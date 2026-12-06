extends CanvasLayer

signal level_selected(level: int)
signal campaign_page_selected(page: int)
signal ghost_pressed
signal ghost_started
signal replay_pressed
signal replay_toggled
signal replay_seek(time_ms: float)
signal replay_scrubbing(active: bool)
signal replay_camera_pressed
signal replay_rate_pressed
signal practice_pressed
signal practice_started(section: int, slow: bool)
signal start_pressed
signal pause_pressed
signal resume_pressed
signal retry_pressed
signal menu_pressed
signal next_pressed
signal endless_pressed
signal rush_pressed
signal rush_started
signal rush_records_pressed
signal rush_records_closed
signal circuit_pressed
signal circuit_started
signal circuit_next_pressed
signal circuit_records_pressed
signal circuit_records_closed
signal circuit_records_tab(previous: bool)
signal daily_pressed
signal daily_started
signal missions_pressed
signal career_pressed
signal career_tab_selected(badges: bool)
signal settings_pressed
signal settings_closed
signal setting_changed(key: String, value: Variant)
signal settings_reset
signal outfits_pressed
signal runners_pressed
signal runner_pressed(id: String)
signal outfit_pressed(id: String)
signal reward_outfit_pressed(id: String)
signal test_purchase_pressed
signal test_purchase_confirmed
signal play_purchase_pressed
signal restore_pressed
signal revive_pressed
signal test_reward_confirmed
signal reward_cancelled
signal privacy_pressed
signal hub_selected(tab: int)
signal gadgets_pressed
signal gadgets_closed
signal gadget_selected(id: String)
signal gadget_activated
signal gadget_tuning_pressed(id: String)
signal gadget_tuning_closed
signal gadget_upgrade_pressed(id: String, from_level: int)
signal seed_pressed
signal seed_closed
signal seed_started(code: String)
signal seed_ghost_pressed(code: String)
signal seed_records_pressed(code: String)
signal seed_records_closed
signal workshop_pressed
signal workshop_closed
signal workshop_tool_selected(tile: String)
signal workshop_cell_pressed(row: int, lane: int)
signal workshop_undo_pressed
signal workshop_copy_pressed
signal workshop_paste_pressed
signal workshop_play_pressed
signal workshop_library_pressed
signal workshop_save_pressed
signal workshop_rename_pressed
signal workshop_save_confirmed(name: String)
signal workshop_save_closed
signal workshop_course_pressed(code: String)
signal workshop_course_race_pressed
signal workshop_course_edit_pressed
signal blackout_pressed
signal blackout_started
signal blackout_closed
signal blackout_records_pressed
signal blackout_records_closed
signal beam_pressed
signal mastery_pressed
signal mastery_closed
signal stakes_pressed
signal stakes_started
signal stakes_closed
signal stakes_banked
signal stakes_continued
signal stakes_records_pressed
signal stakes_records_closed
signal reverse_pressed
signal reverse_closed
signal reverse_course_selected(level: int)
signal reverse_started
signal phase_pressed
signal phase_started
signal phase_closed
signal phase_records_pressed
signal phase_records_closed
signal phase_switched
signal frontier_pressed
signal frontier_started
signal frontier_closed
signal frontier_records_pressed
signal frontier_records_closed
signal tour_pressed
signal tour_started
signal tour_closed
signal tour_cup_pressed
signal tour_cup_started
signal tour_cup_rival_pressed
signal tour_cup_week_pressed
signal tour_cup_closed
signal season_pressed
signal season_closed
signal online_cup_pressed
signal online_cup_closed
signal online_configure_pressed
signal online_connect_pressed(url: String, alias: String)
signal online_invite_pressed(code: String)
signal online_board_pressed
signal online_start_pressed(challenge: bool)
signal online_post_pressed
signal online_share_pressed

enum Hub { COURSES, EVENTS, LOCKER }

const Courses = preload("res://game/courses.gd")
const Daily = preload("res://game/daily.gd")
const Records = preload("res://game/records.gd")
const Runners = preload("res://game/runner_profiles.gd")
const Rush = preload("res://game/rush.gd")
const Career = preload("res://game/career.gd")
const Circuit = preload("res://game/circuit.gd")
const Replay = preload("res://game/replay.gd")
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
const Ghost = preload("res://game/ghost.gd")
const Season = preload("res://game/season.gd")
const Glyph = preload("res://game/ui/glyph.gd")
const ArcadePlate = preload("res://game/ui/arcade_plate.gd")
const KEY_ART = preload("res://game/ui/art/roofline-key-art.png")
const FOREST_COVER = preload("res://game/ui/art/forest-crossing.webp")
const COVER_MOTION = preload("res://game/ui/cover_motion.gdshader")
const TRACK_ART := [
	preload("res://game/ui/art/course-01.webp"), preload("res://game/ui/art/course-02.webp"),
	preload("res://game/ui/art/course-03.webp"), preload("res://game/ui/art/course-04.webp"),
	preload("res://game/ui/art/course-05.webp"), preload("res://game/ui/art/course-06.webp"),
	preload("res://game/ui/art/course-07.webp"), preload("res://game/ui/art/course-08.webp"),
	preload("res://game/ui/art/course-09.webp"),
]
const TEXT_FONT = preload("res://game/ui/Lato-Regular.ttf")
const DISPLAY_FONT = preload("res://game/ui/Lato-Black.ttf")
const ARCADE_FONT = preload("res://game/ui/Lato-BlackItalic.ttf")
const PAPER := Color("#f4f6ee")
const MUTED := Color("#b2c1cb")
const MINT := Color("#e4fa64")
const GOLD := Color("#ffd08b")
const CYAN := Color("#9beafe")
const RUSH_CYAN := Color("#65ffde")
const CIRCUIT_LILAC := Color("#d7b5ff")
const TIMER_WARNING := Color("#ff8f79")
const DARK := Color("#101916")
const SURFACE := Color("#161e36")
const EDGE := Color("#4d5a76")
const BORDER := EDGE
const WORKSHOP_TILES := {
	".": ["Clear", MUTED], "o": ["Package", MINT], "*": ["Air gap", RUSH_CYAN],
	"J": ["Rail", Color("#ffad8c")], "S": ["Beam", CYAN], "G": ["Gap", GOLD],
	"H": ["Shield", CIRCUIT_LILAC], "B": ["Boost", Color("#ffdd76")],
}

var _root: Control
var _backdrop: Control
var _content: Control
var _score: Label
var _packages: Label
var _progress: ProgressBar
var _hint: Label
var _hint_panel: PanelContainer
var _hud_timer: Label
var _run_tag: Label
var _route_stats: Label
var _powerups: Label
var _race_stats: Label
var _cup_clock: Label
var _chain_meter: ProgressBar
var _replay_slider: HSlider
var _replay_time: Label
var _replay_distance: Label
var _replay_play: Button
var _replay_camera: Button
var _replay_rate: Button
var _gadget_button: Button
var _gadget_meter: ProgressBar
var _gadget_status: Label
var _workshop_cells: Array[Button] = []
var _workshop_notice: Label
var _workshop_undo: Button
var _charge_value: Label
var _charge_meter: ProgressBar
var _beam_button: Button
var _phase_button: Button
var _ad_menu := false
var _banner_slot: Control
var _events_scroll_position := 0
signal ad_surface_changed(menu: bool, rect: Rect2i)

func _ready() -> void:
	if OS.has_feature("android"):
		get_viewport().size_changed.connect(_refresh_safe_area)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_IN and OS.has_feature("android"):
		_refresh_safe_area.call_deferred()

func show_menu(hub: int, selected: int, page: int, unlocked: int, scorecards: Array[Dictionary],
		dashboard: Dictionary, animate: bool = false) -> void:
	_reset()
	_home_backdrop(hub, dashboard["motion"])
	_home_header(hub, dashboard["credits"])
	match hub:
		Hub.EVENTS: _home_events(dashboard)
		Hub.LOCKER: _home_locker(dashboard)
		_: _home_courses(selected, page, unlocked, scorecards, dashboard)
	_home_navigation(hub)
	_ad_menu = true
	if OS.has_feature("android"):
		_publish_ad_surface.call_deferred()
	if animate:
		_root.modulate.a = 0.0
		_root.create_tween().tween_property(_root, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_CUBIC)

func _home_backdrop(hub: int, motion: bool) -> void:
	if hub == Hub.COURSES:
		var artwork := TextureRect.new()
		artwork.texture = KEY_ART
		artwork.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		artwork.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		artwork.mouse_filter = Control.MOUSE_FILTER_IGNORE
		artwork.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if motion:
			var material := ShaderMaterial.new()
			material.shader = COVER_MOTION
			artwork.material = material
		_backdrop.add_child(artwork)

	var gradient := Gradient.new()
	if hub == Hub.COURSES:
		gradient.offsets = PackedFloat32Array([0.0, 0.35, 0.47, 0.64, 1.0])
		gradient.colors = PackedColorArray([
			Color("#080d2100"), Color("#080d2110"), Color("#080d2170"), Color("#080d21e3"), Color("#080d21"),
		])
	else:
		gradient.offsets = PackedFloat32Array([0.0, 0.14, 0.27, 0.46, 1.0])
		gradient.colors = PackedColorArray([
			Color("#080d2199"), Color("#080d211f"), Color("#080d216a"), Color("#080d21f0"), Color("#080d21"),
		])
	_add_gradient(_backdrop, gradient, Vector2.DOWN)

func _add_gradient(parent: Control, gradient: Gradient, direction: Vector2) -> void:
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill_from = Vector2.ZERO
	texture.fill_to = direction
	var shade := TextureRect.new()
	shade.texture = texture
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(shade)

func _home_header(hub: int, credits: int) -> void:
	var header := HBoxContainer.new()
	header.anchor_right = 1.0
	header.offset_left = 20.0
	header.offset_right = -20.0
	header.offset_top = 15.0
	header.add_theme_constant_override("separation", 8)
	_content.add_child(header)
	var wordmark := _label("ROOFLINE RELAY" if hub != Hub.COURSES else "", 17)
	wordmark.add_theme_font_override("font", ARCADE_FONT)
	wordmark.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(wordmark)
	var wallet := _chip("%d credits" % credits, GOLD)
	wallet.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	wallet.custom_minimum_size.x = 50.0
	header.add_child(wallet)
	var settings := _arcade_button("Settings", 43.0, false, PAPER)
	settings.add_theme_font_size_override("font_size", 14)
	settings.pressed.connect(func() -> void: settings_pressed.emit())
	header.add_child(settings)

func _home_navigation(hub: int) -> void:
	var bar := HBoxContainer.new()
	bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_left = 20.0
	bar.offset_right = -20.0
	bar.offset_top = -63.0
	bar.offset_bottom = -14.0
	bar.add_theme_constant_override("separation", 5)
	_content.add_child(bar)
	var titles := ["Courses", "Events", "Locker"]
	var icons := ["courses", "events", "locker"]
	for index in titles.size():
		var active := hub == index
		var ink := MINT if active else PAPER
		var tab := _arcade_button(titles[index], 48.0, false, ink, active, icons[index])
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.add_theme_font_size_override("font_size", 15)
		tab.pressed.connect(func() -> void: hub_selected.emit(index))
		bar.add_child(tab)

func _home_panel(top: float, separation: int = 7, top_anchor: float = 0.0) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.anchor_top = top_anchor
	scroll.offset_left = 20.0
	scroll.offset_right = -20.0
	scroll.offset_top = top
	scroll.offset_bottom = -74.0
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_content.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", separation)
	scroll.add_child(content)
	return content

func _poster_line(value: String, point: Vector2, font_size: int, tint: Color) -> void:
	var label := _label(value, font_size, tint)
	label.add_theme_font_override("font", ARCADE_FONT)
	label.add_theme_constant_override("outline_size", 2)
	label.add_theme_color_override("font_outline_color", Color("#0a1025ae"))
	label.position = point
	_content.add_child(label)

func _home_courses(selected: int, page: int, unlocked: int, scorecards: Array[Dictionary], dashboard: Dictionary) -> void:
	_poster_line("ROOFLINE", Vector2(19, 98), 50, PAPER)
	_poster_line("RELAY", Vector2(15, 145), 89, MINT)
	var dash := ColorRect.new()
	dash.position = Vector2(22, 250)
	dash.size = Vector2(58, 5)
	dash.color = MINT
	dash.rotation = -0.09
	dash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(dash)

	var first := page * Courses.COURSES_PER_PAGE
	var has_selection := Courses.page(selected) == page
	var panel := _home_panel(-399.0, 6, 1.0)
	var lead := HBoxContainer.new()
	lead.add_theme_constant_override("separation", 10)
	panel.add_child(lead)
	var name := _label(Courses.LEVELS[selected]["name"] if has_selection else Courses.PAGES[page], 29)
	name.add_theme_font_override("font", ARCADE_FONT)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lead.add_child(name)
	if has_selection:
		var gold := _label("GOLD  %d" % Courses.LEVELS[selected]["gold"], 15, GOLD)
		gold.add_theme_font_override("font", DISPLAY_FONT)
		lead.add_child(gold)

	var detail := "Clear %s to unlock" % Courses.LEVELS[first - 1]["name"] if not has_selection else ""
	if has_selection:
		var fastest: int = scorecards[selected]["time"]
		detail = "Fastest  " + Courses.time_label(fastest) if fastest > 0 else "Gold requires a clean finish"
		if scorecards[selected]["score"] > 0:
			detail += "  ·  Best %d pts" % scorecards[selected]["score"]
		if page == Courses.MASTER:
			detail += "    •    Master Gold %d / %d" % [dashboard["master_golds"], Courses.COURSES_PER_PAGE]
	panel.add_child(_label(detail, 14, MUTED))

	var tiers := HBoxContainer.new()
	tiers.add_theme_constant_override("separation", 5)
	panel.add_child(tiers)
	for index in Courses.PAGES.size():
		var tab := _arcade_button(Courses.PAGES[index], 42, false, MINT if index == page else MUTED, index == page)
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.add_theme_font_size_override("font_size", 16)
		tab.pressed.connect(func() -> void: campaign_page_selected.emit(index))
		tiers.add_child(tab)
	var reel := HBoxContainer.new()
	reel.add_theme_constant_override("separation", 7)
	panel.add_child(reel)
	for level in range(first, first + Courses.COURSES_PER_PAGE):
		reel.add_child(_course_tile(level, scorecards[level], level <= unlocked, level == selected, level_selected))

	var play := _arcade_button("Start run" if has_selection else "Course locked", 55.0, true, MINT)
	play.disabled = not has_selection
	play.add_theme_font_override("font", ARCADE_FONT)
	play.add_theme_font_size_override("font_size", 27)
	play.pressed.connect(func() -> void: start_pressed.emit())
	panel.add_child(play)

	var tools := HBoxContainer.new()
	tools.add_theme_constant_override("separation", 5)
	panel.add_child(tools)
	var names := ["Ghost Race", "Replay", "Practice", "Mastery"]
	var actions := [ghost_pressed, replay_pressed, practice_pressed, mastery_pressed]
	for index in names.size():
		var action: Signal = actions[index]
		var button := _arcade_button(names[index], 42, false, GOLD if index == 3 else PAPER)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 15)
		button.disabled = not has_selection
		button.pressed.connect(action.emit)
		tools.add_child(button)
	_home_privacy(panel, dashboard)

func _course_tile(level: int, card: Dictionary, available: bool, selected: bool, pick: Signal) -> Button:
	var entry := _button("", false, 75)
	entry.tooltip_text = Courses.LEVELS[level]["name"]
	entry.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	entry.disabled = not available
	if selected:
		entry.add_theme_stylebox_override("normal", _style(MINT, MINT, 1, 2, 0))
		entry.add_theme_stylebox_override("hover", _style(MINT, MINT, 1, 2, 0))
	entry.pressed.connect(func() -> void: pick.emit(level))
	var art := _course_art(level)
	art.offset_left = 2.0
	art.offset_right = -2.0
	art.offset_top = 2.0
	art.offset_bottom = -2.0
	if not selected:
		art.modulate = Color("#aab0d2") if available else Color("#6f7994")
	entry.add_child(art)
	var frame := VBoxContainer.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = 8.0
	frame.offset_right = -8.0
	frame.offset_top = 5.0
	frame.offset_bottom = -4.0
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_constant_override("separation", 1)
	entry.add_child(frame)
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(line)
	var number := _label("%02d" % (level + 1), 16, MINT if selected else PAPER)
	number.add_theme_font_override("font", ARCADE_FONT)
	number.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	number.add_theme_color_override("font_outline_color", Color("#080d21"))
	number.add_theme_constant_override("outline_size", 4)
	line.add_child(number)
	if not available:
		line.add_child(Glyph.new("lock", PAPER, 16.0))
	elif card["medal"] > Courses.Medal.NONE:
		var accent := GOLD if card["medal"] == Courses.Medal.GOLD else CYAN if card["medal"] == Courses.Medal.SILVER else PAPER
		line.add_child(Glyph.new("medal", accent, 16.0))
	var space := Control.new()
	space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(space)
	var title := _label(Courses.LEVELS[level]["name"], 13)
	title.add_theme_font_override("font", DISPLAY_FONT)
	title.add_theme_color_override("font_outline_color", Color("#080d21"))
	title.add_theme_constant_override("outline_size", 3)
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	frame.add_child(title)
	return entry

func _course_art(level: int) -> TextureRect:
	return _framed_art(TRACK_ART[level])

func _framed_art(texture: Texture2D) -> TextureRect:
	var art := TextureRect.new()
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.texture = texture
	return art

