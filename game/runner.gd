extends Node3D

const Courses = preload("res://game/courses.gd")
const Daily = preload("res://game/daily.gd")
const Endless = preload("res://game/endless.gd")
const Ghost = preload("res://game/ghost.gd")
const Rooftops = preload("res://game/rooftops.gd")
const Interface = preload("res://game/interface.gd")
const Records = preload("res://game/records.gd")
const Rush = preload("res://game/rush.gd")
const Career = preload("res://game/career.gd")
const Circuit = preload("res://game/circuit.gd")
const Replay = preload("res://game/replay.gd")
const Runners = preload("res://game/runner_profiles.gd")
const Gadgets = preload("res://game/gadgets.gd")
const SeedSprint = preload("res://game/seed_sprint.gd")
const Workshop = preload("res://game/workshop.gd")
const Blackout = preload("res://game/blackout.gd")
const Mastery = preload("res://game/mastery.gd")
const HighStakes = preload("res://game/high_stakes.gd")
const ReverseRelay = preload("res://game/reverse_relay.gd")
const PhaseRun = preload("res://game/phase_run.gd")
const FrontierCourse = preload("res://game/frontier_course.gd")
const WorldTour = preload("res://game/world_tour.gd")
const TourCup = preload("res://game/tour_cup.gd")
const Season = preload("res://game/season.gd")
const OnlineCup = preload("res://game/online_cup.gd")

const JUMP_SPEED := 8.5
const GRAVITY := 22.0
const SLIDE_SECONDS := 0.70
const FINISH_BONUS := 300
const SWIPE_THRESHOLDS := [38.0, 27.0, 18.0]
const NOTICE_SECONDS := 1.5
const WORKSHOP_UNDO_LIMIT := 24

enum State {
	MENU, RUNNING, PAUSED, RESULTS, OUTFITS, TEST_PURCHASE, TEST_REWARD, ANDROID_REWARD, SETTINGS,
	DAILY_BRIEFING, MISSIONS,
	GHOST_BRIEFING, PRACTICE_BRIEFING,
	RUNNERS,
	RUSH_BRIEFING, RUSH_RECORDS,
	CAREER,
	CIRCUIT_BRIEFING, CIRCUIT_RECORDS,
	REPLAY,
	GADGETS,
	SEED_BRIEFING, SEED_RECORDS,
	WORKSHOP, WORKSHOP_LIBRARY, WORKSHOP_NAME, WORKSHOP_COURSE,
	BLACKOUT_BRIEFING, BLACKOUT_RECORDS, MASTERY,
	STAKES_BRIEFING, STAKES_CHECKPOINT, STAKES_RECORDS,
	GADGET_TUNING, REVERSE_BRIEFING, PHASE_BRIEFING, PHASE_RECORDS,
	FRONTIER_BRIEFING, FRONTIER_RECORDS, TOUR_BRIEFING, TOUR_CUP_BRIEFING, SEASON, ONLINE_CUP,
}

enum CourseMode { DELIVERY, GHOST, PRACTICE, WORKSHOP, REVERSE }

var _state: State = State.MENU
var _selected := 0
var _campaign_page := Courses.CITY
var _hub_page := Interface.Hub.COURSES
var _course_mode := CourseMode.DELIVERY
var _reverse: ReverseRelay
var _reverse_choice := 0
var _reverse_return_course := 0
var _mastery_return: State = State.MENU
var _mastery_run: Mastery
var _mastery_stunt := ""
var _new_mastery := 0
var _recording := Ghost.new()
var _replay: Replay
var _opponent: Dictionary = {}
var _opponent_distance := 0.0
var _practice_section := 0
var _practice_slow := false
var _practice_start := 0.0
var _practice_countdown := 0.0
var _practice_attempt := 0
var _records := Records.new()
var _workshop_rows := _records.workshop_rows()
var _workshop_brush := "o"
var _workshop_undo: Array[Array] = []
var _workshop_course_code := ""
var _workshop_name_target := ""
var _workshop_race: Dictionary = {}
var _settings := _records.settings()
var _settings_return: State = State.MENU
var _settings_timer := Timer.new()
var _world: Rooftops
var _camera := Camera3D.new()
var _interface := Interface.new()
var _sounds: Dictionary = {}
var _level_rows: Array = []
var _finish := 0.0
var _speed := 0.0
var _distance := 0.0
var _lane := 1
var _x := 0.0
var _height := 0.0
var _vertical_speed := 0.0
var _slide_remaining := 0.0
var _run_time := 0.0
var _splits := PackedInt32Array()
var _best_splits := PackedInt32Array()
var _boost_until := 0.0
var _ambient_time := 0.0
var _outfit_time := 0.0
var _next_row := 0
var _endless := false
var _seed_code := ""
var _seed_race := false
var _seed_draft := ""
var _seed_records_return: State = State.SEED_BRIEFING
var _blackout: Blackout
var _blackout_records_return: State = State.BLACKOUT_BRIEFING
var _phase_run: PhaseRun
var _phase_records_return: State = State.PHASE_BRIEFING
var _frontier: FrontierCourse
var _tour: WorldTour
var _cup: TourCup
var _cup_previous := false
var _online := OnlineCup.new()
var _online_board: Dictionary = {}
var _online_challenge: Dictionary = {}
var _online_notice := ""
var _online_pending := false
var _online_configure := false
var _online_url_draft := ""
var _online_alias_draft := ""
var _frontier_records_return: State = State.FRONTIER_BRIEFING
var _stakes: HighStakes
var _stakes_records_return: State = State.STAKES_BRIEFING
var _daily := false
var _rush: Rush
var _rush_stunt := ""
var _rush_records_return: State = State.RUSH_BRIEFING
var _circuit: Circuit
var _circuit_week := 0
var _circuit_return_course := 0
var _circuit_records_return: State = State.CIRCUIT_BRIEFING
var _run_day := 0
var _run_season_xp := 0
var _season_banked := 0
var _run_season_id := 0
var _screen_day := 0
var _day_check := 0.0
var _banked_packages := 0
var _run_credits := 0
var _run_xp := 0
var _run_farthest := 0
var _shield := false
var _shield_reserve := 0
var _shield_row := -1
var _magnet_until := 0.0
var _gadget: Gadgets
var _tuning_gadget := ""
var _streak := 0
var _scored_this_row := false
var _packages := 0
var _points_from_packages := 0
var _collected: Dictionary = {}
var _active_finger := -1
var _swipe_origin := Vector2.ZERO
var _can_advance := false
var _revived := false
var _revive_lane := -1
var _revive_row := 0
var _run_notice := ""
var _notice_until := 0.0
var _completed := false
var _result_summary := ""
var _new_best := false
var _new_medal := false
var _new_fastest := false
var _android: Object
var _reward_request := 0
var _ad_status := ""
var _ads_mode := "disabled"
var _privacy_available := false
var _privacy_message := ""
var _play_price := ""
var _play_status := ""
var _play_purchase_pending := false

func _ready() -> void:
	if Engine.has_singleton("RooflineAndroid"):
		_android = Engine.get_singleton("RooflineAndroid")
		_ads_mode = _android.getAdsMode()
		_android.reward_result.connect(_on_ad_result)
		_android.privacy_options.connect(_on_privacy_options)
		_android.store_offer.connect(_on_store_offer)
		_android.play_ownership.connect(_on_play_ownership)
		_android.purchase_result.connect(_on_play_purchase_result)
	add_child(_camera)
	_camera.current = true
	_set_camera_fov(52.0)
	_camera.far = 250.0
	_add_sound("jump", 312.0, 560.0, 0.075)
	_add_sound("slide", 230.0, 142.0, 0.090)
	_add_sound("package", 660.0, 960.0, 0.105)
	_add_sound("crash", 180.0, 65.0, 0.23)
	_add_sound("finish", 550.0, 1120.0, 0.32)
	_add_sound("power", 460.0, 1080.0, 0.19)
	_add_sound("shield", 280.0, 105.0, 0.16)
	_settings_timer.one_shot = true
	_settings_timer.wait_time = 0.25
	_settings_timer.timeout.connect(func() -> void: _records.save_settings(_settings))
	add_child(_settings_timer)
	add_child(_online)
	_apply_settings()
	add_child(_interface)
	_interface.ad_surface_changed.connect(_sync_ad_surface)
	_interface.level_selected.connect(_select)
	_interface.campaign_page_selected.connect(_select_campaign_page)
	_interface.mastery_pressed.connect(_show_mastery)
	_interface.mastery_closed.connect(_close_mastery)
	_interface.ghost_pressed.connect(_show_ghost)
	_interface.ghost_started.connect(_start_ghost)
	_interface.replay_pressed.connect(_show_replay)
	_interface.replay_toggled.connect(_toggle_replay)
	_interface.replay_seek.connect(_seek_replay)
	_interface.replay_scrubbing.connect(_set_replay_scrubbing)
	_interface.replay_camera_pressed.connect(_cycle_replay_camera)
	_interface.replay_rate_pressed.connect(_cycle_replay_rate)
	_interface.practice_pressed.connect(_show_practice)
	_interface.practice_started.connect(_start_practice)
	_interface.start_pressed.connect(_start)
	_interface.endless_pressed.connect(_start_endless)
	_interface.rush_pressed.connect(_show_rush)
	_interface.rush_started.connect(_start_rush)
	_interface.rush_records_pressed.connect(_show_rush_records)
	_interface.rush_records_closed.connect(_close_rush_records)
	_interface.circuit_pressed.connect(_show_circuit)
	_interface.circuit_started.connect(_start_circuit)
	_interface.circuit_next_pressed.connect(_next_circuit_leg)
	_interface.circuit_records_pressed.connect(_open_circuit_records)
	_interface.circuit_records_closed.connect(_close_circuit_records)
	_interface.circuit_records_tab.connect(_render_circuit_records)
	_interface.daily_pressed.connect(_show_daily)
	_interface.daily_started.connect(_start_daily)
	_interface.missions_pressed.connect(_show_missions)
	_interface.career_pressed.connect(_show_career)
	_interface.career_tab_selected.connect(_show_career)
	_interface.pause_pressed.connect(_pause)
	_interface.resume_pressed.connect(_resume)
	_interface.retry_pressed.connect(_start)
	_interface.menu_pressed.connect(_go_courses)
	_interface.hub_selected.connect(_select_hub)
	_interface.gadgets_pressed.connect(_show_gadgets)
	_interface.gadgets_closed.connect(_close_gadgets)
	_interface.gadget_selected.connect(_select_gadget)
	_interface.gadget_tuning_pressed.connect(_show_gadget_tuning)
	_interface.gadget_tuning_closed.connect(_show_gadgets)
	_interface.gadget_upgrade_pressed.connect(_upgrade_gadget)
	_interface.gadget_activated.connect(_activate_gadget)
	_interface.seed_pressed.connect(_show_seed_sprint)
	_interface.seed_closed.connect(_close_seed_sprint)
	_interface.seed_started.connect(_start_seed_sprint)
	_interface.seed_ghost_pressed.connect(_start_seed_sprint.bind(true))
	_interface.seed_records_pressed.connect(_open_seed_records)
	_interface.seed_records_closed.connect(_close_seed_records)
	_interface.workshop_pressed.connect(_show_workshop)
	_interface.workshop_closed.connect(_close_workshop)
	_interface.workshop_tool_selected.connect(_select_workshop_tool)
	_interface.workshop_cell_pressed.connect(_paint_workshop_tile)
	_interface.workshop_undo_pressed.connect(_undo_workshop_edit)
	_interface.workshop_copy_pressed.connect(_copy_workshop_code)
	_interface.workshop_paste_pressed.connect(_paste_workshop_code)
	_interface.workshop_play_pressed.connect(_playtest_workshop)
	_interface.workshop_library_pressed.connect(_show_workshop_library)
	_interface.workshop_save_pressed.connect(_show_workshop_name.bind(false))
	_interface.workshop_rename_pressed.connect(_show_workshop_name.bind(true))
	_interface.workshop_save_confirmed.connect(_save_workshop_name)
	_interface.workshop_save_closed.connect(_close_workshop_name)
	_interface.workshop_course_pressed.connect(_show_workshop_course)
	_interface.workshop_course_race_pressed.connect(_race_workshop_course)
	_interface.workshop_course_edit_pressed.connect(_edit_workshop_course)
	_interface.blackout_pressed.connect(_show_blackout)
	_interface.blackout_closed.connect(_close_blackout)
	_interface.blackout_started.connect(_start_blackout)
	_interface.blackout_records_pressed.connect(_show_blackout_records)
	_interface.blackout_records_closed.connect(_close_blackout_records)
	_interface.beam_pressed.connect(_toggle_beam)
	_interface.stakes_pressed.connect(_show_stakes)
	_interface.stakes_started.connect(_start_stakes)
	_interface.stakes_closed.connect(_close_stakes)
	_interface.stakes_banked.connect(_bank_stakes)
	_interface.stakes_continued.connect(_continue_stakes)
	_interface.stakes_records_pressed.connect(_show_stakes_records)
	_interface.stakes_records_closed.connect(_close_stakes_records)
	_interface.reverse_pressed.connect(_show_reverse)
	_interface.reverse_closed.connect(_close_reverse)
	_interface.reverse_course_selected.connect(_select_reverse_course)
	_interface.reverse_started.connect(_start_reverse)
	_interface.phase_pressed.connect(_show_phase)
	_interface.phase_started.connect(_start_phase)
	_interface.phase_closed.connect(_close_phase)
	_interface.phase_records_pressed.connect(_show_phase_records)
	_interface.phase_records_closed.connect(_close_phase_records)
	_interface.phase_switched.connect(_switch_phase)
	_interface.frontier_pressed.connect(_show_frontier)
	_interface.frontier_started.connect(_start_frontier)
	_interface.frontier_closed.connect(_close_frontier)
	_interface.frontier_records_pressed.connect(_show_frontier_records)
	_interface.frontier_records_closed.connect(_close_frontier_records)
	_interface.tour_pressed.connect(_show_tour)
	_interface.tour_started.connect(_start_tour)
	_interface.tour_closed.connect(_close_tour)
	_interface.tour_cup_pressed.connect(_show_tour_cup)
	_interface.tour_cup_started.connect(_start_tour_cup.bind(false))
	_interface.tour_cup_rival_pressed.connect(_start_tour_cup.bind(true))
	_interface.tour_cup_week_pressed.connect(_toggle_tour_cup_week)
	_interface.tour_cup_closed.connect(_close_tour_cup)
	_interface.season_pressed.connect(_show_season)
	_interface.season_closed.connect(_close_season)
	_interface.online_cup_pressed.connect(_show_online_cup)
	_interface.online_cup_closed.connect(_close_online_cup)
	_interface.online_configure_pressed.connect(_configure_online)
	_interface.online_connect_pressed.connect(_connect_online)
	_interface.online_invite_pressed.connect(_check_online_invite)
	_interface.online_board_pressed.connect(_refresh_online_board)
	_interface.online_start_pressed.connect(_start_online_cup)
	_interface.online_post_pressed.connect(_post_online_finish)
	_interface.online_share_pressed.connect(_share_online_invite)
	_interface.next_pressed.connect(_next_course)
	_interface.outfits_pressed.connect(_show_outfits)
	_interface.runners_pressed.connect(_show_runners)
	_interface.runner_pressed.connect(_select_runner)
	_interface.outfit_pressed.connect(_equip_outfit)
	_interface.reward_outfit_pressed.connect(_buy_reward_outfit)
	_interface.test_purchase_pressed.connect(_open_test_purchase)
	_interface.test_purchase_confirmed.connect(_confirm_test_purchase)
	_interface.play_purchase_pressed.connect(_buy_with_play)
	_interface.restore_pressed.connect(_refresh_play_store)
	_interface.revive_pressed.connect(_request_revive)
	_interface.test_reward_confirmed.connect(_grant_test_revive)
	_interface.reward_cancelled.connect(_cancel_reward)
	_interface.privacy_pressed.connect(_open_privacy_choices)
	_interface.settings_pressed.connect(_open_settings)
	_interface.settings_closed.connect(_close_settings)
	_interface.setting_changed.connect(_change_setting)
	_interface.settings_reset.connect(_reset_settings)
	_menu()
	if _android != null and _ads_mode != "disabled":
		_android.prepareAds()

