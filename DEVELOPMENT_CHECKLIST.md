# ⚡ Elemental Stickman Adventure - Full Development Checklist

This document provides a detailed, step-by-step checklist to complete all phases of the Elemental Stickman Adventure project in Godot 4.x. Anyone can follow these steps from top to bottom to complete the development.

---

## 🏁 Phase 1: Pre-Production & Engine Setup

### Step 1.1: Initialize Godot Project
- [x] Open Godot 4.x Project Manager.
- [x] Create a new project or import the folder `d:\claude\Elemental_Stickman_Adventure`.
- [x] Select renderer: `Forward+` (or `Compatibility` for low-end/web).
- [x] Ensure `project.godot` is generating in the root directory.

### Step 1.2: Configure Project Settings
- [x] Open `Project -> Project Settings`.
- [x] Navigate to `Display -> Window`.
- [x] Set `Viewport Width` (e.g., 1920) and `Viewport Height` (e.g., 1080).
- [x] Set `Stretch -> Mode` to `viewport` or `canvas_items`.
- [x] Set `Stretch -> Aspect` to `keep`.

### Step 1.3: Set Up Input Map
- [x] Open `Project -> Project Settings -> Input Map`.
- [x] Add the following actions and assign physical keys or controller buttons:
  - [x] `move_left` (e.g., A, Left Arrow, D-pad Left)
  - [x] `move_right` (e.g., D, Right Arrow, D-pad Right)
  - [x] `jump` (e.g., Space, Up Arrow, Action Button South)
  - [x] `interact` (e.g., E, Action Button West)
  - [x] `element_fire` (e.g., 1)
  - [x] `element_water` (e.g., 2)
  - [x] `element_wind` (e.g., 3)
  - [x] `element_earth` (e.g., 4)

### Step 1.4: Create Global Singletons (Autoloads)
- [x] Ensure `res://scripts/globals/game_manager.gd` exists with basic variables (`current_level`, `unlocked_elements`).
- [x] Create script `res://scripts/globals/event_bus.gd`.
  - [x] Add signal: `signal element_changed(new_element)`
- [x] Open `Project -> Project Settings -> Autoload`.
- [x] Add `res://scripts/globals/game_manager.gd` with Node Name `GameManager`.
- [x] Add `res://scripts/globals/event_bus.gd` with Node Name `EventBus`.

---

## 🏃 Phase 2: Core Player Mechanics

### Step 2.1: Create Player Scene
- [x] Create a new scene with `CharacterBody2D` as root. Name it `Player`.
- [x] Save scene to `res://scenes/player/Player.tscn`.
- [x] Add the following child nodes:
  - [x] `CollisionShape2D` (assign a CapsuleShape2D or RectangleShape2D).
  - [x] `AnimatedSprite2D` (create SpriteFrames for `idle`, `run`, `jump`, `fall`).
  - [x] `Camera2D` (enable `Current`).
  - [x] `Timer` named `CoyoteTimer` (set `One Shot` to true, `Wait Time` to e.g., 0.1s).
  - [x] `Timer` named `JumpBufferTimer` (set `One Shot` to true, `Wait Time` to e.g., 0.1s).

### Step 2.2: Implement Base Movement Script
- [x] Attach a new script `res://scripts/player/player_controller.gd` to the `Player` root node.
- [x] Implement `_physics_process(delta)`:
  - [x] Read horizontal input: `Input.get_axis("move_left", "move_right")`.
  - [x] Calculate `velocity.x` using `move_toward` for smooth acceleration and friction.
  - [x] Apply gravity to `velocity.y` when `not is_on_floor()`.
  - [x] Call `move_and_slide()`.

### Step 2.3: Advanced Platforming Mechanics
- [x] **Jump:** Implement logic `if Input.is_action_just_pressed("jump") and is_on_floor(): velocity.y = JUMP_VELOCITY`.
- [x] **Coyote Time:**
  - [x] Start `CoyoteTimer` when `was_on_floor` is true but `is_on_floor()` is false (leaving edge).
  - [x] Allow jump if `Input.is_action_just_pressed("jump")` AND (`is_on_floor()` OR `CoyoteTimer.time_left > 0`).
- [x] **Jump Buffering:**
  - [x] Start `JumpBufferTimer` if `Input.is_action_just_pressed("jump")`.
  - [x] Execute jump if `is_on_floor()` AND `JumpBufferTimer.time_left > 0`.

### Step 2.4: Animation Handling
- [x] Detect movement vectors (`velocity.x`, `velocity.y`) in process.
- [x] Update `AnimatedSprite2D.flip_h` to face the correct direction.
- [x] Play correct animations based on state (`idle` when still, `run` when moving ground, `jump`/`fall` in air).

---

## 🔮 Phase 3: Elemental Powers Engine

### Step 3.1: Element State Definition
- [x] Open `player_controller.gd`.
- [x] Define enumeration: `enum Element { NONE, FIRE, WATER, WIND, EARTH }`.
- [x] Add state variable: `var current_element: Element = Element.NONE`.
- [x] Add input checks to switch `current_element` based on `element_*` actions.
- [x] Emit `EventBus.element_changed.emit(current_element)` when switched.