func _home_events(dashboard: Dictionary) -> void:
	var heading_top := 72.0
	var banner_height: int = dashboard.get("banner_height", 0)
	if banner_height > 0:
		var canvas_scale := get_viewport().get_stretch_transform().get_scale().y
		var slot_height := ceilf(banner_height / canvas_scale)
		_banner_slot = Control.new()
		_banner_slot.anchor_right = 1.0
		_banner_slot.offset_top = 65.0
		_banner_slot.offset_bottom = 65.0 + slot_height
		_banner_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_content.add_child(_banner_slot)
		heading_top = maxf(heading_top, _banner_slot.offset_bottom + 8.0)
	_poster_line("EVENTS", Vector2(20, heading_top), 54, PAPER)
	var panel := _home_panel(heading_top + 69.0)
	var scroll := panel.get_parent() as ScrollContainer
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.scroll_deadzone = 8
	scroll.follow_focus = true
	panel.mouse_filter = Control.MOUSE_FILTER_PASS
	var scrollbar := scroll.get_v_scroll_bar()
	scrollbar.add_theme_stylebox_override("scroll", _style(Color("#24304a"), EDGE, 0, 5))
	scrollbar.add_theme_stylebox_override("grabber", _style(Color("#8fa4be"), EDGE, 0, 5))
	scrollbar.add_theme_stylebox_override("grabber_highlight", _style(PAPER, EDGE, 0, 5))
	scrollbar.add_theme_stylebox_override("grabber_pressed", _style(MINT, EDGE, 0, 5))
	scroll.set_deferred("scroll_vertical", _events_scroll_position)
	scrollbar.value_changed.connect(func(value: float) -> void: _events_scroll_position = roundi(value))
	var daily_score: int = dashboard["daily_score"]
	var circuit_score: int = dashboard["circuit_score"]
	var daily_status := "Best %d pts" % daily_score if daily_score > 0 else "+%d credits for your first finish" % Daily.SPRINT_REWARD
	var circuit_status := "Best %d pts" % circuit_score if circuit_score > 0 else "Three courses. One life."
	panel.add_child(_home_banner("World Tour", "City  →  Forest  →  Desert  →  Village", "endless", GOLD, 76,
		tour_pressed, -1, FOREST_COVER))
	panel.add_child(_home_banner("Weekly Tour Cup", "Shared route  ·  Local scores and ghost racing", "flag", CIRCUIT_LILAC, 76,
		tour_cup_pressed, 0))
	panel.add_child(_home_banner("Online Cup", "Shared rankings and friend invites", "flag", RUSH_CYAN, 70,
		online_cup_pressed))
	panel.add_child(_home_banner("Forest Crossing", "City rooftops to riverbank or canopy", "forest", RUSH_CYAN, 76,
		frontier_pressed, -1, FOREST_COVER))
	panel.add_child(_home_banner("Daily Sprint", daily_status, "calendar", GOLD, 72, daily_pressed, 1))
	panel.add_child(_home_banner("High Stakes", "Bank your cargo or risk it for ×4", "flag", GOLD, 72, stakes_pressed, 6))
	panel.add_child(_home_banner("Phase Run", "Switch colors to open rooftop gates", "phase", CYAN, 72, phase_pressed, 5))
	panel.add_child(_home_banner("Reverse Relay", "Race each course from the other end", "reverse", CIRCUIT_LILAC, 72, reverse_pressed, 4))
	panel.add_child(_home_banner("Weekly Circuit", circuit_status, "flag", CIRCUIT_LILAC, 72, circuit_pressed, 7))
	var rush_status := "Best %d m" % dashboard["rush_distance"] if dashboard["rush_distance"] > 0 else "Beat the timer"
	var endless_status := "Best %d pts" % dashboard["endless_best"] if dashboard["endless_best"] > 0 else "Run for distance"
	panel.add_child(_home_banner("Rush Run", rush_status, "events", RUSH_CYAN, 65, rush_pressed, 8))
	panel.add_child(_home_banner("Endless Run", endless_status, "endless", CYAN, 65, endless_pressed, 3))
	panel.add_child(_home_banner("Seed Sprint", "Share a code. Race the same route.", "courses", GOLD, 64, seed_pressed, 4))
	panel.add_child(_home_banner("Route Workshop", "Build and test your own course", "courses", RUSH_CYAN, 64, workshop_pressed, 1))
	panel.add_child(_home_banner("Blackout Run", "Race with a limited battery", "shield", GOLD, 64, blackout_pressed, 8))
	panel.add_child(_home_banner("Missions", "%d / 3 complete" % dashboard["missions_done"], "check", MINT, 62, missions_pressed))
	_home_privacy(panel, dashboard)
	for card in panel.get_children():
		if card is Button:
			card.mouse_filter = Control.MOUSE_FILTER_PASS
			card.focus_mode = Control.FOCUS_ACCESSIBILITY

func _home_locker(dashboard: Dictionary) -> void:
	_poster_line("LOCKER", Vector2(20, 135), 60, PAPER)
	_poster_line(dashboard["runner_name"], Vector2(23, 225), 37, MINT)
	_poster_line(dashboard["outfit_name"], Vector2(25, 273), 19, PAPER)
	var panel := _home_panel(342.0, 8)
	panel.add_child(_home_banner("Runners", "Choose your character", "runner", CYAN, 78, runners_pressed))
	panel.add_child(_home_banner("Outfits", "Equip or unlock gear", "locker", GOLD, 78, outfits_pressed))
	panel.add_child(_home_banner("Season Pass", "Earn gear in World Tour and Tour Cup", "medal", RUSH_CYAN, 70, season_pressed))
	panel.add_child(_home_banner("Gadgets", dashboard["gadget_name"], "shield", CIRCUIT_LILAC, 78, gadgets_pressed))
	panel.add_child(_home_banner("Career", "Rank %d  ·  %d XP" % [dashboard["rank"], dashboard["xp"]],
		"medal", MINT, 78, career_pressed))
	_home_privacy(panel, dashboard)

func _home_banner(title: String, detail: String, icon: String, accent: Color, height: float,
		action: Signal, artwork: int = -1, featured: Texture2D = null) -> Button:
	var button := _arcade_button("", height, false, accent, true)
	button.tooltip_text = title
	button.pressed.connect(action.emit)
	if artwork >= 0 or featured != null:
		var art_panel := Control.new()
		art_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		art_panel.anchor_left = 0.42
		art_panel.offset_top = 2.0
		art_panel.offset_bottom = -4.0
		art_panel.offset_right = -27.0
		art_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(art_panel)
		var art := _framed_art(featured) if featured != null else _course_art(artwork)
		art.modulate = Color("#8993b0")
		art_panel.add_child(art)
		var gradient := Gradient.new()
		gradient.offsets = PackedFloat32Array([0.0, 0.46, 1.0])
		gradient.colors = PackedColorArray([Color("#141b33"), Color("#141b3390"), Color("#141b330d")])
		_add_gradient(art_panel, gradient, Vector2.RIGHT)

	var inner := HBoxContainer.new()
	inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inner.offset_left = 27.0
	inner.offset_right = -32.0
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_theme_constant_override("separation", 12)
	button.add_child(inner)
	inner.add_child(Glyph.new(icon, accent, 23))
	var labels := VBoxContainer.new()
	labels.alignment = BoxContainer.ALIGNMENT_CENTER
	labels.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	labels.mouse_filter = Control.MOUSE_FILTER_IGNORE
	labels.add_theme_constant_override("separation", 2)
	inner.add_child(labels)
	var name := _label(title, 26)
	name.add_theme_font_override("font", ARCADE_FONT)
	labels.add_child(name)
	labels.add_child(_label(detail, 15, PAPER))
	inner.add_child(Glyph.new("arrow", accent, 21))
	return button

func _arcade_button(title: String, height: float, primary: bool, accent: Color,
		active: bool = false, icon: String = "") -> Button:
	var button := _button(title, primary, height)
	button.add_theme_font_override("font", DISPLAY_FONT)
	var empty := StyleBoxEmpty.new()
	empty.content_margin_left = 38.0 if not icon.is_empty() else 15.0
	empty.content_margin_right = 13.0
	for style in ["normal", "hover", "pressed", "disabled", "focus"]:
		button.add_theme_stylebox_override(style, empty)
	if not primary:
		button.add_theme_color_override("font_color", accent)
		button.add_theme_color_override("font_hover_color", PAPER)
	var plate := ArcadePlate.new(accent, primary, active)
	button.add_child(plate)
	if not icon.is_empty():
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var glyph := Glyph.new(icon, accent, 18.0)
		glyph.anchor_top = 0.5
		glyph.anchor_bottom = 0.5
		glyph.offset_left = 15.0
		glyph.offset_top = -9.0
		glyph.offset_bottom = 9.0
		button.add_child(glyph)
	return button

func _chip(text: String, color: Color) -> PanelContainer:
	var chip := PanelContainer.new()
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	chip.add_theme_stylebox_override("panel", _style(Color("#141c33ee"), Color(color, 0.4), 1, 3, 7))
	chip.add_child(_label(text, 14, color))
	return chip

func _home_privacy(panel: VBoxContainer, dashboard: Dictionary) -> void:
	if dashboard["privacy_available"]:
		var button := _button("Privacy choices", false, 44)
		button.pressed.connect(func() -> void: privacy_pressed.emit())
		panel.add_child(button)
	if not dashboard["privacy_message"].is_empty():
		var message := _label(dashboard["privacy_message"], 14, MUTED)
		message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		panel.add_child(message)

func show_rush(best_distance: int, best_chain: int) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(426.0)
	panel.add_child(_label("Rush Run", 34))
	var timer := _label("Start with %d seconds. Every cyan gate adds up to %d seconds."
		% [int(Rush.START_TIME), int(Rush.GATE_TIME)], 19, CYAN)
	timer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(timer)
	var rules := _label("Vault rails, slide under beams, and jump gaps to add time. Chain stunts within %.1f seconds to score up to ×4."
		% Rush.CHAIN_WINDOW, 16, MUTED)
	rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(rules)
	panel.add_child(_label("Farthest %d m  ·  Longest chain %d" % [best_distance, best_chain], 17))
	var milestone := Rush.next_milestone(best_distance)
	var stamp := "All distance rewards earned"
	if not milestone.is_empty():
		stamp = "%d m milestone  ·  %d credits" % [milestone["distance"], milestone["credits"]]
	panel.add_child(_label(stamp, 16, GOLD))
	var start := _button("Start rush", true, 51)
	start.pressed.connect(func() -> void: rush_started.emit())
	panel.add_child(start)
	var records := _button("Rush records", false, 44)
	records.pressed.connect(func() -> void: rush_records_pressed.emit())
	panel.add_child(records)
	var back := _button("Courses", false, 41)
	back.pressed.connect(func() -> void: menu_pressed.emit())
	panel.add_child(back)

func show_blackout(record: Dictionary) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(352.0)
	var title := _label("BLACKOUT RUN", 39, GOLD)
	title.add_theme_font_override("font", ARCADE_FONT)
	panel.add_child(title)
	var description := _label("Reach %d m before your battery runs out. Low beam saves charge. High beam reveals more of the track. Collect amber cells to recharge." % int(Blackout.FINISH), 17, PAPER)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(description)
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 7)
	panel.add_child(stats)
	_metric(stats, "Best distance", "%d m" % record["distance"], CYAN)
	_metric(stats, "Starting battery", "%d%%" % int(Blackout.START_CHARGE), GOLD)
	var start := _arcade_button("Start blackout", 49, true, GOLD)
	start.pressed.connect(func() -> void: blackout_started.emit())
	panel.add_child(start)
	_event_record_actions(panel, blackout_records_pressed, blackout_closed)

func show_blackout_records(record: Dictionary) -> void:
	_reset()
	_scrim()
	var scores: Array = record["scores"]
	var panel := _bottom_panel(155.0 + scores.size() * 44.0)
	panel.add_child(_label("BLACKOUT RECORDS", 32, GOLD))
	panel.add_child(_label("Farthest  ·  %d m" % record["distance"], 17, CYAN))
	if scores.is_empty():
		panel.add_child(_label("Reach the finish to post a score.", 16, MUTED))
	for index in scores.size():
		_circuit_row(panel, "%d.   %d pts" % [index + 1, scores[index]["score"]], Courses.time_label(scores[index]["time_ms"]))
	var back := _arcade_button("Back", 43, false, PAPER)
	back.pressed.connect(func() -> void: blackout_records_closed.emit())
	panel.add_child(back)

func show_blackout_result(run: Blackout, completed: bool, summary: String, distance: int, score: int,
		personal_best: bool, career: String, credits: int) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(328.0)
	var heading := _label("BLACKOUT CLEARED" if completed else "BLACKOUT ENDED", 34, GOLD)
	heading.add_theme_font_override("font", ARCADE_FONT)
	panel.add_child(heading)
	panel.add_child(_label(summary + ("  ·  New record" if personal_best else ""), 16, MUTED))
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 7)
	panel.add_child(stats)
	_metric(stats, "Score", str(score), GOLD)
	_metric(stats, "Distance", "%d m" % distance, CYAN)
	_metric(stats, "Cells", str(run.cells), PAPER)
	if completed:
		panel.add_child(_label("%d%% battery left  ·  +%d reserve points" % [ceili(run.charge), run.reserve_bonus()], 16, GOLD))
	if not career.is_empty():
		panel.add_child(_label(career, 16, CYAN))
	if credits > 0:
		panel.add_child(_label("+%d credits earned this run" % credits, 16, GOLD))
	var retry := _arcade_button("Try again", 49, true, GOLD)
	retry.pressed.connect(func() -> void: retry_pressed.emit())
	panel.add_child(retry)
	_event_record_actions(panel, blackout_records_pressed, blackout_closed)

func _event_record_actions(panel: VBoxContainer, open_records: Signal, close_event: Signal) -> void:
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 7)
	panel.add_child(actions)
	var records := _arcade_button("Records", 43, false, PAPER)
	var back := _arcade_button("Back to Events", 43, false, PAPER)
	for button in [records, back]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		actions.add_child(button)
	records.pressed.connect(open_records.emit)
	back.pressed.connect(close_event.emit)

func show_tour(record: Dictionary) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(382.0)
	var heading := _label("WORLD TOUR", 43, PAPER)
	heading.add_theme_font_override("font", ARCADE_FONT)
	panel.add_child(heading)
	var regions := HBoxContainer.new()
	regions.add_theme_constant_override("separation", 5)
	panel.add_child(regions)
	for biome in WorldTour.BIOMES.size():
		var color: Color = WorldTour.INKS[biome]
		var status := "Cleared" if biome < int(record["cleared"]) else "+%d credits" % WorldTour.REWARDS[biome]
		_metric(regions, status, WorldTour.BIOMES[biome], color)
	var guide := _label("Pick a route in every region. Head right for the higher route, with trickier obstacles and a bonus when you reach the merge.", 17, PAPER)
	guide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(guide)
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 6)
	panel.add_child(stats)
	_metric(stats, "Best score", str(record["score"]), RUSH_CYAN)
	_metric(stats, "Farthest", "%d m" % record["distance"], PAPER)
	_tour_actions(panel, "Start World Tour", tour_started, GOLD)

func show_tour_result(run: WorldTour, summary: String, score: int, distance: int,
		best: Dictionary, credits: int, season_xp: int = 0) -> void:
	_reset()
	_scrim()
	var stage := WorldTour.stage_at(distance)
	var biome := WorldTour.biome(stage)
	var accent: Color = WorldTour.INKS[biome]
	var panel := _bottom_panel(329.0)
	panel.add_child(_label("WORLD TOUR  ·  %s" % WorldTour.BIOMES[biome].to_upper(), 16, accent))
	var heading := _label("NEW TOUR RECORD" if run.new_best else "RUN ENDED", 35, accent)
	heading.add_theme_font_override("font", ARCADE_FONT)
	panel.add_child(heading)
	var cause := _label(summary, 16, MUTED)
	cause.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(cause)
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 7)
	panel.add_child(stats)
	_metric(stats, "Score", str(score), accent)
	_metric(stats, "Distance", "%d m" % distance, PAPER)
	_metric(stats, "Stage reached", str(stage + 1), PAPER)
	panel.add_child(_label("Tour best  ·  %d pts  ·  %d m" % [best["score"], best["distance"]], 16, MUTED))
	if run.bonus_points > 0:
		panel.add_child(_label("+%d points from upper routes" % run.bonus_points, 16, accent))
	if credits > 0:
		panel.add_child(_label("+%d first-clear credits" % credits, 16, GOLD))
	if season_xp > 0:
		panel.add_child(_label("+%d Season XP" % season_xp, 16, RUSH_CYAN))
	_tour_actions(panel, "Run again", retry_pressed, accent)

func _tour_actions(panel: VBoxContainer, primary_label: String, primary: Signal, accent: Color) -> void:
	var start := _arcade_button(primary_label, 49, true, accent)
	start.pressed.connect(primary.emit)
	panel.add_child(start)
	var back := _arcade_button("Back to Events", 43, false, PAPER)
	back.pressed.connect(tour_closed.emit)
	panel.add_child(back)

func show_tour_cup(week: int, previous: bool, scores: Array[Dictionary], ghost: Dictionary) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(440.0)
	var heading := _label("WEEKLY TOUR CUP", 37, CIRCUIT_LILAC)
	heading.add_theme_font_override("font", ARCADE_FONT)
	panel.add_child(heading)
	panel.add_child(_label(TourCup.week_label(week), 15, PAPER))
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 7)
	panel.add_child(tabs)
	for last_week in [false, true]:
		var tab := _arcade_button("Last week" if last_week else "This week", 35, previous == last_week, CIRCUIT_LILAC)
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.add_theme_font_size_override("font_size", 15)
		if previous != last_week:
			tab.pressed.connect(tour_cup_week_pressed.emit)
		tabs.add_child(tab)
	if not previous:
		var route := _label("Race one %d m lap through all four regions. Hit gold pads for speed or collect cargo for score." % int(TourCup.FINISH), 16, PAPER)
		route.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		panel.add_child(route)
	var board := PanelContainer.new()
	board.add_theme_stylebox_override("panel", _style(SURFACE, Color(CIRCUIT_LILAC, 0.50), 1, 6, 9))
	panel.add_child(board)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 4)
	board.add_child(rows)
	_split_labels(rows, "LOCAL TOP 5", "TIME", MUTED, 14, CIRCUIT_LILAC)
	if scores.is_empty():
		rows.add_child(_label("No finishes this week", 16, MUTED))
	for index in scores.size():
		var entry := scores[index]
		var accent := GOLD if index == 0 else PAPER
		_split_labels(rows, "%02d    %d pts" % [index + 1, entry["score"]], Courses.time_label(entry["time_ms"]),
			accent, 18, accent)
	if not previous:
		if ghost.is_empty():
			panel.add_child(_label("+%d credits for your first finish this week" % TourCup.REWARD, 16, GOLD))
		else:
			var trail: FrontierCourse.Route = ghost["playback"]["trail"]
			panel.add_child(_label("Fastest ghost  ·  %s  ·  %s" % [Courses.time_label(ghost["time"]),
				FrontierCourse.path_name(trail)], 16, RUSH_CYAN))
		var actions := HBoxContainer.new()
		actions.add_theme_constant_override("separation", 7)
		panel.add_child(actions)
		var start := _arcade_button("Start race", 48, true, CIRCUIT_LILAC)
		start.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		start.pressed.connect(tour_cup_started.emit)
		actions.add_child(start)
		if not ghost.is_empty():
			var rival := _arcade_button("Race your ghost", 48, false, RUSH_CYAN)
			rival.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			rival.pressed.connect(tour_cup_rival_pressed.emit)
			actions.add_child(rival)
	var back := _arcade_button("Back to Events", 42, false, PAPER)
	back.pressed.connect(tour_cup_closed.emit)
	panel.add_child(back)

