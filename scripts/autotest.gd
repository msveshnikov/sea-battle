extends Node
## --autotest: plays a whole match against the AI with a bot admiral on our side and writes
## screenshots + a log to renders/game/. Flags: --mood=day|sunset|night, --arcade, --quick (fewer shots)
## --shots-only (title, placement and two turns, then quit).
## --trailer: no screenshots, music and sea on, window kept on top; log times are movie time
## (frames / 30), for cutting a Movie Maker recording (see README).

var main: Node
var bot: Admiral
var log_lines: PackedStringArray = []
var out_dir := ""
var turns := 0
var t0 := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	out_dir = ProjectSettings.globalize_path("res://renders/game")
	DirAccess.make_dir_recursive_absolute(out_dir)
	t0 = Time.get_ticks_msec()
	if Game.flag("trailer"):
		get_window().always_on_top = true  # an occluded window stops rendering; Movie Maker would repeat frames
	_log("start renderer=%s adapter=%s" % [RenderingServer.get_current_rendering_method(), RenderingServer.get_video_adapter_name()])
	_run()


func _log(s: String) -> void:
	var t := Engine.get_frames_drawn() / 30.0 if Game.flag("trailer") else (Time.get_ticks_msec() - t0) / 1000.0
	var line := "AUTOTEST %6.1fs %s" % [t, s]
	print(line)
	log_lines.append(line)


func shot(name: String) -> void:
	if Game.flag("trailer"):
		_log("mark " + name)
		return
	if Game.flag("nohud") and main and main.hud:
		main.hud.visible = false  # clean captures for store/site images
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var tag := str(Game.flags.get("lang", "")) + str(Game.flags.get("mood", "x")) + ("_net%d" % Net.my_id if Game.flag("online") else "")
	img.save_png(out_dir.path_join("%s_%s.png" % [tag, name]))
	_log("shot " + name)