func _physics_process(delta: float) -> void:
	if _state != State.RUNNING:
		return
	if _rush != null and not _rush.tick(delta):
		_end_run(false, "Time ran out")
		return
	if _blackout != null and not _blackout.tick(delta):
		_world.set_headlamp(_blackout.high_beam, 0.0)
		_end_run(false, "Battery drained")
		return
	_x = move_toward(_x, Courses.lane_x(_lane), 15.5 * delta)
	if _practice_countdown > 0.0:
		_practice_countdown = maxf(_practice_countdown - delta, 0.0)
		_world.pose(_distance, _x, 0.0, false, 0.0)
		_update_camera(delta)
		_update_hud("Get ready  %d" % ceili(_practice_countdown) if _practice_countdown > 0.0 else "Go!")
		return
	_run_time += delta
	_slide_remaining = maxf(_slide_remaining - delta, 0.0)
	if _height > 0.0 or _vertical_speed > 0.0:
		_vertical_speed -= GRAVITY * delta
		_height = maxf(0.0, _height + _vertical_speed * delta)
		if _height == 0.0:
			_vertical_speed = 0.0
	var speed := _speed + (Courses.BOOST_SPEED if _run_time < _boost_until else 0.0)
	if _reverse != null:
		speed += _reverse.speed_bonus()
	if _course_mode == CourseMode.PRACTICE and _practice_slow:
		speed *= Courses.PRACTICE_SLOW_PACE
	if _gadget != null and _gadget.focus_remaining(_run_time) > 0.0:
		speed *= Gadgets.FOCUS_PACE
	elif _gadget != null and _gadget.overdrive_remaining(_run_time) > 0.0:
		speed += Gadgets.OVERDRIVE_SPEED
	var previous_distance := _distance
	_distance = minf(_finish, _distance + speed * delta)
	if _rush != null:
		_speed = Rush.speed(_distance)
	elif _stakes != null:
		_speed = HighStakes.speed(_distance)
	elif _frontier != null:
		_update_frontier_route(previous_distance)
		_speed = _frontier.speed(_distance)
	elif _endless or _daily:
		_speed = Endless.speed(_distance)
	if _streams_endless():
		_world.stream_endless(_distance)
	if _tour != null:
		_update_tour(previous_distance)
	_world.pose(_distance, _x, _height, _sliding(), _distance * 0.97)
	var moving_cargo_ahead := _update_course_hazards()
	_update_camera(delta)
	var collision := _check_row()
	if not collision.is_empty():
		_end_run(false, collision)
		return
	if _rush != null:
		var gates_before := _rush.gates
		var gain := _rush.cross_gates(_distance)
		if _rush.gates > gates_before:
			_show_notice(_time_notice("Time gate", gain))
			_play("power")
	var campaign_run := not _endless and not _daily and _course_mode in [CourseMode.DELIVERY, CourseMode.GHOST]
	if campaign_run:
		_check_split()
	if (campaign_run or not _seed_code.is_empty() or _cup != null) and not _revived and _circuit == null:
		_recording.capture(_elapsed_ms(), _distance, _x, _height, _sliding(), _cup != null and _distance >= _finish)
	if _racing_ghost():
		_update_ghost_pose()
	if _distance >= _finish:
		if _stakes != null:
			_show_stakes_checkpoint()
			return
		var summary := "" if _course_mode in [CourseMode.PRACTICE, CourseMode.REVERSE] else "Finish bonus  +%d" % FINISH_BONUS
		_end_run(true, summary)
		return
	var hint := ""
	if _run_time < _notice_until:
		hint = _run_notice
	elif _rush != null or _stakes != null or _frontier != null or (_tour != null and _distance >= 23.0) \
			or ((_daily or _course_mode == CourseMode.WORKSHOP or (not _endless and Courses.page(_selected) >= Courses.EXPERT))
			and _next_row < _level_rows.size()):
		match _row_at(_next_row):
			"JJJ": hint = "Jump over the rails"
			"SSS": hint = "Slide under the beams"
			"GGG": hint = "Jump across the roof gap"
			"LLL": hint = "Jump over the fallen log"
			"VVV": hint = "Slide under the market awnings"
		if hint.is_empty() and moving_cargo_ahead:
			hint = "Follow the green lane past moving cargo"
	elif (_endless or _selected == 0) and _distance < 23.0:
		hint = "Swipe to change lanes" if OS.has_feature("mobile") else "←  →  Change lanes"
		if _distance > 12.0:
			hint = "Swipe up to jump  ·  Down to slide" if OS.has_feature("mobile") else "↑  Jump     ↓  Slide"
	elif _phase_run != null and _distance < 44.0:
		hint = "Match your phase to the gate"
	elif _endless and _distance < 44.0:
		hint = "Purple shield  ·  Cyan magnet"
	_update_hud(hint)

func _process(delta: float) -> void:
	if _state == State.MENU or _state == State.RUNNING:
		_ambient_time += delta
		_world.animate_packages(_ambient_time, _distance)
		if _state == State.MENU and _hub_page != Interface.Hub.EVENTS and not _settings["reduced_motion"]:
			_world.preview_courier(2.72, _ambient_time)
	elif _state == State.REPLAY and _replay != null and _replay.advance(delta):
		_render_replay()
	elif _state in [State.OUTFITS, State.TEST_PURCHASE, State.RUNNERS, State.SEASON] and not _settings["reduced_motion"]:
		_outfit_time += delta
		_world.preview_courier(2.58 + _outfit_time * 0.57, _outfit_time)
	if _state in [State.MENU, State.DAILY_BRIEFING, State.MISSIONS, State.CIRCUIT_BRIEFING, State.TOUR_CUP_BRIEFING]:
		_day_check -= delta
		if _day_check <= 0.0:
			_day_check = 1.0
			if _state == State.CIRCUIT_BRIEFING and _records.current_circuit_week() != _circuit_week:
				_show_circuit()
			elif _records.current_day() != _screen_day:
				match _state:
					State.MENU: _render_menu()
					State.DAILY_BRIEFING: _show_daily()
					State.MISSIONS: _show_missions()
					State.TOUR_CUP_BRIEFING: _render_tour_cup()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if _handle_key(event.physical_keycode):
			get_viewport().set_input_as_handled()
		return
	if _state != State.RUNNING:
		return
	if event is InputEventScreenTouch:
		if event.pressed and _active_finger == -1:
			if _interface.gadget_control_at(event.position) or _interface.beam_control_at(event.position) \
					or _interface.phase_control_at(event.position):
				return
			_active_finger = event.index
			_swipe_origin = event.position
		elif event.index == _active_finger:
			if not event.canceled:
				_handle_swipe(event.position - _swipe_origin)
			_active_finger = -1
	elif event is InputEventScreenDrag and event.index == _active_finger:
		if _handle_swipe(event.position - _swipe_origin):
			_active_finger = -1
			get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if _state == State.RUNNING:
			_pause()
		elif _state == State.REPLAY and _replay != null:
			_replay.playing = false
			_replay.scrubbing = false
			_render_replay()
		elif _state == State.SETTINGS:
			_flush_settings()

func _handle_key(key: Key) -> bool:
	if _state == State.REPLAY:
		return _handle_replay_key(key)
	if _state == State.STAKES_CHECKPOINT:
		if key == KEY_B or (key in [KEY_ENTER, KEY_KP_ENTER] and not _stakes.can_push_on()):
			_bank_stakes()
			return true
		if key in [KEY_ENTER, KEY_KP_ENTER]:
			_continue_stakes()
			return true
		return false
	if key == KEY_ESCAPE or key == KEY_P:
		if _state == State.MENU and _hub_page != Interface.Hub.COURSES:
			_select_hub(Interface.Hub.COURSES)
			return true
		if _state == State.RUNNING:
			_pause()
			return true
		if _state == State.PAUSED:
			_resume()
			return true
		if _state == State.SETTINGS:
			_close_settings()
			return true
		if _state == State.RUNNERS:
			_menu()
			return true
		if _state == State.GADGETS:
			_close_gadgets()
			return true
		if _state == State.GADGET_TUNING:
			_show_gadgets()
			return true
		if _state == State.MASTERY:
			_close_mastery()
			return true
		if _state == State.RUSH_RECORDS:
			_close_rush_records()
			return true
		if _state == State.CIRCUIT_RECORDS:
			_close_circuit_records()
			return true
		if _state == State.SEED_RECORDS:
			_close_seed_records()
			return true
		if _state == State.SEED_BRIEFING:
			_close_seed_sprint()
			return true
		if _state == State.BLACKOUT_RECORDS:
			_close_blackout_records()
			return true
		if _state == State.BLACKOUT_BRIEFING:
			_close_blackout()
			return true
		if _state == State.STAKES_BRIEFING:
			_close_stakes()
			return true
		if _state == State.STAKES_RECORDS:
			_close_stakes_records()
			return true
		if _state == State.REVERSE_BRIEFING:
			_close_reverse()
			return true
		if _state == State.PHASE_BRIEFING:
			_close_phase()
			return true
		if _state == State.PHASE_RECORDS:
			_close_phase_records()
			return true
		if _state == State.FRONTIER_BRIEFING:
			_close_frontier()
			return true
		if _state == State.TOUR_BRIEFING:
			_close_tour()
			return true
		if _state == State.TOUR_CUP_BRIEFING or (_state == State.RESULTS and _cup != null):
			_close_tour_cup()
			return true
		if _state == State.ONLINE_CUP and key == KEY_ESCAPE:
			_close_online_cup()
			return true
		if _state == State.FRONTIER_RECORDS:
			_close_frontier_records()
			return true
		if _state == State.WORKSHOP and key == KEY_ESCAPE:
			_close_workshop()
			return true
		if key == KEY_ESCAPE:
			match _state:
				State.WORKSHOP_LIBRARY:
					_show_workshop()
					return true
				State.WORKSHOP_NAME:
					_close_workshop_name()
					return true
				State.WORKSHOP_COURSE:
					_show_workshop_library()
					return true
		if _state in [State.RUSH_BRIEFING, State.CIRCUIT_BRIEFING]:
			_menu()
			return true
		if _state == State.SEASON:
			_close_season()
			return true
		if _state in [State.OUTFITS, State.DAILY_BRIEFING, State.MISSIONS, State.GHOST_BRIEFING,
				State.PRACTICE_BRIEFING, State.CAREER]:
			_menu()
			return true
		if _state == State.TEST_PURCHASE:
			_show_outfits()
			return true
		if _state == State.TEST_REWARD or _state == State.ANDROID_REWARD:
			_cancel_reward()
			return true
	if key == KEY_ENTER or key == KEY_KP_ENTER:
		if _state == State.MENU and _hub_page != Interface.Hub.COURSES:
			return false
		if _state == State.RUSH_BRIEFING:
			_start_rush()
			return true
		if _state == State.BLACKOUT_BRIEFING:
			_start_blackout()
			return true
		if _state == State.STAKES_BRIEFING:
			_start_stakes()
			return true
		if _state == State.REVERSE_BRIEFING:
			_start_reverse()
			return true
		if _state == State.PHASE_BRIEFING:
			_start_phase()
			return true
		if _state == State.FRONTIER_BRIEFING:
			_start_frontier()
			return true
		if _state == State.TOUR_BRIEFING:
			_start_tour()
			return true
		if _state == State.TOUR_CUP_BRIEFING:
			if _cup_previous:
				_toggle_tour_cup_week()
			else:
				_start_tour_cup(false)
			return true
		if _state == State.CIRCUIT_BRIEFING:
			_start_circuit()
			return true
		if _state == State.RESULTS and _circuit != null and _circuit.can_continue():
			_next_circuit_leg()
			return true
		if _state == State.GHOST_BRIEFING:
			if _opponent.is_empty():
				_start()
			else:
				_start_ghost()
			return true
		if _state == State.DAILY_BRIEFING:
			_start_daily()
			return true
		if _state in [State.MENU, State.RESULTS] or (_state == State.MASTERY and _mastery_return == State.MENU):
			_start()
			return true
	if _state != State.RUNNING:
		return false
	match key:
		KEY_LEFT, KEY_A: _move(-1)
		KEY_RIGHT, KEY_D: _move(1)
		KEY_UP, KEY_W, KEY_SPACE: _jump()
		KEY_DOWN, KEY_S: _slide()
		KEY_E: _activate_gadget()
		KEY_F:
			if _blackout == null:
				return false
			_toggle_beam()
		KEY_Q:
			if _phase_run == null:
				return false
			_switch_phase()
		_: return false
	return true