func show_tour_cup_result(cup: TourCup, trail: FrontierCourse.Route, summary: String, score: int,
		distance: int, time_ms: int, completed: bool, credits: int, season_xp: int = 0, online_busy: bool = false) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(385.0)
	panel.add_child(_label("WEEKLY TOUR CUP  ·  %s" % Daily.date_label(cup.week), 15, CIRCUIT_LILAC))
	var title := "WEEKLY BEST" if cup.rank == 1 else ("CUP CLEARED" if completed else "RUN ENDED")
	var heading := _label(title, 37, CIRCUIT_LILAC)
	heading.add_theme_font_override("font", ARCADE_FONT)
	panel.add_child(heading)
	var details := _label(summary, 16, PAPER)
	if completed:
		details.text = "%s trail" % FrontierCourse.path_name(trail)
		if cup.faster:
			details.text += "  ·  New fastest ghost"
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(details)
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 6)
	panel.add_child(stats)
	_metric(stats, "Score", str(score), GOLD)
	_metric(stats, "Time", Courses.time_label(time_ms), PAPER)
	if cup.rank > 0:
		_metric(stats, "Local rank", "#%d" % cup.rank, CIRCUIT_LILAC)
	else:
		_metric(stats, "Distance", "%d m" % distance, PAPER)
	if not cup.splits.is_empty():
		panel.add_child(_label("REGION TIMES", 13, MUTED))
		var splits := HBoxContainer.new()
		splits.add_theme_constant_override("separation", 5)
		panel.add_child(splits)
		var prior := 0
		for stage in cup.splits.size():
			var time := _metric(splits, WorldTour.BIOMES[stage], Courses.time_label(cup.splits[stage] - prior), WorldTour.INKS[stage])
			time.add_theme_font_size_override("font_size", 20)
			prior = cup.splits[stage]
	if completed and not cup.rival.is_empty():
		var gap := time_ms - int(cup.rival["time"])
		panel.add_child(_label("Matched your ghost" if gap == 0 else "%s %s your ghost" %
			[Courses.time_label(absi(gap)), "ahead of" if gap < 0 else "behind"], 16, RUSH_CYAN))
	if credits > 0:
		panel.add_child(_label("+%d weekly first-finish credits" % credits, 16, GOLD))
	if season_xp > 0:
		panel.add_child(_label("+%d Season XP" % season_xp, 16, RUSH_CYAN))
	if not cup.online.is_empty():
		if completed:
			var posted := cup.online.has("finish")
			var status := _label(str(cup.online.get("notice", "Post this finish to the shared Cup rankings.")), 16, RUSH_CYAN)
			status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			panel.add_child(status)
			var post := _arcade_button("Copy friend invite" if posted else "Post online", 47, true, RUSH_CYAN)
			post.disabled = online_busy
			if posted:
				post.pressed.connect(online_share_pressed.emit)
			else:
				post.pressed.connect(online_post_pressed.emit)
			panel.add_child(post)
		var online_back := _arcade_button("Back to Online Cup", 42, false, PAPER)
		online_back.disabled = online_busy
		online_back.pressed.connect(tour_cup_closed.emit)
		panel.add_child(online_back)
		return
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 7)
	panel.add_child(actions)
	var retry := _arcade_button("Run again", 47, true, CIRCUIT_LILAC)
	retry.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	retry.pressed.connect(retry_pressed.emit)
	actions.add_child(retry)
	if completed:
		var copy := _arcade_button("Copy result", 47, false, PAPER)
		copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		copy.pressed.connect(func() -> void:
			DisplayServer.clipboard_set("Roofline Relay Weekly Tour Cup · Week of %s UTC\n%d pts · %s · %s trail" %
				[Daily.date_label(cup.week), score, Courses.time_label(time_ms), FrontierCourse.path_name(trail)])
			copy.text = "Copied")
		actions.add_child(copy)
	var back := _arcade_button("Back to Cup", 42, false, PAPER)
	back.pressed.connect(tour_cup_closed.emit)
	panel.add_child(back)

func show_online_cup(endpoint: String, alias: String, configure: bool, board: Dictionary,
		challenge: Dictionary, notice: String, pending: bool) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(355.0 if configure else 487.0)
	var title := _label("ONLINE CUP", 38, RUSH_CYAN)
	title.add_theme_font_override("font", ARCADE_FONT)
	panel.add_child(title)
	if configure:
		var tip := _label("Enter your group’s Cup server address and pick a display name.", 16, PAPER)
		tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		panel.add_child(tip)
		var url := _online_field(endpoint, "https://cup.example.com", 160)
		url.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_URL
		panel.add_child(url)
		var player := _online_field(alias, "Display name (optional)", 18)
		panel.add_child(player)
		var connect_button := _arcade_button("Connect", 46, true, RUSH_CYAN)
		connect_button.disabled = pending
		connect_button.pressed.connect(func() -> void: online_connect_pressed.emit(url.text, player.text))
		panel.add_child(connect_button)
	else:
		var subtitle := TourCup.week_label(int(board["week"])) if board.has("week") else "Weekly rankings"
		_split_labels(panel, subtitle, alias, RUSH_CYAN, 15)
		var in_challenge := not challenge.is_empty()
		var view := challenge if in_challenge else board
		if in_challenge and challenge.get("target") is Dictionary:
			var target: Dictionary = challenge["target"]
			panel.add_child(_label("Invite %s  ·  %s set the target" % [challenge.get("code", ""), target.get("name", "")], 16, GOLD))
		_online_rankings(panel, view.get("entries", []), in_challenge)
		var start := _arcade_button("Race this challenge" if in_challenge else "Start ranked race", 46, true, RUSH_CYAN)
		start.disabled = pending
		start.pressed.connect(func() -> void: online_start_pressed.emit(in_challenge))
		panel.add_child(start)
		var actions := HBoxContainer.new()
		actions.add_theme_constant_override("separation", 7)
		panel.add_child(actions)
		var invite := _online_field("", "Friend invite code", 8)
		invite.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		actions.add_child(invite)
		var join := _arcade_button("View invite", 40, false, GOLD)
		join.disabled = pending
		join.pressed.connect(func() -> void: online_invite_pressed.emit(invite.text))
		actions.add_child(join)
		var nav := HBoxContainer.new()
		nav.add_theme_constant_override("separation", 7)
		panel.add_child(nav)
		var refresh := _arcade_button("Weekly rankings" if in_challenge else "Refresh rankings", 38, false, PAPER)
		var change := _arcade_button("Change server", 38, false, PAPER)
		for action in [refresh, change]:
			action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			action.disabled = pending
			nav.add_child(action)
		refresh.pressed.connect(online_board_pressed.emit)
		change.pressed.connect(online_configure_pressed.emit)
	if not notice.is_empty():
		var status := _label(notice, 15, GOLD)
		status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		panel.add_child(status)
	var back := _arcade_button("Back to Events", 42, false, PAPER)
	back.pressed.connect(online_cup_closed.emit)
	panel.add_child(back)

func _online_field(value: String, placeholder: String, limit: int) -> LineEdit:
	var field := LineEdit.new()
	field.text = value
	field.placeholder_text = placeholder
	field.max_length = limit
	field.custom_minimum_size.y = 40.0
	field.add_theme_font_override("font", TEXT_FONT)
	field.add_theme_stylebox_override("normal", _style(SURFACE, EDGE, 1, 5, 8))
	return field

func _online_rankings(panel: VBoxContainer, entries: Variant, challenge: bool) -> void:
	_split_labels(panel, "CHALLENGE SCORES" if challenge else "WEEKLY LEADERBOARD", "TIME", MUTED, 14, RUSH_CYAN)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.y = 148.0
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)
	if not entries is Array or entries.is_empty():
		rows.add_child(_label("No posted finishes yet", 16, MUTED))
		return
	for index in mini(entries.size(), 8):
		var entry: Variant = entries[index]
		if not entry is Dictionary:
			continue
		var name := str(entry.get("name", "")).left(18)
		_split_labels(rows, "%02d  %s  ·  %d pts" % [index + 1, name, int(entry.get("score", 0))],
			Courses.time_label(int(entry.get("time_ms", 0))), GOLD if index == 0 else PAPER)

func show_frontier(cards: Dictionary) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(437.0)
	var cover := Control.new()
	cover.custom_minimum_size.y = 102.0
	cover.clip_contents = true
	panel.add_child(cover)
	cover.add_child(_framed_art(FOREST_COVER))
	var shade := Gradient.new()
	shade.colors = PackedColorArray([Color("#10172c18"), Color("#10172cfb")])
	_add_gradient(cover, shade, Vector2.DOWN)
	var heading := _label("FOREST CROSSING", 39, RUSH_CYAN)
	heading.add_theme_font_override("font", ARCADE_FONT)
	heading.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	heading.offset_left = 8.0
	heading.offset_top = -50.0
	cover.add_child(heading)
	panel.add_child(_label("CITY  →  FOREST   ·   %d M" % int(FrontierCourse.FINISH), 16, RUSH_CYAN))
	var rules := _label("Use the signs to pick a lane before the fork. Both trails lead to the forest finish.", 17, PAPER)
	rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(rules)
	for route: FrontierCourse.Route in FrontierCourse.ROUTES:
		var river := route == FrontierCourse.Route.RIVERBANK
		var lane := "Left or center" if river else "Right lane"
		var detail := "Lower trail along the water" if river else "High bridge  ·  +%d pts on finish" % FrontierCourse.CANOPY_BONUS
		var credit := "First finish  +%d credits" % FrontierCourse.FINISH_REWARDS[route]
		if cards[route]["time_ms"] > 0:
			credit = "Best  %s" % Courses.time_label(cards[route]["time_ms"])
		_frontier_card(panel, route, lane, "%s  ·  %s" % [detail, credit], 14)
	var start := _arcade_button("Start forest run", 49, true, RUSH_CYAN)
	start.pressed.connect(frontier_started.emit)
	panel.add_child(start)
	_event_record_actions(panel, frontier_records_pressed, frontier_closed)

func show_frontier_records(cards: Dictionary) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(259.0)
	panel.add_child(_label("FOREST RECORDS", 33, RUSH_CYAN))
	for route: FrontierCourse.Route in FrontierCourse.ROUTES:
		var record: Dictionary = cards[route]
		var status := "%d pts" % record["score"] if record["time_ms"] > 0 else "Unfinished"
		var detail := "Fastest  %s" % Courses.time_label(record["time_ms"]) if record["time_ms"] > 0 \
			else "First finish  +%d credits" % FrontierCourse.FINISH_REWARDS[route]
		_frontier_card(panel, route, status, detail)
	var back := _arcade_button("Back", 44, false, PAPER)
	back.pressed.connect(frontier_records_closed.emit)
	panel.add_child(back)

func _frontier_card(panel: VBoxContainer, route: FrontierCourse.Route, status: String,
		detail: String, detail_size: int = 16) -> void:
	var accent := RUSH_CYAN if route == FrontierCourse.Route.RIVERBANK else GOLD
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _style(SURFACE, Color(accent, 0.58), 1, 4, 8))
	panel.add_child(card)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 4)
	card.add_child(lines)
	_split_labels(lines, FrontierCourse.path_name(route), status, accent, 21)
	var label := _label(detail, detail_size, MUTED)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lines.add_child(label)

func show_frontier_result(route: FrontierCourse.Route, completed: bool, summary: String,
		score: int, distance: int, time_ms: int, best: Dictionary, is_record: bool, credits: int) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(335.0)
	var accent := GOLD if route == FrontierCourse.Route.CANOPY else RUSH_CYAN
	panel.add_child(_label(FrontierCourse.path_name(route).to_upper(), 16, accent))
	var heading := _label("FOREST CLEARED" if completed else "RUN ENDED", 35, accent)
	heading.add_theme_font_override("font", ARCADE_FONT)
	panel.add_child(heading)
	if completed and route == FrontierCourse.Route.CANOPY:
		summary += "  ·  Canopy +%d" % FrontierCourse.CANOPY_BONUS
	panel.add_child(_label(summary, 16, MUTED))
	var metrics := HBoxContainer.new()
	metrics.add_theme_constant_override("separation", 7)
	panel.add_child(metrics)
	_metric(metrics, "Score", str(score), accent)
	_metric(metrics, "Distance", "%d m" % distance, PAPER)
	_metric(metrics, "Time", Courses.time_label(time_ms), PAPER)
	if is_record:
		panel.add_child(_label("New %s record" % FrontierCourse.path_name(route), 16, accent))
	elif best["time_ms"] > 0:
		panel.add_child(_label("Trail best  ·  %d pts  ·  %s" % [best["score"], Courses.time_label(best["time_ms"])], 16, MUTED))
	if credits > 0:
		panel.add_child(_label("+%d first-finish credits" % credits, 16, GOLD))
	var again := _arcade_button("Run again", 49, true, accent)
	again.pressed.connect(retry_pressed.emit)
	panel.add_child(again)
	_event_record_actions(panel, frontier_records_pressed, frontier_closed)

func show_phase(record: Dictionary) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(388.0)
	var heading := _label("PHASE RUN", 41, CYAN)
	heading.add_theme_font_override("font", ARCADE_FONT)
	panel.add_child(heading)
	var directions := "Tap the phase button" if OS.has_feature("mobile") else "Tap the phase button or press Q"
	var rules := _label("%s to switch between Cyan and Amber. Match a gate’s color to pass through it. Bypass lanes break your chain." % directions, 17, PAPER)
	rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(rules)
	panel.add_child(_label("%d m  ·  %d gates  ·  Chain bonus up to ×3" % [PhaseRun.FINISH, PhaseRun.GATES.size()], 16, CYAN))
	var goals := ["Finish the route", "Chain %d gates and finish" % PhaseRun.CHAIN_GOAL, "Match every gate and finish"]
	for index in goals.size():
		var earned := (int(record["goals"]) & (1 << index)) != 0
		var status := "Earned" if earned else "+%d credits" % PhaseRun.REWARDS[index]
		_circuit_row(panel, goals[index], status, MINT if earned else GOLD)
	var start := _arcade_button("Start phase run", 49, true, CYAN)
	start.pressed.connect(phase_started.emit)
	panel.add_child(start)
	_event_record_actions(panel, phase_records_pressed, phase_closed)

func show_phase_records(record: Dictionary) -> void:
	_reset()
	_scrim()
	var scores: Array = record["scores"]
	var panel := _bottom_panel(183.0 + scores.size() * 44.0)
	panel.add_child(_label("PHASE RECORDS", 32, CYAN))
	var fastest: int = record["fastest_ms"]
	var status := "Farthest  ·  %d m" % record["distance"]
	if fastest > 0:
		status += "  ·  Fastest %s" % Courses.time_label(fastest)
	panel.add_child(_label(status, 17, MUTED))
	if scores.is_empty():
		panel.add_child(_label("Finish the route to post a score.", 16, MUTED))
	for index in scores.size():
		_circuit_row(panel, "%d.   %d pts" % [index + 1, scores[index]["score"]], Courses.time_label(scores[index]["time_ms"]))
	var back := _arcade_button("Back", 43, false, PAPER)
	back.pressed.connect(phase_records_closed.emit)
	panel.add_child(back)

func show_phase_result(run: PhaseRun, completed: bool, summary: String, score: int, distance: int,
		elapsed_ms: int, personal_best: bool, credits: int) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(337.0)
	var heading := _label("PHASE RUN CLEARED" if completed else "PHASE RUN ENDED", 35, CYAN)
	heading.add_theme_font_override("font", ARCADE_FONT)
	panel.add_child(heading)
	panel.add_child(_label(summary + ("  ·  New record" if personal_best else ""), 16, MUTED))
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 7)
	panel.add_child(stats)
	_metric(stats, "Score", str(score), CYAN)
	_metric(stats, "Gates", "%d/%d" % [run.passed, PhaseRun.GATES.size()], PAPER)
	_metric(stats, "Best chain", str(run.best_chain), GOLD)
	panel.add_child(_label("%d m  ·  %s  ·  +%d gate points" % [distance, Courses.time_label(elapsed_ms), run.points], 16, MUTED))
	if credits > 0:
		panel.add_child(_label("+%d challenge credits earned" % credits, 16, GOLD))
	var retry := _arcade_button("Run again", 49, true, CYAN)
	retry.pressed.connect(retry_pressed.emit)
	panel.add_child(retry)
	_event_record_actions(panel, phase_records_pressed, phase_closed)

func show_stakes(record: Dictionary) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(369.0)
	var heading := _label("HIGH STAKES", 41, GOLD)
	heading.add_theme_font_override("font", ARCADE_FONT)
	panel.add_child(heading)
	var rules := _label("Collect packages and bank their points at a gold gate. Push on for a bigger multiplier. A crash costs all your unbanked cargo.", 17, PAPER)
	rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(rules)
	var gates := HBoxContainer.new()
	gates.add_theme_constant_override("separation", 6)
	panel.add_child(gates)
	for index in HighStakes.CHECKPOINTS.size():
		var reached := index < int(record["banked"])
		_metric(gates, "%d m" % HighStakes.CHECKPOINTS[index], "×%d" % (index + 1), MINT if reached else GOLD)
	var scores: Array = record["scores"]
	var best := "Best %d pts  ·  " % scores[0]["score"] if not scores.is_empty() else ""
	panel.add_child(_label(best + "Farthest %d m" % record["distance"], 16, CYAN))
	var rewards := HighStakes.reward(record["banked"], HighStakes.CHECKPOINTS.size())
	if rewards > 0:
		panel.add_child(_label("First-time gate rewards  ·  %d credits available" % rewards, 15, GOLD))
	var start := _arcade_button("Start run", 49, true, GOLD)
	start.pressed.connect(func() -> void: stakes_started.emit())
	panel.add_child(start)
	_event_record_actions(panel, stakes_records_pressed, stakes_closed)

func show_stakes_checkpoint(run: HighStakes, cargo: int, credits: int) -> void:
	_reset()
	_scrim()
	var can_push := run.can_push_on()
	var panel := _bottom_panel(346.0 if can_push else 263.0)
	panel.add_child(_label("GATE %d / %d  ·  %d M" % [run.multiplier(), HighStakes.CHECKPOINTS.size(), run.target()], 15, GOLD))
	var heading := _label("BANK OR PUSH ON" if can_push else "FINAL GATE", 36)
	heading.add_theme_font_override("font", ARCADE_FONT)
	panel.add_child(heading)
	var values := HBoxContainer.new()
	values.add_theme_constant_override("separation", 7)
	panel.add_child(values)
	_metric(values, "Cargo", str(cargo), PAPER)
	_metric(values, "Multiplier", "×%d" % run.multiplier(), GOLD)
	_metric(values, "Bank score", str(cargo * run.multiplier()), MINT)
	if credits > 0:
		panel.add_child(_label("+%d first-time credits if you bank here" % credits, 16, GOLD))
	var bank := _arcade_button("Bank cargo", 52, true, GOLD)
	bank.pressed.connect(func() -> void: stakes_banked.emit())
	panel.add_child(bank)
	if can_push:
		var next_gate: int = HighStakes.CHECKPOINTS[run.checkpoint + 1]
		var push := _arcade_button("Push on  ·  ×%d at %d m" % [run.multiplier() + 1, next_gate], 48, false, CYAN)
		push.pressed.connect(func() -> void: stakes_continued.emit())
		panel.add_child(push)
		panel.add_child(_label("A crash loses the cargo from this run.", 16, MUTED))

