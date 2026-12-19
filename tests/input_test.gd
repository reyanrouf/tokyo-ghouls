extends Node
var failures:= 0
func check(condition: bool, message: String) -> void:
	if not condition:
		failures +=1
		push_error("FAIL: "+message)
func frames(n: int) -> void:
	for i in range(n):
		await get_tree().physics_frame
func _ready() -> void:
	call_deferred("run")
func run() -> void:
	Campaign.mobile_controls = true
	var level = load("res://scenes/chapters/chapter_04.tscn").instantiate()
	add_child(level)
	await frames(15)
	var player = level.player
	check(player.is_on_floor(),"floor collision")
	var start: Vector3 = player.position
	Input.action_press("move_forward")
	await frames(20)
	Input.action_release("move_forward")
	check(player.position.z < start.z-0.6,"keybord movement")
	var before: float = player.position.x
	player.mobile_move = Vector2(1,0)
	await frames(20)
	player.mobile_move = Vector2.ZERO
	check(player.position.x>before+0.6,"mobile move vector")
	var yaw: float = player.yaw
	player.look(Vector2(20,0))
	check(player.yaw != yaw,"camera orbit")
	player.hurt(15)
	check(player.health==85,"camera orbit")
	player.restore()
	check(player.health==100,"recovery")
	player.hurt(100)
	check(player.health==0 and level.overlay_open and player.locked,"deathscreen")
	print("INPUT TEST FINISHED; failures=",failures)
	level.queue_free()
	await get_tree().process_frame
	get_tree().quit(failures)