func _handle_swipe(offset: Vector2) -> bool:
	if maxf(absf(offset.x), absf(offset.y)) < SWIPE_THRESHOLDS[_settings["swipe"]]:
		return false
	if absf(offset.x) > absf(offset.y):
		_move(1 if offset.x > 0.0 else -1)
	elif offset.y < 0.0:
		_jump()
	else:
		_slide()
	return true

func _move(direction: int) -> void:
	_lane = clampi(_lane + direction, 0, 2)

func _jump() -> void:
	if _practice_countdown <= 0.0 and _height == 0.0 and _vertical_speed == 0.0:
		_slide_remaining = 0.0
		_vertical_speed = JUMP_SPEED
		_play("jump")

func _slide() -> void:
	if _practice_countdown > 0.0:
		return
	_slide_remaining = SLIDE_SECONDS
	if _height > 0.0:
		_vertical_speed = minf(-10.0, _vertical_speed)
	_play("slide")

func _sliding() -> bool:
	return _slide_remaining > 0.0 and _height < 0.10

func _streams_endless() -> bool:
	return _endless and _seed_code.is_empty() and _blackout == null and _phase_run == null and _frontier == null

func _row_at(index: int) -> String:
	if _streams_endless():
		return _world.endless_row(index)
	return _level_rows[index] if index < _level_rows.size() else ""

func _check_row() -> String:
	var row := _row_at(_next_row)
	if row.is_empty():
		return ""
	var offset := _distance - Courses.row_distance(_next_row)
	if offset > Courses.GAP_HALF_LENGTH:
		if _phase_run != null and _next_row == _phase_run.next_gate():
			var points := _phase_run.finish_gate()
			if points > 0:
				_show_notice("Gate matched  ·  +%d pts" % points)
				_play("power")
		if _reverse != null:
			_reverse.leave_row()
		if not _mastery_stunt.is_empty():
			_mastery_run.record_stunt(_mastery_stunt)
			_mastery_stunt = ""
		if _rush != null and not _rush_stunt.is_empty():
			var gain := _rush.clear_stunt()
			_show_notice(_time_notice("%s  ·  ×%d" % [_rush_stunt, _rush.multiplier()], gain))
			_rush_stunt = ""
		if (_endless or _daily) and _collected.is_empty():
			_streak = 0
		_collected.clear()
		_scored_this_row = false
		_next_row += 1
		return ""
	if offset < -Courses.GAP_HALF_LENGTH:
		return ""
	if row == Courses.SWEEPER_ROW:
		if absf(offset) <= Courses.SWEEPER_HALF_DEPTH and Courses.sweeper_blocks(_next_row, _hazard_clock(), _x):
			return "Follow the green lane past moving cargo."
		return ""
	var lane := clampi(roundi(_x / Courses.LANE_WIDTH) + 1, 0, 2)
	var tile := row[lane]
	if Courses.is_gap(tile) and _height < 0.13:
		return "Jump a little earlier to clear the gap."
	if absf(offset) <= 0.47 and _shield_row != _next_row:
		if tile == "X":
			return "Change lanes to dodge the cargo."
		if tile == "D":
			return "Change lanes to dodge the rockfall."
		if _phase_run != null and PhaseRun.is_panel(tile) and not _phase_run.match_panel(tile):
			return "Switch to %s before the gate." % PhaseRun.label(tile)
		var barrier := ""
		if tile == "J" and _height < 0.69:
			barrier = "Jump over the orange rails."
		elif tile == "L" and _height < 0.69:
			barrier = "Jump over the fallen log."
		elif tile == "S" and not _sliding():
			barrier = "Slide under the blue beams."
		elif tile == "V" and not _sliding():
			barrier = "Slide under the market awnings."
		if not barrier.is_empty():
			if not _shield:
				return barrier
			_shield = _shield_reserve > 0
			_shield_reserve = maxi(0, _shield_reserve - 1)
			_shield_row = _next_row
			_show_notice("Shield absorbed the hit")
			_play("shield")
		elif _rush != null and _rush_stunt.is_empty():
			match tile:
				"J": _rush_stunt = "Rail vault"
				"S": _rush_stunt = "Beam slide"
				"G", "*": _rush_stunt = "Gap jump"
		elif _mastery_run != null and tile in ["J", "S", "G", "*"]:
			_mastery_stunt = tile
	if absf(offset) <= 0.66:
		_collect_row(row, lane)
	return ""

func _collect_row(row: String, lane: int) -> void:
	if absf(_x - Courses.lane_x(lane)) <= 0.56:
		var tile := row[lane]
		if tile == "o" and _height < 0.84:
			_collect(lane, 40)
		elif tile == "*" and _height >= 0.74:
			if _collect(lane, 150):
				if _mastery_run != null:
					_mastery_run.air_packages += 1
				if not _seed_code.is_empty():
					_boost_until = _run_time + SeedSprint.AIR_BOOST_SECONDS
					_show_notice("Air boost")
					_play("power")
		elif (tile == "H" or tile == "M") and _height < 0.84:
			_collect_powerup(lane, tile)
		elif tile == "E" and _height < 0.84 and _blackout != null and _take_pickup(lane):
			_blackout.collect_cell()
			_show_notice("Charge cell collected")
			_play("power")
		elif tile == "B" and _height < 0.18 and _take_pickup(lane):
			_boost_until = _run_time + Courses.BOOST_SECONDS
			_show_notice("Speed boost")
			_play("power")
	if _run_time < _magnet_until:
		for nearby_lane in 3:
			if row[nearby_lane] == "o":
				_collect(nearby_lane, 40, false)

func _take_pickup(lane: int) -> bool:
	var id := _next_row * 3 + lane
	if _collected.has(id):
		return false
	_collected[id] = true
	if not _endless and not _daily and _circuit == null and not _revived \
			and _course_mode in [CourseMode.DELIVERY, CourseMode.GHOST]:
		_recording.capture_pickup(_elapsed_ms(), id)
	_world.collect(_next_row, lane)
	return true

func _collect(lane: int, points: int, direct: bool = true) -> bool:
	if not _take_pickup(lane):
		return false
	if (_endless and _rush == null and _stakes == null and _phase_run == null and _frontier == null) or _daily:
		if not _scored_this_row:
			_streak += 1
			_scored_this_row = true
		points *= Endless.multiplier(_streak)
	if _gadget != null and _gadget.overdrive_remaining(_run_time) > 0.0:
		points *= Gadgets.OVERDRIVE_MULTIPLIER
	_points_from_packages += points
	_packages += 1
	if _reverse != null:
		_reverse.collect_package()
	if _mastery_run != null:
		_mastery_run.packages += 1
	if _gadget != null and direct:
		_gadget.collect()
	_play("package")
	return true

func _collect_powerup(lane: int, tile: String) -> void:
	if not _take_pickup(lane):
		return
	if tile == "H":
		_shield = true
		_show_notice("Shield blocks one barrier")
	else:
		_magnet_until = maxf(_magnet_until, _run_time + Endless.MAGNET_DURATION)
		_show_notice("Magnet collects across lanes")
	_play("power")

func _gadget_active() -> bool:
	match _gadget.id:
		Gadgets.SHIELD: return _shield
		Gadgets.MAGNET: return _run_time < _magnet_until
		Gadgets.FOCUS: return _gadget.focus_remaining(_run_time) > 0.0
		Gadgets.OVERDRIVE: return _gadget.overdrive_remaining(_run_time) > 0.0
	return false

func _activate_gadget() -> void:
	if _state != State.RUNNING or _gadget == null or not _gadget.ready() or _gadget_active():
		return
	_gadget.spend()
	var duration := Gadgets.duration(_gadget.id, _gadget.level)
	match _gadget.id:
		Gadgets.SHIELD:
			_shield = true
			_shield_reserve = Gadgets.shield_hits(_gadget.level) - 1
		Gadgets.MAGNET: _magnet_until = _run_time + duration
		Gadgets.FOCUS: _gadget.focus_until = _run_time + duration
		Gadgets.OVERDRIVE: _gadget.overdrive_until = _run_time + duration
	var notice := "%s activated" % Gadgets.CATALOG[_gadget.id]["name"]
	_show_notice(notice)
	_update_hud(notice)
	_play("power")

func _show_notice(message: String) -> void:
	_run_notice = message
	_notice_until = _run_time + NOTICE_SECONDS

func _score(completed: bool = false) -> int:
	var stunt_points := _rush.points if _rush != null else 0
	var finish_points := FINISH_BONUS if completed else 0
	if _blackout != null:
		stunt_points += _blackout.cells * Blackout.CELL_POINTS
		if completed:
			finish_points += _blackout.reserve_bonus()
	elif _phase_run != null:
		stunt_points = _phase_run.points
	elif _tour != null:
		stunt_points = _tour.bonus_points
	elif _frontier != null and completed and _frontier.route == FrontierCourse.Route.CANOPY:
		finish_points += FrontierCourse.CANOPY_BONUS
	return int(_distance * 2.0) + _points_from_packages + stunt_points + finish_points

func _time_notice(title: String, gain: float) -> String:
	return "%s  ·  +%.2f s" % [title, gain] if gain > 0.005 else title

func _elapsed_ms() -> int:
	return roundi(_run_time * 1000.0)

func _check_split() -> void:
	var index := _splits.size()
	if index >= Courses.SPLIT_COUNT or _distance < Courses.split_distance(_finish, index):
		return
	var elapsed := _elapsed_ms()
	_splits.append(elapsed)
	var readout := "Split %d  ·  %s" % [index + 1, Courses.time_label(elapsed)]
	if not _revived and index < _best_splits.size():
		var change := elapsed - _best_splits[index]
		var sign_label := "−" if change < 0 else "+"
		readout = "Split %d  ·  %s%s vs best" % [index + 1, sign_label, Courses.time_label(absi(change))]
	_show_notice(readout)

func _select(level: int) -> void:
	if level < 0 or level == _selected or level > _records.unlocked(Courses.LEVELS.size()):
		return
	_selected = level
	_campaign_page = Courses.page(level)
	_menu()

func _select_campaign_page(page: int) -> void:
	if _state != State.MENU or page < 0 or page >= Courses.PAGES.size() or page == _campaign_page:
		return
	_campaign_page = page
	var first := page * Courses.COURSES_PER_PAGE
	var last := mini(first + Courses.COURSES_PER_PAGE - 1, _records.unlocked(Courses.LEVELS.size()))
	if last >= first:
		_selected = last
		_reset_course()
	_render_menu()

func _select_hub(tab: int) -> void:
	if _state == State.MENU and tab in [Interface.Hub.COURSES, Interface.Hub.EVENTS, Interface.Hub.LOCKER] and tab != _hub_page:
		_hub_page = tab
		_render_menu(true)

func _go_courses() -> void:
	var show_transition_ad := _ads_mode != "disabled" and _state == State.RESULTS and _run_time >= 8.0 and not _revived
	_hub_page = Interface.Hub.COURSES
	_menu()
	if show_transition_ad:
		_report_ad_transition.call_deferred()

func _sync_ad_surface(menu: bool, rect: Rect2i) -> void:
	if _android != null and _ads_mode != "disabled":
		_android.setAdSurface(menu, rect.position.x, rect.position.y, rect.size.x, rect.size.y)

func _report_ad_transition() -> void:
	if _android != null and _state == State.MENU:
		_android.resultExited()

func _menu() -> void:
	if _state == State.PAUSED and _rush != null:
		_record_rush()
	if _circuit != null:
		_selected = _circuit_return_course
		_circuit = null
	if _reverse != null:
		_selected = _reverse_return_course
		_reverse = null
	_state = State.MENU
	_endless = false
	_seed_code = ""
	_seed_race = false
	_blackout = null
	_phase_run = null
	_frontier = null
	_tour = null
	_cup = null
	_stakes = null
	_daily = false
	_rush = null
	_replay = null
	_course_mode = CourseMode.DELIVERY
	_workshop_race.clear()
	_opponent.clear()
	_practice_section = 0
	_practice_slow = false
	_reset_course()
	_render_menu()

func _render_menu(animate: bool = false) -> void:
	_screen_day = _records.current_day()
	var scorecards: Array[Dictionary] = []
	for level in Courses.LEVELS.size():
		scorecards.append({"score": _records.best(level), "medal": _records.course_medal(level),
			"time": _records.fastest_time(level)})
	var daily_progress := _records.daily_progress(_screen_day)
	var completed_goals := 0
	for goal in Daily.goals(_screen_day):
		completed_goals += int(daily_progress[goal["key"]] >= goal["target"])
	var circuit_scores := _records.circuit_scores(_records.current_circuit_week())
	var outfit := _records.outfit(_android != null)
	var outfit_name := "Standard gear"
	if outfit == Records.NIGHT_SHIFT:
		outfit_name = "Night Shift"
	elif Records.REWARD_OUTFITS.has(outfit):
		outfit_name = Records.REWARD_OUTFITS[outfit]["name"]
	var xp := _records.career_xp()
	var gadget := _records.equipped_gadget()
	var gadget_name := "No gadget equipped"
	if gadget != Gadgets.NONE:
		gadget_name = "%s  ·  %s" % [Gadgets.CATALOG[gadget]["name"], Gadgets.LEVEL_NAMES[_records.gadget_level(gadget) - 1]]
	var dashboard := {
		"credits": _records.credits(), "rank": Career.rank(xp) + 1, "xp": xp,
		"runner_name": Runners.ROSTER[_records.runner_id()]["name"], "outfit_name": outfit_name,
		"gadget_name": gadget_name,
		"daily_score": daily_progress["sprint_score"], "missions_done": completed_goals,
		"circuit_score": 0 if circuit_scores.is_empty() else circuit_scores[0]["score"],
		"endless_best": _records.endless_best(), "rush_distance": _records.rush_distance(),
		"master_golds": _records.master_golds(), "privacy_available": _privacy_available,
		"privacy_message": _privacy_message,
		"motion": not _settings["reduced_motion"] and not _settings["low_scenery"],
		"banner_height": _android.bannerHeightPixels() if _android != null and _ads_mode != "disabled" else 0,
	}
	_frame_hub()
	_interface.show_menu(_hub_page, _selected, _campaign_page, _records.unlocked(Courses.LEVELS.size()),
		scorecards, dashboard, animate and not _settings["reduced_motion"])

