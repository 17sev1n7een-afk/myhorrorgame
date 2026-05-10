extends CharacterBody3D
@export var walk_speed=5.0
@export var jump_force=4.0
@export var mouse_sens=0.002
@export var run_speed=10.0
@onready var head: Node3D = $head
@onready var camera_3d: Camera3D = $head/Camera3D
enum state{
	IDLE,
	WALKING,
	RUNNING,
	JUMPING
}
var current_state:state=state.IDLE
var gravity=9.8
var current_input_dir=Vector3.ZERO
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if mouse_sens == null or mouse_sens == 0:
		mouse_sens = 0.002
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		head.rotate_y(-event.relative.x * mouse_sens)
		camera_3d.rotate_x(-event.relative.y * mouse_sens)
		camera_3d.rotation.x=clamp(camera_3d.rotation.x,deg_to_rad(-90),deg_to_rad(90))

func _physics_process(delta: float) -> void:
	
	match current_state:
		state.IDLE:
			process_idle_state(delta)
		state.WALKING:
			process_walking_state(delta)
		state.RUNNING:
			process_running_state(delta)
		state.JUMPING:
			process_jumping_state(delta)
	move_and_slide()
func process_idle_state(delta):
	apply_gravity(delta)
	velocity.x=move_toward(velocity.x,0,walk_speed)
	velocity.z=move_toward(velocity.z,0,walk_speed)
	var input_dir=get_input_direction()
	if input_dir!=Vector3.ZERO:
		current_state=state.WALKING
	if Input.is_action_just_pressed("jump")and is_on_floor():
		current_state=state.JUMPING
		
func process_walking_state(delta):
	apply_gravity(delta)
	var input_dir=get_input_direction()
	if input_dir == Vector3.ZERO:
		current_state=state.IDLE
	elif Input.is_action_just_pressed("run"):
		current_state=state.RUNNING
	elif Input.is_action_just_pressed("jump")and is_on_floor():
		current_state=state.JUMPING
	else:
		velocity.x=input_dir.x*walk_speed
		velocity.z=input_dir.z*walk_speed
func process_running_state(delta):
	apply_gravity(delta)
	var input_dir=get_input_direction()
	if input_dir == Vector3.ZERO:
		current_state=state.IDLE
	elif !Input.is_action_just_pressed("run"):
		current_state=state.RUNNING
	elif Input.is_action_just_pressed("jump")and is_on_floor():
		current_state=state.JUMPING
	else:
		velocity.x=input_dir.x*run_speed
		velocity.z=input_dir.z*run_speed
func process_jumping_state(delta):
	apply_gravity(delta)
	if is_on_floor():
		current_state=state.IDLE
	else:
		var input_dir=get_input_direction()
		velocity.x=input_dir.x*walk_speed
		velocity.z=input_dir.z*walk_speed
func get_input_direction():
	var input_dir=Vector3.ZERO
	input_dir.x=Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	input_dir.z=Input.get_action_strength("move_down") - Input.get_action_strength("move_up")
	return input_dir.normalized().rotated(Vector3.UP,camera_3d.global_transform.basis.get_euler().y)
func apply_gravity(delta):
	if not is_on_floor():
		velocity.y-=gravity*delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y=jump_force