func show_stakes_records(record: Dictionary) -> void:
	_reset()
	_scrim()
	var scores: Array = record["scores"]
	var panel := _bottom_panel(184.0 + scores.size() * 44.0)
	panel.add_child(_label("HIGH STAKES RECORDS", 31, GOLD))
	panel.add_child(_label("Farthest  ·  %d m" % record["distance"], 17, CYAN))
	panel.add_child(_label("Gate rewards earned  ·  %d / %d" % [record["banked"], HighStakes.CHECKPOINTS.size()], 16, MUTED))
	if scores.is_empty():
		panel.add_child(_label("Bank cargo to post a score.", 16, MUTED))
	for index in scores.size():
		_circuit_row(panel, "%d.   %d pts" % [index + 1, scores[index]["score"]], Courses.time_label(scores[index]["time_ms"]))
	var back := _arcade_button("Back", 43, false, PAPER)
	back.pressed.connect(func() -> void: stakes_records_closed.emit())
	panel.add_child(back)

func show_stakes_result(run: HighStakes, banked: bool, summary: String, distance: int, cargo: int,
		personal_best: bool, credits: int) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(304.0)
	var heading := _label("CARGO BANKED" if banked else "CARGO LOST", 39, GOLD)
	heading.add_theme_font_override("font", ARCADE_FONT)
	panel.add_child(heading)
	panel.add_child(_label(summary + ("  ·  New record" if personal_best else ""), 16, MUTED))
	var values := HBoxContainer.new()
	values.add_theme_constant_override("separation", 7)
	panel.add_child(values)
	_metric(values, "Banked score", str(cargo * run.multiplier()) if banked else "0", MINT)
	_metric(values, "Distance", "%d m" % distance, CYAN)
	_metric(values, "Cargo value", str(cargo), PAPER)
	if credits > 0:
		panel.add_child(_label("+%d credits earned" % credits, 16, GOLD))
	var retry := _arcade_button("Run again", 49, true, GOLD)
	retry.pressed.connect(func() -> void: retry_pressed.emit())
	panel.add_child(retry)
	_event_record_actions(panel, stakes_records_pressed, stakes_closed)

func show_reverse(selected: int, unlocked: int, cards: Array[Dictionary]) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(580.0)
	var heading := _label("REVERSE RELAY", 39, CIRCUIT_LILAC)
	heading.add_theme_font_override("font", ARCADE_FONT)
	panel.add_child(heading)
	var rules := _label("Race each course backwards. Collect packages on consecutive rows to build speed and beat the clock.", 16, PAPER)
	rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(rules)
	for page in Courses.PAGES.size():
		panel.add_child(_label(Courses.PAGES[page], 15, MUTED))
		var reel := HBoxContainer.new()
		reel.add_theme_constant_override("separation", 6)
		panel.add_child(reel)
		var first := page * Courses.COURSES_PER_PAGE
		for level in range(first, first + Courses.COURSES_PER_PAGE):
			reel.add_child(_course_tile(level, cards[level], level <= unlocked, level == selected, reverse_course_selected))
	var earned: int = cards[selected]["medal"]
	var reward := ReverseRelay.reward(earned, Courses.Medal.GOLD)
	var remaining := "%d credits left" % reward if reward > 0 else "All rewards earned"
	_split_labels(panel, Courses.LEVELS[selected]["name"], remaining, GOLD, 20)
	var metrics := HBoxContainer.new()
	metrics.add_theme_constant_override("separation", 7)
	panel.add_child(metrics)
	var time: int = cards[selected]["time_ms"]
	_metric(metrics, "Best time", Courses.time_label(time) if time > 0 else "—", PAPER)
	_metric(metrics, "Silver", Courses.time_label(ReverseRelay.target_time(selected, Courses.Medal.SILVER)), CYAN)
	_metric(metrics, "Gold", Courses.time_label(ReverseRelay.target_time(selected, Courses.Medal.GOLD)), GOLD)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	panel.add_child(actions)
	var back := _arcade_button("Back to Events", 49, false, PAPER)
	back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back.pressed.connect(reverse_closed.emit)
	actions.add_child(back)
	var start := _arcade_button("Start reverse run", 49, true, CIRCUIT_LILAC)
	start.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start.pressed.connect(reverse_started.emit)
	actions.add_child(start)

func show_reverse_result(level: int, completed: bool, summary: String, elapsed_ms: int, packages: int,
		card: Dictionary, personal_best: bool, credits: int) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(315.0)
	panel.add_child(_label("REVERSE RELAY  ·  %s" % Courses.LEVELS[level]["name"], 16, CIRCUIT_LILAC))
	var grade := ReverseRelay.medal_for_time(level, elapsed_ms) if completed else Courses.Medal.NONE
	var heading := _label("%s FINISH" % Courses.MEDALS[grade].to_upper() if completed else "RUN ENDED", 36,
		GOLD if grade == Courses.Medal.GOLD else CIRCUIT_LILAC)
	heading.add_theme_font_override("font", ARCADE_FONT)
	panel.add_child(heading)
	if personal_best:
		panel.add_child(_label("New reverse course record", 16, CYAN))
	elif not summary.is_empty():
		panel.add_child(_label(summary, 16, MUTED))
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 7)
	panel.add_child(stats)
	_metric(stats, "Finish time" if completed else "Run time", Courses.time_label(elapsed_ms), PAPER)
	_metric(stats, "Best time", Courses.time_label(card["time_ms"]) if card["time_ms"] > 0 else "—", CYAN)
	_metric(stats, "Packages", str(packages), CIRCUIT_LILAC)
	if credits > 0:
		panel.add_child(_label("+%d medal credits earned" % credits, 16, GOLD))
	var retry := _arcade_button("Run again", 49, true, CIRCUIT_LILAC)
	retry.pressed.connect(retry_pressed.emit)
	panel.add_child(retry)
	var back := _arcade_button("Reverse courses", 43, false, PAPER)
	back.pressed.connect(reverse_pressed.emit)
	panel.add_child(back)

func show_workshop(rows: Array[String], brush: String, can_undo: bool) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(607.0)
	var title := _label("ROUTE WORKSHOP", 34, RUSH_CYAN)
	title.add_theme_font_override("font", ARCADE_FONT)
	panel.add_child(title)
	panel.add_child(_label("Pick a tile, then tap a lane to place it.", 16, MUTED))
	var palette := GridContainer.new()
	palette.columns = 4
	palette.add_theme_constant_override("h_separation", 5)
	palette.add_theme_constant_override("v_separation", 5)
	panel.add_child(palette)
	var tools := ButtonGroup.new()
	for tile in Workshop.TILES:
		var tool := _workshop_tile_button(39)
		_style_workshop_tile(tool, tile)
		tool.toggle_mode = true
		tool.button_group = tools
		tool.button_pressed = tile == brush
		tool.pressed.connect(func() -> void: workshop_tool_selected.emit(tile))
		palette.add_child(tool)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.y = 248
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.scroll_deadzone = 12
	panel.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = Workshop.LANES + 1
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 5)
	grid.add_theme_constant_override("v_separation", 4)
	scroll.add_child(grid)
	for label_text in ["", "LEFT", "CENTER", "RIGHT"]:
		var label := _label(label_text, 13, CYAN)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		grid.add_child(label)
	for row in rows.size():
		var distance := _label("%d m" % int(Courses.row_distance(row)), 14, MUTED)
		distance.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		distance.custom_minimum_size.x = 54
		grid.add_child(distance)
		for lane in Workshop.LANES:
			var cell := _workshop_tile_button(40)
			_style_workshop_tile(cell, rows[row][lane])
			cell.pressed.connect(func() -> void: workshop_cell_pressed.emit(row, lane))
			_workshop_cells.append(cell)
			grid.add_child(cell)
	var paging := HBoxContainer.new()
	paging.add_theme_constant_override("separation", 6)
	panel.add_child(paging)
	var earlier := _button("Earlier rows", false, 37)
	var later := _button("Later rows", false, 37)
	for button in [earlier, later]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 15)
		paging.add_child(button)
	earlier.pressed.connect(func() -> void: scroll.scroll_vertical -= int(scroll.size.y) - 28)
	later.pressed.connect(func() -> void: scroll.scroll_vertical += int(scroll.size.y) - 28)
	var bar := scroll.get_v_scroll_bar()
	var update_paging := func() -> void:
		earlier.disabled = bar.value <= bar.min_value
		later.disabled = bar.value >= bar.max_value - bar.page
	bar.value_changed.connect(func(_value: float) -> void: update_paging.call())
	bar.changed.connect(update_paging)
	update_paging.call_deferred()
	_workshop_notice = _label("Draft saves on this device.", 15, MUTED)
	_workshop_notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(_workshop_notice)
	var utilities := HBoxContainer.new()
	utilities.add_theme_constant_override("separation", 6)
	panel.add_child(utilities)
	_workshop_undo = _arcade_button("Undo", 43, false, PAPER)
	_workshop_undo.disabled = not can_undo
	var copy := _arcade_button("Copy code", 43, false, PAPER)
	var paste := _arcade_button("Paste code", 43, false, PAPER)
	for button in [_workshop_undo, copy, paste]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 16)
		utilities.add_child(button)
	_workshop_undo.pressed.connect(func() -> void: workshop_undo_pressed.emit())
	copy.pressed.connect(func() -> void: workshop_copy_pressed.emit())
	paste.pressed.connect(func() -> void: workshop_paste_pressed.emit())
	var play := _arcade_button("Playtest  ·  %d m" % int(Workshop.FINISH), 49, true, MINT)
	play.pressed.connect(func() -> void: workshop_play_pressed.emit())
	panel.add_child(play)
	var back := _arcade_button("Back to Events", 43, false, PAPER)
	back.pressed.connect(func() -> void: workshop_closed.emit())
	var navigation := HBoxContainer.new()
	navigation.add_theme_constant_override("separation", 6)
	panel.add_child(navigation)
	var library := _arcade_button("Route Library", 43, false, RUSH_CYAN)
	library.pressed.connect(func() -> void: workshop_library_pressed.emit())
	for button in [library, back]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		navigation.add_child(button)

func _workshop_tile_button(height: float) -> Button:
	var button := _button("", false, height)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_override("font", DISPLAY_FONT)
	button.add_theme_font_size_override("font_size", 14)
	return button

func _style_workshop_tile(button: Button, tile: String) -> void:
	var tile_style: Array = WORKSHOP_TILES[tile]
	var accent: Color = tile_style[1]
	button.text = tile_style[0]
	button.add_theme_color_override("font_color", accent)
	button.add_theme_color_override("font_pressed_color", DARK)
	button.add_theme_stylebox_override("normal", _style(SURFACE.lerp(accent, 0.08), Color(accent, 0.28), 1, 5))
	button.add_theme_stylebox_override("hover", _style(SURFACE.lerp(accent, 0.20), accent, 1, 5))
	button.add_theme_stylebox_override("pressed", _style(accent, accent, 1, 5))

func update_workshop_cell(row: int, lane: int, tile: String) -> void:
	_style_workshop_tile(_workshop_cells[row * Workshop.LANES + lane], tile)

func update_workshop_notice(message: String, can_undo: bool, invalid: bool = false) -> void:
	_workshop_notice.text = message
	_workshop_notice.add_theme_color_override("font_color", GOLD if invalid else CYAN)
	_workshop_undo.disabled = not can_undo

func show_workshop_library(courses: Array[Dictionary]) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(265.0 if courses.is_empty() else 486.0)
	var title := _label("ROUTE LIBRARY", 36, RUSH_CYAN)
	title.add_theme_font_override("font", ARCADE_FONT)
	panel.add_child(title)
	if courses.is_empty():
		panel.add_child(_label("Save your current draft to start a collection.", 16, MUTED))
	else:
		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size.y = minf(275.0, courses.size() * 53.0)
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		panel.add_child(scroll)
		var list := VBoxContainer.new()
		list.add_theme_constant_override("separation", 6)
		list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.add_child(list)
		for course in courses:
			var code: String = course["code"]
			var route := _arcade_button(course["name"], 48, false, CYAN, false, "flag")
			route.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			route.pressed.connect(func() -> void: workshop_course_pressed.emit(code))
			list.add_child(route)
	var save := _arcade_button("Save current draft", 49, true, MINT)
	save.pressed.connect(func() -> void: workshop_save_pressed.emit())
	panel.add_child(save)
	var back := _arcade_button("Back to Workshop", 43, false, PAPER)
	back.pressed.connect(func() -> void: workshop_pressed.emit())
	panel.add_child(back)

func show_workshop_course_name(initial_name: String, renaming: bool) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(315.0)
	var title := _label("RENAME COURSE" if renaming else "SAVE COURSE", 34, RUSH_CYAN)
	title.add_theme_font_override("font", ARCADE_FONT)
	panel.add_child(title)
	var entry := LineEdit.new()
	entry.text = initial_name
	entry.placeholder_text = "Course name"
	entry.select_all_on_focus = true
	entry.max_length = Workshop.NAME_LIMIT
	entry.custom_minimum_size.y = 50
	entry.add_theme_font_override("font", DISPLAY_FONT)
	entry.add_theme_font_size_override("font_size", 23)
	entry.add_theme_color_override("font_color", PAPER)
	entry.add_theme_stylebox_override("normal", _style(SURFACE, EDGE, 1, 5, 10))
	entry.add_theme_stylebox_override("focus", _style(SURFACE, CYAN, 1, 5, 10))
	panel.add_child(entry)
	if initial_name.is_empty():
		panel.add_child(_label("Leave the name blank to use the next course number.", 15, MUTED))
	var save := _arcade_button("Save name" if renaming else "Save course", 49, true, MINT)
	save.pressed.connect(func() -> void: workshop_save_confirmed.emit(entry.text))
	entry.text_submitted.connect(func(value: String) -> void: workshop_save_confirmed.emit(value))
	panel.add_child(save)
	var back := _arcade_button("Back", 43, false, PAPER)
	back.pressed.connect(func() -> void: workshop_save_closed.emit())
	panel.add_child(back)

func show_workshop_course(course: Dictionary, record: Dictionary) -> void:
	_reset()
	_scrim()
	var scores: Array = record["scores"]
	var panel := _bottom_panel(315.0 + scores.size() * 44.0)
	var title := _label(course["name"], 33, RUSH_CYAN)
	title.add_theme_font_override("font", ARCADE_FONT)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(title)
	panel.add_child(_label("%d m course  ·  Farthest %d m" % [int(Workshop.FINISH), record["distance"]], 17, CYAN))
	if scores.is_empty():
		panel.add_child(_label("Finish a race to post a score.", 16, MUTED))
	for index in scores.size():
		_circuit_row(panel, "%d.   %d pts" % [index + 1, scores[index]["score"]],
			Courses.time_label(scores[index]["time_ms"]))
	var race := _arcade_button("Race course", 49, true, MINT)
	race.pressed.connect(func() -> void: workshop_course_race_pressed.emit())
	panel.add_child(race)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 6)
	panel.add_child(actions)
	var edit := _arcade_button("Edit route", 43, false, PAPER)
	var copy := _arcade_button("Copy code", 43, false, PAPER)
	var rename := _arcade_button("Rename", 43, false, PAPER)
	for button in [edit, copy, rename]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 16)
		actions.add_child(button)
	edit.pressed.connect(func() -> void: workshop_course_edit_pressed.emit())
	copy.pressed.connect(func() -> void:
		DisplayServer.clipboard_set(course["code"])
		copy.text = "Copied")
	rename.pressed.connect(func() -> void: workshop_rename_pressed.emit())
	var back := _arcade_button("Route Library", 43, false, PAPER)
	back.pressed.connect(func() -> void: workshop_library_pressed.emit())
	panel.add_child(back)

func show_workshop_result(completed: bool, summary: String, distance: int, score: int, elapsed_ms: int,
		course: Dictionary = {}, personal_best: bool = false) -> void:
	_reset()
	_scrim()
	var raced := not course.is_empty()
	var panel := _bottom_panel(315.0 if raced else 286.0)
	var heading := "PLAYTEST CLEARED" if completed else "PLAYTEST ENDED"
	if raced:
		heading = "COURSE CLEARED" if completed else "RACE ENDED"
	var title := _label(heading, 33, MINT if completed else PAPER)
	title.add_theme_font_override("font", ARCADE_FONT)
	panel.add_child(title)
	if raced:
		var caption := _label(course["name"] + ("  ·  Personal best" if personal_best else ""), 17, CYAN)
		caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		panel.add_child(caption)
	panel.add_child(_label(summary, 16, MUTED))
	var metrics := HBoxContainer.new()
	metrics.add_theme_constant_override("separation", 6)
	panel.add_child(metrics)
	_metric(metrics, "Distance", "%d m" % distance, PAPER)
	_metric(metrics, "Time", Courses.time_label(elapsed_ms), CYAN)
	_metric(metrics, "Score", str(score), MINT)
	var again := "Race again" if raced else "Playtest again"
	var retry := _arcade_button(again, 49 if raced else 44, raced, MINT if raced else PAPER)
	retry.pressed.connect(func() -> void: retry_pressed.emit())
	if raced:
		panel.add_child(retry)
		var records := _arcade_button("Course records", 44, false, PAPER)
		records.pressed.connect(func() -> void: workshop_course_pressed.emit(course["code"]))
		panel.add_child(records)
	else:
		var edit := _arcade_button("Edit route", 49, true, MINT)
		edit.pressed.connect(func() -> void: workshop_pressed.emit())
		panel.add_child(edit)
		panel.add_child(retry)