func _frame_hub() -> void:
	if _hub_page == Interface.Hub.EVENTS:
		_set_camera_fov(54.0)
		_camera.position = Vector3(2.5, 5.5, 9.0)
		_camera.look_at(Vector3(-1.75, 1.0, -20.0))
		return
		_set_camera_fov(49.0)
	_camera.position = Vector3(2.55, 2.6, 6.0)
	_camera.look_at(Vector3(-1.15, -1.45, -0.5))
	_world.preview_courier(2.72, 0.0)

func _show_rush() -> void:
	if _state in [State.MENU, State.RUSH_RECORDS]:
		_state = State.RUSH_BRIEFING
		_interface.show_rush(_records.rush_distance(), _records.rush_best_chain())

func _show_rush_records() -> void:
	if _state == State.RUSH_BRIEFING or (_state == State.RESULTS and _rush != null):
		_rush_records_return = _state
		_state = State.RUSH_RECORDS
		_interface.show_rush_records(_records.rush_scores(), _records.rush_distance(), _records.rush_best_chain())

func _close_rush_records() -> void:
	if _state != State.RUSH_RECORDS:
		return
	if _rush_records_return == State.RESULTS:
		_show_result()
	else:
		_show_rush()

func _show_circuit() -> void:
	if _state not in [State.MENU, State.CIRCUIT_BRIEFING, State.CIRCUIT_RECORDS]:
		return
	_state = State.CIRCUIT_BRIEFING
	_screen_day = _records.current_day()
	_circuit_week = _records.current_circuit_week()
	var scores := _records.circuit_scores(_circuit_week)
	_interface.show_circuit(_circuit_week, _records.course_medal(0) > Courses.Medal.NONE,
		{} if scores.is_empty() else scores[0])

func _open_circuit_records() -> void:
	if _state == State.CIRCUIT_BRIEFING or (_state == State.RESULTS and _circuit != null):
		_circuit_records_return = _state
		_state = State.CIRCUIT_RECORDS
		_render_circuit_records(false)

func _render_circuit_records(previous: bool) -> void:
	if _state != State.CIRCUIT_RECORDS:
		return
	var week := _circuit_week - (Circuit.WEEK_DAYS if previous else 0)
	_interface.show_circuit_records(week, previous, _records.circuit_scores(week))

func _close_circuit_records() -> void:
	if _state != State.CIRCUIT_RECORDS:
		return
	if _circuit_records_return == State.RESULTS:
		_show_result()
	else:
		_show_circuit()

func _start_circuit() -> void:
	if _state != State.CIRCUIT_BRIEFING or _records.course_medal(0) == Courses.Medal.NONE:
		return
	if _circuit_week != _records.current_circuit_week():
		_show_circuit()
		return
	_circuit_return_course = _selected
	_circuit = Circuit.new(_circuit_week)
	_begin_circuit_leg()

func _begin_circuit_leg() -> void:
	_selected = _circuit.levels[_circuit.legs.size()]
	_begin_run()

func _next_circuit_leg() -> void:
	if _state == State.RESULTS and _circuit != null and _circuit.can_continue():
		_begin_circuit_leg()

func _show_mastery() -> void:
	var from_menu := _state == State.MENU and _hub_page == Interface.Hub.COURSES and Courses.page(_selected) == _campaign_page
	var from_result := _state == State.RESULTS and _mastery_run != null
	if not (from_menu or from_result):
		return
	_mastery_return = _state
	_state = State.MASTERY
	_interface.show_mastery(_selected, _records.mastery_mask(_selected), _mastery_run if from_result else null,
		_new_mastery, _completed and not _revived)

func _close_mastery() -> void:
	if _state != State.MASTERY:
		return
	if _mastery_return == State.RESULTS:
		_show_result()
	else:
		_state = State.MENU
		_render_menu()

func _show_ghost() -> void:
	if _state == State.MENU and Courses.page(_selected) == _campaign_page:
		_state = State.GHOST_BRIEFING
		_opponent = _records.course_ghost(_selected)
		_interface.show_ghost(_selected, _opponent.get("time", 0))

func _start_ghost() -> void:
	if _state == State.GHOST_BRIEFING and not _opponent.is_empty():
		_course_mode = CourseMode.GHOST
		_start()

func _show_replay() -> void:
	if _state != State.MENU or Courses.page(_selected) != _campaign_page:
		return
	_state = State.REPLAY
	var saved := _records.course_ghost(_selected)
	if saved.is_empty():
		_interface.show_replay_empty(_selected)
		return
	_replay = Replay.new(_selected, saved)
	_reset_course()
	_interface.show_replay(_selected, _replay)
	_render_replay()

func _toggle_replay() -> void:
	if _replay != null:
		_replay.toggle()
		_render_replay()

func _seek_replay(time_ms: float) -> void:
	if _replay != null:
		_replay.seek(time_ms)
		_render_replay()

func _set_replay_scrubbing(active: bool) -> void:
	if _replay != null:
		_replay.scrubbing = active

func _cycle_replay_camera() -> void:
	if _replay != null:
		_replay.camera = (_replay.camera + 1) % Replay.CAMERA_NAMES.size()
		_render_replay()

func _cycle_replay_rate() -> void:
	if _replay != null:
		_replay.rate = (_replay.rate + 1) % Replay.RATES.size()
		_render_replay()

func _handle_replay_key(key: Key) -> bool:
	if key == KEY_ESCAPE:
		_menu()
		return true
	if _replay == null:
		if key in [KEY_ENTER, KEY_KP_ENTER]:
			_start()
			return true
		return false
	match key:
		KEY_SPACE, KEY_P, KEY_ENTER, KEY_KP_ENTER: _toggle_replay()
		KEY_LEFT: _seek_replay(_replay.time_ms - 2000.0)
		KEY_RIGHT: _seek_replay(_replay.time_ms + 2000.0)
		KEY_HOME: _seek_replay(0.0)
		KEY_END: _seek_replay(_replay.duration)
		KEY_C: _cycle_replay_camera()
		KEY_V: _cycle_replay_rate()
		_: return false
	return true

func _render_replay() -> void:
	var pose := _replay.pose()
	var time := _replay.time_ms * 0.001
	var stride := pose.x * 0.97 if _replay.time_ms < _replay.duration else 0.0
	_world.pose(pose.x, pose.y, pose.z, pose.w > 0.0, stride)
	_world.update_replay_pickups(_replay.time_ms, _replay.pickup_times)
	_world.animate_packages(time, pose.x)
	if not _replay.arrivals.is_empty():
		_world.update_sweepers(time, pose.x, _speed, _speed, 0.0, _replay.arrivals)
	_frame_replay_camera(pose)
	_interface.update_replay(_replay, pose.x, _finish)

func _frame_replay_camera(pose: Vector4) -> void:
	var z := -pose.x
	var lift := 0.0 if _settings["reduced_motion"] else pose.z * 0.22
	match _replay.camera:
		1:
			_set_camera_fov(55.0)
			_camera.position = Vector3(4.65, 3.8 + lift, z + 4.4)
			_camera.look_at(Vector3(pose.y * 0.74, 0.9, z - 0.9))
		2:
			_set_camera_fov(55.0)
			_camera.position = Vector3(pose.y * 0.30, 13.6, z + 6.4)
			_camera.look_at(Vector3(pose.y * 0.28, 0.0, z - 1.1))
		_:
			_set_camera_fov(53.0)
			_camera.position = Vector3(pose.y * 0.60, 4.65 + lift, z + 7.0)
			_camera.look_at(Vector3(pose.y * 0.52, 0.9, z - 1.65))

func _show_practice() -> void:
	if _state == State.MENU and Courses.page(_selected) != _campaign_page:
		return
	if _state == State.MENU or (_state == State.RESULTS and _course_mode == CourseMode.PRACTICE):
		_state = State.PRACTICE_BRIEFING
		_interface.show_practice(_selected, _practice_section, _practice_slow)

func _start_practice(section: int, slow: bool) -> void:
	if _state != State.PRACTICE_BRIEFING or section < 0 or section >= Courses.PRACTICE_SECTIONS:
		return
	_course_mode = CourseMode.PRACTICE
	_practice_section = section
	_practice_slow = slow
	_practice_attempt = 0
	_start()

func _show_daily() -> void:
	if _state == State.MENU or _state == State.DAILY_BRIEFING:
		_state = State.DAILY_BRIEFING
		_screen_day = _records.current_day()
		_interface.show_daily(_screen_day, _records.daily_progress(_screen_day)["sprint_score"])

func _show_missions() -> void:
	if _state == State.MENU or _state == State.MISSIONS:
		_state = State.MISSIONS
		_screen_day = _records.current_day()
		_interface.show_missions(_screen_day, _records.daily_progress(_screen_day), _records.credits())

func _show_career(show_badges: bool = false) -> void:
	if _state in [State.MENU, State.CAREER]:
		_state = State.CAREER
		_interface.show_career(_records.career_xp(), _records.career_badges(), show_badges)

func _open_settings() -> void:
	if _state != State.MENU and _state != State.PAUSED:
		return
	_settings_return = _state
	_state = State.SETTINGS
	_interface.show_settings(_settings)

func _close_settings() -> void:
	if _state != State.SETTINGS:
		return
	_flush_settings()
	_state = _settings_return
	if _state == State.PAUSED:
		_show_pause_controls()
	else:
		_render_menu()

func _change_setting(key: String, value: Variant) -> void:
	if _state != State.SETTINGS or not _settings.has(key) or _settings[key] == value:
		return
	_settings[key] = value
	_apply_settings()
	_settings_timer.start()

func _reset_settings() -> void:
	if _state != State.SETTINGS:
		return
	_settings = Records.DEFAULT_SETTINGS.duplicate()
	_apply_settings()
	_settings_timer.start()
	_interface.show_settings(_settings)

func _flush_settings() -> void:
	if not _settings_timer.is_stopped():
		_settings_timer.stop()
		_records.save_settings(_settings)

func _apply_settings() -> void:
	Engine.max_fps = _settings["frame_limit"]
	_camera.far = 150.0 if _settings["low_scenery"] else 250.0
	get_viewport().msaa_3d = Viewport.MSAA_DISABLED if _settings["low_scenery"] else Viewport.MSAA_2X
	var gain := linear_to_db(maxf(float(_settings["volume"]) / 100.0, 0.0001))
	for sound: AudioStreamPlayer in _sounds.values():
		sound.volume_db = -17.0 + gain
	if is_instance_valid(_world):
		_world.set_low_detail(_settings["low_scenery"])

func _open_privacy_choices() -> void:
	if _android != null and _state == State.MENU and _privacy_available:
		_android.showPrivacyChoices()

func _on_privacy_options(required: bool, message: String) -> void:
	if _privacy_available == required and _privacy_message == message:
		return
	_privacy_available = required
	_privacy_message = message
	if _state == State.MENU:
		_render_menu()

func _show_outfits() -> void:
	if _state not in [State.MENU, State.OUTFITS, State.TEST_PURCHASE, State.RUNNERS]:
		return
	if _state == State.MENU:
		_outfit_time = 0.0
	_state = State.OUTFITS
	_frame_runner_preview()
	if _android != null:
		_refresh_play_store()
	else:
		_render_outfits()

func _show_runners() -> void:
	if _state != State.MENU:
		return
	_state = State.RUNNERS
	_outfit_time = 0.0
	_frame_runner_preview()
	_interface.show_runners(_records.runner_id())

func _show_gadgets() -> void:
	if _state not in [State.MENU, State.GADGETS, State.GADGET_TUNING]:
		return
	_state = State.GADGETS
	var levels := {}
	for id in Gadgets.CATALOG:
		levels[id] = _records.gadget_level(id)
	_interface.show_gadgets(_records.equipped_gadget(), levels, _records.credits())

func _show_gadget_tuning(id: String) -> void:
	if _state not in [State.GADGETS, State.GADGET_TUNING] or not Gadgets.CATALOG.has(id):
		return
	_state = State.GADGET_TUNING
	_tuning_gadget = id
	_interface.show_gadget_tuning(id, _records.gadget_level(id), _records.credits())

func _upgrade_gadget(id: String, from_level: int) -> void:
	if _state == State.GADGET_TUNING and _tuning_gadget == id:
		_records.upgrade_gadget(id, from_level)
		_show_gadget_tuning(id)

func _close_gadgets() -> void:
	if _state == State.GADGETS:
		_hub_page = Interface.Hub.LOCKER
		_menu()

func _select_gadget(id: String) -> void:
	if _state == State.GADGET_TUNING and _tuning_gadget == id and not _records.owns_gadget(id):
		_records.buy_gadget(id)
		_show_gadget_tuning(id)
		return
	if _state != State.GADGETS:
		return
	if id == Gadgets.NONE or _records.owns_gadget(id):
		_records.equip_gadget(id)
	else:
		_records.buy_gadget(id)
	_show_gadgets()

func _frame_runner_preview() -> void:
	_camera.position = Vector3(1.52, 2.10, 5.32)
	_camera.look_at(Vector3(0.0, -0.40, 0.0))
	_world.preview_courier(2.58 + _outfit_time * 0.57, _outfit_time)

func _select_runner(id: String) -> void:
	if _state != State.RUNNERS:
		return
	var previous := _records.runner_id()
	_records.select_runner(id)
	if _records.runner_id() == previous:
		return
	_world.set_runner(id)
	_world.set_outfit(_records.outfit(_android != null))
	_outfit_time = 0.0
	_frame_runner_preview()
	_interface.show_runners(id)