func _wait(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout


func _run() -> void:
	await _wait(2.0)
	await shot("01_title")
	main.hud.show_ai_setup()
	await _wait(0.6)
	await shot("02_setup")
	Game.difficulty = 0 if Game.flag("trailer") else 2  # trailer: a short match that ends in victory
	Game.mode = "arcade" if Game.flag("arcade") or not Game.flag("classic") else "classic"
	if Game.flag("online"):
		Game.player_name = "Bot%d" % (randi() % 1000)
		main.hud.show_online()
		main.online_quick()
		_log("online: searching")
		while main.state != main.State.PLACEMENT:
			await _wait(0.5)
			if Time.get_ticks_msec() - t0 > 60000:
				_log("online: no opponent found")
				_finish()
				return
		_log("online: matched with %s (id %d, me %d)" % [main.opponent_name, main.opponent_id, Net.my_id])
	else:
		main.start_ai_game()
	if Game.flags.has("mood"):
		main._set_mood(str(Game.flags["mood"]))
	await _wait(2.0)
	# place two ships by hand to exercise the click path, then auto
	main.hover_cell = Vector2i(2, 2)
	main._update_ghost()
	await _wait(0.4)
	await shot("03_placement_ghost")
	main._try_place(Vector2i(2, 2))
	main._try_place(Vector2i(7, 6))
	await _wait(0.6)
	main.on_auto_place()
	await _wait(1.2)
	await shot("04_placement_done")
	_log("fleet placed: %d ships" % main.my_board.ships.size())
	bot = Admiral.new(2, main.arcade)
	main.on_ready()


func my_turn() -> void:
	turns += 1
	if Game.flag("shots-only") and turns > 3:
		_finish()
		return
	await _wait(1.5)
	if main.state != main.State.BATTLE or not main.my_turn:
		return
	var d := bot.decide(main.enemy_track)
	if Game.flag("torpedo") and turns <= 2 and main.charges["torpedo"] > 0:
		# --torpedo: open with a torpedo at a row that holds a ship (turn 1), frames along its run
		var row := 4
		var far := -1
		if main.enemy_board:  # the row whose first ship sits furthest along: the longest run
			for y in 10:
				for x in 10:
					if main.enemy_board.ship_at(Vector2i(x, y)) != -1:
						if x > far:
							far = x
							row = y
						break
		d = {"kind": "torpedo", "cell": Vector2i(2, row)}
		for k in 6:
			get_tree().create_timer(2.5 + k * 0.7, true, false, true).timeout.connect(shot.bind("torpedo_%d" % k))
	if d["kind"] != "shell":
		main.select_ability(d["kind"])
		main.hover_cell = Vector2i(-1, -1)
		main._hover(main.cam.unproject_position(main.arena.enemy_grid.cell_world(d["cell"])))
		await _wait(0.3)
		await shot("ability_%s" % d["kind"])
	else:
		main.hover_cell = Vector2i(-1, -1)
		main._hover(main.cam.unproject_position(main.arena.enemy_grid.cell_world(d["cell"])))
	_log("turn %d: %s at %s" % [turns, d["kind"], d["cell"]])
	if turns <= 2:
		await shot("05_attack_aim_%d" % turns)
	if Game.flag("trailer"):
		await _cine(true)
	main.fire_at(d["cell"])
	if turns == 1:
		await _wait(0.9)
		await shot("06_shell_flight")
	if turns == 3:
		await _wait(2.2)
		await shot("07_impact")
	if turns % 6 == 0 and turns < 30:
		await _wait(2.5)
		await shot("08_battle_%d" % turns)


## Trailer camera: glide from the tactical preset down to a low side angle on the grid being shot at.
var _cine_i := 0
const CINE := [[0.85, -0.42, 0.62], [-0.8, -0.38, 0.6], [0.35, -0.48, 0.52], [-0.4, -0.3, 0.7], [1.1, -0.35, 0.66]]


func _cine(attack := false) -> void:
	var c: Array = CINE[_cine_i % CINE.size()].duplicate()
	_cine_i += 1
	if attack:  # the enemy grid is empty until hits: stay wider and higher
		c[1] *= 0.6
		c[2] = 0.9
	var cam: CameraRig = main.cam
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(cam, "user_yaw", c[0], 1.1)
	tw.tween_property(cam, "user_pitch", c[1], 1.1)
	tw.tween_property(cam, "user_zoom", c[2], 1.1)
	await _wait(1.1)


func game_over(won: bool) -> void:
	_log("game over: %s after %d turns, shots %d hits %d" % ["WON" if won else "LOST", turns, main.shots, main.hits])
	await _wait(3.5)
	await shot("09_game_over")
	if Game.flag("rematch") and Game.flag("online"):
		# --rematch: ask for a rematch; if the opponent is gone this must turn into a quick-match search
		await _wait(2.0)
		_log("rematch: pressed (opponent id %d)" % main.opponent_id)
		main.on_play_again()
		var t := Time.get_ticks_msec()
		while main.state != main.State.PLACEMENT and Time.get_ticks_msec() - t < 150000:
			await _wait(0.5)
			if main.hud.screen_name == "wait" and not has_meta("wait_shot"):
				set_meta("wait_shot", true)
				await _wait(1.0)
				_log("rematch: waiting screen '%s'" % main.hud.status_label.text)
				await shot("11_rematch_wait")
		_log("rematch: %s" % ("new round vs %s" % main.opponent_name if main.state == main.State.PLACEMENT else "timed out"))
	_finish()


func _finish() -> void:
	_log("done")
	var f := FileAccess.open(out_dir.path_join("autotest.log"), FileAccess.WRITE)
	if f:
		f.store_string("\n".join(log_lines))
	get_tree().quit()


func _process(_delta: float) -> void:
	if Game.flag("trailer"):
		var enemy_turn: bool = main != null and main.state == main.State.BATTLE and not main.my_turn
		if enemy_turn and not has_meta("enemy_cine"):
			set_meta("enemy_cine", true)
			get_tree().create_timer(1.45, true, false, true).timeout.connect(_cine)
		elif not enemy_turn and has_meta("enemy_cine"):
			remove_meta("enemy_cine")
		return
	# enemy-turn screenshots (defence camera) a couple of times
	if main and main.state == main.State.BATTLE and not main.my_turn and not has_meta("def_shot"):
		set_meta("def_shot", true)
		get_tree().create_timer(3.2).timeout.connect(func(): shot("10_defense"))
