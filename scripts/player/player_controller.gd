extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -400.0

enum Element { NONE, FIRE, WATER, WIND, EARTH }
var current_element: Element = Element.NONE

# Get the gravity from the project settings to be synced with RigidBody nodes.
var default_gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var placeholder_visual: ColorRect = $PlaceholderVisual
@onready var coyote_timer: Timer = $CoyoteTimer
@onready var jump_buffer_timer: Timer = $JumpBufferTimer
@onready var fire_hitbox: Area2D = $FireHitbox
@onready var fire_shape: CollisionShape2D = $FireHitbox/CollisionShape2D
@onready var water_raycast: RayCast2D = $WaterRayCast

var was_on_floor: bool = false
var facing_direction: float = 1.0

func _ready() -> void:
	EventBus.element_changed.connect(_on_element_changed)

func _physics_process(delta: float) -> void:
	_handle_element_input()
	
	var current_gravity = default_gravity * (0.5 if current_element == Element.WIND else 1.0)
	var current_jump = JUMP_VELOCITY * (1.5 if current_element == Element.WIND else 1.0)

	# Handle gravity
	if not is_on_floor():
		velocity.y += current_gravity * delta
		
		# Start coyote timer if we just left the floor (and aren't moving up)
		if was_on_floor and velocity.y >= 0:
			coyote_timer.start()
			
	# Handle jump buffer
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer.start()
		
	# Handle jump execution (Jump Buffering and Coyote Time)
	var can_jump = is_on_floor() or (not coyote_timer.is_stopped())
	if can_jump and not jump_buffer_timer.is_stopped():
		velocity.y = current_jump
		jump_buffer_timer.stop()
		coyote_timer.stop()

	# Get the input direction and handle the movement/deceleration.
	var direction := Input.get_axis("move_left", "move_right")
	if direction:
		# Smooth acceleration
		velocity.x = move_toward(velocity.x, direction * SPEED, SPEED * 10 * delta)
		facing_direction = direction
	else:
		# Smooth friction
		velocity.x = move_toward(velocity.x, 0, SPEED * 10 * delta)

	# Handle Fire and Water Actions (assuming 'interact' is the action button)
	_handle_abilities()

	was_on_floor = is_on_floor()
	move_and_slide()
	
	# Handle pushing RigidBody2D objects on Layer 3
	if current_element == Element.EARTH:
		for i in get_slide_collision_count():
			var c = get_slide_collision(i)
			if c.get_collider() is RigidBody2D:
				# Only push horizontally if we are walking into the side of the box
				if abs(c.get_normal().x) > 0.5 and direction != 0:
					c.get_collider().apply_central_force(Vector2(direction * 4000.0, 0))

	_update_animations(direction)

func _handle_element_input() -> void:
	if Input.is_action_just_pressed("element_fire"):
		_switch_element(Element.FIRE)
	elif Input.is_action_just_pressed("element_water"):
		_switch_element(Element.WATER)
	elif Input.is_action_just_pressed("element_wind"):
		_switch_element(Element.WIND)
	elif Input.is_action_just_pressed("element_earth"):
		_switch_element(Element.EARTH)

func _switch_element(new_element: Element) -> void:
	if current_element != new_element:
		current_element = new_element
		EventBus.element_changed.emit(current_element)

func _on_element_changed(new_element: Element) -> void:
	# Visual Feedback
	match new_element:
		Element.NONE: placeholder_visual.color = Color(1, 1, 1)     # White
		Element.FIRE: placeholder_visual.color = Color(1, 0.3, 0.3) # Red
		Element.WATER: placeholder_visual.color = Color(0.3, 0.5, 1) # Blue
		Element.WIND: placeholder_visual.color = Color(0.6, 1, 0.6)  # Light Green
		Element.EARTH: placeholder_visual.color = Color(0.7, 0.5, 0.3) # Brown

	# Collision Mask Changes for Earth (Layer 3 is Heavy Objects -> bit 2, so value 4)
	if new_element == Element.EARTH:
		set_collision_mask_value(3, true)
	else:
		set_collision_mask_value(3, false)
		
	# Reset abilities states
	fire_shape.disabled = true
	water_raycast.enabled = false

func _handle_abilities() -> void:
	if current_element == Element.FIRE:
		# Update hitbox direction
		fire_hitbox.position.x = 36 * facing_direction
		if Input.is_action_pressed("interact"):
			fire_shape.disabled = false
			for area in fire_hitbox.get_overlapping_areas():
				if area.get_parent().has_method("melt"):
					area.get_parent().melt()
		else:
			fire_shape.disabled = true
			
	elif current_element == Element.WATER:
		water_raycast.target_position = Vector2(80 * facing_direction, 0)
		water_raycast.enabled = true
		water_raycast.force_raycast_update() # Ensure raycast physics are calculated immediately
		
		if Input.is_action_just_pressed("interact") and water_raycast.is_colliding():
			var collider = water_raycast.get_collider()
			if collider and collider.has_method("grow_vine"):
				collider.grow_vine()

func _update_animations(direction: float) -> void:
	# Update sprite facing direction
	if direction > 0:
		animated_sprite.flip_h = false
	elif direction < 0:
		animated_sprite.flip_h = true
		
	# Play correct animations based on state
	if is_on_floor():
		if direction == 0:
			animated_sprite.play("idle")
		else:
			animated_sprite.play("run")
	else:
		if velocity.y < 0:
			animated_sprite.play("jump")
		else:
			animated_sprite.play("fall")