func show_seed_sprint(initial: String, history: Array[Dictionary], ghost_time_for: Callable) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(428.0)
	var head := _label("SEED SPRINT", 39, MINT)
	head.add_theme_font_override("font", ARCADE_FONT)
	panel.add_child(head)
	var description := _label("540 m, one life, and an Impact Shield. Jump for lime packages to get a speed boost.",
		16, MUTED)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(description)
	var code_entry := LineEdit.new()
	code_entry.text = initial
	code_entry.placeholder_text = "Route code"
	code_entry.max_length = 24
	code_entry.select_all_on_focus = true
	code_entry.custom_minimum_size.y = 49
	code_entry.alignment = HORIZONTAL_ALIGNMENT_CENTER
	code_entry.add_theme_font_override("font", DISPLAY_FONT)
	code_entry.add_theme_font_size_override("font_size", 27)
	code_entry.add_theme_color_override("font_color", PAPER)
	code_entry.add_theme_stylebox_override("normal", _style(Color("#141d35"), EDGE, 1, 4, 9))
	code_entry.add_theme_stylebox_override("focus", _style(Color("#222d47"), CYAN, 1, 4, 9))
	panel.add_child(code_entry)
	var notice := _label("", 14, MUTED)
	panel.add_child(notice)
	var helpers := HBoxContainer.new()
	helpers.add_theme_constant_override("separation", 7)
	panel.add_child(helpers)
	var generate := _arcade_button("New code", 44, false, PAPER)
	var copy := _arcade_button("Copy", 44, false, PAPER)
	var paste := _arcade_button("Paste", 44, false, PAPER)
	var records := _arcade_button("Records", 44, false, PAPER)
	for button in [generate, copy, paste, records]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 16)
		helpers.add_child(button)
	var ghost_status := _label("", 15, CYAN)
	ghost_status.custom_minimum_size.y = 18.0
	panel.add_child(ghost_status)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 7)
	panel.add_child(actions)
	var start := _arcade_button("Start sprint", 49, true, MINT)
	var race := _arcade_button("Race ghost", 49, true, CYAN)
	for button in [start, race]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		actions.add_child(button)
	var refresh := func(value: String) -> void:
		var code := SeedSprint.normalize(value)
		var valid := not code.is_empty()
		start.disabled = not valid
		copy.disabled = not valid
		records.disabled = not valid
		notice.text = "Type or paste a code to switch routes." if valid else "Enter a valid six-character route code."
		notice.add_theme_color_override("font_color", MUTED if valid else GOLD)
		var time: int = ghost_time_for.call(code) if valid else 0
		race.visible = time > 0
		ghost_status.text = "Fastest ghost  ·  %s" % Courses.time_label(time) if time > 0 else (
			"Finish this route to unlock its ghost." if valid else "")
	code_entry.text_changed.connect(refresh)
	refresh.call(initial)
	var play := func() -> void:
		var code := SeedSprint.normalize(code_entry.text)
		if not code.is_empty():
			seed_started.emit(code)
	start.pressed.connect(play)
	race.pressed.connect(func() -> void: seed_ghost_pressed.emit(SeedSprint.normalize(code_entry.text)))
	code_entry.text_submitted.connect(func(_value: String) -> void: play.call())
	generate.pressed.connect(func() -> void:
		code_entry.text = SeedSprint.new_code()
		refresh.call(code_entry.text))
	copy.pressed.connect(func() -> void:
		var code := SeedSprint.normalize(code_entry.text)
		if not code.is_empty():
			DisplayServer.clipboard_set(code)
			notice.text = "Copied %s" % code
			notice.add_theme_color_override("font_color", MINT))
	paste.pressed.connect(func() -> void:
		var code := SeedSprint.normalize(DisplayServer.clipboard_get())
		if code.is_empty():
			notice.text = "Clipboard has no valid route code."
			notice.add_theme_color_override("font_color", GOLD)
			return
		code_entry.text = code
		refresh.call(code))
	records.pressed.connect(func() -> void: seed_records_pressed.emit(SeedSprint.normalize(code_entry.text)))
	if not history.is_empty():
		panel.add_child(_label("Recent routes", 18))
		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size.y = minf(131.0, history.size() * 44.0)
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		panel.add_child(scroll)
		var recents := VBoxContainer.new()
		recents.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.add_child(recents)
		for entry in history:
			var code: String = entry["code"]
			var scores: Array = entry["scores"]
			var detail := "%d / %d m" % [entry["distance"], int(SeedSprint.FINISH)]
			if not scores.is_empty():
				detail = "%d pts" % scores[0]["score"]
			var use := _arcade_button("%s   ·   %s" % [code, detail], 40, false, CYAN)
			use.add_theme_font_size_override("font_size", 16)
			use.pressed.connect(func() -> void:
				code_entry.text = code
				refresh.call(code))
			recents.add_child(use)
	var back := _arcade_button("Back to Events", 43, false, PAPER)
	back.pressed.connect(func() -> void: seed_closed.emit())
	panel.add_child(back)

func show_seed_records(record: Dictionary, ghost_time: int) -> void:
	_reset()
	_scrim()
	var code: String = record["code"]
	var scores: Array = record["scores"]
	var panel := _bottom_panel(166.0 + scores.size() * 44.0)
	panel.add_child(_label("SEED RECORDS", 32, MINT))
	panel.add_child(_label("%s  ·  Best distance %d m" % [code, record["distance"]], 18, CYAN))
	if ghost_time > 0:
		panel.add_child(_label("Fastest ghost  ·  %s" % Courses.time_label(ghost_time), 16, CYAN))
	if scores.is_empty():
		panel.add_child(_label("Finish the route to post a score.", 17, MUTED))
	for index in scores.size():
		var entry: Dictionary = scores[index]
		_circuit_row(panel, "%d.   %d pts" % [index + 1, entry["score"]], Courses.time_label(entry["time_ms"]))
	var back := _arcade_button("Back", 43, false, PAPER)
	back.pressed.connect(func() -> void: seed_records_closed.emit())
	panel.add_child(back)

func show_seed_result(code: String, score: int, distance: int, elapsed_ms: int, cleared: bool,
		is_record: bool, summary: String, career: String, credits: int,
		ghost_time: int, new_ghost: bool, rival_time: int) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(350.0)
	var heading := _label("SPRINT CLEARED" if cleared else "SPRINT ENDED", 35, MINT if cleared else PAPER)
	heading.add_theme_font_override("font", ARCADE_FONT)
	panel.add_child(heading)
	panel.add_child(_label("Route %s%s" % [code, "  ·  New record" if is_record else ""], 18, CYAN))
	panel.add_child(_label(summary, 16, MUTED))
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 7)
	panel.add_child(stats)
	_metric(stats, "Score", str(score), MINT)
	_metric(stats, "Distance", "%d m" % distance, PAPER)
	_metric(stats, "Time", Courses.time_label(elapsed_ms), CYAN)
	if new_ghost:
		panel.add_child(_label("Fastest ghost saved  ·  %s" % Courses.time_label(ghost_time), 17, CYAN))
	if cleared and rival_time > 0:
		var gap := elapsed_ms - rival_time
		var outcome := "Tied with your ghost"
		if absi(gap) >= 5:
			outcome = ("Beat your ghost by %s" if gap < 0 else "Ghost won by %s") % Courses.time_label(absi(gap))
		panel.add_child(_label(outcome, 17, MINT if gap < 0 else CYAN))
	if not career.is_empty():
		panel.add_child(_label(career, 16, CYAN))
	if credits > 0:
		panel.add_child(_label("+%d credits earned this run" % credits, 16, GOLD))
	var retry := _arcade_button("Retry ghost race" if rival_time > 0 else "Retry same route", 49, true, MINT)
	retry.pressed.connect(func() -> void: retry_pressed.emit())
	panel.add_child(retry)
	if ghost_time > 0 and rival_time == 0:
		var race := _arcade_button("Race ghost", 44, false, CYAN)
		race.pressed.connect(func() -> void: seed_ghost_pressed.emit(code))
		panel.add_child(race)
	var options := HBoxContainer.new()
	options.add_theme_constant_override("separation", 7)
	panel.add_child(options)
	var records := _arcade_button("Records", 43, false, PAPER)
	var copy := _arcade_button("Copy code", 43, false, PAPER)
	for button in [records, copy]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		options.add_child(button)
	records.pressed.connect(func() -> void: seed_records_pressed.emit(code))
	copy.pressed.connect(func() -> void:
		DisplayServer.clipboard_set(code)
		copy.text = "Copied")
	var routes := _arcade_button("Choose another route", 43, false, PAPER)
	routes.pressed.connect(func() -> void: seed_pressed.emit())
	panel.add_child(routes)

func show_rush_records(scores: Array[Dictionary], distance: int, chain: int) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(194.0 + scores.size() * 39.0)
	panel.add_child(_label("Rush records", 31))
	panel.add_child(_label("Farthest %d m  ·  Longest chain %d" % [distance, chain], 17, RUSH_CYAN))
	if scores.is_empty():
		panel.add_child(_label("Finish a Rush Run to post your first score.", 16, MUTED))
	for index in scores.size():
		var entry := scores[index]
		var row := _label("%d.   %d pts     %d m     Chain %d" % [
			index + 1, entry["score"], entry["distance"], entry["chain"],
		], 17, GOLD if index == 0 else PAPER)
		row.custom_minimum_size.y = 32.0
		row.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		panel.add_child(row)
	var back := _button("Back", true, 48)
	back.pressed.connect(func() -> void: rush_records_closed.emit())
	panel.add_child(back)

func show_rush_result(summary: String, score: int, distance: int, gates: int, stunts: int,
		chain: int, credits_earned: int, is_record: bool, career_summary: String = "") -> void:
	_reset()
	_scrim()
	var height := 379.0 if credits_earned > 0 else 352.0
	if not career_summary.is_empty():
		height += 27.0
	var panel := _bottom_panel(height)
	panel.add_child(_label("Rush scorecard", 31))
	panel.add_child(_label(summary, 17, MUTED))
	panel.add_child(_label("%d points%s" % [score, "  ·  New best" if is_record else ""], 21, RUSH_CYAN))
	panel.add_child(_label("Distance %d m  ·  Gates %d" % [distance, gates], 16))
	panel.add_child(_label("Stunts %d  ·  Longest chain %d" % [stunts, chain], 16))
	if not career_summary.is_empty():
		panel.add_child(_label(career_summary, 16, CYAN))
	if credits_earned > 0:
		panel.add_child(_label("+%d credits earned this run" % credits_earned, 16, GOLD))
	var retry := _button("Run again", true, 49)
	retry.pressed.connect(func() -> void: retry_pressed.emit())
	panel.add_child(retry)
	var records := _button("Rush records", false, 42)
	records.pressed.connect(func() -> void: rush_records_pressed.emit())
	panel.add_child(records)
	var back := _button("Courses", false, 41)
	back.pressed.connect(func() -> void: menu_pressed.emit())
	panel.add_child(back)

func show_circuit(week: int, available: bool, best: Dictionary) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(472.0)
	panel.add_child(_label("Week of %s  ·  UTC" % Daily.date_label(week), 15, CIRCUIT_LILAC))
	panel.add_child(_label("Weekly Circuit", 32))
	var rules := _label("Run one City, one Expert, and one Master course with one life for the whole circuit.", 17, MUTED)
	rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(rules)
	for level in Circuit.lineup(week):
		_circuit_row(panel, Courses.LEVELS[level]["name"], Courses.PAGES[Courses.page(level)])
	panel.add_child(_label("Silver %d  ·  Gold %d" % [Circuit.target(week, "silver"), Circuit.target(week, "gold")], 16, GOLD))
	if best.is_empty():
		panel.add_child(_label("First finish this week earns %d credits" % Circuit.FIRST_FINISH_REWARD, 16, MINT))
	else:
		panel.add_child(_label("Weekly best %d  ·  %s" % [best["score"], Courses.time_label(best["time_ms"])], 16, MINT))
	var start := _button("Start circuit" if available else "Finish The Takeoff to unlock", true, 49)
	start.disabled = not available
	start.pressed.connect(func() -> void: circuit_started.emit())
	panel.add_child(start)
	_circuit_actions(panel)

func show_circuit_records(week: int, previous: bool, scores: Array[Dictionary]) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(454.0 if scores.size() == Circuit.RECORDS_LIMIT else 420.0)
	panel.add_child(_label("Circuit records", 30))
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	panel.add_child(tabs)
	for tab in [false, true]:
		var button := _button("Last week" if tab else "This week", previous == tab, 43)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(func() -> void: circuit_records_tab.emit(tab))
		tabs.add_child(button)
	panel.add_child(_label("Week of %s  ·  UTC" % Daily.date_label(week), 15, CIRCUIT_LILAC))
	var names := PackedStringArray()
	for level in Circuit.lineup(week):
		names.append(Courses.LEVELS[level]["name"])
	panel.add_child(_label("  ·  ".join(names), 15, MUTED))
	if scores.is_empty():
		panel.add_child(_label("No completed circuits this week", 17, MUTED))
	for index in scores.size():
		var entry := scores[index]
		var label := "%d   %d pts" % [index + 1, entry["score"]]
		var detail := "%s  ·  %s" % [Circuit.medal(week, entry["score"]), Courses.time_label(entry["time_ms"])]
		_circuit_row(panel, label, detail, GOLD if index == 0 else MUTED)
	var back := _button("Back", false, 44)
	back.pressed.connect(func() -> void: circuit_records_closed.emit())
	panel.add_child(back)

func show_circuit_result(circuit: Circuit, summary: String, is_record: bool) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(421.0)
	var title := "Circuit ended"
	var caption := summary
	if circuit.cleared():
		title = "Circuit complete"
		caption = "%s medal%s" % [Circuit.medal(circuit.week, circuit.score), "  ·  New weekly best" if is_record else ""]
	elif circuit.can_continue():
		title = "Leg %d cleared" % circuit.legs.size()
		caption = "Next  ·  %s" % Courses.LEVELS[circuit.levels[circuit.legs.size()]]["name"]
	panel.add_child(_label(title, 32))
	panel.add_child(_label(caption, 17, CIRCUIT_LILAC))
	panel.add_child(_label("%d total points  ·  %s" % [circuit.score, Courses.time_label(circuit.time_ms)], 19, MINT))
	for index in circuit.levels.size():
		var detail := "Ahead"
		var color := MUTED
		if index < circuit.legs.size():
			var leg := circuit.legs[index]
			detail = "%d pts  ·  %s" % [leg["score"], Courses.time_label(leg["time_ms"])]
			color = PAPER if leg["completed"] else TIMER_WARNING
		_circuit_row(panel, Courses.LEVELS[circuit.levels[index]]["name"], detail, color)
	var rewards := "+%d XP" % circuit.xp
	if circuit.credits > 0:
		rewards += "  ·  +%d credits" % circuit.credits
	panel.add_child(_label(rewards, 16, GOLD))
	var forward := _button("Next leg" if circuit.can_continue() else "Run circuit again", true, 49)
	if circuit.can_continue():
		forward.pressed.connect(func() -> void: circuit_next_pressed.emit())
	else:
		forward.pressed.connect(func() -> void: retry_pressed.emit())
	panel.add_child(forward)
	_circuit_actions(panel)

func _circuit_row(panel: VBoxContainer, name: String, detail: String, accent: Color = MUTED) -> void:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _style(SURFACE, BORDER, 1, 9, 8))
	panel.add_child(card)
	_split_labels(card, name, detail, accent)

func _split_labels(panel: Container, name: String, detail: String, accent: Color,
		name_size: int = 17, name_color: Color = PAPER) -> void:
	var row := HBoxContainer.new()
	panel.add_child(row)
	var label := _label(name, name_size, name_color)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	row.add_child(_label(detail, 15, accent))

func _circuit_actions(panel: VBoxContainer) -> void:
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	panel.add_child(actions)
	var records := _button("Circuit records", false, 43)
	records.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	records.pressed.connect(func() -> void: circuit_records_pressed.emit())
	actions.add_child(records)
	var back := _button("Courses", false, 43)
	back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back.pressed.connect(func() -> void: menu_pressed.emit())
	actions.add_child(back)

func show_mastery(level: int, saved_mask: int, run: Mastery, new_mask: int, clean: bool) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(409.0 if run == null else 433.0)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	panel.add_child(header)
	var title := VBoxContainer.new()
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_child(_label("COURSE MASTERY", 15, GOLD))
	var course := _label(Courses.LEVELS[level]["name"], 30)
	course.add_theme_font_override("font", ARCADE_FONT)
	title.add_child(course)
	title.add_child(_label("%d of %d goals earned" % [Mastery.count(saved_mask), Mastery.COUNT], 15, MINT))
	header.add_child(title)
	var thumbnail := Control.new()
	thumbnail.custom_minimum_size = Vector2(112, 72)
	thumbnail.clip_contents = true
	thumbnail.add_child(_course_art(level))
	header.add_child(thumbnail)
	var note := "Finish without a revive to earn credits."
	if run != null and clean:
		note = "Last run  ·  Clean finish"
	elif run != null:
		note = "Rewards require a clean finish."
	panel.add_child(_label(note, 16, MUTED))
	var targets := Mastery.targets(level)
	var values: Array[int] = [0, 0, 0]
	if run != null:
		values = run.values()
	var lime_packages := "Collect %d lime package" if targets[1] == 1 else "Collect %d lime packages"
	var descriptions := ["Collect %d packages", lime_packages, "Clear %d rails, beams, or gaps"]
	for goal in Mastery.COUNT:
		var bit := 1 << goal
		var earned := (saved_mask & bit) != 0
		var target := targets[goal]
		var value: int = target if run == null and earned else values[goal]
		var reward := "+%d credits" % Mastery.goal_reward(level, goal)
		if (new_mask & bit) != 0:
			reward += " earned"
		elif earned:
			reward = "Earned"
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _style(SURFACE, Color(MINT, 0.45) if earned else BORDER, 1, 7, 8))
		panel.add_child(card)
		var lines := VBoxContainer.new()
		lines.add_theme_constant_override("separation", 3)
		card.add_child(lines)
		_split_labels(lines, Mastery.TITLES[goal], reward, MINT if earned else GOLD)
		_split_labels(lines, descriptions[goal] % target, "%d / %d" % [value, target], MUTED, 15, MUTED)
		var bar := _meter(MINT if earned else CYAN)
		bar.value = minf(float(value) / target, 1.0)
		lines.add_child(bar)
	if run != null:
		panel.add_child(_label("Vaults %d  ·  Slides %d  ·  Gap jumps %d" % [run.vaults, run.slides, run.gap_jumps], 15, MUTED))
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	panel.add_child(actions)
	var back := _button("Back to courses" if run == null else "Back to scorecard", false, 46)
	back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back.pressed.connect(func() -> void: mastery_closed.emit())
	actions.add_child(back)
	if run == null:
		var start := _arcade_button("Start run", 46, true, MINT)
		start.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		start.pressed.connect(func() -> void: start_pressed.emit())
		actions.add_child(start)