func _render_outfits() -> void:
	var uses_play := _android != null
	var outfit := _records.outfit(uses_play)
	_world.set_outfit(outfit)
	var owned: Array[String] = []
	for id in Records.REWARD_OUTFITS:
		if _records.owns_reward_outfit(id):
			owned.append(id)
	_interface.show_outfits(outfit, _records.owns_night_shift(uses_play), uses_play,
		_play_price, _play_status, _play_purchase_pending, _records.credits(), owned)

func _equip_outfit(id: String) -> void:
	if _state == State.OUTFITS:
		_records.equip(id, _android != null)
		_render_outfits()
	elif _state == State.SEASON and _records.owns_season_outfit(id):
		_records.equip(id, _android != null)
		_show_season()

func _show_season() -> void:
	if _state not in [State.MENU, State.OUTFITS, State.SEASON]:
		return
	_state = State.SEASON
	var equipped := _records.outfit(_android != null)
	_world.set_outfit(equipped)
	_frame_runner_preview()
	_interface.show_season(_records.season_progress(), equipped)

func _close_season() -> void:
	_hub_page = Interface.Hub.LOCKER
	_menu()

func _buy_reward_outfit(id: String) -> void:
	if _state == State.OUTFITS and _records.buy_reward_outfit(id):
		_render_outfits()

func _open_test_purchase() -> void:
	if _android != null or _state != State.OUTFITS or _records.owns_night_shift():
		return
	_state = State.TEST_PURCHASE
	_world.set_outfit(Records.NIGHT_SHIFT)
	_interface.show_test_purchase()

func _confirm_test_purchase() -> void:
	if _state == State.TEST_PURCHASE:
		_records.grant_test_outfit()
		_show_outfits()

func _refresh_play_store() -> void:
	if _android == null or _state != State.OUTFITS or _play_purchase_pending:
		return
	_play_price = ""
	_play_status = "Checking Google Play…"
	_render_outfits()
	_android.refreshStore()

func _buy_with_play() -> void:
	if _android == null or _state != State.OUTFITS or _play_purchase_pending:
		return
	if _play_price.is_empty() or _records.owns_night_shift(true):
		return
	_play_purchase_pending = true
	_play_status = "Opening Google Play…"
	_render_outfits()
	_android.buyNightShift()

func _on_store_offer(price: String, message: String) -> void:
	_play_price = price
	if not _play_purchase_pending:
		_play_status = "" if _records.owns_night_shift(true) else message
	if _state == State.OUTFITS:
		_render_outfits()

func _on_play_ownership(owned: bool) -> void:
	_records.set_play_ownership(owned, owned and _play_purchase_pending)
	if owned:
		_play_purchase_pending = false
		_play_status = ""
	if _state == State.OUTFITS:
		_render_outfits()
	else:
		_world.set_outfit(_records.outfit(true))

func _on_play_purchase_result(message: String) -> void:
	_play_purchase_pending = false
	_play_status = message
	if _state == State.OUTFITS:
		_render_outfits()

func _start_endless() -> void:
	if _state == State.MENU:
		_endless = true
		_start()

func _show_blackout() -> void:
	if _state in [State.MENU, State.BLACKOUT_RECORDS]:
		_state = State.BLACKOUT_BRIEFING
		_interface.show_blackout(_records.blackout_record())

func _close_blackout() -> void:
	if _state == State.BLACKOUT_BRIEFING or (_state == State.RESULTS and _blackout != null):
		_hub_page = Interface.Hub.EVENTS
		_menu()

func _start_blackout() -> void:
	if _state == State.BLACKOUT_BRIEFING:
		_blackout = Blackout.new()
		_endless = true
		_begin_run()

func _show_blackout_records() -> void:
	if _state == State.BLACKOUT_BRIEFING or (_state == State.RESULTS and _blackout != null):
		_blackout_records_return = _state
		_state = State.BLACKOUT_RECORDS
		_interface.show_blackout_records(_records.blackout_record())

func _close_blackout_records() -> void:
	if _state != State.BLACKOUT_RECORDS:
		return
	if _blackout_records_return == State.RESULTS:
		_show_result()
	else:
		_show_blackout()

func _toggle_beam() -> void:
	if _state == State.RUNNING and _blackout != null:
		_blackout.high_beam = not _blackout.high_beam
		_update_hud("")

func _show_phase() -> void:
	if _state in [State.MENU, State.PHASE_RECORDS]:
		_state = State.PHASE_BRIEFING
		_interface.show_phase(_records.phase_record())

func _start_phase() -> void:
	if _state == State.PHASE_BRIEFING:
		_phase_run = PhaseRun.new()
		_endless = true
		_begin_run()

func _close_phase() -> void:
	if _state == State.PHASE_BRIEFING or (_state == State.RESULTS and _phase_run != null):
		_hub_page = Interface.Hub.EVENTS
		_menu()

func _switch_phase() -> void:
	if _state == State.RUNNING and _phase_run != null:
		_phase_run.toggle()
		_world.set_phase(_phase_run.active)
		_play("power")
		_update_hud("")

func _show_phase_records() -> void:
	if _state == State.PHASE_BRIEFING or (_state == State.RESULTS and _phase_run != null):
		_phase_records_return = _state
		_state = State.PHASE_RECORDS
		_interface.show_phase_records(_records.phase_record())

func _close_phase_records() -> void:
	if _state != State.PHASE_RECORDS:
		return
	if _phase_records_return == State.RESULTS:
		_show_result()
	else:
		_show_phase()

func _show_frontier() -> void:
	if _state in [State.MENU, State.FRONTIER_RECORDS]:
		_state = State.FRONTIER_BRIEFING
		_interface.show_frontier(_frontier_cards())

func _show_tour() -> void:
	if _state == State.MENU:
		_state = State.TOUR_BRIEFING
		_interface.show_tour(_records.tour_record())

func _start_tour() -> void:
	if _state == State.TOUR_BRIEFING:
		_tour = WorldTour.new()
		_endless = true
		_begin_run()

func _close_tour() -> void:
	if _state == State.TOUR_BRIEFING or (_state == State.RESULTS and _tour != null):
		_hub_page = Interface.Hub.EVENTS
		_menu()

func _show_tour_cup() -> void:
	if _state == State.MENU or (_state == State.RESULTS and _cup != null):
		_state = State.TOUR_CUP_BRIEFING
		_cup_previous = false
		_render_tour_cup()

func _render_tour_cup() -> void:
	_screen_day = _records.current_day()
	var week := _records.current_tour_week() - (Circuit.WEEK_DAYS if _cup_previous else 0)
	_interface.show_tour_cup(week, _cup_previous, _records.tour_cup_scores(week), _records.tour_cup_ghost(week))

func _toggle_tour_cup_week() -> void:
	if _state == State.TOUR_CUP_BRIEFING:
		_cup_previous = not _cup_previous
		_render_tour_cup()

func _start_tour_cup(rival: bool) -> void:
	if _state != State.TOUR_CUP_BRIEFING or _cup_previous:
		return
	var week := _records.current_tour_week()
	var ghost := _records.tour_cup_ghost(week) if rival else {}
	if rival and ghost.is_empty():
		_render_tour_cup()
		return
	_launch_cup(week, ghost)

func _launch_cup(week: int, ghost: Dictionary = {}, online: Dictionary = {}) -> void:
	_tour = WorldTour.new(true)
	_cup = TourCup.new(week, ghost)
	_cup.online = online
	_opponent = ghost
	_endless = true
	_begin_run()

func _close_tour_cup() -> void:
	if _state == State.TOUR_CUP_BRIEFING:
		_hub_page = Interface.Hub.EVENTS
		_menu()
	elif _state == State.RESULTS and _cup != null:
		if _cup.online.is_empty():
			_show_tour_cup()
		else:
			_show_online_cup()

func _show_online_cup() -> void:
	if _online_pending or _state not in [State.MENU, State.RESULTS]:
		return
	_state = State.ONLINE_CUP
	_online_notice = ""
	_online_configure = not _online.connected()
	_online_url_draft = _online.endpoint
	_online_alias_draft = _online.display_name
	_online_challenge.clear()
	_online_board.clear()
	if _online_configure:
		_render_online_cup()
	else:
		await _refresh_online_board()

func _close_online_cup() -> void:
	if _state == State.ONLINE_CUP:
		_hub_page = Interface.Hub.EVENTS
		_menu()

func _render_online_cup() -> void:
	if _state == State.ONLINE_CUP:
		var url := _online_url_draft if _online_configure else _online.endpoint
		var alias := _online_alias_draft if _online_configure else _online.display_name
		_interface.show_online_cup(url, alias, _online_configure,
			_online_board, _online_challenge, _online_notice, _online_pending)

func _configure_online() -> void:
	if _online_pending or _state != State.ONLINE_CUP:
		return
	_online_configure = true
	_online_url_draft = _online.endpoint
	_online_alias_draft = _online.display_name
	_online_notice = ""
	_render_online_cup()

func _online_loading(message: String) -> bool:
	if _online_pending or _state != State.ONLINE_CUP:
		return false
	_online_pending = true
	_online_notice = message
	_render_online_cup()
	return true

func _online_reply(reply: Dictionary) -> bool:
	_online_pending = false
	_online_notice = str(reply.get("error", ""))
	if reply.get("status") == 401:
		_online_configure = true
	return _state == State.ONLINE_CUP

func _connect_online(url: String, alias: String) -> void:
	_online_url_draft = url
	_online_alias_draft = alias
	if not _online_loading("Connecting…"):
		return
	var reply := await _online.connect_profile(url, alias)
	if _online_reply(reply):
		if not reply.has("error"):
			_online_configure = false
			_online_board = reply
			_online_challenge.clear()
		_render_online_cup()

func _refresh_online_board() -> void:
	if not _online_loading("Loading rankings…"):
		return
	var reply := await _online.call_api("/v1/board")
	if _online_reply(reply):
		if not reply.has("error"):
			_online_board = reply
			_online_challenge.clear()
		_render_online_cup()

func _check_online_invite(code: String) -> void:
	code = code.strip_edges().to_upper()
	if code.length() != 8 or not code.is_valid_hex_number(false):
		_online_notice = "Enter the eight-character invite code."
		_render_online_cup()
		return
	if not _online_loading("Looking up invite…"):
		return
	var reply := await _online.call_api("/v1/challenges/" + code)
	if _online_reply(reply):
		if not reply.has("error"):
			_online_challenge = reply
		_render_online_cup()

func _start_online_cup(challenge: bool) -> void:
	if not _online_loading("Starting race…"):
		return
	var code: String = str(_online_challenge.get("code", "")) if challenge else ""
	var reply := await _online.call_api("/v1/tickets", {"rules": TourCup.RULES, "code": code})
	if _online_reply(reply):
		if reply.has("error"):
			_render_online_cup()
		elif reply.has("ticket") and reply.has("week"):
			_launch_cup(int(reply["week"]), {}, reply)
		else:
			_online_notice = "The server did not issue a race ticket."
			_render_online_cup()

func _post_online_finish() -> void:
	if _state != State.RESULTS or not _completed or _cup == null or _cup.online.is_empty() \
			or _cup.online.has("finish") or _online_pending:
		return
	var cup := _cup
	_online_pending = true
	cup.online["notice"] = "Posting finish…"
	_show_result()
	var reply := await _online.call_api("/v1/finish", {
		"ticket": cup.online["ticket"], "score": _score(true), "time_ms": _elapsed_ms(),
		"trail": int(_tour.fork_route), "proof": Marshalls.raw_to_base64(_recording.frames),
	})
	_online_pending = false
	if _state == State.RESULTS and _cup == cup:
		if reply.has("finish"):
			cup.online["finish"] = reply["finish"]
			cup.online["notice"] = str(reply.get("outcome", "Finish posted to online rankings."))
		else:
			cup.online["notice"] = str(reply.get("error", "Unable to post this finish."))
		_show_result()

func _share_online_invite() -> void:
	if _state != State.RESULTS or _cup == null or not _cup.online.has("finish") or _online_pending:
		return
	var cup := _cup
	if not cup.online.has("invite"):
		_online_pending = true
		cup.online["notice"] = "Creating invite…"
		_show_result()
		var reply := await _online.call_api("/v1/challenges", {"finish": cup.online["finish"]})
		_online_pending = false
		if _state != State.RESULTS or _cup != cup:
			return
		if not reply.has("code"):
			cup.online["notice"] = str(reply.get("error", "Unable to create the invite."))
			_show_result()
			return
		cup.online["invite"] = reply["code"]
	DisplayServer.clipboard_set("Roofline Relay · Online Cup challenge %s\nServer %s" %
		[cup.online["invite"], _online.endpoint])
	cup.online["notice"] = "Invite %s copied" % cup.online["invite"]
	_show_result()

func _update_tour(previous_distance: float) -> void:
	var stage := WorldTour.stage_at(_distance)
	if stage > WorldTour.stage_at(previous_distance):
		_bank_season()
		if _cup != null:
			_cup.splits.append(_elapsed_ms())
			if _distance < _finish:
				_show_notice("%s split  ·  %s" % [WorldTour.BIOMES[stage - 1], Courses.time_label(_elapsed_ms())])
				_play("power")
		else:
			var credits := _record_tour()
			var message := "%s  ·  Stage %d" % [WorldTour.BIOMES[WorldTour.biome(stage)], stage + 1]
			if credits > 0:
				message += "  ·  +%d credits" % credits
			_show_notice(message)
			_play("power")
	if _tour.choose_route(_distance, _x):
		_world.set_tour_route()
		_show_notice(WorldTour.trail_name(_tour.fork_stage, _tour.fork_route))
		_play("power")
	elif _tour.clear_trail(previous_distance, _distance):
		var bonus := WorldTour.trail_bonus(_tour.fork_stage, _tour.fork_route)
		if bonus > 0:
			_show_notice("%s cleared  ·  +%d pts" % [WorldTour.trail_name(_tour.fork_stage, _tour.fork_route), bonus])
			_play("power")

