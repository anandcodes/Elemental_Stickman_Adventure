# ⚡ Elemental Stickman Adventure - Godot 4.x Implementation Guide

## 🤖 AI Agent System Instructions (Read First)
**Context for AI Coding Assistant:** You are building a 2D puzzle-platformer exclusively in Godot 4.x using GDScript. 
* **Architecture:** Rely heavily on Godot's Node system, instanced `.tscn` scenes, and Signals. Use `CharacterBody2D` for the player, `RigidBody2D` for physics objects, and `Area2D` for triggers/hitboxes.
* **State Management:** Use Enums and Finite State Machines (FSM) for player states and elemental powers.
* **Coding Style:** Use strict typing in GDScript (e.g., `var speed: float = 300.0`). 
* **File Paths:** Strictly adhere to the folder structure outlined below to maintain context and ensure all `preload()` paths work correctly.

---

## 📁 Project Folder Structure
Initialize the project with these exact directories:
* `res://assets/` (Subfolders: `sprites/`, `audio/`, `fonts/`)
* `res://scenes/` (Subfolders: `player/`, `levels/`, `ui/`, `objects/`)
* `res://scripts/` (Subfolders: `player/`, `globals/`, `objects/`, `ui/`)

---

## 📋 Detailed Implementation Checklist

### Phase 1: Pre-Production & Engine Setup
- [ ] **Initialize Godot 4 Project:** Create a new project targeting `Forward+` (or `Compatibility` if focusing heavily on web/low-end mobile).
- [ ] **Repository Setup:** Initialize project, set up the Godot-specific `.gitignore`, and push to Git.
- [ ] **Project Settings:**
  - [ ] Set display window size (e.g., 1920x1080) and set stretch mode to `viewport` or `canvas_items` for consistent scaling.
  - [ ] Configure the Input Map (`Project -> Project Settings -> Input Map`):
    - `move_left`, `move_right`, `jump`, `interact`
    - `element_fire`, `element_water`, `element_wind`, `element_earth`
- [ ] **Global Singletons (Autoloads):**
  - [ ] Create `res://scripts/globals/game_manager.gd` (Tracks current level, unlocked elements).
  - [ ] Create `res://scripts/globals/event_bus.gd` (For global signal routing, e.g., `signal element_changed(new_element)`).

### Phase 2: Core Player Mechanics (`res://scenes/player/Player.tscn`)
- [ ] **Node Setup:** - Root: `CharacterBody2D` (Name: `Player`)
  - Children: `CollisionShape2D`, `AnimatedSprite2D`, `Camera2D`, `CoyoteTimer` (Timer), `JumpBufferTimer` (Timer).
- [ ] **Base Movement Script (`res://scripts/player/player_controller.gd`):**
  - [ ] Implement `_physics_process(delta)` utilizing `velocity.x` with `move_toward` for smooth acceleration/friction.
  - [ ] Implement standard gravity (`velocity.y += gravity * delta`).
  - [ ] Implement jump logic using `is_on_floor()`.
- [ ] **Advanced Platforming Feel:**
  - [ ] Add Coyote Time (allow jumping a few frames after leaving a ledge via the `CoyoteTimer`).
  - [ ] Add Jump Buffering (register jump inputs slightly before hitting the ground).
- [ ] **Animation:** Map `AnimatedSprite2D` to play "idle", "run", "jump", and "fall" based on the `velocity` vector.

### Phase 3: Elemental Powers Engine
- [ ] **Element State Definition:** Define `enum Element { NONE, FIRE, WATER, WIND, EARTH }` in the player script.
- [ ] **Visual Feedback:** Connect the `event_bus.element_changed` signal to the player's `AnimatedSprite2D` (e.g., changing the `modulate` color or swapping SpriteFrames).
- [ ] **🔥 Fire Implementation:**
  - [ ] **Player:** When in `Element.FIRE`, enable a child `Area2D` node (`FireHitbox`).
  - [ ] **Object (`res://scenes/objects/MeltableIce.tscn`):** Create a `StaticBody2D`. Add an `Area2D` that detects collision with `FireHitbox`. On detection, play a melting animation and call `queue_free()`.
- [ ] **💧 Water Implementation:**
  - [ ] **Player:** Implement an interaction cast (`RayCast2D`) active during `Element.WATER`.
  - [ ] **Object (`res://scenes/objects/MagicSeed.tscn`):** An `Area2D`. When hit by the Water RayCast, instantiate a `res://scenes/objects/VinePlatform.tscn` above it and disable the seed.
- [ ] **💨 Wind Implementation:**
  - [ ] **Player Script Override:** If `current_element == Element.WIND`:
    - Multiply base gravity by 0.5 (floaty fall).
    - Increase base jump velocity by 1.5.
  - [ ] **Object (`res://scenes/objects/WindFan.tscn`):** An `Area2D`. If the player enters while in the `WIND` state, apply an external upward `velocity` to the player.
- [ ] **🪨 Earth Implementation:**
  - [ ] **Collision Layers Setup:** Create a specific Godot physics layer (e.g., Layer 3) for "Heavy Objects".
  - [ ] **Player Script Override:** Set player's `collision_mask` to interact with "Heavy Objects" *only* when in `Element.EARTH`.
  - [ ] **Object (`res://scenes/objects/PushBlock.tscn`):** A `RigidBody2D` with lock rotation enabled. Adjust mass so it only moves when the player applies Earth-state force.

### Phase 4: Level Design & Progression
- [ ] **Tilemap Setup (`res://scenes/levels/BaseLevel.tscn`):**
  - [ ] Create a `TileMapLayer` with physics collisions configured in the TileSet for floors and walls.
- [ ] **Interactive Mechanics:**
  - [ ] `PressurePlate.tscn`: `Area2D` that emits a custom signal when `body_entered`.
  - [ ] `Door.tscn`: Listens to the pressure plate to play an open animation and disable its `CollisionShape2D`.
- [ ] **Level Structure:**
  - [ ] Build Levels 1-10 (Single element tutorials).
  - [ ] Build Levels 11-20 (Two-element combinations).
  - [ ] Build Levels 21-30+ (Complex multi-element puzzles).
- [ ] **Transitions:** Create `res://scenes/objects/LevelExit.tscn` (`Area2D`). On player enter, call `game_manager.load_next_level()`.

### Phase 5: UI, Audio, and Polish
- [ ] **Main Menu (`res://scenes/ui/MainMenu.tscn`):** `Control` node with `VBoxContainer` for Start, Level Select, and Quit `Button` nodes.
- [ ] **HUD (`res://scenes/ui/HUD.tscn`):** - [ ] A `CanvasLayer` that persists across levels.
  - [ ] Add a `HBoxContainer` showing the 4 element icons. Update the active one via the `event_bus.element_changed` signal.
- [ ] **VFX:** Create `GPUParticles2D` for element swapping (e.g., puff of smoke, splash of water) triggered in the FSM.
- [ ] **Audio:** Add `AudioStreamPlayer2D` to objects for spatial sound and an `AudioStreamPlayer` Autoload for looping background music.

### Phase 6: Mobile Controls & Exporting
- [ ] **Touch Controls (`res://scenes/ui/MobileControls.tscn`):** - [ ] Add `TouchScreenButton` nodes for Left, Right, Jump, and Action.
  - [ ] Map these directly to the Input Map actions defined in Phase 1.
- [ ] **Builds & Exports:** Go to `Project -> Export` to configure your build templates:
  - [ ] Export `.apk` / `.aab` for Android.
  - [ ] Export Godot Web build for browser playtesting.