func show_ghost(level: int, time: int) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(300.0 if time > 0 else 268.0)
	panel.add_child(_label(Courses.LEVELS[level]["name"], 16, CYAN))
	panel.add_child(_label("Ghost Race", 32))
	var rules := "Finish this course without reviving to record a ghost."
	if time > 0:
		rules = "Chase your fastest recorded clean run. The ghost follows its original route."
	var details := _label(rules, 17, MUTED)
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(details)
	if time > 0:
		panel.add_child(_label("Ghost time  " + Courses.time_label(time), 19, CYAN))
	var play := _button("Race ghost" if time > 0 else "Start a run", true, 50)
	if time > 0:
		play.pressed.connect(func() -> void: ghost_started.emit())
	else:
		play.pressed.connect(func() -> void: start_pressed.emit())
	panel.add_child(play)
	var back := _button("Courses", false, 43)
	back.pressed.connect(func() -> void: menu_pressed.emit())
	panel.add_child(back)

func show_replay_empty(level: int) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(268.0)
	panel.add_child(_label(Courses.LEVELS[level]["name"], 16, CYAN))
	panel.add_child(_label("Replay Theater", 32))
	var description := _label("Finish this course without reviving to save a replay.", 17, MUTED)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(description)
	var start := _button("Start a run", true, 48)
	start.pressed.connect(func() -> void: start_pressed.emit())
	panel.add_child(start)
	var back := _button("Courses", false, 43)
	back.pressed.connect(func() -> void: menu_pressed.emit())
	panel.add_child(back)

func show_replay(level: int, replay: Replay) -> void:
	_reset()
	var container := PanelContainer.new()
	container.anchor_right = 1.0
	container.offset_left = 16.0
	container.offset_right = -16.0
	container.offset_top = 16.0
	container.add_theme_stylebox_override("panel", _style(Color("#111e26f2"), EDGE, 1, 14, 12))
	_content.add_child(container)
	var header := HBoxContainer.new()
	container.add_child(header)
	var title := VBoxContainer.new()
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_constant_override("separation", 0)
	header.add_child(title)
	title.add_child(_label("REPLAY THEATER", 12, CYAN))
	title.add_child(_label(Courses.LEVELS[level]["name"], 21))
	var back := _button("Courses", false, 42)
	back.custom_minimum_size.x = 84.0
	back.pressed.connect(func() -> void: menu_pressed.emit())
	header.add_child(back)

	var panel := _bottom_panel(192.0)
	var readout := HBoxContainer.new()
	panel.add_child(readout)
	_replay_time = _label("", 16, CYAN)
	_replay_time.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	readout.add_child(_replay_time)
	_replay_distance = _label("", 15, MUTED)
	readout.add_child(_replay_distance)
	_replay_slider = HSlider.new()
	_replay_slider.focus_mode = Control.FOCUS_NONE
	_replay_slider.custom_minimum_size.y = 34.0
	_replay_slider.max_value = replay.duration
	_replay_slider.step = 1.0
	_replay_slider.add_theme_stylebox_override("slider", _style(BORDER, BORDER, 0, 4, 3))
	_replay_slider.add_theme_stylebox_override("grabber_area", _style(CYAN, CYAN, 0, 4, 3))
	_replay_slider.add_theme_stylebox_override("grabber_area_highlight", _style(MINT, MINT, 0, 4, 3))
	_replay_slider.value_changed.connect(func(value: float) -> void: replay_seek.emit(value))
	_replay_slider.drag_started.connect(func() -> void: replay_scrubbing.emit(true))
	_replay_slider.drag_ended.connect(func(_changed: bool) -> void: replay_scrubbing.emit(false))
	panel.add_child(_replay_slider)
	var chapters := HBoxContainer.new()
	chapters.add_theme_constant_override("separation", 7)
	panel.add_child(chapters)
	var chapter_times := PackedInt32Array([0])
	chapter_times.append_array(replay.checkpoints)
	chapter_times.append(replay.duration)
	var labels := ["Start", "CP 1", "CP 2", "Finish"]
	for index in chapter_times.size():
		var stamp := chapter_times[index]
		var marker := _button(labels[index], false, 37)
		marker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		marker.pressed.connect(func() -> void: replay_seek.emit(stamp))
		chapters.add_child(marker)
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 8)
	panel.add_child(controls)
	_replay_play = _button("Play", true, 45)
	_replay_play.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_replay_play.pressed.connect(func() -> void: replay_toggled.emit())
	controls.add_child(_replay_play)
	_replay_rate = _button("Speed 1×", false, 45)
	_replay_rate.custom_minimum_size.x = 100.0
	_replay_rate.pressed.connect(func() -> void: replay_rate_pressed.emit())
	controls.add_child(_replay_rate)
	_replay_camera = _button("Chase", false, 45)
	_replay_camera.custom_minimum_size.x = 111.0
	_replay_camera.pressed.connect(func() -> void: replay_camera_pressed.emit())
	controls.add_child(_replay_camera)

func update_replay(replay: Replay, distance: float, finish: float) -> void:
	_replay_slider.set_value_no_signal(replay.time_ms)
	_replay_time.text = "%s / %s" % [Courses.time_label(roundi(replay.time_ms)), Courses.time_label(replay.duration)]
	_replay_distance.text = "%d / %d m" % [roundi(distance), roundi(finish)]
	_replay_play.text = "Pause" if replay.playing else ("Replay" if replay.time_ms >= replay.duration else "Play")
	_replay_rate.text = "Speed " + Replay.RATE_NAMES[replay.rate]
	_replay_camera.text = Replay.CAMERA_NAMES[replay.camera]

func show_practice(level: int, section: int, slow: bool) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(364.0)
	panel.add_child(_label(Courses.LEVELS[level]["name"], 16, CYAN))
	panel.add_child(_label("Practice", 32))
	var description := _label("Repeat any section at your chosen pace. Practice attempts are unscored.", 17, MUTED)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(description)
	var choices := {"section": section, "slow": slow}
	var ranges: Array[String] = []
	for index in Courses.PRACTICE_SECTIONS:
		ranges.append("%d  ·  %d–%d m" % [index + 1, roundi(Courses.practice_start(level, index)),
			roundi(Courses.practice_finish(level, index))])
	_settings_choice(panel, "Section", ranges, section,
		func(index: int) -> void: choices["section"] = index)
	_settings_choice(panel, "Pace", ["Full speed", "75% speed"], int(slow),
		func(index: int) -> void: choices["slow"] = index == 1)
	var play := _button("Start practice", true, 50)
	play.pressed.connect(func() -> void: practice_started.emit(choices["section"], choices["slow"]))
	panel.add_child(play)
	var back := _button("Courses", false, 43)
	back.pressed.connect(func() -> void: menu_pressed.emit())
	panel.add_child(back)

func show_practice_result(level: int, section: int, completed: bool, summary: String,
		elapsed_ms: int, attempts: int) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(305.0 if completed else 333.0)
	panel.add_child(_label("%s  ·  Section %d" % [Courses.LEVELS[level]["name"], section + 1], 16, CYAN))
	panel.add_child(_label("Section complete" if completed else "Practice ended", 30))
	if not completed:
		panel.add_child(_label(summary, 17, MUTED))
	panel.add_child(_label("Time %s  ·  Attempt %d" % [Courses.time_label(elapsed_ms), attempts], 17, MUTED))
	var retry := _button("Retry section", true, 50)
	retry.pressed.connect(func() -> void: retry_pressed.emit())
	panel.add_child(retry)
	var choose := _button("Choose section", false, 43)
	choose.pressed.connect(func() -> void: practice_pressed.emit())
	panel.add_child(choose)
	var back := _button("Courses", false, 43)
	back.pressed.connect(func() -> void: menu_pressed.emit())
	panel.add_child(back)

func show_daily(day: int, score: int) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(352.0)
	panel.add_child(_label("%s  ·  UTC" % Daily.date_label(day), 15, GOLD))
	panel.add_child(_label("Daily Sprint", 32))
	var rules := _label("Run 360 m and clear full-width rails and beams. One life per attempt.", 17, MUTED)
	rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(rules)
	panel.add_child(_label("Best finish  %d  ·  %s" % [score, Daily.medal(score)], 19, MINT))
	panel.add_child(_label("Silver  %d  ·  Gold  %d" % [Daily.SILVER_SCORE, Daily.GOLD_SCORE], 16, GOLD))
	var reward := "First finish earns %d credits" % Daily.SPRINT_REWARD
	if score > 0:
		reward = "First-finish reward earned"
	panel.add_child(_label(reward, 16, MUTED))
	var play := _button("Start sprint", true, 50)
	play.pressed.connect(func() -> void: daily_started.emit())
	panel.add_child(play)
	var back := _button("Courses", false, 43)
	back.pressed.connect(func() -> void: menu_pressed.emit())
	panel.add_child(back)

func show_missions(day: int, progress: Dictionary, credits: int) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(434.0)
	panel.add_child(_label("%s  ·  UTC" % Daily.date_label(day), 15, GOLD))
	panel.add_child(_label("Daily Missions", 32))
	panel.add_child(_label("Balance  %d credits" % credits, 17, MINT))
	for goal in Daily.goals(day):
		var target: int = goal["target"]
		var value: int = progress[goal["key"]]
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _style(SURFACE, BORDER, 1, 11, 10))
		panel.add_child(card)
		var content := VBoxContainer.new()
		card.add_child(content)
		content.add_child(_label(goal["title"], 17))
		var stats := HBoxContainer.new()
		content.add_child(stats)
		var unit := " m" if goal["key"] == "distance" else ""
		var readout := _label("%d / %d%s" % [value, target, unit], 15, MUTED)
		readout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		stats.add_child(readout)
		var reward := "Earned" if value >= target else "+%d credits" % int(goal["reward"])
		stats.add_child(_label(reward, 15, MINT if value >= target else GOLD))
		var meter := _meter()
		meter.value = float(value) / target
		content.add_child(meter)
	var back := _button("Courses", true, 46)
	back.pressed.connect(func() -> void: menu_pressed.emit())
	panel.add_child(back)

func show_career(xp: int, badges: Array[Dictionary], show_badges: bool) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(622.0 if show_badges else 588.0)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	panel.add_child(header)
	var title := _label("Career", 32)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	for tab in [false, true]:
		var button := _button("Badges" if tab else "Ranks", show_badges == tab, 40)
		button.custom_minimum_size.x = 78.0
		button.pressed.connect(func() -> void: career_tab_selected.emit(tab))
		header.add_child(button)
	var rank := Career.rank(xp)
	var info: Dictionary = Career.RANKS[rank]
	panel.add_child(_label("Rank %d  ·  %s" % [rank + 1, info["name"]], 24, MINT))
	var meter := _meter(CYAN)
	if rank + 1 < Career.RANKS.size():
		var next: Dictionary = Career.RANKS[rank + 1]
		panel.add_child(_label("%d / %d XP  ·  %s next" % [xp, next["xp"], next["name"]], 16, MUTED))
		meter.value = float(xp - info["xp"]) / (next["xp"] - info["xp"])
	else:
		panel.add_child(_label("%d XP  ·  Top rank" % xp, 16, MUTED))
		meter.value = 1.0
	panel.add_child(meter)
	if show_badges:
		var earned := 0
		for badge in badges:
			earned += int(badge["value"] >= badge["goal"])
		panel.add_child(_label("%d / %d badges earned" % [earned, badges.size()], 16, GOLD))
		for badge in badges:
			_career_badge(panel, badge)
	else:
		panel.add_child(_label("Earn XP from distance, packages, and finishes.", 15, MUTED))
		for index in Career.RANKS.size():
			var tier: Dictionary = Career.RANKS[index]
			var row := PanelContainer.new()
			row.custom_minimum_size.y = 36.0
			row.add_theme_stylebox_override("panel", _style(SURFACE, MINT if index == rank else BORDER, 1, 8, 7))
			panel.add_child(row)
			var labels := HBoxContainer.new()
			row.add_child(labels)
			var name := _label("%d  %s" % [index + 1, tier["name"]], 16, MINT if index == rank else PAPER)
			name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			labels.add_child(name)
			var requirement := "%d XP  ·  +%d credits" % [tier["xp"], tier["credits"]]
			if index <= rank:
				requirement = "Current" if index == rank else "Reached"
			labels.add_child(_label(requirement, 14, MUTED if index <= rank else GOLD))
	var back := _button("Courses", true, 45)
	back.pressed.connect(func() -> void: menu_pressed.emit())
	panel.add_child(back)

func _career_badge(panel: VBoxContainer, badge: Dictionary) -> void:
	var value := clampi(int(badge["value"]), 0, int(badge["goal"]))
	var earned: bool = value == badge["goal"]
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _style(SURFACE, GOLD if earned else BORDER, 1, 8, 7))
	panel.add_child(card)
	var row := HBoxContainer.new()
	card.add_child(row)
	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.add_theme_constant_override("separation", 1)
	row.add_child(details)
	details.add_child(_label(badge["name"], 16))
	details.add_child(_label(badge["description"], 14, MUTED))
	row.add_child(_label("Earned" if earned else "%d / %d" % [value, badge["goal"]], 15, GOLD if earned else MUTED))

func show_settings(options: Dictionary) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(445.0)
	panel.add_child(_label("Settings", 30))

	var sound := _label("Sound effects  %d%%" % int(options["volume"]), 18)
	panel.add_child(sound)
	var volume := HSlider.new()
	volume.max_value = 100.0
	volume.value = options["volume"]
	volume.custom_minimum_size.y = 30.0
	var track := _style(BORDER, BORDER, 0, 4, 0)
	track.content_margin_top = 3.0
	track.content_margin_bottom = 3.0
	var filled := track.duplicate() as StyleBoxFlat
	filled.bg_color = MINT
	volume.add_theme_stylebox_override("slider", track)
	volume.add_theme_stylebox_override("grabber_area", filled)
	volume.add_theme_stylebox_override("grabber_area_highlight", filled)
	volume.value_changed.connect(func(value: float) -> void:
		sound.text = "Sound effects  %d%%" % int(value)
		setting_changed.emit("volume", int(value)))
	panel.add_child(volume)

	_settings_choice(panel, "Swipe sensitivity", ["Low", "Normal", "High"], options["swipe"],
		func(index: int) -> void: setting_changed.emit("swipe", index))
	_settings_choice(panel, "Frame limit", ["Display default", "30 FPS", "60 FPS", "120 FPS"],
		Records.FRAME_LIMITS.find(options["frame_limit"]),
		func(index: int) -> void: setting_changed.emit("frame_limit", Records.FRAME_LIMITS[index]))
	_settings_choice(panel, "Scenery detail", ["Full", "Low"], int(options["low_scenery"]),
		func(index: int) -> void: setting_changed.emit("low_scenery", index == 1))
	_settings_choice(panel, "Camera motion", ["Standard", "Reduced"], int(options["reduced_motion"]),
		func(index: int) -> void: setting_changed.emit("reduced_motion", index == 1))

	var reset := _button("Reset defaults", false, 42)
	reset.pressed.connect(func() -> void: settings_reset.emit())
	panel.add_child(reset)
	var back := _button("Back", true, 47)
	back.pressed.connect(func() -> void: settings_closed.emit())
	panel.add_child(back)