func _record_tour() -> int:
	var report := _records.record_tour(_score(), int(_distance), WorldTour.stage_at(_distance))
	_tour.new_best = _tour.new_best or report["new_best"]
	_run_credits += int(report["credits"])
	return report["credits"]

func _bank_season(cup_finished: bool = false) -> void:
	if _tour == null:
		return
	var xp := Season.run_xp(_packages, _tour.trails_cleared, cup_finished)
	_run_season_xp += _records.record_season_xp(_run_season_id, xp - _season_banked)
	_season_banked = xp

func _start_frontier() -> void:
	if _state == State.FRONTIER_BRIEFING:
		_frontier = FrontierCourse.new()
		_endless = true
		_begin_run()

func _close_frontier() -> void:
	if _state == State.FRONTIER_BRIEFING or (_state == State.RESULTS and _frontier != null):
		_hub_page = Interface.Hub.EVENTS
		_menu()

func _update_frontier_route(previous_distance: float) -> void:
	if _frontier.route == FrontierCourse.Route.APPROACH and _distance >= FrontierCourse.SPLIT:
		_frontier.lock_route(_x)
		_level_rows = FrontierCourse.rows(_frontier.route)
		_world.set_frontier_route(_frontier.route)
		_show_notice("%s trail" % FrontierCourse.path_name(_frontier.route))
		_play("power")
	elif previous_distance < FrontierCourse.MERGE and _distance >= FrontierCourse.MERGE:
		_show_notice("The trails rejoin")

func _frontier_cards() -> Dictionary:
	var cards := {}
	for route in FrontierCourse.ROUTES:
		cards[route] = _records.frontier_record(route)
	return cards

func _show_frontier_records() -> void:
	if _state == State.FRONTIER_BRIEFING or (_state == State.RESULTS and _frontier != null):
		_frontier_records_return = _state
		_state = State.FRONTIER_RECORDS
		_interface.show_frontier_records(_frontier_cards())

func _close_frontier_records() -> void:
	if _state != State.FRONTIER_RECORDS:
		return
	if _frontier_records_return == State.RESULTS:
		_show_result()
	else:
		_show_frontier()

func _show_stakes() -> void:
	if _state in [State.MENU, State.STAKES_RECORDS]:
		_state = State.STAKES_BRIEFING
		_interface.show_stakes(_records.stakes_record())

func _start_stakes() -> void:
	if _state == State.STAKES_BRIEFING:
		_stakes = HighStakes.new()
		_endless = true
		_begin_run()

func _close_stakes() -> void:
	if _state == State.STAKES_BRIEFING or (_state == State.RESULTS and _stakes != null):
		_hub_page = Interface.Hub.EVENTS
		_menu()

func _show_stakes_checkpoint() -> void:
	_state = State.STAKES_CHECKPOINT
	_active_finger = -1
	_records.record_stakes(int(_distance))
	_play("power")
	var already_banked: int = _records.stakes_record()["banked"]
	var credits := HighStakes.reward(already_banked, _stakes.multiplier()) if _points_from_packages > 0 else 0
	_interface.show_stakes_checkpoint(_stakes, _points_from_packages, credits)

func _bank_stakes() -> void:
	if _state == State.STAKES_CHECKPOINT:
		_end_run(true, "Gate %d  ·  %d m" % [_stakes.multiplier(), int(_distance)])

func _continue_stakes() -> void:
	if _state == State.STAKES_CHECKPOINT and _stakes.can_push_on():
		_stakes.checkpoint += 1
		_finish = float(_stakes.target())
		_resume()

func _show_stakes_records() -> void:
	if _state == State.STAKES_BRIEFING or (_state == State.RESULTS and _stakes != null):
		_stakes_records_return = _state
		_state = State.STAKES_RECORDS
		_interface.show_stakes_records(_records.stakes_record())

func _close_stakes_records() -> void:
	if _state != State.STAKES_RECORDS:
		return
	if _stakes_records_return == State.RESULTS:
		_show_result()
	else:
		_show_stakes()

func _show_reverse() -> void:
	if _state not in [State.MENU, State.REVERSE_BRIEFING] and not (_state == State.RESULTS and _reverse != null):
		return
	_state = State.REVERSE_BRIEFING
	var unlocked := _records.unlocked(Courses.LEVELS.size())
	_reverse_choice = mini(_reverse_choice, unlocked)
	var cards: Array[Dictionary] = []
	for level in Courses.LEVELS.size():
		cards.append(_records.reverse_record(level))
	_interface.show_reverse(_reverse_choice, unlocked, cards)

func _select_reverse_course(level: int) -> void:
	if _state == State.REVERSE_BRIEFING and level >= 0 and level <= _records.unlocked(Courses.LEVELS.size()):
		_reverse_choice = level
		_show_reverse()

func _close_reverse() -> void:
	if _state == State.REVERSE_BRIEFING:
		_hub_page = Interface.Hub.EVENTS
		_menu()

func _start_reverse() -> void:
	if _state != State.REVERSE_BRIEFING:
		return
	if _reverse == null:
		_reverse_return_course = _selected
	_selected = _reverse_choice
	_course_mode = CourseMode.REVERSE
	_start()

func _show_seed_sprint() -> void:
	if _state == State.RESULTS and not _seed_code.is_empty():
		_seed_code = ""
		_seed_race = false
		_opponent.clear()
		_endless = false
		_reset_course()
	elif _state not in [State.MENU, State.SEED_BRIEFING, State.SEED_RECORDS]:
		return
	_state = State.SEED_BRIEFING
	var history := _records.seed_history()
	if _seed_draft.is_empty():
		_seed_draft = SeedSprint.new_code() if history.is_empty() else history[0]["code"]
	_interface.show_seed_sprint(_seed_draft, history, _records.seed_ghost_time)

func _close_seed_sprint() -> void:
	if _state == State.SEED_BRIEFING:
		_hub_page = Interface.Hub.EVENTS
		_menu()

func _start_seed_sprint(code: String, race_ghost: bool = false) -> void:
	var normalized := SeedSprint.normalize(code)
	if normalized.is_empty():
		return
	var result_action := _state == State.RESULTS and normalized == _seed_code and race_ghost
	if _state != State.SEED_BRIEFING and not result_action:
		return
	_seed_code = normalized
	_seed_draft = normalized
	_seed_race = race_ghost
	_opponent.clear()
	_endless = true
	_start()

func _open_seed_records(code: String) -> void:
	if _state != State.SEED_BRIEFING and (_state != State.RESULTS or _seed_code.is_empty()):
		return
	var normalized := SeedSprint.normalize(code)
	if normalized.is_empty():
		return
	_seed_records_return = _state
	if _state == State.SEED_BRIEFING:
		_seed_draft = normalized
	_state = State.SEED_RECORDS
	_interface.show_seed_records(_records.seed_record(normalized), _records.seed_ghost_time(normalized))

func _close_seed_records() -> void:
	if _state != State.SEED_RECORDS:
		return
	if _seed_records_return == State.RESULTS:
		_show_result()
	else:
		_show_seed_sprint()

func _show_workshop() -> void:
	var returning := _course_mode == CourseMode.WORKSHOP and _state in [State.PAUSED, State.RESULTS]
	if _state not in [State.MENU, State.WORKSHOP_LIBRARY, State.WORKSHOP_COURSE] and not returning:
		return
	_state = State.WORKSHOP
	_course_mode = CourseMode.DELIVERY
	_workshop_race.clear()
	_interface.show_workshop(_workshop_rows, _workshop_brush, not _workshop_undo.is_empty())

func _close_workshop() -> void:
	if _state == State.WORKSHOP:
		_hub_page = Interface.Hub.EVENTS
		_menu()

func _select_workshop_tool(tile: String) -> void:
	if _state == State.WORKSHOP and tile.length() == 1 and Workshop.TILES.contains(tile):
		_workshop_brush = tile

func _paint_workshop_tile(row: int, lane: int) -> void:
	if _state != State.WORKSHOP or row < 0 or row >= Workshop.ROW_COUNT or lane < 0 or lane >= Workshop.LANES:
		return
	var tiles := _workshop_rows[row]
	if tiles[lane] == _workshop_brush:
		return
	var edited := _workshop_rows.duplicate()
	edited[row] = tiles.left(lane) + _workshop_brush + tiles.substr(lane + 1)
	_remember_workshop_edit(edited)
	_interface.update_workshop_cell(row, lane, _workshop_brush)
	_interface.update_workshop_notice("Draft saved.", true)

func _remember_workshop_edit(rows: Array[String]) -> void:
	_workshop_undo.append(_workshop_rows)
	if _workshop_undo.size() > WORKSHOP_UNDO_LIMIT:
		_workshop_undo.pop_front()
	_workshop_rows = rows
	_records.save_workshop(rows)

func _refresh_workshop_tiles() -> void:
	for row in Workshop.ROW_COUNT:
		for lane in Workshop.LANES:
			_interface.update_workshop_cell(row, lane, _workshop_rows[row][lane])

func _undo_workshop_edit() -> void:
	if _state != State.WORKSHOP or _workshop_undo.is_empty():
		return
	_workshop_rows = _workshop_undo.pop_back()
	_records.save_workshop(_workshop_rows)
	_refresh_workshop_tiles()
	_interface.update_workshop_notice("Edit undone.", not _workshop_undo.is_empty())

func _copy_workshop_code() -> void:
	if _state == State.WORKSHOP:
		DisplayServer.clipboard_set(Workshop.encode(_workshop_rows))
		_interface.update_workshop_notice("Route code copied.", not _workshop_undo.is_empty())

func _paste_workshop_code() -> void:
	if _state != State.WORKSHOP:
		return
	var imported := Workshop.decode(DisplayServer.clipboard_get())
	if imported.is_empty():
		_interface.update_workshop_notice("Clipboard has no valid Workshop code.", not _workshop_undo.is_empty(), true)
		return
	if imported != _workshop_rows:
		_remember_workshop_edit(imported)
		_refresh_workshop_tiles()
	_interface.update_workshop_notice("Route loaded into your draft.", not _workshop_undo.is_empty())

func _playtest_workshop() -> void:
	if _state == State.WORKSHOP:
		_course_mode = CourseMode.WORKSHOP
		_workshop_race.clear()
		_start()

func _show_workshop_library() -> void:
	if _state in [State.WORKSHOP, State.WORKSHOP_COURSE, State.WORKSHOP_NAME]:
		_state = State.WORKSHOP_LIBRARY
		_interface.show_workshop_library(_records.workshop_library())

func _show_workshop_name(renaming: bool) -> void:
	var previous := State.WORKSHOP_COURSE if renaming else State.WORKSHOP_LIBRARY
	if _state != previous:
		return
	_workshop_name_target = _workshop_course_code if renaming else ""
	var code := _workshop_name_target if renaming else Workshop.encode(_workshop_rows)
	var course := _records.workshop_course(code)
	_state = State.WORKSHOP_NAME
	_interface.show_workshop_course_name(course.get("name", ""), renaming)

func _close_workshop_name() -> void:
	if _state != State.WORKSHOP_NAME:
		return
	if _workshop_name_target.is_empty():
		_show_workshop_library()
	else:
		_show_workshop_course(_workshop_name_target)

func _save_workshop_name(name: String) -> void:
	if _state != State.WORKSHOP_NAME:
		return
	var rows := _workshop_rows if _workshop_name_target.is_empty() else Workshop.decode(_workshop_name_target)
	var code := _records.save_workshop_course(rows, name)
	if not code.is_empty():
		_show_workshop_course(code)

func _show_workshop_course(code: String) -> void:
	var returning: bool = _state in [State.PAUSED, State.RESULTS] and _workshop_race.get("code", "") == code
	if _state not in [State.WORKSHOP_LIBRARY, State.WORKSHOP_NAME, State.WORKSHOP_COURSE] and not returning:
		return
	var course := _records.workshop_course(code)
	if course.is_empty():
		return
	_workshop_course_code = code
	_workshop_race.clear()
	_course_mode = CourseMode.DELIVERY
	_state = State.WORKSHOP_COURSE
	_interface.show_workshop_course(course, _records.workshop_race_record(code))

func _race_workshop_course() -> void:
	if _state != State.WORKSHOP_COURSE:
		return
	_workshop_race = _records.workshop_course(_workshop_course_code)
	if not _workshop_race.is_empty():
		_course_mode = CourseMode.WORKSHOP
		_start()

func _edit_workshop_course() -> void:
	if _state != State.WORKSHOP_COURSE:
		return
	var rows := Workshop.decode(_workshop_course_code)
	if rows.is_empty():
		return
	if rows != _workshop_rows:
		_remember_workshop_edit(rows)
	_show_workshop()

func _start_rush() -> void:
	if _state == State.RUSH_BRIEFING:
		_rush = Rush.new()
		_endless = true
		_start()

func _start_daily() -> void:
	if _state == State.DAILY_BRIEFING:
		_daily = true
		_start()

func _start() -> void:
	if _state == State.RESULTS and _cup != null and not _cup.online.is_empty():
		_show_online_cup()
		return
	if _state == State.MASTERY and _mastery_return != State.MENU:
		return
	if _circuit != null:
		_circuit = Circuit.new(_circuit.week)
		_begin_circuit_leg()
		return
	if _state == State.MENU and not _endless and Courses.page(_selected) != _campaign_page:
		return
	if _rush != null:
		if _state == State.PAUSED:
			_record_rush()
		_rush = Rush.new()
	elif _blackout != null:
		_blackout = Blackout.new()
	elif _stakes != null:
		_stakes = HighStakes.new()
	elif _phase_run != null:
		_phase_run = PhaseRun.new()
	elif _frontier != null:
		_frontier = FrontierCourse.new()
	elif _tour != null:
		_tour = WorldTour.new(_cup != null)
		if _cup != null:
			var ticket := _cup.online
			_cup = TourCup.new(_cup.week, _cup.rival)
			_cup.online = ticket
	elif _course_mode == CourseMode.REVERSE:
		_reverse = ReverseRelay.new()
	if _course_mode == CourseMode.PRACTICE:
		_practice_attempt += 1
	elif _course_mode == CourseMode.GHOST:
		_opponent = _records.course_ghost(_selected)
		if _opponent.is_empty():
			_menu()
			return
	elif _seed_race:
		_opponent = _records.seed_ghost(_seed_code)
		_seed_race = not _opponent.is_empty()
	_begin_run()