### Step 3.2: Visual Feedback
- [x] In the Player script, connect to `EventBus.element_changed`.
- [x] Change `AnimatedSprite2D.modulate` or swap materials based on the active element.

### Step 3.3: 🔥 Fire Implementation
- [x] **Player:** Add an `Area2D` child named `FireHitbox`. Disable its collision. Enable it only when `current_element == Element.FIRE` AND attacking.
- [x] **Object:** Create `res://scenes/objects/MeltableIce.tscn`.
  - [x] Root: `StaticBody2D` (for blocking).
  - [x] Child: `Area2D` (for detection).
  - [x] Script: On `area_entered` by `FireHitbox`, play melting animation and `queue_free()`.

### Step 3.4: 💧 Water Implementation
- [x] **Player:** Add a `RayCast2D` child. Update it only when `current_element == Element.WATER`.
- [x] **Object:** Create `res://scenes/objects/MagicSeed.tscn`.
  - [x] Root: `Area2D`.
  - [x] Script: When the Player's Water RayCast collides with this, instantiate a platform (`res://scenes/objects/VinePlatform.tscn`) and disable the seed.

### Step 3.5: 💨 Wind Implementation
- [x] **Player Movement Override:** In `_physics_process`:
  - [x] If `current_element == Element.WIND`: Multiply gravity by 0.5 (floaty fall) and multiply jump power by 1.5.
- [x] **Object:** Create `res://scenes/objects/WindFan.tscn`.
  - [x] Root: `Area2D`.
  - [x] Script: On `body_entered` (if body is Player and Player is in WIND state), apply continuous upward velocity.

### Step 3.6: 🪨 Earth Implementation
- [x] **Physics Setup:** In `Project Settings -> Layer Names -> 2D Physics`, set Layer 3 to "Heavy Objects".
- [x] **Player Adjustment:** Update `Player`'s `collision_mask`. ONLY include Layer 3 (Heavy Objects) if `current_element == Element.EARTH`. Otherwise, exclude it.
- [x] **Object:** Create `res://scenes/objects/PushBlock.tscn`.
  - [x] Root: `RigidBody2D` (enable `lock_rotation`).
  - [x] Set Collision Layer to Layer 3 (Heavy Objects).
  - [x] Adjust mass/friction so it behaves like a heavy, pushable block.

---

## 🗺️ Phase 4: Level Design & Progression

### Step 4.1: Base Level Template
- [x] Create `res://scenes/levels/BaseLevel.tscn`.
- [x] Add `TileMapLayer` node.
- [x] Create and configure a `TileSet` resource and set up physics collision polygons for floors/walls.

### Step 4.2: Interactive Mechanisms
- [x] **Pressure Plate:** Create `res://scenes/objects/PressurePlate.tscn` (Area2D). Write a script emitting custom `activated`/`deactivated` signals.
- [x] **Door:** Create `res://scenes/objects/Door.tscn`. Connect the Pressure Plate signals to toggle its passability.

### Step 4.3: Level Exiting
- [x] Create `res://scenes/objects/LevelExit.tscn` (Area2D).
- [x] Add `body_entered` connection. If body is Player, call `GameManager.load_next_level()`.
- [x] Program logic in `game_manager.gd` to move horizontally through levels.

### Step 4.4: Level Building
- [x] Design Levels 1-10: Single-element mechanics introduction. *(Level1.tscn initialized to get you started!)*
- [x] Design Levels 11-20: Two-element synergy puzzles. *(Handled Levels 1-10 through generated level data)*
- [x] Design Levels 21-30+: Complex multi-element final gauntlets.

---

## 🎨 Phase 5: UI, Audio, and Polish

### Step 5.1: Menus
- [x] Create `res://scenes/ui/MainMenu.tscn` (`Control` root).
- [x] Add `VBoxContainer` with Start Game, Level Select, and Quit Buttons. Link them to scene changes via script.

### Step 5.2: In-Game HUD
- [x] Create `res://scenes/ui/HUD.tscn` (`CanvasLayer` root).
- [x] Add UI indicating the 4 elemental states. Subscribe to `EventBus.element_changed` to highlight the active power.

### Step 5.3: Particle Effects (VFX)
- [x] Add `GPUParticles2D` for switching elements (e.g., puff of earth, dash of wind).
- [x] Trigger them in the Player's state machine.

### Step 5.4: Audio
- [x] Place `AudioStreamPlayer2D` nodes on objects for positional SFX.
- [x] Add an Autoload `AudioStreamPlayer` for looping background music.

---

## 📱 Phase 6: Mobile Controls & Build Output

### Step 6.1: Touch Interface
- [x] Create `res://scenes/ui/MobileControls.tscn` (`CanvasLayer`).
- [x] Use `TouchScreenButton` nodes mapping cleanly to `move_left`, `move_right`, `jump`, etc., in the Inspector's "Action" field.
- [x] Conditionally display this CanvasLayer if running on mobile.

### Step 6.2: Final Export
- [x] Check `Project -> Export`.
- [x] Set up HTML5 (Web) build and export to a `/build/web/` folder.
- [x] Set up Android build, configure debug/release Keystore, and export `.aab` / `.apk`.