func _settings_choice(panel: VBoxContainer, title: String, labels: Array[String],
		selected: int, changed: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	panel.add_child(row)
	var label := _label(title, 18)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(label)
	var choice := OptionButton.new()
	choice.custom_minimum_size = Vector2(160.0, 40.0)
	choice.add_theme_font_override("font", TEXT_FONT)
	choice.add_theme_font_size_override("font_size", 16)
	choice.add_theme_stylebox_override("normal", _style(SURFACE, BORDER, 1, 10, 9))
	choice.add_theme_stylebox_override("hover", _style(SURFACE.lightened(0.10), MINT, 1, 10, 9))
	choice.add_theme_stylebox_override("pressed", _style(SURFACE.darkened(0.12), MINT, 1, 10, 9))
	for item in labels:
		choice.add_item(item)
	choice.select(selected)
	choice.item_selected.connect(changed)
	row.add_child(choice)

func show_runners(equipped: String) -> void:
	_reset()
	var title := _hero("Runners")
	title.position = Vector2(24.0, 22.0)
	title.add_theme_font_size_override("font_size", 46)
	_content.add_child(title)
	var panel := _bottom_panel(278.0)
	for id: String in Runners.ROSTER:
		var entry := _button("", false, 48)
		entry.disabled = id == equipped
		entry.pressed.connect(func() -> void: runner_pressed.emit(id))
		panel.add_child(entry)
		_course_label(entry, Runners.ROSTER[id]["name"], "Equipped" if id == equipped else "Select", true,
			MINT if id == equipped else MUTED)
	panel.add_child(_label(Runners.ROSTER[equipped]["detail"], 16, MUTED))
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	panel.add_child(actions)
	var outfits := _button("Outfits", false, 48)
	outfits.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	outfits.pressed.connect(func() -> void: outfits_pressed.emit())
	actions.add_child(outfits)
	var courses := _button("Courses", true, 48)
	courses.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	courses.pressed.connect(func() -> void: menu_pressed.emit())
	actions.add_child(courses)

func show_outfits(equipped: String, owns_night_shift: bool, uses_play: bool = false,
		price: String = "", status: String = "", purchase_pending: bool = false,
		credits: int = 0, owned_rewards: Array[String] = []) -> void:
	_reset()
	var title := _hero("Outfits")
	title.position = Vector2(24.0, 22.0)
	title.add_theme_font_size_override("font_size", 46)
	_content.add_child(title)
	var height := 388.0
	if uses_play:
		height += 32.0 if status.is_empty() else 58.0
	var panel := _bottom_panel(height)
	var balance := HBoxContainer.new()
	panel.add_child(balance)
	var heading := _label("Courier gear", 25)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	balance.add_child(heading)
	var credit_label := _label("%d credits" % credits, 17, GOLD)
	credit_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	balance.add_child(credit_label)
	var standard := _button("Standard gear  ·  Equipped" if equipped == Records.COURIER
		else "Equip standard gear", false, 48)
	standard.disabled = equipped == Records.COURIER
	standard.pressed.connect(func() -> void: outfit_pressed.emit(Records.COURIER))
	panel.add_child(standard)
	var night_label := "Night Shift  ·  Test purchase"
	if owns_night_shift:
		night_label = "Night Shift  ·  Equipped" if equipped == Records.NIGHT_SHIFT else "Equip Night Shift"
	elif uses_play:
		night_label = "Night Shift" if price.is_empty() else "Buy Night Shift  ·  " + price
	var night := _button(night_label, false, 48)
	night.disabled = equipped == Records.NIGHT_SHIFT
	if owns_night_shift:
		night.pressed.connect(func() -> void: outfit_pressed.emit(Records.NIGHT_SHIFT))
	elif uses_play:
		night.disabled = price.is_empty() or purchase_pending
		night.pressed.connect(func() -> void: play_purchase_pressed.emit())
	else:
		night.pressed.connect(func() -> void: test_purchase_pressed.emit())
	panel.add_child(night)
	for id: String in Records.REWARD_OUTFITS:
		var long_name: String = Records.REWARD_OUTFITS[id]["name"]
		var cost: int = Records.REWARD_OUTFITS[id]["cost"]
		var owned := id in owned_rewards
		var caption := "%s  ·  %d credits" % [long_name, cost]
		if owned:
			caption = "%s  ·  Equipped" % long_name if equipped == id else "Equip " + long_name
		var reward := _button(caption, false, 48)
		reward.disabled = equipped == id or (not owned and credits < cost)
		if owned:
			reward.pressed.connect(func() -> void: outfit_pressed.emit(id))
		else:
			reward.pressed.connect(func() -> void: reward_outfit_pressed.emit(id))
		panel.add_child(reward)
	if uses_play:
		if not status.is_empty():
			var notice := _label(status, 15, MUTED)
			notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			panel.add_child(notice)
		var restore := _button("Restore Google Play purchases", false, 44)
		restore.disabled = purchase_pending
		restore.pressed.connect(func() -> void: restore_pressed.emit())
		panel.add_child(restore)
	var seasonal := _arcade_button("Season rewards", 42, false, RUSH_CYAN)
	seasonal.pressed.connect(season_pressed.emit)
	panel.add_child(seasonal)
	var back := _button("Courses", true, 48)
	back.pressed.connect(func() -> void: menu_pressed.emit())
	panel.add_child(back)

func show_season(progress: Dictionary, equipped: String) -> void:
	_reset()
	var title := _hero("SEASON %02d" % [int(progress["id"]) + 1], RUSH_CYAN)
	title.position = Vector2(24.0, 22.0)
	title.add_theme_font_size_override("font_size", 40)
	_content.add_child(title)
	var panel := _bottom_panel(339.0)
	_split_labels(panel, "%d / %d XP" % [progress["xp"], Season.MAX_XP],
		"Ends %s UTC" % Season.ends_on(progress["id"]), RUSH_CYAN, 24)
	var bar := _meter(RUSH_CYAN)
	bar.max_value = Season.MAX_XP
	bar.value = progress["xp"]
	panel.add_child(bar)
	var guide := _label("Collect cargo, clear trails, and finish Tour Cup races to earn XP.", 16, PAPER)
	guide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(guide)
	for reward: Dictionary in Season.REWARDS:
		var id: String = reward["id"]
		var owned: bool = id in progress["gear"]
		var status := "Equip" if owned else "%d XP" % reward["xp"]
		if equipped == id:
			status = "Equipped"
		var gear := _arcade_button("", 44, false, reward["color"])
		gear.disabled = not owned or equipped == id
		gear.pressed.connect(func() -> void: outfit_pressed.emit(id))
		panel.add_child(gear)
		_course_label(gear, reward["name"], status, owned, reward["color"])
	var back := _arcade_button("Back to Locker", 42, false, PAPER)
	back.pressed.connect(season_closed.emit)
	panel.add_child(back)

func show_gadgets(equipped: String, levels: Dictionary, credits: int) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(588.0)
	var header := HBoxContainer.new()
	panel.add_child(header)
	var title := _label("GADGETS", 36)
	title.add_theme_font_override("font", ARCADE_FONT)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	header.add_child(_chip("%d credits" % credits, GOLD))
	var tip := _label("Pick up packages directly to charge your gadget in Endless Run.", 16, MUTED)
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(tip)
	for id: String in Gadgets.CATALOG:
		var info: Dictionary = Gadgets.CATALOG[id]
		var active := equipped == id
		var level: int = levels[id]
		var unlocked := level > 0
		var preview_level := maxi(1, level)
		var accent: Color = info["color"]
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _style(SURFACE, accent if active else EDGE, 1, 4, 8))
		panel.add_child(card)
		var content := VBoxContainer.new()
		content.add_theme_constant_override("separation", 4)
		card.add_child(content)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		content.add_child(row)
		row.add_child(Glyph.new(info["icon"], accent, 19.0))
		var name := _label(info["name"], 21, accent)
		name.add_theme_font_override("font", DISPLAY_FONT)
		name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name)
		row.add_child(_label("%s  ·  %d pickups" % [Gadgets.LEVEL_NAMES[preview_level - 1],
			Gadgets.charge_required(id, preview_level)], 14, MUTED))
		var detail := _label(Gadgets.description(id, preview_level), 15, PAPER)
		detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		content.add_child(detail)
		var choices := HBoxContainer.new()
		choices.add_theme_constant_override("separation", 6)
		content.add_child(choices)
		var caption := "Equipped" if active else "Equip"
		if not unlocked:
			caption = "Unlock  ·  %d credits" % info["cost"]
		var button := _arcade_button(caption, 39.0, not unlocked, accent, active)
		button.tooltip_text = info["name"]
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.disabled = active or (not unlocked and credits < info["cost"])
		button.pressed.connect(func() -> void: gadget_selected.emit(id))
		choices.add_child(button)
		var tune := _arcade_button("Tune" if unlocked else "Preview", 39.0, false, accent)
		tune.tooltip_text = "Tune " + str(info["name"])
		tune.custom_minimum_size.x = 108.0
		tune.pressed.connect(func() -> void: gadget_tuning_pressed.emit(id))
		choices.add_child(tune)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	panel.add_child(actions)
	var unequip := _arcade_button("No gadget", 43.0, false, MUTED)
	unequip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	unequip.disabled = equipped == Gadgets.NONE
	unequip.pressed.connect(func() -> void: gadget_selected.emit(Gadgets.NONE))
	actions.add_child(unequip)
	var back := _arcade_button("Back to Locker", 43.0, false, PAPER)
	back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back.pressed.connect(func() -> void: gadgets_closed.emit())
	actions.add_child(back)

func show_gadget_tuning(id: String, level: int, credits: int) -> void:
	_reset()
	_scrim()
	var info: Dictionary = Gadgets.CATALOG[id]
	var accent: Color = info["color"]
	var panel := _bottom_panel(414.0)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	panel.add_child(header)
	var label := _label("GADGET TUNING", 15, accent)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(label)
	header.add_child(_chip("%d credits" % credits, GOLD))
	var title := HBoxContainer.new()
	title.add_theme_constant_override("separation", 9)
	panel.add_child(title)
	title.add_child(Glyph.new(info["icon"], accent, 27))
	var name := _label(info["name"], 33)
	name.add_theme_font_override("font", ARCADE_FONT)
	title.add_child(name)
	for tier in range(1, Gadgets.MAX_LEVEL + 1):
		var current := tier == level
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _style(SURFACE, accent if current else EDGE, 1, 5, 8))
		panel.add_child(card)
		var lines := VBoxContainer.new()
		lines.add_theme_constant_override("separation", 3)
		card.add_child(lines)
		var grade: String = Gadgets.LEVEL_NAMES[tier - 1]
		if current:
			grade += "  ·  Current"
		_split_labels(lines, grade, "%d pickups to charge" % Gadgets.charge_required(id, tier), accent if current else MUTED)
		var effect := _label(Gadgets.description(id, tier), 15, PAPER)
		effect.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lines.add_child(effect)
	if level == Gadgets.MAX_LEVEL:
		panel.add_child(_label("Fully upgraded", 17, accent))
	else:
		var cost: int = info["cost"] if level == 0 else Gadgets.upgrade_price(id, level)
		var caption := "Unlock  ·  %d credits" % cost if level == 0 \
			else "Upgrade to %s  ·  %d credits" % [Gadgets.LEVEL_NAMES[level], cost]
		var action := _arcade_button(caption, 48, true, accent)
		action.disabled = credits < cost
		if level == 0:
			action.pressed.connect(func() -> void: gadget_selected.emit(id))
		else:
			action.pressed.connect(func() -> void: gadget_upgrade_pressed.emit(id, level))
		panel.add_child(action)
	var back := _arcade_button("Back to Gadgets", 42, false, PAPER)
	back.pressed.connect(func() -> void: gadget_tuning_closed.emit())
	panel.add_child(back)

func show_test_purchase() -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(223.0)
	panel.add_child(_label("Night Shift outfit", 28))
	panel.add_child(_label("Test purchase · No charge", 17, MUTED))
	var confirm := _button("Unlock test outfit", true, 49)
	confirm.pressed.connect(func() -> void: test_purchase_confirmed.emit())
	panel.add_child(confirm)
	var back := _button("Back to outfits", false, 44)
	back.pressed.connect(func() -> void: outfits_pressed.emit())
	panel.add_child(back)

func show_test_reward() -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(244.0)
	panel.add_child(_label("Reward preview", 29))
	panel.add_child(_label("Simulate earning one revive for this run.", 17, MUTED))
	var reward := _button("Simulate reward", true, 49)
	reward.pressed.connect(func() -> void: test_reward_confirmed.emit())
	panel.add_child(reward)
	var cancel := _button("Back to scorecard", false, 44)
	cancel.pressed.connect(func() -> void: reward_cancelled.emit())
	panel.add_child(cancel)

func show_ad_wait(test_ads: bool) -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(172.0)
	panel.add_child(_label("Loading test ad" if test_ads else "Loading ad", 29))
	var cancel := _button("Back to scorecard", false, 48)
	cancel.pressed.connect(func() -> void: reward_cancelled.emit())
	panel.add_child(cancel)

func show_run(level: int, endless: bool = false, daily_day: int = -1,
		ghost: bool = false, practice: bool = false, rush: bool = false, circuit_leg: int = 0,
		gadget: Gadgets = null, seed_code: String = "", workshop: bool = false, course_name: String = "",
		blackout: bool = false, stakes: bool = false, reverse: bool = false, phase: bool = false,
		frontier: bool = false, tour: bool = false, cup: bool = false) -> void:
	_reset()
	var container := PanelContainer.new()
	container.anchor_right = 1.0
	container.offset_left = 16.0
	container.offset_right = -16.0
	container.offset_top = 14.0
	container.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(container)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 5)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.add_child(content)
	var header := HBoxContainer.new()
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(header)
	var tag := "STAGE 01" if endless else "LEVEL %02d" % (level + 1)
	var title: String = "Endless Run" if endless else Courses.LEVELS[level]["name"]
	if blackout:
		tag = "LOW BEAM"
		title = "Blackout Run"
	elif phase:
		title = "Phase Run"
	elif frontier:
		title = "Forest Crossing"
	elif cup:
		title = "Weekly Tour Cup"
	elif tour:
		title = "World Tour"
	elif stakes:
		title = "High Stakes"
	elif reverse:
		tag = "REVERSE RELAY"
	elif not seed_code.is_empty():
		tag = "ROUTE  " + seed_code
		title = "Ghost Rival" if ghost else "Seed Sprint"
	elif workshop:
		tag = "CUSTOM COURSE" if course_name.is_empty() else "LIBRARY RACE"
		title = "Workshop Playtest" if course_name.is_empty() else course_name
	elif rush:
		tag = "GATES  0"
		title = "Rush Run"
	elif daily_day >= 0:
		tag = "%s  ·  UTC" % Daily.date_label(daily_day)
		title = "Daily Sprint"
	elif ghost:
		tag = "GHOST RACE"
	elif practice:
		tag = "PRACTICE"
	elif circuit_leg > 0:
		tag = "WEEKLY CIRCUIT  ·  LEG %d / %d" % [circuit_leg, Courses.PAGES.size()]
	var accent := RUSH_CYAN if rush else (GOLD if daily_day >= 0 or blackout or stakes else MINT)
	if circuit_leg > 0 or reverse:
		accent = CIRCUIT_LILAC
	elif phase:
		accent = CYAN
	elif frontier:
		accent = RUSH_CYAN
	elif cup:
		accent = CIRCUIT_LILAC
	elif tour:
		accent = CYAN
	elif ghost and not seed_code.is_empty():
		accent = CYAN
	header.add_theme_constant_override("separation", 5)
	var score_label := "Cargo" if stakes else ("Section" if practice else "Score")
	if reverse:
		score_label = "Time"
	_score = _metric(header, score_label, "0", accent)
	_packages = _metric(header, "Packages", "0", PAPER)
	if rush:
		_hud_timer = _metric(header, "Time left", "16.0 s", Color.WHITE)
	elif blackout:
		_charge_value = _metric(header, "Battery", "50%", GOLD)
	var pause := _arcade_button("Pause", 47.0, false, PAPER, false, "pause")
	pause.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pause.add_theme_font_size_override("font_size", 15)
	pause.pressed.connect(func() -> void: pause_pressed.emit())
	header.add_child(pause)
	var route := HBoxContainer.new()
	route.mouse_filter = Control.MOUSE_FILTER_IGNORE
	route.add_theme_constant_override("separation", 8)
	content.add_child(route)
	var caption := _hud_label(title, 16, PAPER)
	caption.add_theme_font_override("font", ARCADE_FONT)
	caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if not course_name.is_empty():
		caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	route.add_child(caption)
	_run_tag = _hud_label(tag, 12, accent)
	route.add_child(_run_tag)
	_progress = _meter(accent)
	_progress.custom_minimum_size.y = 5.0
	content.add_child(_progress)
	_route_stats = _hud_label("", 15, PAPER)
	content.add_child(_route_stats)
	if rush:
		_race_stats = _hud_label("", 15, CYAN)
		content.add_child(_race_stats)
		_chain_meter = _meter(GOLD)
		content.add_child(_chain_meter)
	elif blackout:
		_charge_meter = _meter(GOLD)
		_charge_meter.max_value = Blackout.MAX_CHARGE
		content.add_child(_charge_meter)
	elif phase or frontier or tour:
		_race_stats = _hud_label("", 15, PAPER)
		content.add_child(_race_stats)
	elif endless and not stakes:
		_powerups = _hud_label("", 15, MINT)
		content.add_child(_powerups)
		if not seed_code.is_empty():
			_race_stats = _hud_label("", 16, CYAN)
			content.add_child(_race_stats)
	elif ghost:
		_race_stats = _hud_label("", 15, CYAN)
		content.add_child(_race_stats)
	if cup:
		_cup_clock = _hud_label("", 15, PAPER)
		content.add_child(_cup_clock)

	_hint_panel = PanelContainer.new()
	_hint_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_hint_panel.offset_left = 33.0
	_hint_panel.offset_right = -33.0
	_hint_panel.offset_top = -59.0
	_hint_panel.offset_bottom = -16.0
	_hint_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_panel.add_theme_stylebox_override("panel", _style(Color("#101831ee"), EDGE, 1, 3, 8))
	_content.add_child(_hint_panel)
	_hint = _label("", 17)
	_hint.add_theme_font_override("font", ARCADE_FONT)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint_panel.add_child(_hint)
	_hint_panel.hide()
	if gadget != null:
		_show_gadget_charge(gadget)
	elif blackout:
		_beam_button = _run_action("High beam", GOLD, beam_pressed)
	elif phase:
		_phase_button = _run_action("Switch phase", CYAN, phase_switched, 198.0)

func _run_action(title: String, accent: Color, action: Signal, width: float = 174.0) -> Button:
	var button := _arcade_button(title, 47, true, accent)
	button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	button.offset_left = -16.0 - width
	button.offset_right = -16.0
	button.offset_top = -113.0
	button.offset_bottom = -66.0
	button.add_theme_font_size_override("font_size", 16)
	button.pressed.connect(action.emit)
	_content.add_child(button)
	return button

func _show_gadget_charge(gadget: Gadgets) -> void:
	var info: Dictionary = Gadgets.CATALOG[gadget.id]
	var container := PanelContainer.new()
	container.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	container.offset_left = -214.0
	container.offset_right = -17.0
	container.offset_top = -155.0
	container.offset_bottom = -66.0
	container.grow_vertical = Control.GROW_DIRECTION_BEGIN
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.add_theme_stylebox_override("panel", _style(Color("#101831ee"), EDGE, 1, 6, 7))
	_content.add_child(container)
	var content := VBoxContainer.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_theme_constant_override("separation", 4)
	container.add_child(content)
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override("separation", 6)
	content.add_child(line)
	line.add_child(Glyph.new(info["icon"], info["color"], 15.0))
	var name := _label(info["name"], 14, info["color"])
	if gadget.level > 1:
		name.text += " " + Gadgets.LEVEL_NAMES[gadget.level - 1]
	name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(name)
	_gadget_status = _label("", 13, PAPER)
	line.add_child(_gadget_status)
	_gadget_meter = _meter(info["color"])
	_gadget_meter.max_value = gadget.capacity()
	content.add_child(_gadget_meter)
	_gadget_button = _arcade_button("Charging", 44.0, true, info["color"])
	_gadget_button.disabled = true
	_gadget_button.add_theme_font_size_override("font_size", 16)
	_gadget_button.pressed.connect(func() -> void: gadget_activated.emit())
	content.add_child(_gadget_button)

func update_gadget(gadget: Gadgets, active: bool) -> void:
	_gadget_meter.value = gadget.charge
	_gadget_status.text = "%d / %d" % [gadget.charge, gadget.capacity()]
	var disabled := active or not gadget.ready()
	if _gadget_button.disabled != disabled:
		_gadget_button.disabled = disabled
		for child in _gadget_button.get_children():
			if child is ArcadePlate:
				child.queue_redraw()
	if active:
		_gadget_button.text = "Active"
	elif gadget.ready():
		_gadget_button.text = "Activate" if OS.has_feature("mobile") else "Activate [E]"
	else:
		_gadget_button.text = "Charging"

func gadget_control_at(point: Vector2) -> bool:
	return is_instance_valid(_gadget_button) and _gadget_button.is_visible_in_tree() \
		and not _gadget_button.disabled and _gadget_button.get_global_rect().has_point(point)

func beam_control_at(point: Vector2) -> bool:
	return is_instance_valid(_beam_button) and _beam_button.get_global_rect().has_point(point)

func phase_control_at(point: Vector2) -> bool:
	return is_instance_valid(_phase_button) and _phase_button.get_global_rect().has_point(point)