func _begin_run() -> void:
	_run_day = _records.current_day()
	_run_season_id = _records.season_progress()["id"]
	_reset_course()
	if not _endless and not _daily and _blackout == null and _seed_code.is_empty() and _circuit == null \
			and _course_mode in [CourseMode.DELIVERY, CourseMode.GHOST]:
		_mastery_run = Mastery.new()
	_resume()

func _pause() -> void:
	_state = State.PAUSED
	_active_finger = -1
	_world.set_overdrive_trail(false)
	_bank_season()
	if _stakes != null:
		_records.record_stakes(int(_distance))
	elif _phase_run != null:
		_records.record_phase(_phase_run, 0, int(_distance), 0, false)
	elif _tour != null and _cup == null:
		_record_tour()
	elif not _seed_code.is_empty():
		_records.record_seed_sprint(_seed_code, 0, int(_distance), 0, false)
	elif _streams_endless() and _rush == null and _cup == null:
		_records.record_endless(_score(), int(_distance))
	_bank_progress()
	_show_pause_controls()

func _show_pause_controls() -> void:
	_interface.show_pause(_course_mode == CourseMode.PRACTICE, _circuit != null,
		_course_mode == CourseMode.WORKSHOP, _workshop_race.get("code", ""))

func _resume() -> void:
	_state = State.RUNNING
	_interface.show_run(_selected, _endless, _run_day if _daily else -1,
		_course_mode == CourseMode.GHOST or _seed_race, _course_mode == CourseMode.PRACTICE, _rush != null,
		0 if _circuit == null else _circuit.legs.size() + 1, _gadget, _seed_code,
		_course_mode == CourseMode.WORKSHOP, _workshop_race.get("name", ""), _blackout != null, _stakes != null,
		_reverse != null, _phase_run != null, _frontier != null, _tour != null, _cup != null)
	_update_hud("Get ready  %d" % ceili(_practice_countdown) if _practice_countdown > 0.0 else "")

func _update_hud(hint: String) -> void:
	if _course_mode == CourseMode.PRACTICE:
		_interface.update_practice(_practice_section, _practice_attempt, _practice_slow, _packages,
			_elapsed_ms(), (_distance - _practice_start) / (_finish - _practice_start), hint)
		return
	var progress := _distance / _finish
	var score := _score()
	if _rush != null:
		progress = _rush.time_left / Rush.MAX_TIME
		var gate_in := maxi(0, ceili(Rush.gate_distance(_rush.gates) - _distance))
		_interface.update_rush(_rush.time_left, gate_in, _rush.gates, _rush.chain, _rush.multiplier(),
			_rush.chain_progress())
	elif _blackout != null:
		_world.set_headlamp(_blackout.high_beam, _blackout.charge)
		_interface.update_blackout(_blackout, int(_distance))
	elif _phase_run != null:
		_interface.update_phase(_phase_run, _distance)
	elif _frontier != null:
		_interface.update_frontier(_frontier.route, _distance)
	elif _tour != null:
		var stage := WorldTour.stage_at(_distance)
		var start := WorldTour.stage_start(stage) if stage > 0 else 0.0
		if _cup == null:
			progress = (_distance - start) / (WorldTour.stage_start(stage + 1) - start)
		_interface.update_tour(_tour, _distance, _cup, _elapsed_ms())
	elif _stakes != null:
		progress = _stakes.progress(_distance)
		score = _points_from_packages
		_interface.update_stakes(_stakes, _distance)
	elif _reverse != null:
		_interface.update_reverse(_reverse, _selected, _elapsed_ms(), _packages, progress, hint)
		return
	elif _endless:
		if _seed_code.is_empty():
			progress = fmod(_distance, Endless.STAGE_LENGTH) / Endless.STAGE_LENGTH
		var powers := PackedStringArray()
		if _shield:
			powers.append("Shield ×2" if _shield_reserve > 0 else "Shield ready")
		if _run_time < _magnet_until:
			powers.append("Magnet %d s" % ceili(_magnet_until - _run_time))
		if not _seed_code.is_empty() and _run_time < _boost_until:
			powers.append("Air boost %d s" % ceili(_boost_until - _run_time))
		if _gadget != null:
			var focus := _gadget.focus_remaining(_run_time)
			if focus > 0.0:
				powers.append("Focus %d s" % ceili(focus))
			if _gadget.id == Gadgets.OVERDRIVE:
				var boost := _gadget.overdrive_remaining(_run_time)
				_world.set_overdrive_trail(boost > 0.0 and not _settings["low_scenery"] and not _settings["reduced_motion"])
				if boost > 0.0:
					powers.append("Overdrive %d s  ·  ×2" % ceili(boost))
			_interface.update_gadget(_gadget, _gadget_active())
		_interface.update_endless(Endless.stage(_distance), int(_distance), _streak,
			Endless.multiplier(_streak), "  ·  ".join(powers), not _seed_code.is_empty())
		if not _seed_code.is_empty():
			var elapsed := _elapsed_ms()
			var ghost_gap := elapsed - Ghost.time_at_distance(_opponent["frames"], _distance) if _seed_race else 0
			_interface.update_seed_clock(elapsed, _seed_race, ghost_gap)
	elif _daily:
		_interface.update_daily(int(_distance), _streak, Endless.multiplier(_streak))
	else:
		var elapsed := _elapsed_ms()
		if _circuit != null:
			elapsed += _circuit.time_ms
			score += _circuit.score
		_interface.update_course(elapsed, maxf(_boost_until - _run_time, 0.0))
		if _course_mode == CourseMode.GHOST:
			_interface.update_ghost(_distance - _opponent_distance)
	_interface.update_run(score, _packages, progress, hint)

func _racing_ghost() -> bool:
	return _course_mode == CourseMode.GHOST or _seed_race or (_cup != null and not _cup.rival.is_empty())

func _update_ghost_pose() -> void:
	var elapsed := mini(_elapsed_ms(), _opponent["time"])
	var sample := Ghost.sample(_opponent["frames"], elapsed)
	_opponent_distance = sample.x
	var stride := elapsed * 0.018 if elapsed < int(_opponent["time"]) else 0.0
	var center := Vector2.ZERO
	if _cup != null:
		center = WorldTour.trail_center(sample.x, WorldTour.Biome.FOREST, _opponent["playback"]["trail"])
	_world.pose_ghost(sample, stride, center)

func _bank_progress(completed: bool = false) -> void:
	if _stakes != null or _phase_run != null or _frontier != null or _tour != null \
			or _course_mode in [CourseMode.PRACTICE, CourseMode.WORKSHOP, CourseMode.REVERSE]:
		return
	var sprint_score := _score(true) if _daily and completed else 0
	_run_farthest = maxi(_run_farthest, int(_distance))
	var xp := Career.run_xp(_run_farthest, _packages, completed)
	_run_credits += _records.record_progress(_run_day, _packages - _banked_packages,
		int(_distance) if _streams_endless() and _rush == null else 0,
		completed, sprint_score, maxi(0, xp - _run_xp))
	_banked_packages = _packages
	_run_xp = maxi(xp, _run_xp)

func _career_summary() -> String:
	if _run_xp == 0:
		return ""
	var xp := _records.career_xp()
	var rank := Career.rank(xp)
	if rank > Career.rank(xp - _run_xp):
		return "+%d XP  ·  Promoted to %s" % [_run_xp, Career.RANKS[rank]["name"]]
	return "+%d XP  ·  Rank %d" % [_run_xp, rank + 1]

func _end_run(completed: bool, summary: String) -> void:
	_active_finger = -1
	_world.set_overdrive_trail(false)
	var level_count := Courses.LEVELS.size()
	_completed = completed
	_result_summary = summary
	_ad_status = ""
	_play("finish" if completed else "crash")
	_bank_season(_cup != null and completed)
	if _cup != null:
		if completed:
			var report := _records.record_tour_cup(_cup.week, _score(true), _elapsed_ms(),
				_tour.fork_route, _recording.frames)
			_cup.rank = report["rank"]
			_cup.faster = report["faster"]
			_run_credits = report["credits"]
		_show_result()
		return
	if _tour != null:
		_record_tour()
		_show_result()
		return
	if _frontier != null:
		_new_best = false
		if completed:
			var report := _records.record_frontier_finish(_frontier.route, _score(true), _elapsed_ms())
			_run_credits = report["credits"]
			_new_best = report["new_best"]
		_show_result()
		return
	if _phase_run != null:
		var report := _records.record_phase(_phase_run, _score(completed), int(_distance), _elapsed_ms(), completed)
		_run_credits = report["credits"]
		_new_best = report["new_best"]
		_show_result()
		return
	if _reverse != null:
		_new_best = false
		if completed:
			var report := _records.record_reverse_finish(_selected, _elapsed_ms())
			_run_credits = report["credits"]
			_new_best = report["new_best"]
		_show_result()
		return
	if _stakes != null:
		var banked := _points_from_packages * _stakes.multiplier() if completed else 0
		var report := _records.record_stakes(int(_distance), banked, _elapsed_ms())
		_run_credits = report["credits"]
		_new_best = report["new_best"]
		_show_result()
		return
	if _course_mode == CourseMode.WORKSHOP and not _workshop_race.is_empty():
		_new_best = _records.record_workshop_race(_workshop_race["code"], _score(completed),
			int(_distance), _elapsed_ms(), completed)
	if _course_mode in [CourseMode.PRACTICE, CourseMode.WORKSHOP]:
		_show_result()
		return
	if _circuit != null:
		_bank_progress(completed)
		_circuit.add_leg(completed, _score(completed), _elapsed_ms())
		_circuit.xp += _run_xp
		_circuit.credits += _run_credits
		_new_best = false
		if _circuit.cleared():
			var report := _records.record_circuit(_circuit)
			_new_best = report["new_best"]
			_circuit.credits += int(report["credits"])
		_show_result()
		return
	if _rush != null:
		_record_rush()
	elif _blackout != null:
		_new_best = _records.record_blackout(_score(completed), int(_distance), _elapsed_ms(), completed)
	elif not _seed_code.is_empty():
		var elapsed := _elapsed_ms()
		var previous_ghost := _records.seed_ghost_time(_seed_code) if completed else 0
		if completed:
			_recording.capture(elapsed, _distance, _x, _height, _sliding(), true)
		_new_best = _records.record_seed_sprint(_seed_code, _score(completed), int(_distance), elapsed, completed,
			_recording.frames if completed else PackedByteArray())
		_new_fastest = completed and previous_ghost != elapsed and _records.seed_ghost_time(_seed_code) == elapsed
	elif _endless:
		_new_best = _records.record_endless(_score(), int(_distance))
	elif _daily:
		_new_best = completed and _score(true) > int(_records.daily_progress(_run_day)["sprint_score"])
	else:
		var score := _score(completed)
		var previous_time := _records.fastest_time(_selected)
		var credits_before := _records.credits()
		var previous_mastery := _records.mastery_mask(_selected)
		_new_fastest = completed and not _revived and (previous_time == 0 or _elapsed_ms() < previous_time)
		_new_medal = completed and Courses.medal(_selected, score, _revived) > _records.course_medal(_selected)
		var playback := {}
		if completed and not _revived:
			_recording.capture(_elapsed_ms(), _distance, _x, _height, _sliding(), true)
			playback = {"runner": _records.runner_id(), "outfit": _records.outfit(_android != null),
				"pickups": _recording.pickups}
		_new_best = _records.record(_selected, score, completed, level_count, _revived, _elapsed_ms(),
			_splits, _recording.frames, playback, _mastery_run)
		_new_mastery = _records.mastery_mask(_selected) & ~previous_mastery
		_run_credits += _records.credits() - credits_before
	_bank_progress(completed)
	_can_advance = (not _endless and not _daily and _course_mode == CourseMode.DELIVERY
		and completed and _selected < level_count - 1)
	_revive_lane = -1
	_revive_row = _next_row
	if not completed and not _revived and not _daily and _rush == null and _blackout == null \
			and _seed_code.is_empty() and _course_mode == CourseMode.DELIVERY:
		_revive_lane = _safe_revive_lane(_revive_row)
		if _revive_lane < 0 and not _endless:
			_revive_row += 1
			_revive_lane = _safe_revive_lane(_revive_row)
	_show_result()

func _record_rush() -> void:
	var report := _records.record_rush(_score(), int(_distance), _rush.longest_chain)
	_new_best = report["new_best"]
	_run_credits += int(report["credits"])

func _show_result() -> void:
	_state = State.RESULTS
	if _cup != null:
		_interface.show_tour_cup_result(_cup, _tour.fork_route, _result_summary, _score(_completed),
			int(_distance), _elapsed_ms(), _completed, _run_credits, _run_season_xp, _online_pending)
		return
	if _tour != null:
		_interface.show_tour_result(_tour, _result_summary, _score(), int(_distance), _records.tour_record(), _run_credits, _run_season_xp)
		return
	if _frontier != null:
		_interface.show_frontier_result(_frontier.route, _completed, _result_summary, _score(_completed),
			int(_distance), _elapsed_ms(), _records.frontier_record(_frontier.route), _new_best, _run_credits)
		return
	if _phase_run != null:
		_interface.show_phase_result(_phase_run, _completed, _result_summary,
			_score(_completed), int(_distance), _elapsed_ms(), _new_best, _run_credits)
		return
	if _reverse != null:
		_interface.show_reverse_result(_selected, _completed, _result_summary, _elapsed_ms(), _packages,
			_records.reverse_record(_selected), _new_best, _run_credits)
		return
	if _course_mode == CourseMode.WORKSHOP:
		_interface.show_workshop_result(_completed, _result_summary, int(_distance), _score(_completed),
			_elapsed_ms(), _workshop_race, _new_best)
		return
	if _circuit != null:
		_interface.show_circuit_result(_circuit, _result_summary, _new_best)
		return
	if _rush != null:
		_interface.show_rush_result(_result_summary, _score(), int(_distance), _rush.gates,
			_rush.stunts, _rush.longest_chain, _run_credits, _new_best, _career_summary())
		return
	if _blackout != null:
		_interface.show_blackout_result(_blackout, _completed, _result_summary, int(_distance), _score(_completed),
			_new_best, _career_summary(), _run_credits)
		return
	if _stakes != null:
		_interface.show_stakes_result(_stakes, _completed, _result_summary, int(_distance),
			_points_from_packages, _new_best, _run_credits)
		return
	if not _seed_code.is_empty():
		_interface.show_seed_result(_seed_code, _score(_completed), int(_distance), _elapsed_ms(), _completed,
			_new_best, _result_summary, _career_summary(), _run_credits, _records.seed_ghost_time(_seed_code),
			_new_fastest, _opponent.get("time", 0) if _seed_race else 0)
		return
	if _course_mode == CourseMode.PRACTICE:
		_interface.show_practice_result(_selected, _practice_section, _completed, _result_summary,
			_elapsed_ms(), _practice_attempt)
		return
	var can_revive := _revive_lane >= 0 and (_android == null or _ads_mode != "disabled")
	var best := _records.best(_selected)
	var distance_summary := ""
	var campaign := PackedStringArray()
	if _endless:
		best = _records.endless_best()
		distance_summary = "Distance %d m  ·  Best %d m" % [int(_distance), _records.endless_distance()]
	elif _daily:
		best = _records.daily_progress(_run_day)["sprint_score"]
		distance_summary = "%d / %d m  ·  %s" % [int(_distance), int(Daily.FINISH),
			Daily.medal(_score(true)) if _completed else "Sprint incomplete"]
	elif _completed:
		var medal := Courses.medal(_selected, _score(true), _revived)
		var medal_label := "%s medal" % Courses.MEDALS[medal]
		if _new_medal:
			medal_label += "  ·  New medal"
		campaign.append(medal_label)
		var finish_time := "Time %s" % Courses.time_label(_elapsed_ms())
		if _revived:
			finish_time += "  ·  Revived run"
		elif _new_fastest:
			finish_time += "  ·  New fastest"
		else:
			finish_time += "  ·  Best %s" % Courses.time_label(_records.fastest_time(_selected))
		campaign.append(finish_time)
		if _course_mode == CourseMode.GHOST:
			var difference := _elapsed_ms() - int(_opponent["time"])
			var result := "Tied with your ghost"
			if difference < 0:
				result = "Beat your ghost by %s" % Courses.time_label(-difference)
			elif difference > 0:
				result = "Ghost won by %s" % Courses.time_label(difference)
			campaign.append(result)
		if _new_mastery != 0:
			var earned := Mastery.count(_new_mastery)
			campaign.append("Mastery  ·  %d new %s" % [earned, "goal" if earned == 1 else "goals"])
	var gadget_summary := ""
	if _gadget != null and _gadget.activations > 0:
		var name: String = Gadgets.CATALOG[_gadget.id]["name"]
		if _gadget.level > 1:
			name += " " + Gadgets.LEVEL_NAMES[_gadget.level - 1]
		gadget_summary = "%s  ·  Uses %d" % [name, _gadget.activations]
	_interface.show_result(_completed, _result_summary, _score(_completed),
		best, _packages, _new_best, _can_advance, can_revive,
		_android != null, _ad_status, _ads_mode == "test", distance_summary, _daily, _run_credits, campaign,
		_course_mode == CourseMode.GHOST, _career_summary(), not _settings["reduced_motion"], gadget_summary,
		_mastery_run != null)

func _safe_revive_lane(row: int) -> int:
	var tiles := _row_at(row)
	if tiles.is_empty():
		return -1
	var nearest_lane := -1
	var nearest_distance := INF
	for lane in tiles.length():
		if Courses.is_clear(tiles[lane]):
			var distance := absf(Courses.lane_x(lane) - _x)
			if distance < nearest_distance:
				nearest_distance = distance
				nearest_lane = lane
	return nearest_lane

func _request_revive() -> void:
	if _state != State.RESULTS or _revive_lane < 0:
		return
	if _android == null:
		_state = State.TEST_REWARD
		_interface.show_test_reward()
	elif _ads_mode != "disabled":
		_state = State.ANDROID_REWARD
		_reward_request += 1
		_interface.show_ad_wait(_ads_mode == "test")
		_android.requestReward(_reward_request)

func _cancel_reward() -> void:
	if _state == State.ANDROID_REWARD:
		_android.cancelReward(_reward_request)
	_show_result()

func _on_ad_result(request: int, earned: bool, message: String) -> void:
	if _state != State.ANDROID_REWARD or request != _reward_request:
		return
	if earned:
		_revive()
	else:
		_ad_status = message
		_show_result()

func _grant_test_revive() -> void:
	if _state == State.TEST_REWARD:
		_revive()

func _revive() -> void:
	if _revive_lane < 0:
		return
	_revived = true
	_mastery_stunt = ""
	_show_notice("Revived")
	_lane = _revive_lane
	_revive_lane = -1
	_x = Courses.lane_x(_lane)
	if _revive_row != _next_row:
		_next_row = _revive_row
		_collected.clear()
		_scored_this_row = false
	_distance = Courses.row_distance(_next_row) - Courses.GAP_HALF_LENGTH - 2.0
	_height = 0.0
	_vertical_speed = 0.0
	_slide_remaining = 0.0
	if _endless:
		_speed = Endless.speed(_distance)
	_world.pose(_distance, _x, 0.0, false, 0.0)
	_update_course_hazards()
	_update_camera(0.0)
	_resume()
	_update_hud("Revived")

func _next_course() -> void:
	if _can_advance:
		_selected += 1
		_campaign_page = Courses.page(_selected)
		_start()

func _reset_course() -> void:
	if is_instance_valid(_world):
		remove_child(_world)
		_world.queue_free()
	_world = Rooftops.new()
	add_child(_world)
	var runner_id := _records.runner_id()
	var outfit := _records.outfit(_android != null)
	if _replay != null:
		runner_id = _replay.appearance.get("runner", runner_id)
		outfit = _replay.appearance.get("outfit", outfit)
	var run_seed := randi() if _streams_endless() else 0
	if _cup != null:
		run_seed = TourCup.seed_for(_cup.week)
	var custom_rows: Array[String] = []
	var custom_finish := 0.0
	var workshop := _course_mode == CourseMode.WORKSHOP
	if _blackout != null:
		run_seed = Blackout.TRACK_SEED
		custom_rows = Blackout.rows()
		custom_finish = Blackout.FINISH
	elif _phase_run != null:
		run_seed = PhaseRun.TRACK_SEED
		custom_rows = PhaseRun.rows()
		custom_finish = PhaseRun.FINISH
	elif _frontier != null:
		custom_rows = FrontierCourse.rows(_frontier.route)
		custom_finish = FrontierCourse.FINISH
	elif not _seed_code.is_empty():
		run_seed = SeedSprint.seed_for(_seed_code)
		custom_rows = SeedSprint.rows(run_seed)
		custom_finish = SeedSprint.FINISH
	elif workshop:
		custom_rows = _workshop_rows if _workshop_race.is_empty() else Workshop.decode(_workshop_race["code"])
		custom_finish = Workshop.FINISH
	elif _reverse != null:
		custom_rows = ReverseRelay.rows(_selected)
		custom_finish = Courses.finish_distance(_selected)
	_world.build(_selected, _endless or workshop, run_seed, _settings["low_scenery"],
		_run_day if _daily else -1, runner_id, _rush != null, custom_rows, custom_finish, _blackout != null, _stakes != null,
		_reverse != null, _frontier != null, _tour, _cup != null)
	_world.set_outfit(outfit)
	if _phase_run != null:
		_world.install_phase_gates()
	if not custom_rows.is_empty():
		_level_rows = custom_rows
		_finish = custom_finish
	elif _daily:
		_level_rows = Daily.rows(_run_day)
		_finish = Daily.FINISH
	else:
		_level_rows = [] if _endless else Courses.LEVELS[_selected]["rows"]
		_finish = INF if _endless else Courses.finish_distance(_selected)
	if _cup != null:
		_finish = TourCup.FINISH
	_speed = Endless.START_SPEED if _endless or _daily else Courses.LEVELS[_selected]["speed"]
	if workshop:
		_speed = Workshop.SPEED
	elif _frontier != null:
		_speed = _frontier.speed(0.0)
	elif _rush != null:
		_speed = Rush.speed(0.0)
	elif _stakes != null:
		_finish = float(_stakes.target())
	_distance = 0.0
	_lane = 1
	_x = 0.0
	_height = 0.0
	_vertical_speed = 0.0
	_slide_remaining = 0.0
	_run_time = 0.0
	_rush_stunt = ""
	_mastery_run = null
	_mastery_stunt = ""
	_new_mastery = 0
	_recording = Ghost.new()
	_practice_countdown = 0.0
	_practice_start = 0.0
	_splits.clear()
	_best_splits = _records.fastest_splits(_selected) if custom_rows.is_empty() and not _endless and not _daily and _circuit == null else PackedInt32Array()
	_boost_until = 0.0
	_next_row = 0
	_packages = 0
	_banked_packages = 0
	_run_credits = 0
	_run_xp = 0
	_run_season_xp = 0
	_season_banked = 0
	_run_farthest = 0
	_points_from_packages = 0
	_active_finger = -1
	_can_advance = false
	_revived = false
	_revive_lane = -1
	_revive_row = 0
	_run_notice = ""
	_notice_until = 0.0
	_shield = false
	_shield_reserve = 0
	_shield_row = -1
	_magnet_until = 0.0
	var gadget := _records.equipped_gadget() if _streams_endless() and _rush == null and _stakes == null and _tour == null else Gadgets.NONE
	if not _seed_code.is_empty():
		_gadget = Gadgets.new(Gadgets.SHIELD)
	else:
		_gadget = null if gadget == Gadgets.NONE else Gadgets.new(gadget, _records.gadget_level(gadget))
	_streak = 0
	_scored_this_row = false
	_collected.clear()
	if _course_mode == CourseMode.PRACTICE:
		_practice_start = Courses.practice_start(_selected, _practice_section)
		_distance = _practice_start
		_next_row = Courses.practice_first_row(_selected, _practice_section)
		_finish = Courses.practice_finish(_selected, _practice_section)
		_practice_countdown = 2.0
		if _practice_section < Courses.PRACTICE_SECTIONS - 1:
			_world.mark_practice_finish(_finish)
	elif _cup != null or not _seed_code.is_empty() or (custom_rows.is_empty() and not _endless and not _daily and _circuit == null):
		_recording.capture(0, 0.0, 0.0, 0.0, false)
	if _racing_ghost():
		_world.create_ghost()
		_update_ghost_pose()
	_world.pose(_distance, 0.0, 0.0, false, 0.0)
	_update_course_hazards()
	_update_camera(0.0)

func _hazard_clock() -> float:
	return _run_time + _practice_start / _speed

func _update_course_hazards() -> bool:
	if _endless or _daily or _selected < Courses.MASTER_FIRST:
		return false
	var pace := Courses.PRACTICE_SLOW_PACE if (_course_mode == CourseMode.PRACTICE and _practice_slow) else 1.0
	var speed := _speed + (_reverse.speed_bonus() if _reverse != null else 0.0)
	return _world.update_sweepers(_hazard_clock(), _distance, speed * pace,
		(speed + Courses.BOOST_SPEED) * pace, maxf(0.0, _boost_until - _run_time))

func _update_camera(delta: float) -> void:
	var lift := 0.0 if _settings["reduced_motion"] else _height * 0.16
	var racing := _course_mode == CourseMode.GHOST
	var target := Vector3(_x * (0.30 if racing else 0.63), 4.8 + lift,
		-_distance + (9.25 if racing else 7.65))
	if _frontier != null or _tour != null:
		var center := _tour.path_center(_distance) if _tour != null else FrontierCourse.center(_distance, _frontier.route)
		target.x += center.x
		target.y += center.y
	if delta > 0.0:
		target.x = lerpf(_camera.position.x, target.x, minf(delta * 10.0, 1.0))
	var fov := 56.0 if racing else 52.0
	if not _settings["reduced_motion"]:
		if _endless:
			fov += clampf((_speed - Endless.START_SPEED) * 0.47, 0.0, 5.0)
		if _run_time < _boost_until:
			fov += clampf((_boost_until - _run_time) * 7.0, 0.0, 3.5)
	_set_camera_fov(fov)
	_camera.position = target
	var look := Vector3(target.x * 0.58, 0.95, -_distance - 15.0)
	if _frontier != null or _tour != null:
		var distance := _distance + 15.0
		var ahead := _tour.path_center(distance) if _tour != null else FrontierCourse.center(distance, _frontier.route)
		look.x = ahead.x + _x * 0.37
		look.y += ahead.y
	_camera.look_at(look)

func _set_camera_fov(fov: float) -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var design_size := Vector2(get_window().content_scale_size)
	var vertical_scale := viewport_size.aspect() / design_size.aspect()
	# Keep the same horizontal view of the lanes on taller screens.
	_camera.fov = fov if vertical_scale >= 1.0 else rad_to_deg(2.0 * atan(tan(deg_to_rad(fov * 0.5)) / vertical_scale))

func _play(id: String) -> void:
	if _settings["volume"] == 0:
		return
	var audio: AudioStreamPlayer = _sounds[id]
	audio.play()

func _add_sound(id: String, from_hz: float, to_hz: float, duration: float) -> void:
	const RATE := 22050
	var samples := int(duration * RATE)
	var data := PackedByteArray()
	data.resize(samples * 2)
	var phase := 0.0
	for i in samples:
		var fraction := float(i) / samples
		phase += TAU * lerpf(from_hz, to_hz, fraction) / RATE
		var envelope := minf(fraction * 23.0, 1.0) * pow(1.0 - fraction, 2.0)
		data.encode_s16(i * 2, int(sin(phase) * envelope * 12000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = data
	var audio := AudioStreamPlayer.new()
	audio.volume_db = -17.0
	audio.stream = stream
	add_child(audio)
	_sounds[id] = audio