func update_tour(run: WorldTour, distance: float, cup: TourCup = null, elapsed_ms: int = 0) -> void:
	var stage := WorldTour.stage_at(distance)
	var biome := WorldTour.biome(stage)
	_run_tag.text = "%s  ·  STAGE %02d" % [WorldTour.BIOMES[biome].to_upper(), stage + 1]
	_run_tag.add_theme_color_override("font_color", WorldTour.INKS[biome])
	var fork := run.upcoming_fork(distance)
	_race_stats.visible = fork >= distance and fork - distance <= WorldTour.FORK_NOTICE
	if _race_stats.visible:
		var next_stage := run.upcoming_stage(distance)
		_route_stats.text = "%d m  ·  Fork in %d m" % [int(distance), ceili(fork - distance)]
		_race_stats.text = "←  %s (or center)     %s  →" % [WorldTour.trail_name(next_stage, FrontierCourse.Route.RIVERBANK),
			WorldTour.trail_name(next_stage, FrontierCourse.Route.CANOPY)]
	elif stage == run.fork_stage and distance < WorldTour.merge_distance(stage):
		_route_stats.text = "%d m  ·  %s" % [int(distance), WorldTour.trail_name(stage, run.fork_route)]
	else:
		var next_region: String = "Finish" if cup != null and biome == WorldTour.Biome.VILLAGE else WorldTour.BIOMES[WorldTour.biome(stage + 1)]
		_route_stats.text = "%d m  ·  %s in %d m" % [int(distance), next_region,
			ceili(WorldTour.stage_start(stage + 1) - distance)]
	if cup != null:
		var racing := not cup.rival.is_empty()
		var gap := elapsed_ms - Ghost.time_at_distance(cup.rival["frames"], distance) if racing else 0
		_update_race_clock(_cup_clock, elapsed_ms, racing, gap)

func update_frontier(route: FrontierCourse.Route, distance: float) -> void:
	var approaching := route == FrontierCourse.Route.APPROACH
	_run_tag.text = FrontierCourse.path_name(route).to_upper()
	_run_tag.add_theme_color_override("font_color", GOLD if route == FrontierCourse.Route.CANOPY else RUSH_CYAN)
	_race_stats.visible = approaching and distance >= FrontierCourse.NOTICE_FROM
	if _race_stats.visible:
		_route_stats.text = "Fork in %d m" % ceili(FrontierCourse.SPLIT - distance)
		_race_stats.text = "←  Riverbank (or center)     Canopy  →"
	else:
		_route_stats.text = "%d / %d m" % [int(distance), int(FrontierCourse.FINISH)]
		if distance >= FrontierCourse.MERGE:
			_route_stats.text += "  ·  Forest finish"

func update_phase(run: PhaseRun, distance: float) -> void:
	_run_tag.text = "%s PHASE" % PhaseRun.label(run.active).to_upper()
	_run_tag.add_theme_color_override("font_color", PhaseRun.ink(run.active))
	var next := run.next_gate()
	if next < 0:
		_route_stats.text = "Finish in %d m" % ceili(PhaseRun.FINISH - distance)
	else:
		var row: String = PhaseRun.GATES[next]
		var phase := "Cyan / Amber" if "C" in row and "A" in row else ("Cyan" if "C" in row else "Amber")
		_route_stats.text = "Next gate %d m  ·  %s" % [maxi(0, ceili(Courses.row_distance(next) - distance)), phase]
	_race_stats.text = "Gates %d/%d  ·  Chain %d  ·  ×%d" % [run.passed, PhaseRun.GATES.size(), run.chain, run.multiplier()]
	_phase_button.text = "Switch to %s" % PhaseRun.label(run.other_phase())
	if not OS.has_feature("mobile"):
		_phase_button.text += " [Q]"

func update_blackout(run: Blackout, distance: int) -> void:
	_run_tag.text = "HIGH BEAM" if run.high_beam else "LOW BEAM"
	_route_stats.text = "%d / %d m  ·  %d cells" % [distance, int(Blackout.FINISH), run.cells]
	_charge_value.text = "%d%%" % ceili(run.charge)
	_charge_value.modulate = TIMER_WARNING if run.charge < 20.0 else Color.WHITE
	_charge_meter.value = run.charge
	_charge_meter.modulate = TIMER_WARNING if run.charge < 20.0 else Color.WHITE
	_beam_button.text = "Low beam" if run.high_beam else "High beam"
	if not OS.has_feature("mobile"):
		_beam_button.text += " [F]"

func update_stakes(run: HighStakes, distance: float) -> void:
	_run_tag.text = "GATE %d / %d" % [run.multiplier(), HighStakes.CHECKPOINTS.size()]
	_route_stats.text = "%d m to bank  ·  ×%d" % [ceili(run.target() - distance), run.multiplier()]

func update_reverse(run: ReverseRelay, level: int, elapsed_ms: int, packages: int, progress: float, hint: String) -> void:
	_score.text = Courses.time_label(elapsed_ms)
	_packages.text = str(packages)
	_progress.value = progress
	var target := ReverseRelay.target_time(level, Courses.Medal.GOLD)
	_route_stats.text = "Momentum %d/%d  ·  +%.1f m/s  ·  Gold %s" % [run.momentum,
		ReverseRelay.MAX_MOMENTUM, run.speed_bonus(), Courses.time_label(target)]
	_set_hint(hint)

func _hud_label(value: String, font_size: int, color: Color) -> Label:
	var label := _label(value, font_size, color)
	label.add_theme_constant_override("outline_size", 4)
	label.add_theme_color_override("font_outline_color", Color("#080d21"))
	return label

func update_run(score: int, packages: int, progress: float, hint: String) -> void:
	_score.text = str(score)
	_packages.text = str(packages)
	_progress.value = progress
	_set_hint(hint)

func update_endless(stage: int, distance: int, streak: int, multiplier: int, powers: String,
		seeded: bool = false) -> void:
	if not seeded:
		_run_tag.text = "STAGE %02d" % stage
	var location := "%d / %d m" % [distance, int(SeedSprint.FINISH)] if seeded else "%d m" % distance
	_route_stats.text = "%s  ·  Streak %d  ·  ×%d" % [location, streak, multiplier]
	_powerups.text = powers
	_powerups.visible = not powers.is_empty()

func update_rush(time_left: float, gate_in: int, gates: int, chain: int, multiplier: int,
		chain_progress: float) -> void:
	_run_tag.text = "GATES  %d" % gates
	_hud_timer.text = "%.1f s" % time_left
	_hud_timer.modulate = TIMER_WARNING if time_left <= 5.0 else RUSH_CYAN
	_route_stats.text = "Gate in %d m" % gate_in
	_race_stats.text = "Stunt chain %d  ·  ×%d points" % [chain, multiplier]
	_chain_meter.visible = chain > 0
	_chain_meter.value = chain_progress

func update_daily(distance: int, streak: int, multiplier: int) -> void:
	_route_stats.text = "%d / %d m  ·  Streak %d  ·  ×%d" % [distance, int(Daily.FINISH), streak, multiplier]

func update_course(elapsed_ms: int, boost_remaining: float) -> void:
	_route_stats.text = "Time  " + Courses.time_label(elapsed_ms)
	if boost_remaining > 0.0:
		_route_stats.text += "  ·  Boost %d s" % ceili(boost_remaining)

func update_ghost(lead: float) -> void:
	var gap := roundi(absf(lead))
	if gap == 0:
		_race_stats.text = "Level with ghost"
	else:
		_race_stats.text = "You lead by %d m" % gap if lead > 0.0 else "Ghost leads by %d m" % gap

func update_seed_clock(elapsed_ms: int, racing: bool, gap_ms: int) -> void:
	_update_race_clock(_race_stats, elapsed_ms, racing, gap_ms)

func _update_race_clock(label: Label, elapsed_ms: int, racing: bool, gap_ms: int) -> void:
	label.text = Courses.time_label(elapsed_ms)
	if not racing:
		return
	if absi(gap_ms) < 5:
		label.text += "  ·  Level with ghost"
		label.modulate = CYAN
	else:
		var format := "  ·  %s ahead of ghost" if gap_ms < 0 else "  ·  %s behind ghost"
		label.text += format % Courses.time_label(absi(gap_ms))
		label.modulate = MINT if gap_ms < 0 else GOLD

func update_practice(section: int, attempt: int, slow: bool, packages: int, elapsed_ms: int,
		progress: float, hint: String) -> void:
	_score.text = "%d / %d" % [section + 1, Courses.PRACTICE_SECTIONS]
	_packages.text = str(packages)
	_route_stats.text = "%s  ·  Attempt %d  ·  %s" % [
		Courses.time_label(elapsed_ms), attempt, "75% pace" if slow else "Full pace",
	]
	_progress.value = progress
	_set_hint(hint)

func _set_hint(hint: String) -> void:
	_hint.text = hint
	_hint_panel.visible = not hint.is_empty()

func _metric(parent: HBoxContainer, caption: String, value: String, accent: Color) -> Label:
	var tile := PanelContainer.new()
	tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var frame := _style(Color("#131c34ef"), EDGE, 1, 3, 6)
	frame.border_color = Color(accent, 0.66)
	frame.border_width_left = 3
	tile.add_theme_stylebox_override("panel", frame)
	parent.add_child(tile)
	var stack := VBoxContainer.new()
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_theme_constant_override("separation", 0)
	tile.add_child(stack)
	stack.add_child(_label(caption.to_upper(), 11, MUTED))
	var number := _label(value, 27, accent)
	number.add_theme_font_override("font", ARCADE_FONT)
	stack.add_child(number)
	return number

func show_pause(practice: bool = false, circuit: bool = false, workshop: bool = false, course_code: String = "") -> void:
	_reset()
	_scrim()
	var panel := _bottom_panel(291.0)
	var title := _label("RUN PAUSED", 39)
	title.add_theme_font_override("font", ARCADE_FONT)
	panel.add_child(title)
	var resume := _arcade_button("Resume run", 51, true, MINT)
	resume.pressed.connect(func() -> void: resume_pressed.emit())
	panel.add_child(resume)
	var restart := "Restart section" if practice else "Restart"
	if circuit:
		restart = "Restart circuit"
	var retry := _button(restart, false, 44)
	retry.pressed.connect(func() -> void: retry_pressed.emit())
	panel.add_child(retry)
	var options := _button("Settings", false, 44)
	options.pressed.connect(func() -> void: settings_pressed.emit())
	panel.add_child(options)
	var menu := _button("Edit route" if workshop else "Courses", false, 44)
	if not course_code.is_empty():
		menu.text = "Course details"
		menu.pressed.connect(func() -> void: workshop_course_pressed.emit(course_code))
	else:
		menu.pressed.connect(workshop_pressed.emit if workshop else menu_pressed.emit)
	panel.add_child(menu)

func show_result(completed: bool, summary: String, score: int, best: int, packages: int,
		is_record: bool, has_next: bool, can_revive: bool, uses_ads: bool = false,
		ad_status: String = "", test_ads: bool = true, distance_summary: String = "",
		daily: bool = false, credits_earned: int = 0, campaign: PackedStringArray = PackedStringArray(),
		ghost: bool = false, career_summary: String = "", animate: bool = false,
		gadget_summary: String = "", mastery_available: bool = false) -> void:
	_reset()
	_scrim()
	var height := 353.0 if has_next or can_revive else 290.0
	if not ad_status.is_empty():
		height += 31.0
	if not distance_summary.is_empty():
		height += 27.0
	if credits_earned > 0:
		height += 27.0
	if not career_summary.is_empty():
		height += 27.0
	if not gadget_summary.is_empty():
		height += 27.0
	height += campaign.size() * 27.0
	var panel := _bottom_panel(height)
	var title := "Delivery complete" if completed else "Run ended"
	if daily:
		title = "Daily scorecard"
	elif ghost:
		title = "Ghost scorecard"
	elif not distance_summary.is_empty():
		title = "Endless scorecard"
	var heading := _label(title.to_upper(), 35)
	heading.add_theme_font_override("font", ARCADE_FONT)
	panel.add_child(heading)
	panel.add_child(_label(summary, 17, MUTED))
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 8)
	panel.add_child(stats)
	var points := _metric(stats, "New best" if is_record else "Score", str(score), MINT)
	if animate and score > 0:
		points.text = "0"
		points.create_tween().tween_method(func(value: float) -> void: points.text = str(roundi(value)),
			0.0, float(score), 0.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if not is_record:
		_metric(stats, "Best finish" if daily else "Personal best", str(best), PAPER)
	_metric(stats, "Packages", str(packages), CYAN)
	if not distance_summary.is_empty():
		panel.add_child(_label(distance_summary, 16, MUTED))
	if not gadget_summary.is_empty():
		panel.add_child(_label(gadget_summary, 16, CIRCUIT_LILAC))
	for index in campaign.size():
		panel.add_child(_label(campaign[index], 17, GOLD if index == 0 else MUTED))
	if not career_summary.is_empty():
		panel.add_child(_label(career_summary, 16, CYAN))
	if credits_earned > 0:
		panel.add_child(_label("+%d credits earned this run" % credits_earned, 16, GOLD))
	if not ad_status.is_empty():
		var notice := _label(ad_status, 15, MUTED)
		notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		panel.add_child(notice)
	if has_next:
		var next := _arcade_button("Next course", 50, true, MINT)
		next.pressed.connect(func() -> void: next_pressed.emit())
		panel.add_child(next)
	if can_revive:
		var revive_label := "Try a test revive"
		if uses_ads:
			revive_label = "Watch test ad to revive" if test_ads else "Watch ad to revive"
		var revive := _arcade_button(revive_label, 49, true, MINT)
		revive.pressed.connect(func() -> void: revive_pressed.emit())
		panel.add_child(revive)
	var retry := _arcade_button("Run again" if completed else "Try again", 47,
		not (has_next or can_revive), MINT if not (has_next or can_revive) else PAPER)
	retry.pressed.connect(func() -> void: retry_pressed.emit())
	panel.add_child(retry)
	var menu := _button("Courses", false, 42)
	menu.pressed.connect(func() -> void: menu_pressed.emit())
	if mastery_available:
		var actions := HBoxContainer.new()
		actions.add_theme_constant_override("separation", 8)
		panel.add_child(actions)
		var mastery := _arcade_button("Mastery", 42, false, GOLD)
		mastery.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mastery.pressed.connect(func() -> void: mastery_pressed.emit())
		actions.add_child(mastery)
		menu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		actions.add_child(menu)
	else:
		panel.add_child(menu)

func _reset() -> void:
	if _ad_menu:
		_ad_menu = false
		_banner_slot = null
		ad_surface_changed.emit(false, Rect2i())
	_gadget_button = null
	_beam_button = null
	_phase_button = null
	_workshop_cells.clear()
	if is_instance_valid(_root):
		remove_child(_root)
		_root.queue_free()
	_root = Control.new()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	_backdrop = Control.new()
	_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_backdrop)
	_content = Control.new()
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_content)
	if OS.has_feature("android"):
		_refresh_safe_area()

func _refresh_safe_area() -> void:
	if is_instance_valid(_content):
		_fit_controls(Rect2(DisplayServer.get_display_safe_area()))
		if _ad_menu:
			_publish_ad_surface.call_deferred()

func _publish_ad_surface() -> void:
	if not _ad_menu:
		return
	var rect := Rect2i()
	if is_instance_valid(_banner_slot):
		var screen := get_viewport().get_stretch_transform() * _banner_slot.get_global_rect()
		rect = Rect2i(screen.position.round(), screen.size.round())
	ad_surface_changed.emit(true, rect)

func _fit_controls(screen_safe_area: Rect2) -> void:
	var viewport := get_viewport()
	var frame := viewport.get_visible_rect()
	var to_canvas := viewport.get_stretch_transform().affine_inverse()
	var safe := frame.intersection(to_canvas * screen_safe_area)
	if not safe.has_area():
		safe = frame
	_content.offset_left = safe.position.x
	_content.offset_top = safe.position.y
	_content.offset_right = safe.end.x - frame.end.x
	_content.offset_bottom = safe.end.y - frame.end.y

func _scrim() -> void:
	var wash := ColorRect.new()
	wash.color = Color(0.04, 0.07, 0.09, 0.54)
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop.add_child(wash)

func _bottom_panel(height: float) -> VBoxContainer:
	var container := PanelContainer.new()
	container.anchor_right = 1.0
	container.anchor_top = 1.0
	container.anchor_bottom = 1.0
	container.offset_left = 22.0
	container.offset_right = -22.0
	container.offset_bottom = -23.0
	container.offset_top = -23.0 - height
	container.grow_vertical = Control.GROW_DIRECTION_BEGIN
	container.add_theme_stylebox_override("panel", _style(Color("#10172cf7"), EDGE, 1, 5, 15))
	_content.add_child(container)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 7)
	container.add_child(content)
	return content

func _course_label(row: Button, title: String, status: String, enabled: bool, status_color: Color = MUTED) -> void:
	var labels := HBoxContainer.new()
	labels.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	labels.offset_left = 13.0
	labels.offset_right = -13.0
	labels.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(labels)
	var name := _label(title, 18, PAPER if enabled else MUTED)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	labels.add_child(name)
	var state := _label(status, 14, status_color)
	state.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	labels.add_child(state)

func _hero(value: String, color: Color = PAPER) -> Label:
	var title := _label(value, 58, color)
	title.add_theme_constant_override("outline_size", 8)
	title.add_theme_color_override("font_outline_color", Color("#2a324759"))
	return title

func _meter(color: Color = MINT) -> ProgressBar:
	var meter := ProgressBar.new()
	meter.show_percentage = false
	meter.max_value = 1.0
	meter.step = 0.0
	meter.custom_minimum_size.y = 5.0
	meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	meter.add_theme_stylebox_override("background", _style(BORDER, BORDER, 0, 4, 0))
	meter.add_theme_stylebox_override("fill", _style(color, color, 0, 4, 0))
	return meter

func _label(value: String, font_size: int, color: Color = PAPER) -> Label:
	var label := Label.new()
	label.text = value
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", DISPLAY_FONT if font_size >= 23 else TEXT_FONT)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label

func _button(value: String, primary: bool, height: float) -> Button:
	var button := Button.new()
	button.text = value
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = height
	var main := MINT if primary else SURFACE
	var text_color := DARK if primary else PAPER
	button.add_theme_font_override("font", DISPLAY_FONT if primary else TEXT_FONT)
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_disabled_color", MUTED)
	button.add_theme_color_override("font_color", text_color)
	button.add_theme_color_override("font_hover_color", text_color)
	button.add_theme_color_override("font_pressed_color", text_color)
	button.add_theme_stylebox_override("normal", _style(main, BORDER, 0 if primary else 1))
	button.add_theme_stylebox_override("hover", _style(main.lightened(0.12), MINT, 1))
	button.add_theme_stylebox_override("pressed", _style(main.darkened(0.13), MINT, 1))
	button.add_theme_stylebox_override("disabled", _style(Color("#142027"), Color("#2d4048"), 1))
	return button

func _style(fill: Color, border: Color, border_width: int, radius: int = 10,
		inset: int = 5) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	style.content_margin_left = inset
	style.content_margin_top = inset
	style.content_margin_right = inset
	style.content_margin_bottom = inset
	return style
