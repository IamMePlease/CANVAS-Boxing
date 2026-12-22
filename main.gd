extends Control
## CANVAS - Boxing Management. Portrait mobile UI, all built in code.

const SimScript := preload("res://sim.gd")
const VERSION := "4.2h" # keep synced with export_presets.cfg version/name
const DIV_SHORT := ["Minimum", "Lt Fly", "Fly", "Sup Fly", "Bantam", "Sup Bantam",
	"Feather", "Sup Feather", "Light", "Sup Light", "Welter", "Sup Welter",
	"Middle", "Sup Middle", "Lt Heavy", "Cruiser", "Bridger", "Heavy"]
const SLOT_PATHS := ["user://canvas_slot1.json", "user://canvas_slot2.json", "user://canvas_slot3.json"]
var sim: Sim
var screen: String = "title"
var in_game: bool = false
var current_slot: int = 0
var sel_div: int = 17
var sel_scope: String = "World"
var sel_region: String = "Greece & Balkans"
var sel_boxer: int = -1
var boxer_stack: Array = [] # v3.1 back navigation through record links
var ranks_page: int = 0
var recruit_query: String = ""
var recruit_div: int = -1
var fight: Dictionary = {}
var my_tactic: String = "Balanced"
var opp_tactic: String = "Balanced"
# v3.9 fight night flow: tape -> rules -> corner -> ringside -> earnings.
var fight_stage: String = "tape"
var my_plan: Dictionary = {}
var opp_plan: Dictionary = {}
var plan_save_name: String = ""
var fight_result: Dictionary = {}
var playback_t: float = 0.0
var playback_speed_idx: int = 1
var playback_paused: bool = false
var ringside_refs: Dictionary = {}
var confirm_towel: bool = false
const PLAYBACK_SPEEDS := [1, 2, 4, 8, 16]
const PLAYBACK_SECONDS := 24.0
var fight_mine_id: int = -1
var pending_new_slot: int = -1
var sel_body: String = ""
var sel_gender: String = "M"
var hist_fight: Dictionary = {}
var import_query: String = ""
var count_step: int = 99 # knockdown count reveal (99 = fully shown)
var count_timer: float = 0.0
var count_round_seen: int = -1
var pending_career_name: String = ""
var career_cfg: Dictionary = {"start_year": 2026, "bare_knuckle": false, "ref_sensitivity": "Standard", "outside_life": true, "ped_testing": "Standard", "start_level": "Regional", "roster": "Generated", "era": "2020-2026", "ratings": "CANVAS", "records_start": "Seeded", "mode": "Gym", "women": "Mixed cards", "fight_activity": "Normal"}
var sb_a: int = -1 # sandbox matchmaker corner A
var sb_b: int = -1
var sb_rounds: int = 12
var sb_belt: String = ""
var sb_venue: String = ""
var sb_weeks: int = 4
var _save_timer: float = -1.0 # debounced autosave countdown (v1.8)
# Auto-advance week (hotfix 1.8h): timer ticks weeks until toggled off
# or something important lands (offer, fight night, injury, retirement).
const AUTO_INTERVALS := [1.2, 0.6, 0.3] # seconds per week at 1x / 2x / 4x
const AUTO_LABELS := ["1x", "2x", "4x"]
var auto_on: bool = false
var auto_speed: int = 0
var auto_timer: float = 0.0
var auto_msg: String = ""
var _auto_weeks_since_save: int = 0
var auto_bar: HBoxContainer
var auto_btn: Button
var auto_speed_btn: Button
var auto_status: Label
# v3.5 boxer icons + save transfer
var icon_cache: Dictionary = {} # boxer id -> ImageTexture
var icon_failed: Dictionary = {}
var icon_http: HTTPRequest
var icon_queue: Array = []
var icon_busy: bool = false
var icon_msg: String = ""
var transfer_msg: String = ""
var pending_import: Dictionary = {}
var import_file_dialog: FileDialog

var header: Label
var content: VBoxContainer
var scroll: ScrollContainer
var nav: HBoxContainer
var nav_buttons: Dictionary = {}
var safe_margin: MarginContainer

# Finger drag scrolling (hotfix 1.3h). ScrollContainer does not drag-scroll
# over Button/Panel children (MOUSE_FILTER_STOP eats the gesture), so the
# list is scrolled manually from touch events with momentum.
var _touch_down: bool = false
var _touch_scrolling: bool = false
var _touch_blocked: bool = false
var _touch_start: Vector2 = Vector2.ZERO
var _touch_vel: float = 0.0
var _touch_last_ms: int = 0
var _momentum: float = 0.0

# v3.2 design system: dark arena, gold primary, crimson danger.
const BG := Color(0.043, 0.043, 0.063)
const PANEL := Color(0.086, 0.086, 0.118)
const PANEL2 := Color(0.118, 0.118, 0.157)
const LINE := Color(0.20, 0.20, 0.26)
const GOLD := Color(0.91, 0.71, 0.24)
const GOLD_DARK := Color(0.23, 0.18, 0.05)
const CRIMSON := Color(0.62, 0.13, 0.16)
const TXT := Color(0.94, 0.94, 0.96)
const DIM := Color(0.66, 0.68, 0.74)
const RED := Color(0.90, 0.36, 0.36)
const GREEN := Color(0.40, 0.84, 0.50)
const SPACE := 10

class RingView:
	extends Control
	var pos_a := Vector2(0.24, 0.72)
	var pos_b := Vector2(0.76, 0.28)
	var name_a := "A"
	var name_b := "B"
	var range_text := ""
	func _draw() -> void:
		var rect = Rect2(Vector2(18, 18), size - Vector2(36, 36))
		draw_rect(rect, Color(0.88, 0.86, 0.80), true)
		draw_rect(rect, Color(0.62, 0.13, 0.16), false, 5.0)
		for i in range(1, 4):
			var inset = float(i) * 9.0
			draw_rect(rect.grow(-inset), Color(0.25, 0.28, 0.38, 0.55), false, 2.0)
		draw_circle(rect.position + Vector2(10, rect.size.y - 10), 13.0, Color(0.72, 0.12, 0.14))
		draw_circle(rect.position + Vector2(rect.size.x - 10, 10), 13.0, Color(0.08, 0.25, 0.62))
		var pa = rect.position + pos_a * rect.size
		var pb = rect.position + pos_b * rect.size
		draw_line(pa, pb, Color(0.10, 0.10, 0.12, 0.20), 3.0)
		draw_circle(pa + Vector2(3, 5), 27.0, Color(0, 0, 0, 0.22))
		draw_circle(pb + Vector2(3, 5), 27.0, Color(0, 0, 0, 0.22))
		draw_circle(pa, 27.0, Color(0.78, 0.16, 0.16))
		draw_circle(pb, 27.0, Color(0.08, 0.30, 0.72))
		draw_arc(pa, 27.0, 0.0, TAU, 40, Color.WHITE, 3.0)
		draw_arc(pb, 27.0, 0.0, TAU, 40, Color.WHITE, 3.0)
		var font = get_theme_default_font()
		draw_string(font, pa + Vector2(-8, 8), name_a.left(1), HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color.WHITE)
		draw_string(font, pb + Vector2(-8, 8), name_b.left(1), HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color.WHITE)
		if range_text != "":
			draw_string(font, rect.position + Vector2(16, 34), range_text.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.18, 0.18, 0.22))

func _ready() -> void:
	sim = SimScript.new()
	icon_http = HTTPRequest.new()
	icon_http.timeout = 20.0
	add_child(icon_http)
	icon_http.request_completed.connect(_on_icon_downloaded)
	# migrate the old single save into slot 1 if present
	if FileAccess.file_exists("user://canvas_save.json") and not FileAccess.file_exists(SLOT_PATHS[0]):
		var old = FileAccess.open("user://canvas_save.json", FileAccess.READ)
		if old != null:
			var txt = old.get_as_text()
			old.close()
			var nf = FileAccess.open(SLOT_PATHS[0], FileAccess.WRITE)
			if nf != null:
				nf.store_string(txt)
				nf.close()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg = ColorRect.new()
	bg.color = BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	# Safe margins: keep clear of punch-hole camera, rounded corners, gesture bar.
	safe_margin = MarginContainer.new()
	var margin = safe_margin
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 30)
	margin.add_theme_constant_override("margin_bottom", 18)
	add_child(margin)
	_apply_safe_area()
	get_tree().root.size_changed.connect(_apply_safe_area)
	var root = VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)
	header = _label("", 25, GOLD)
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	header.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(header)
	# Persistent auto-advance bar, visible in game on every screen.
	auto_bar = HBoxContainer.new()
	auto_bar.add_theme_constant_override("separation", 8)
	root.add_child(auto_bar)
	auto_btn = _button("AUTO ▶", func() -> void: _toggle_auto(), Color(0.16, 0.35, 0.20))
	auto_btn.custom_minimum_size = Vector2(148, 62)
	auto_btn.add_theme_font_size_override("font_size", 25)
	auto_bar.add_child(auto_btn)
	auto_speed_btn = _button("1x", func() -> void:
		auto_speed = (auto_speed + 1) % AUTO_INTERVALS.size()
		auto_timer = minf(auto_timer, float(AUTO_INTERVALS[auto_speed]))
		_update_auto_bar())
	auto_speed_btn.custom_minimum_size = Vector2(72, 62)
	auto_bar.add_child(auto_speed_btn)
	auto_status = _label("", 20, DIM)
	auto_status.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	auto_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	auto_status.autowrap_mode = TextServer.AUTOWRAP_OFF
	auto_status.clip_text = true
	auto_status.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	auto_bar.add_child(auto_status)
	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.follow_focus = false # focus jumps fought finger scrolling
	root.add_child(scroll)
	var vbar = scroll.get_v_scroll_bar()
	vbar.custom_minimum_size.x = 14
	var scroll_margin = MarginContainer.new()
	scroll_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_margin.add_theme_constant_override("margin_right", 18)
	scroll_margin.add_theme_constant_override("margin_bottom", 10)
	scroll.add_child(scroll_margin)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", SPACE)
	scroll_margin.add_child(content)
	nav = HBoxContainer.new()
	nav.add_theme_constant_override("separation", 6)
	root.add_child(nav)
	for item in [["🥊", "Stable", "stable"], ["🎟️", "Cards", "cards"], ["🏆", "Ranks", "ranks"], ["✍️", "Sign", "recruit"], ["🛠️", "Create", "create"], ["👑", "Legacy", "legacy"], ["📰", "News", "news"], ["☰", "Menu", "title"]]:
		var scr: String = item[2]
		var b = _button("%s\n%s" % [item[0], item[1]], func() -> void:
			if scr == "title": _stop_auto()
			screen = scr
			if scr == "title": in_game = false
			refresh())
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 98)
		b.add_theme_font_size_override("font_size", 19)
		b.autowrap_mode = TextServer.AUTOWRAP_OFF
		b.clip_text = true
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		for st in ["normal", "hover", "pressed"]:
			var nsb = b.get_theme_stylebox(st).duplicate() as StyleBoxFlat
			nsb.content_margin_left = 2; nsb.content_margin_right = 2
			b.add_theme_stylebox_override(st, nsb)
		nav.add_child(b)
		nav_buttons[scr] = b
	refresh()

func _apply_safe_area() -> void:
	# Keep UI clear of punch-hole cameras, rounded corners, gesture bar.
	# Base margins always apply; a real display cutout adds to them.
	if safe_margin == null:
		return
	var win := Vector2(DisplayServer.window_get_size())
	var view := get_viewport_rect().size
	var scale := 1.0
	if win.x > 0.0 and view.x > 0.0:
		scale = view.x / win.x
	var safe := DisplayServer.get_display_safe_area()
	var left := 16
	var right := 16
	var top := 34
	var bottom := 22
	if safe.size.x > 0 and win.x > 0.0:
		left = maxi(left, int(round(float(safe.position.x) * scale)) + 8)
		right = maxi(right, int(round((win.x - float(safe.position.x + safe.size.x)) * scale)) + 8)
		top = maxi(top, int(round(float(safe.position.y) * scale)) + 8)
		bottom = maxi(bottom, int(round((win.y - float(safe.position.y + safe.size.y)) * scale)) + 8)
	safe_margin.add_theme_constant_override("margin_left", left)
	safe_margin.add_theme_constant_override("margin_right", right)
	safe_margin.add_theme_constant_override("margin_top", top)
	safe_margin.add_theme_constant_override("margin_bottom", bottom)

func _label(t: String, size: int = 24, col: Color = TXT) -> Label:
	var l = Label.new()
	l.text = t
	# v3.2 type scale: caption 22, body 25, title 30, hero 36+ (at 720 wide).
	var px = size + 2 if size < 30 else size
	l.add_theme_font_size_override("font_size", maxi(21, px))
	l.add_theme_constant_override("line_spacing", 3)
	l.add_theme_color_override("font_color", col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

func _style(bg: Color, border: Color, radius: int = 12) -> StyleBoxFlat:
	var sb = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 14; sb.content_margin_right = 14
	sb.content_margin_top = 9; sb.content_margin_bottom = 9
	return sb

## Button hierarchy: primary = gold fill, danger = crimson, ghost = outline
## only, secondary = panel. Kind inferred from the legacy colour argument
## when not given, so old call sites keep their meaning.
func _button(t: String, cb: Callable, col: Color = PANEL, kind: String = "") -> Button:
	var b = Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(0, 72)
	b.add_theme_font_size_override("font_size", 26)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.clip_text = true
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if kind == "":
		if col.g > 0.30 and col.r < 0.30: kind = "primary"
		elif col.r > 0.34 and col.g < 0.22: kind = "danger"
		elif col.r > 0.30 and col.g > 0.24: kind = "gold"
		else: kind = "secondary"
	var fg = TXT
	var sb: StyleBoxFlat
	match kind:
		"primary":
			sb = _style(Color(0.13, 0.42, 0.20), Color(0.25, 0.62, 0.32))
		"danger":
			sb = _style(CRIMSON, Color(0.78, 0.25, 0.28))
		"gold":
			sb = _style(Color(0.42, 0.32, 0.09), GOLD)
			fg = Color(1.0, 0.92, 0.72)
		"ghost":
			sb = _style(Color(0, 0, 0, 0), LINE)
			fg = DIM
		_:
			sb = _style(PANEL2, LINE)
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)
	b.add_theme_color_override("font_disabled_color", DIM)
	b.add_theme_stylebox_override("normal", sb)
	var sb2 = sb.duplicate() as StyleBoxFlat
	sb2.bg_color = sb.bg_color.lightened(0.16)
	b.add_theme_stylebox_override("hover", sb2)
	b.add_theme_stylebox_override("pressed", sb2)
	var dis = sb.duplicate() as StyleBoxFlat
	dis.bg_color = PANEL
	b.add_theme_stylebox_override("disabled", dis)
	b.pressed.connect(cb)
	return b

func _panel(parent: Container = null) -> VBoxContainer:
	var p = PanelContainer.new()
	p.add_theme_stylebox_override("panel", _style(PANEL, LINE, 14))
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)
	(parent if parent != null else content).add_child(p)
	return v

## Section header: gold tick + title, optional caption. Replaces big titles.
func _section(title: String, caption: String = "") -> void:
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var tick = ColorRect.new()
	tick.color = GOLD
	tick.custom_minimum_size = Vector2(5, 34)
	row.add_child(tick)
	var l = _label(title, 29, TXT)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(l)
	content.add_child(row)
	if caption != "":
		content.add_child(_label(caption, 21, DIM))

func _chip(text: String, col: Color = DIM) -> PanelContainer:
	var p = PanelContainer.new()
	p.add_theme_stylebox_override("panel", _style(PANEL2, LINE, 999))
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var l = _label(text, 20, col)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	p.add_child(l)
	return p

func _chip_row(items: Array) -> HFlowContainer:
	var row = HFlowContainer.new()
	row.add_theme_constant_override("v_separation", 6)
	row.add_theme_constant_override("separation", 6)
	for it in items:
		row.add_child(_chip(String(it[0]), it[1]))
	return row

## Segmented control: one row, selected segment gold.
func _segmented(options: Array, selected: int, cb: Callable, parent: Container = null) -> void:
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	for i in options.size():
		var idx = i
		var b = _button(String(options[i]), func() -> void: cb.call(idx),
			PANEL, "gold" if i == selected else "ghost")
		b.custom_minimum_size = Vector2(0, 64)
		b.add_theme_font_size_override("font_size", 22)
		row.add_child(b)
	(parent if parent != null else content).add_child(row)

## Collapsible section. Returns body VBox when open, null when closed.
func _expandable(title: String, key: String, parent: Container = null, start_open: bool = false) -> VBoxContainer:
	var open = bool(ui_open.get(key, start_open))
	var host: Container = parent if parent != null else content
	var b = _button(("▾  " if open else "▸  ") + title, func() -> void:
		ui_open[key] = not open
		refresh(), PANEL, "ghost")
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(0, 64)
	host.add_child(b)
	if not open:
		return null
	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	host.add_child(v)
	return v

## Compact boxer row card used by stable/rankings/signing/legacy.
func _boxer_card(b: Dictionary, action: String, cb: Callable, extra: String = "") -> void:
	var panel_v = _panel()
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	panel_v.add_child(row)
	row.add_child(_boxer_icon(b, 92))
	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(v)
	var belts = sim.belts_of(b)
	var badges = ""
	if sim.is_undisputed(b): badges = "  👑 UNDISPUTED"
	elif not belts.is_empty(): badges = "  ★ " + sim.belt_labels(belts, b).replace(", ", "/")
	elif not b.regional_belts.is_empty(): badges = "  ☆ " + sim.belt_labels(b.regional_belts, b).replace(", ", "/")
	if sim.is_undefeated(b) and int(b.wins) >= 8: badges += "  🔥"
	if int(b.banned_weeks) > 0: badges += "  🚫 %dw" % int(b.banned_weeks)
	if int(b.get("booked_bout", -1)) != -1: badges += "  📅"
	if sim.is_free_agent(b): badges += "  🆓"
	var nick = " \"%s\"" % b.nick if b.nick != "" else ""
	v.add_child(_label("#%d  %s %s%s%s%s" % [sim.rank_of(b), sim.flag_of(b.nation), b.name, nick, badges,
		"  [YOURS]" if b.mine else ""], 26, GOLD if sim.is_champion(b) or b.mine else TXT))
	var stars_n = sim.boxer_stars(b)
	v.add_child(_chip_row([
		["%d-%d-%d · %d KO" % [b.wins, b.losses, b.draws, b.kos], TXT],
		["OVR %d" % sim.overall(b), GOLD],
		["★".repeat(stars_n) if stars_n > 0 else "unrated", GOLD if stars_n > 0 else DIM],
		[Sim.DIVISIONS[int(b.div)], DIM],
		["%s · %d" % [b.nation, b.age], DIM]]))
	v.add_child(_label("%s · %s · %s circuit%s" % [sim.style_of(b), sim.tier_of(b), sim.circuit_label(b),
		" · " + extra if extra != "" else ""], 21, DIM))
	if action != "":
		var btn = _button(action, cb, PANEL, "ghost")
		btn.custom_minimum_size = Vector2(0, 60)
		v.add_child(btn)

func _line_edit(placeholder: String, initial: String = "") -> LineEdit:
	var e = LineEdit.new()
	e.placeholder_text = placeholder
	e.text = initial
	e.custom_minimum_size = Vector2(0, 72)
	e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	e.add_theme_font_size_override("font_size", 26)
	var sb = StyleBoxFlat.new()
	sb.bg_color = PANEL2
	sb.border_color = LINE
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 18; sb.content_margin_right = 18
	e.add_theme_stylebox_override("normal", sb)
	var fsb = sb.duplicate() as StyleBoxFlat
	fsb.border_color = GOLD
	e.add_theme_stylebox_override("focus", fsb)
	return e

func _cell(t: String, size: int = 26, col: Color = TXT, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l = _label(t, size, col)
	l.add_theme_font_size_override("font_size", maxi(20, size))
	l.horizontal_alignment = align
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

func _stat_chip(parent: GridContainer, title: String, val: int, suffix: String = "%") -> void:
	var p = PanelContainer.new()
	var sb = StyleBoxFlat.new()
	sb.bg_color = PANEL2
	sb.corner_radius_top_left = 12; sb.corner_radius_top_right = 12
	sb.corner_radius_bottom_left = 12; sb.corner_radius_bottom_right = 12
	sb.content_margin_left = 12; sb.content_margin_right = 12
	sb.content_margin_top = 8; sb.content_margin_bottom = 8
	p.add_theme_stylebox_override("panel", sb)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	p.add_child(v)
	var col = GREEN if val >= 85 else (Color(0.95, 0.80, 0.25) if val >= 70 else (RED if val < 45 else TXT))
	v.add_child(_label(title if suffix == "range" else "%s  %d%s" % [title, val, suffix], 24, col))
	var bar = ProgressBar.new()
	bar.min_value = 0; bar.max_value = 100; bar.value = val
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 12)
	var bg_sb = StyleBoxFlat.new()
	bg_sb.bg_color = Color(0.08, 0.08, 0.11)
	bg_sb.set_corner_radius_all(8)
	var fill_sb = StyleBoxFlat.new()
	fill_sb.bg_color = col
	fill_sb.set_corner_radius_all(8)
	bar.add_theme_stylebox_override("background", bg_sb)
	bar.add_theme_stylebox_override("fill", fill_sb)
	v.add_child(bar)
	parent.add_child(p)

func _clear() -> void:
	for c in content.get_children():
		content.remove_child(c)
		c.queue_free()
	scroll.scroll_vertical = 0

func money_str(n: int) -> String:
	var s = str(absi(n))
	var out = ""
	while s.length() > 3:
		out = "," + s.right(3) + out
		s = s.left(s.length() - 3)
	return ("-£" if n < 0 else "£") + s + out

func autosave() -> void:
	# Debounced: taps used to trigger a full save each (the big source of
	# delay). Now saves coalesce ~1.2s after the last change; big moments
	# (advance week, fight end, manual save, app pause) save immediately.
	if in_game:
		_save_timer = 1.2

func autosave_now() -> void:
	_save_timer = -1.0
	if in_game:
		sim.save_game(SLOT_PATHS[current_slot])

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		_stop_auto()
		autosave_now()

# --- Auto-advance week (hotfix 1.8h) ---
func _update_auto_bar() -> void:
	if auto_bar == null: return
	auto_bar.visible = in_game
	auto_btn.text = "AUTO ⏸" if auto_on else "AUTO ▶"
	auto_speed_btn.text = AUTO_LABELS[auto_speed]
	if auto_on:
		auto_status.text = "Rolling at %s — pauses for offers & fight night." % AUTO_LABELS[auto_speed]
	elif auto_msg != "":
		auto_status.text = auto_msg
	else:
		auto_status.text = "Auto-advance"

func _stop_auto(msg: String = "") -> void:
	if auto_on:
		auto_on = false
		autosave_now() # never lose auto-advanced weeks
	if msg != "":
		auto_msg = msg
	_update_auto_bar()

func _toggle_auto() -> void:
	if auto_on:
		_stop_auto("Auto off. %s." % sim.today_text())
		refresh()
		return
	if not in_game or screen == "fight":
		return
	var due = sim.player_fight_due()
	if not due.is_empty():
		auto_msg = "🔔 Fight night: %s vs %s is due. Fight first, then AUTO." % [String(due.mine_name), String(due.opp_name)]
		sel_boxer = int(due.mine_id); screen = "boxer"; refresh()
		return
	auto_on = true
	auto_msg = ""
	auto_timer = float(AUTO_INTERVALS[auto_speed])
	_auto_weeks_since_save = 0
	_update_auto_bar()
	refresh()

func _auto_step() -> void:
	var before = sim.auto_snapshot()
	sim.advance_week()
	_auto_weeks_since_save += 1
	var reason = sim.auto_pause_reason(before)
	if reason != "":
		auto_on = false
		auto_msg = reason
		autosave_now()
		# Land the player where the action is.
		if reason.contains("offer"):
			screen = "promoters"
		elif reason.contains("Fight night"):
			var due = sim.player_fight_due()
			if not due.is_empty():
				sel_boxer = int(due.mine_id); screen = "boxer"
		else:
			screen = "news"
		refresh()
		return
	# Save every four auto weeks; stopping or pausing saves at once.
	# No per-week save: that was the old tap-delay all over again.
	if _auto_weeks_since_save >= 4:
		_auto_weeks_since_save = 0
		autosave_now()
	var keep_scroll = scroll.scroll_vertical
	refresh()
	scroll.scroll_vertical = keep_scroll


## Buttons/panels inside the list must not eat the drag gesture: PASS lets
## the touch reach the ScrollContainer while taps still register. Inputs
## that need the gesture themselves (sliders, text fields, dropdowns)
## keep STOP.
func _make_scroll_friendly(node: Node) -> void:
	for c in node.get_children():
		if c is HSlider or c is LineEdit or c is OptionButton or c is TextEdit:
			pass
		elif c is ProgressBar or c is TextureRect or c is ColorRect:
			(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		elif c is Control:
			(c as Control).mouse_filter = Control.MOUSE_FILTER_PASS
		_make_scroll_friendly(c)

func _control_at(pos: Vector2) -> Control:
	var found: Control = null
	var stack: Array = [content]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
			if c is Control and (c as Control).is_visible_in_tree() \
					and (c as Control).get_global_rect().has_point(pos):
				if found == null or (c as Control).get_global_rect().get_area() <= found.get_global_rect().get_area():
					found = c
	return found

func _max_scroll() -> float:
	var bar = scroll.get_v_scroll_bar()
	return maxf(0.0, bar.max_value - bar.page)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed:
			_momentum = 0.0
			_touch_down = scroll.get_global_rect().has_point(t.position)
			_touch_scrolling = false
			_touch_start = t.position
			_touch_vel = 0.0
			_touch_last_ms = Time.get_ticks_msec()
			var hit = _control_at(t.position) if _touch_down else null
			_touch_blocked = hit is HSlider or hit is LineEdit or hit is OptionButton or hit is TextEdit
		else:
			if _touch_scrolling:
				# release belongs to the scroll, not to the button under the finger
				get_viewport().set_input_as_handled()
				_momentum = clampf(-_touch_vel, -2600.0, 2600.0)
			_touch_down = false
			_touch_scrolling = false
	elif event is InputEventScreenDrag and _touch_down and not _touch_blocked:
		var d := event as InputEventScreenDrag
		if not _touch_scrolling:
			var total = d.position - _touch_start
			if absf(total.y) > 14.0 and absf(total.y) > absf(total.x):
				_touch_scrolling = true
				# cancel the pending button press under the finger
				var cancel = InputEventMouseButton.new()
				cancel.button_index = MOUSE_BUTTON_LEFT
				cancel.pressed = false
				cancel.position = Vector2(-200, -200)
				Input.parse_input_event(cancel)
		if _touch_scrolling:
			get_viewport().set_input_as_handled()
			scroll.scroll_vertical = int(clampf(float(scroll.scroll_vertical) - d.relative.y, 0.0, _max_scroll()))
			var now = Time.get_ticks_msec()
			var dt = maxf(1.0, float(now - _touch_last_ms)) / 1000.0
			_touch_last_ms = now
			_touch_vel = lerpf(_touch_vel, d.relative.y / dt, 0.35)

func _process(delta: float) -> void:
	if auto_on:
		if not in_game or screen == "fight" or screen == "title":
			_stop_auto()
		else:
			auto_timer -= delta
			if auto_timer <= 0.0:
				auto_timer = float(AUTO_INTERVALS[auto_speed])
				_auto_step()
	if _save_timer > 0.0:
		_save_timer -= delta
		if _save_timer <= 0.0:
			autosave_now()
	# v3.9 live ringside playback. The round is resolved by the sim, then
	# revealed through the clock, ring position, stats and commentary.
	if screen == "fight" and fight_stage == "ringside" and not fight.is_empty() and not playback_paused:
		playback_t = minf(1.0, playback_t + delta * float(PLAYBACK_SPEEDS[playback_speed_idx]) / PLAYBACK_SECONDS)
		_update_ringside()
		if playback_t >= 1.0:
			_finish_playback()
	# dramatic knockdown count reveal, one number at a time
	if screen == "fight" and not fight.is_empty() and count_step < 10:
		var lc: Dictionary = fight.get("last_count", {})
		if not lc.is_empty() and int(lc.get("round", -1)) == count_round_seen:
			count_timer += delta
			if count_timer >= 0.55:
				count_timer = 0.0
				count_step += 1
				var keep_scroll = scroll.scroll_vertical
				refresh()
				scroll.scroll_vertical = keep_scroll
	if absf(_momentum) > 24.0 and not _touch_down:
		scroll.scroll_vertical = int(clampf(float(scroll.scroll_vertical) + _momentum * delta, 0.0, _max_scroll()))
		_momentum *= exp(-3.2 * delta)
		if scroll.scroll_vertical <= 0 or float(scroll.scroll_vertical) >= _max_scroll():
			_momentum = 0.0
	elif _momentum != 0.0 and not _touch_down:
		_momentum = 0.0

func refresh() -> void:
	nav.visible = in_game
	_update_auto_bar()
	for scr in nav_buttons.keys():
		var nb: Button = nav_buttons[scr]
		var active = scr == screen or (scr == "stable" and screen == "boxer") or (scr == "stable" and screen == "fight")
		nb.modulate = Color(1.25, 1.12, 0.75) if active else Color(1, 1, 1)
	if nav_buttons.has("news"):
		var nb2: Button = nav_buttons["news"]
		nb2.text = "📰\nNews" + ("•%d" % sim.offers.size() if in_game and not sim.offers.is_empty() else "")
	if in_game:
		header.text = "CANVAS v%s%s%s · %s\n%s · %s%s" % [VERSION, " BK" if sim.is_bare_knuckle() else "", " 🧪" if sim.is_sandbox() else "", sim.gym_name, sim.today_text(), money_str(sim.money),
			" · 📨 %d" % sim.offers.size() if not sim.offers.is_empty() else ""]
	else:
		header.text = ""
	_clear()
	match screen:
		"title": _screen_title()
		"slots": _screen_slots()
		"settings": _screen_settings()
		"howto": _screen_howto()
		"stable": _screen_stable()
		"ranks": _screen_ranks()
		"recruit": _screen_recruit()
		"create": _screen_create()
		"news": _screen_news()
		"cards": _screen_cards()
		"promoters": _screen_promoters()
		"editor": _screen_editor()
		"legacy": _screen_legacy()
		"boxer": _screen_boxer()
		"fight": _screen_fight()
		"sandbox": _screen_sandbox()
		"history": _screen_history()
		"library": _screen_library()
		"gym": _screen_gym()
		"transfer": _screen_transfer()
	_make_scroll_friendly(content)

# --- Greeting / title screen and save slots ---
func _screen_title() -> void:
	var icon = TextureRect.new()
	icon.texture = load("res://icon_512.png")
	icon.custom_minimum_size = Vector2(252, 252)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	content.add_child(icon)
	var t = _label("CANVAS", 60, GOLD)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(t)
	var sub = _label("Boxing Management", 30, TXT)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(sub)
	var tag = _label("Build a stable. Make champions. Don't get caught.", 24, DIM)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(tag)
	# Continue = most recent existing slot (first found)
	var cont_slot = -1
	for i in SLOT_PATHS.size():
		if FileAccess.file_exists(SLOT_PATHS[i]):
			cont_slot = i
			break
	if cont_slot >= 0:
		var sum = Sim.slot_summary(SLOT_PATHS[cont_slot])
		content.add_child(_button("▶  Continue — %s (%s)" % [sum.get("save_name", "Career"), Sim.fmt_date(int(sum.get("year", 2027)), int(sum.get("week", 1)))],
			func() -> void: _load_slot(cont_slot), Color(0.16, 0.35, 0.20)))
	content.add_child(_button("🥊  New Career", func() -> void:
		pending_new_slot = -1
		screen = "slots"; refresh(), Color(0.35, 0.28, 0.10)))
	content.add_child(_button("💾  Load Career", func() -> void:
		pending_new_slot = -2
		screen = "slots"; refresh()))
	content.add_child(_button("🏛️  Historical Fights — manage a classic corner", func() -> void: screen = "history"; refresh(), Color(0.30, 0.20, 0.35)))
	content.add_child(_button("💾  Export / Import Saves", func() -> void: screen = "transfer"; refresh()))
	content.add_child(_button("❓  How to Play", func() -> void: screen = "howto"; refresh()))
	var ver = _label("CANVAS Boxing v" + VERSION, 24, GOLD)
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(ver)

func _screen_slots() -> void:
	var making_new = pending_new_slot != -2
	content.add_child(_label("New Career — choose a slot" if making_new else "Load Career", 36, GOLD))
	content.add_child(_label("Three save slots. Each autosaves as you play. Starting a new career in an occupied slot overwrites it.", 23, DIM))
	for i in SLOT_PATHS.size():
		var v = _panel()
		var sum = Sim.slot_summary(SLOT_PATHS[i])
		if sum.is_empty():
			v.add_child(_label("Slot %d — Empty" % (i + 1), 27, DIM))
		else:
			v.add_child(_label("Slot %d — %s" % [i + 1, sum.save_name], 28, GOLD))
			v.add_child(_label("%s • %s • Stable: %d boxers" % [Sim.fmt_date(int(sum.year), int(sum.week)), money_str(sum.money), sum.stable], 23, DIM))
		var slot = i
		if making_new:
			var name_edit = _line_edit("Career name (e.g. Athens Gym)")
			v.add_child(name_edit)
			v.add_child(_button("Career Settings → Slot %d" % (i + 1), func() -> void:
				pending_new_slot = slot
				pending_career_name = name_edit.text
				screen = "settings"; refresh(), Color(0.16, 0.35, 0.20)))
		elif not sum.is_empty():
			v.add_child(_button("Load Slot %d" % (i + 1), func() -> void: _load_slot(slot),
				Color(0.16, 0.35, 0.20)))
			v.add_child(_button("Delete Slot %d" % (i + 1), func() -> void:
				DirAccess.remove_absolute(SLOT_PATHS[slot])
				DirAccess.remove_absolute(SLOT_PATHS[slot] + ".meta")
				refresh(), Color(0.35, 0.16, 0.16)))
	content.add_child(_button("← Back", func() -> void: screen = "title"; refresh()))

func _screen_settings() -> void:
	_section("Career Settings", "Era and rules lock in for this career.")
	_section("World")
	var roster_names = ["Generated", "Real", "Mixed", "Real + Journeymen"]
	_option_row("Roster", ["🎲 Generated fighters", "⭐ Real boxers (era form)", "🎭 Mixed — real + generated", "⭐🧱 Real + Journeymen — real stars, club pool"],
		roster_names.find(String(career_cfg.get("roster", "Generated"))),
		func(i: int) -> void:
			career_cfg.roster = roster_names[i]
			if roster_names[i] != "Generated":
				var rng2: Array = Sim.ERA_RANGES[String(career_cfg.get("era", "2020-2026"))]
				if int(career_cfg.start_year) < int(rng2[0]) or int(career_cfg.start_year) > int(rng2[1]):
					career_cfg.start_year = (int(rng2[0]) + int(rng2[1])) / 2
			refresh())
	if String(career_cfg.get("roster", "Generated")) != "Generated":
		_option_row("Era", Sim.ERAS, Sim.ERAS.find(String(career_cfg.get("era", "2020-2026"))),
			func(i: int) -> void:
				career_cfg.era = Sim.ERAS[i]
				var rng3: Array = Sim.ERA_RANGES[Sim.ERAS[i]]
				career_cfg.start_year = (int(rng3[0]) + int(rng3[1])) / 2
				refresh())
		var era_rng: Array = Sim.ERA_RANGES[String(career_cfg.get("era", "2020-2026"))]
		_slider_row("Start year", int(era_rng[0]), int(era_rng[1]), int(career_cfg.start_year), func(v: float) -> void: career_cfg.start_year = int(v))
		content.add_child(_label("True age and form for your start year. REAL is all-real everywhere. Mixed adds generated fill. Real + Journeymen keeps every real boxer and fills the lower ranks with capped generated club journeymen for prospects to climb on.", 21, DIM))
	else:
		_slider_row("Start year", 1950, 2026, int(career_cfg.start_year), func(v: float) -> void: career_cfg.start_year = int(v))
		content.add_child(_label("1956 for smoke-filled halls, 2026 for the streaming era.", 21, DIM))
	_section("Rules")
	_option_row("Ratings", ["🏆 CANVAS rankings", "📊 BoxRec ratings (opponent quality)"],
		["CANVAS", "BoxRec"].find(String(career_cfg.get("ratings", "CANVAS"))),
		func(i: int) -> void: career_cfg.ratings = ["CANVAS", "BoxRec"][i])
	content.add_child(_label("Record quality decides. Journeymen and 0-0 men are unrated, stars run 1 (rare) to 5.", 21, DIM))
	_option_row("Ruleset", ["🥊 Gloved boxing (12-round titles)", "👊 Bare knuckle (5 x 2-min rounds, no gloves)"],
		1 if bool(career_cfg.bare_knuckle) else 0,
		func(i: int) -> void: career_cfg.bare_knuckle = i == 1)
	content.add_child(_label("More cuts, knockouts and injuries. Smaller purses, BK belts.", 21, DIM))
	_option_row("Referee sensitivity", ["Lenient — lets them fight", "Standard", "Strict — early stoppages"],
		["Lenient", "Standard", "Strict"].find(String(career_cfg.ref_sensitivity)),
		func(i: int) -> void: career_cfg.ref_sensitivity = ["Lenient", "Standard", "Strict"][i])
	_option_row("Outside life", ["On — accidents, law, fame", "Off — ring only"],
		0 if bool(career_cfg.outside_life) else 1,
		func(i: int) -> void: career_cfg.outside_life = i == 0)
	_option_row("PED testing", ["Relaxed", "Standard", "Strict"],
		["Relaxed", "Standard", "Strict"].find(String(career_cfg.ped_testing)),
		func(i: int) -> void: career_cfg.ped_testing = ["Relaxed", "Standard", "Strict"][i])
	_option_row("Fight activity", ["🐌 Rare — big fights are events", "Low — pick their spots", "🥊 Normal — modern pace", "Busy — old-school schedule", "🔥 Very Busy — fight every month"],
		Sim.ACTIVITY_LEVELS.find(String(career_cfg.get("fight_activity", "Normal"))),
		func(i: int) -> void:
			career_cfg.fight_activity = Sim.ACTIVITY_LEVELS[i]
			refresh())
	content.add_child(_label("How often fighters fight: " + Sim.activity_pace_text_static(String(career_cfg.get("fight_activity", "Normal"))) + " It is probability, not a fixture list — each man still chooses his own layoff by age, hunger, money and damage. Changeable later in Gym & Business.", 21, DIM))
	_section("Career")
	_option_row("Start level", ["🗺️ Regional — around home first", "National — wider map", "Continental", "🌍 World — anywhere"],
		Sim.CIRCUITS.find(String(career_cfg.get("start_level", "Regional"))),
		func(i: int) -> void: career_cfg.start_level = Sim.CIRCUITS[i])
	content.add_child(_label("Fight around home first, graduate National → Continental → World by winning.", 21, DIM))
	_option_row("Records start", ["📜 Seeded records — careers already lived", "0️⃣ Everyone 0-0 — amateur records only"],
		["Seeded", "0-0"].find(String(career_cfg.get("records_start", "Seeded"))),
		func(i: int) -> void: career_cfg.records_start = ["Seeded", "0-0"][i])
	content.add_child(_label("No professional records. Rankings run on rating until results pile up.", 21, DIM))
	_option_row("Mode", ["🥊 Gym — run your stable", "🧪 Sandbox — control the whole sport"],
		["Gym", "Sandbox"].find(String(career_cfg.get("mode", "Gym"))),
		func(i: int) -> void: career_cfg.mode = ["Gym", "Sandbox"][i])
	content.add_child(_label("Book any fight, strip or award belts, edit fighters. CPU still runs the sport.", 21, DIM))
	_option_row("Women's boxing", ["♀️ Mixed cards — women on the same shows", "♀️ Separate world — own cards", "Off — men's boxing only"],
		["Mixed cards", "Separate world", "Off"].find(String(career_cfg.get("women", "Mixed cards"))),
		func(i: int) -> void: career_cfg.women = ["Mixed cards", "Separate world", "Off"][i])
	content.add_child(_label("Own divisions and belts. Title shots need 10 pro fights for everyone.", 21, DIM))
	content.add_child(_label("CANVAS Boxing v" + VERSION, 22, DIM))
	content.add_child(_button("🔔 Start Career — %d%s" % [int(career_cfg.start_year), " • BARE KNUCKLE" if bool(career_cfg.bare_knuckle) else ""],
		func() -> void: _new_career(pending_new_slot, pending_career_name), Color(0.16, 0.35, 0.20)))
	content.add_child(_button("← Back", func() -> void: screen = "slots"; refresh()))

func _new_career(slot: int, career_name: String) -> void:
	auto_on = false; auto_msg = ""
	sim = SimScript.new()
	sim.generate_world(40, career_cfg)
	sim.save_name = career_name.strip_edges() if career_name.strip_edges() != "" else "Career %d" % (slot + 1)
	current_slot = slot
	in_game = true
	screen = "stable"
	autosave_now()
	refresh()

func _load_slot(slot: int) -> void:
	auto_on = false; auto_msg = ""
	sim = SimScript.new()
	if sim.load_game(SLOT_PATHS[slot]):
		current_slot = slot
		in_game = true
		screen = "stable"
	refresh()

func _screen_howto() -> void:
	_section("How to Play")
	content.add_child(_label("CANVAS Boxing Management v" + VERSION, 24, DIM))
	var lines = [
		"You run a boxing stable. Recruit or create fighters, train them, feed them, and climb the ladder. A journeyman cannot challenge the champion: world title shots need a top-10 ranking, a regional belt, mandatory status, or an unbeaten run.",
		"📅 Fights are booked ahead by date with a training camp. A booked fighter cannot be challenged. Champions fight two or three times a year, prospects more often. Rounds grow with the record: four and six early, then eight, ten, and twelve at title level. Early opponents are journeymen until the record is built, elite amateurs excepted. Decisions come as UD, SD or MD, draws as split, majority or unanimous.",
		"🎩 Rich promoters run the sport. They offer superfights, pay step-aside money, poach free agents, and the corrupt ones bend mandatories and judges. Former undisputed champions can cross divisions to challenge another champion, for serious money.",
		"🏅 Create your own belts and stadiums in the editor. They enter the world, crown holders, and host cards.",
		"🥊 Fight night runs Tale of the Tape, Bout Rules, The Corner and live Ringside. Build a full fightplan: stance, range, mentality, crisis and advantage instructions, clinch behaviour, plus separate shot selection, tempo, targeting and responses at long, mid and close range. Save plans, read corner advice, then watch the round at 1x to 16x.",
		"🍽️ Diet costs money weekly and moves weight. Bulk up and he may outgrow the division. Cut hard and he can drop a division, drained.",
		"💉 You can put a fighter on PEDs for a boost. Testing is random, post-fight tests included. Caught means a long ban, a stripped title, and the result overturned to a no contest.",
		"⚠️ Fouls are rare. Warnings, point deductions, then disqualification. Accidental head clashes can end a fight as a no contest or technical decision.",
		"👬 Brothers turn up in the ranks. Loyal brothers refuse to fight each other. Fighters remember opponents: grudges sell rematches.",
		"📅 Fight cards run through the calendar at named venues: main events, title fights, tournaments, callouts and mandatory challengers. Advance the date and read the card.",
		"🏆 Four sanctioning bodies plus Regional and Intercontinental belts. Unify them all to become undisputed. In Real/Mixed careers they are the real WBA, WBC, IBF (from 1983) and WBO (from 1988), with The Ring champion, IBO and area titles (EBU, British/Commonwealth, NABF, OPBF) underneath, real venues, referees and promoters of the era.",
		"📨 CPU camps and promoters now offer your fighters bouts, local fighters first for Regional and National men: local shows, title shots, eliminators, step-up tests, grudge rematches and short-notice money. Check the Offers inbox, negotiate the purse up if you dare, but push too hard and they walk away. Offers expire.",
		"⭐ Real roster: ALL real — every signable man is a real boxer of the era at his true age and form, champions and journeymen alike, no generated fill. Mixed keeps the real stars with generated fill. Real + Journeymen keeps every real boxer and fills the lower ranks of every division with capped generated club journeymen (marked 🧱), so prospects learn on them instead of becoming champions in three fights. Contracts expire and promoters release men, so real free agents hit the market and anyone can sign them.",
		"📅 Fight activity (Career Settings, or Gym & Business mid-career): Rare, Low, Normal, Busy or Very Busy sets how often fighters fight. It bends the probability — rest between fights, card size, booking volume and offer rate — while each man still chooses his own layoff by age, commitment, money, appeal and accumulated damage. Champions fight less than prospects at every level. Injuries, drug bans and other unavailability are never shortened or lengthened by it, and your own men can always be booked manually.",
		"👑 GOAT ranking (Legacy screen): quality over quantity. Wins are priced by who was beaten — rating and belt status on fight night — with diminishing returns, so farming journeymen cannot make a GOAT. A 30-0 man who beat champions outranks a 70-win club fighter. Undisputed reigns, divisions conquered and title defences count heavily; raw wins and longevity are capped. Losing to a journeyman hurts far more than losing to the best.",
		"📖 v3.8: every record is mirrored on both fighters' pages. Boxers have personas, marketability, heat and regional popularity; biographies and career footnotes write themselves. Opponents' attributes are scouted ranges until your scout knows them. Walking weight and the cut cost stamina. Your men make requests and hold you to promises; gym credibility moves gates; call-outs carry crowd interest; fights are rated for excitement with Fight of the Night bonuses and expanded yearly awards; eras boom and crash; retired men become trainers, cutmen, judges and promoters.",
		"🔙 Comebacks: retired fighters can return after at least six months away — yours, CPU men and legends. They come back older, slower, chin and timing dulled, ranking cut, rusty for the first fights, and the first fight back is against a journeyman. Invite your own retired fighter back from his Career tab, or accept a comeback offer in the inbox. He may refuse. A second retirement is final, doctors' retirements never return, and Hall of Fame voting waits three years after retirement — coming back restarts that clock.",
		"📊 Ratings setting: CANVAS sanctioning-body points, or BoxRec ratings where points reward opponent quality, inactivity bleeds them, and bouts carry a star rating. Records read like BoxRec: date, opponent, his w-l-d, W-KO badge, rounds — tap a row for venue, belts, judges and purse.",
		"🥊 Knockdowns bring the referee's count. Flash knockdowns rise quick, heavy ones beat it wobbly at eight or nine, and some men do not beat it at all. Three knockdowns in a round ends it.",
		"🌍 Forty-one nationalities now, from Panama and Puerto Rico to Angola and the Congo, every name matched to its flag.",
		"💾 Three save slots, autosaved. Continue from the title screen. Export / Import Saves on the title screen backs up every slot, custom boxers and icons included, into one file.",
		"🖼️ Boxer icons: paste a direct image URL when creating a boxer, or on any boxer's Career tab. It shows on his profile, stable and rankings, and travels inside your saves and exports.",
		"🎓 Amateur pedigree matters. A Lomachenko-style amateur (hundreds of wins, a medal) gets bigger fights sooner, but a world title shot still needs 10 pro bouts. Check the amateur record on every profile.",
		"⚙️ New careers choose a start year (1950-2026), gloved or bare-knuckle rules, referee sensitivity, outside-life events on or off, and PED testing strictness.",
		"👊 Bare knuckle means five two-minute rounds, no gloves, legal clinch work, more cuts, more knockouts, more injuries.",
		"🧑‍⚖️ Every fight has a named referee. Strict refs stop fights early, deduct points fast and count hurt men out sooner. Lenient refs let them fight.",
		"👋 You can recommend a stable fighter retire, with or without a farewell fight. He may refuse. Accumulated damage and training injuries can also force a rare life-changing retirement.",
		"⚖️ All eighteen weight classes, minimumweight to heavyweight, bridgerweight (224lb) included between cruiserweight and heavyweight. Diet moves men between neighbouring divisions.",
		"🗺️ Regional circuits: every fighter has a home region and every division keeps a local scene. On a Regional start your men fight around home for small purses in local halls, chase the circuit title, and graduate National → Continental → World as they win. Check the Regional tab in Rankings.",
		"🌃 Outside life can wreck or inspire a career: accidents, arrests, investigations, overturned results, fame and family. Promoters even trade fighters between stables, and superfights headline numbered PPVs.",
		"⏩ AUTO button (top of the screen): the calendar rolls by itself, a week at a time, at 1x, 2x or 4x. It pauses itself for a new fight offer, a title shot, fight night for one of your men, an injury, outside-life trouble or a retirement. Tap AUTO again to stop it.",
	]
	for l in lines:
		var v = _panel()
		v.add_child(_label(l, 24))
	content.add_child(_button("← Back", func() -> void: screen = "title"; refresh()))

func boxer_line(b: Dictionary) -> String:
	var belts = sim.belts_of(b)
	var champ = ""
	if sim.is_undisputed(b): champ = " 👑UNDISPUTED"
	elif not belts.is_empty(): champ = " ★" + sim.belt_labels(belts, b).replace(", ", "/") + " CHAMPION"
	elif not b.regional_belts.is_empty(): champ = " ☆" + sim.belt_labels(b.regional_belts, b).replace(", ", "/")
	var stars_n = sim.boxer_stars(b)
	var star_txt = " · " + ("★".repeat(stars_n) if stars_n > 0 else "unrated")
	var pts = (" · %d pts" % int(round(sim.boxrec_points(b))) if stars_n > 0 else " · no pts") if sim.boxrec_ratings() else ""
	var fa = " 🆓" if sim.is_free_agent(b) else ""
	var nick = " \"%s\"" % b.nick if b.nick != "" else ""
	var banned = " 🚫%dw" % int(b.banned_weeks) if int(b.banned_weeks) > 0 else ""
	var undef = " 🔥" if sim.is_undefeated(b) and int(b.wins) >= 8 else ""
	var booked = " 📅" if int(b.get("booked_bout", -1)) != -1 else ""
	var journey = " 🧱 CLUB JOURNEYMAN" if sim.is_generated_journeyman(b) else ""
	var comeback = " 🔙 COMEBACK" if bool(b.get("comeback_pending", false)) or int(b.get("comeback_rust", 0)) > 0 else ""
	return "#%d %s %s%s%s%s%s%s%s%s%s\n%s, %d · %s · OVR %d%s%s · %d-%d-%d (%d KO) · %s circuit" % [
		sim.rank_of(b), sim.flag_of(b.nation), b.name, nick, champ, journey, comeback, banned, undef, booked, fa,
		b.nation, b.age, sim.style_of(b), sim.overall(b), star_txt, pts,
		b.wins, b.losses, b.draws, b.kos, sim.circuit_label(b)]

func _screen_stable() -> void:
	_section("Your Stable")
	var stable = sim.my_stable()
	if stable.is_empty():
		content.add_child(_label("No boxers signed yet. Sign a prospect or create your own fighter.", 24, DIM))
	for b in stable:
		var id: int = b.id
		var why = sim.unavailable_reason(b)
		_boxer_card(b, "Manage / Fight  ›", func() -> void: sel_boxer = id; screen = "boxer"; boxer_tab = "Overview"; refresh(),
			why if why != "" else "Fit · %.0fkg · Fit %d · Morale %d · %s / %s" % [float(b.weight_kg), b.fitness, b.morale, b.training, b.diet])
	# primary actions
	var act = GridContainer.new(); act.columns = 2
	act.add_theme_constant_override("h_separation", 8); act.add_theme_constant_override("v_separation", 8)
	content.add_child(act)
	var adv = _button("▶ Advance to Next Week", func() -> void:
		_stop_auto(); sim.advance_week(); autosave_now(); screen = "cards"; refresh(), PANEL, "primary")
	act.add_child(adv)
	var offers_btn = _button("📨 Offers (%d)" % sim.offers.size(), func() -> void:
		screen = "promoters"; refresh(), PANEL, "gold" if not sim.offers.is_empty() else "secondary")
	act.add_child(offers_btn)
	# secondary destinations, one tidy grid instead of a wall of buttons
	_section("Club")
	var grid = GridContainer.new(); grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8); grid.add_theme_constant_override("v_separation", 8)
	content.add_child(grid)
	var links = [["🏋️ Gym & Business", "gym"], ["⭐ Import / Library", "library"],
		["🏅 Belts & Stadiums", "editor"], ["🏛️ Historical Fights", "history"]]
	if sim.is_sandbox(): links.append(["🧪 Sandbox", "sandbox"])
	links.append(["💾 Save · Slot %d" % (current_slot + 1), "save"])
	for link in links:
		var dest: String = link[1]
		var btn = _button(String(link[0]), func() -> void:
			if dest == "save":
				autosave_now(); sim.add_news("Game saved to slot %d." % (current_slot + 1)); refresh()
			else:
				screen = dest; refresh(), PANEL, "ghost")
		btn.custom_minimum_size = Vector2(0, 64)
		btn.add_theme_font_size_override("font_size", 24)
		grid.add_child(btn)

func _screen_ranks() -> void:
	_section("Rankings")
	var div_labels: Array = []
	for d in Sim.DIVISIONS.size():
		div_labels.append("%s — %s" % [Sim.DIVISIONS[d], "no limit" if d == Sim.DIVISIONS.size() - 1 else "%dlb" % int(Sim.DIV_LIMITS_LB[d])])
	_option_row("Division", div_labels, sel_div, func(i: int) -> void: sel_div = i; ranks_page = 0; refresh())
	if sim.women_mode() != "Off":
		_segmented(["♂ Men", "♀ Women"], 0 if sel_gender == "M" else 1,
			func(i: int) -> void: sel_gender = "M" if i == 0 else "F"; ranks_page = 0; refresh())
	_segmented(["🌍 World", "🗺 Regional"], 0 if sel_scope == "World" else 1,
		func(i: int) -> void: sel_scope = "World" if i == 0 else "Regional"; refresh())
	if sel_scope == "Regional":
		_option_row("Region", Sim.REGIONS, maxi(0, Sim.REGIONS.find(sel_region)),
			func(i: int) -> void: sel_region = String(Sim.REGIONS[i]); refresh())
		var rc = sim.regional_champion(sel_div, sel_region)
		var rcv = _panel()
		rcv.add_child(_label("🗺 %s circuit champion" % sel_region, 24, GOLD))
		if rc.is_empty():
			rcv.add_child(_label("No local fighters in this division yet.", 22, DIM))
		else:
			var rcid: int = rc.id
			rcv.add_child(_label("%s %s · %d-%d-%d (%d KO)" % [sim.flag_of(rc.nation), rc.name, rc.wins, rc.losses, rc.draws, rc.kos], 24, GOLD))
			var vb = _button("View champion  ›", func() -> void: open_boxer(rcid), PANEL, "ghost")
			vb.custom_minimum_size = Vector2(0, 60)
			rcv.add_child(vb)
		var rr = sim.regional_rankings(sel_div, sel_region)
		content.add_child(_label("%d local fighters" % rr.size(), 21, DIM))
		for i in mini(40, rr.size()):
			var rb2: Dictionary = rr[i]
			var rid: int = rb2.id
			_boxer_card(rb2, "View  ›", func() -> void: open_boxer(rid), "Regional #%d" % (i + 1))
		return
	var body_opts: Array = [""] + sim.bodies() + (["RING"] if sim.is_real_world() else [])
	if sel_body != "" and not body_opts.has(sel_body): sel_body = ""
	var body_labels: Array = []
	for bo in body_opts:
		body_labels.append("Overall" if String(bo) == "" else sim.belt_label(String(bo)))
	_option_row("Body", body_labels, maxi(0, body_opts.find(sel_body)),
		func(i: int) -> void: sel_body = String(body_opts[i]); refresh())
	var cv = _panel()
	cv.add_child(_label("Champions — %s" % Sim.DIVISIONS[sel_div], 24, GOLD))
	for belt in sim.bodies() + (["RING"] if sim.is_real_world() else []) + Sim.REGIONAL_BELTS:
		var holder = sim.by_id(sim.champion_of(sim.champ_key(sel_div, sel_gender), belt))
		if holder.is_empty():
			cv.add_child(_label("%s · vacant" % sim.belt_label(belt), 22, DIM))
		else:
			var mand_text = ""
			if sim.is_world_belt(belt):
				var mand = sim.by_id(sim.mandatory_for(sim.champ_key(sel_div, sel_gender), belt))
				if not mand.is_empty(): mand_text = " · Mand: %s" % mand.name
			cv.add_child(_label("%s · %s %s%s%s" % [sim.belt_label(belt, holder), sim.flag_of(holder.nation), holder.name,
				" 👑" if sim.is_undisputed(holder) else "", mand_text], 22, GOLD))
	if sel_body != "":
		content.add_child(_label("%s — %s" % [sim.belt_label(sel_body), sim.body_full_name(sel_body)], 21, DIM))
	elif sim.boxrec_ratings():
		content.add_child(_label("📊 BoxRec: record quality decides, journeymen unrated.", 21, DIM))
	var r = sim.rankings(sel_div, sel_body, sel_gender)
	var page_size = 25
	var pages = maxi(1, int(ceil(float(r.size()) / float(page_size))))
	ranks_page = clampi(ranks_page, 0, pages - 1)
	var prow = HBoxContainer.new(); prow.add_theme_constant_override("separation", 8)
	content.add_child(prow)
	var prev_b = _button("⬅ Prev", func() -> void: ranks_page = maxi(0, ranks_page - 1); refresh(), PANEL, "ghost")
	prev_b.custom_minimum_size = Vector2(0, 60)
	prev_b.disabled = ranks_page == 0
	prow.add_child(prev_b)
	var page_l = _label("%d %s · page %d/%d" % [r.size(), "women" if sel_gender == "F" else "men", ranks_page + 1, pages], 21, DIM)
	page_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	prow.add_child(page_l)
	var next_b = _button("Next ➡", func() -> void: ranks_page = mini(pages - 1, ranks_page + 1); refresh(), PANEL, "ghost")
	next_b.custom_minimum_size = Vector2(0, 60)
	next_b.disabled = ranks_page >= pages - 1
	prow.add_child(next_b)
	for i in range(ranks_page * page_size, mini(r.size(), (ranks_page + 1) * page_size)):
		var b: Dictionary = r[i]
		var id: int = b.id
		_boxer_card(b, "View  ›", func() -> void: open_boxer(id))

func _screen_recruit() -> void:
	_section("Sign", "Free agents headline the market. Promoter men ranked 18+ cost a buyout.")
	var srow = HBoxContainer.new(); srow.add_theme_constant_override("separation", 8)
	content.add_child(srow)
	var search = _line_edit("Search name or nation…", recruit_query)
	search.text_changed.connect(func(t: String) -> void: recruit_query = t)
	search.text_submitted.connect(func(_t: String) -> void: refresh())
	srow.add_child(search)
	var sbtn = _button("🔍", func() -> void: refresh(), PANEL, "gold")
	sbtn.custom_minimum_size = Vector2(88, 72)
	sbtn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	srow.add_child(sbtn)
	var div_labels: Array = ["All divisions"]
	for d in Sim.DIVISIONS.size(): div_labels.append(Sim.DIVISIONS[d])
	_option_row("Division", div_labels, recruit_div + 1,
		func(i: int) -> void: recruit_div = i - 1; refresh())
	var pool_list = sim.recruits()
	if recruit_query.strip_edges() != "" or recruit_div != -1:
		pool_list = sim.search_signable(recruit_query, recruit_div)
		content.add_child(_label("%d signable match(es)" % pool_list.size(), 21, GOLD))
	for b in pool_list:
		var fee = sim.signing_fee(b)
		var id: int = b.id
		var status_line = "🧱 Generated club journeyman" if sim.is_generated_journeyman(b) else ("🎓 Just turned pro" if sim.just_turned_pro(b) and sim.is_free_agent(b) else ("🆓 Free agent" if sim.is_free_agent(b) else "🎩 %s · %d wks" % [String(sim.promoter_of(b).get("company", sim.promoter_of(b).name)) if not sim.promoter_of(b).is_empty() else "Promoter", int(b.get("contract_weeks", 0))]))
		_boxer_card(b, "Sign for %s" % money_str(fee), func() -> void:
			var bx = sim.by_id(id)
			if not sim.sign_boxer(bx):
				sim.add_news("Not enough money to sign %s." % bx.name)
			autosave(); refresh(),
			"%s · Pot %d · Peak %d" % [status_line, b.potential, b.peak_age])

func _screen_news() -> void:
	_section("News")
	var nv = _panel()
	for n in sim.news:
		nv.add_child(_label("• " + String(n), 22))

func _screen_cards() -> void:
	_section("🎟 Fight Cards", "Shows by date. Advance the calendar from Stable, results land here.")
	if not sim.tournaments.is_empty():
		for t in sim.tournaments:
			var tv = _panel()
			tv.add_child(_label("🏆 %s — %s" % [String(t.name), Sim.DIVISIONS[int(t.div)]], 27, GOLD))
			var names: Array = []
			for eid in t.entrants:
				var eb = sim.by_id(int(eid))
				if not eb.is_empty(): names.append("%s %s" % [sim.flag_of(eb.nation), eb.name])
			tv.add_child(_label("Still in: " + ", ".join(names), 23, TXT))
	if not sim.booked_bouts.is_empty():
		content.add_child(_label("📅 Upcoming booked bouts", 28, GOLD))
		var upcoming = sim.booked_bouts.duplicate()
		upcoming.sort_custom(func(x, y): return int(x.week_abs) < int(y.week_abs))
		for bout in upcoming.slice(0, 14):
			var ba = sim.by_id(int(bout.a)); var bb = sim.by_id(int(bout.b))
			if ba.is_empty() or bb.is_empty(): continue
			var bv = _panel()
			var stakes2: Array = bout.get("stakes", [])
			bv.add_child(_label("%s: %s %s vs %s %s\n%d rounds • %s %s %s • %s%s%s" % [
				String(bout.kind), sim.flag_of(ba.nation), ba.name, sim.flag_of(bb.nation), bb.name,
				int(bout.rounds), String(bout.venue), String(bout.venue_flag), "★".repeat(int(bout.stars)),
				sim.fmt_date_abs(int(bout.week_abs)),
				" • For the %s title(s)" % sim.belt_labels(stakes2, ba) if not stakes2.is_empty() else "",
				" • YOUR FIGHTER" if ba.mine or bb.mine else ""], 23, GOLD if ba.mine or bb.mine else TXT))
	if sim.cards.is_empty():
		content.add_child(_label("No cards yet. Advance the calendar and the first show runs.", 25, DIM))
	for card in sim.cards:
		var v = _panel()
		v.add_child(_label("\"%s\" — %s %s %s" % [String(card.name), String(card.venue),
			String(card.venue_flag), "★".repeat(int(card.stars))], 28, GOLD))
		v.add_child(_label("%s • %d bouts" % [Sim.fmt_date(int(card.year), int(card.week)), card.bouts.size()], 22, DIM))
		for bout in card.bouts:
			var stakes: Array = bout.get("stakes", [])
			var stake_text = ""
			if not stakes.is_empty():
				var world_stakes: Array = []
				var reg_stakes: Array = []
				for st in stakes:
					if sim.is_world_belt(String(st)): world_stakes.append(sim.belt_label(String(st)))
					else: reg_stakes.append(sim.belt_label(String(st)))
				var parts: Array = []
				if not world_stakes.is_empty(): parts.append("%s World Championship" % ", ".join(world_stakes))
				if not reg_stakes.is_empty(): parts.append("%s title" % ", ".join(reg_stakes))
				stake_text = "\n%d round %s contest for the %s" % [int(bout.rounds),
					String(bout.div).to_upper(), " and ".join(parts)]
			v.add_child(_label(String(bout.billing), 22, GOLD if String(bout.billing) == "MAIN EVENT" else DIM))
			var bout_stars = int(bout.get("stars_bout", 0))
			v.add_child(_label("%s %s vs %s %s%s%s" % [String(bout.a_flag), String(bout.a_name),
				String(bout.b_flag), String(bout.b_name), stake_text,
				"\n%s bout" % sim.stars_text(bout_stars) if bout_stars > 0 else ""], 24))
			v.add_child(_label("%s — %s (R%d)" % [String(bout.winner), String(bout.method), int(bout.round)], 23, DIM))

func _screen_legacy() -> void:
	_section("👑 Legacy & Hall of Fame")
	var rec = sim.legacy_records()
	var rv = _panel()
	rv.add_child(_label("All-time records", 27, GOLD))
	if not rec.most_earnings.is_empty():
		rv.add_child(_label("💰 Highest career earnings: %s %s — %s" % [sim.flag_of(rec.most_earnings.nation), rec.most_earnings.name, money_str(int(rec.most_earnings.earnings))], 23))
	if not rec.most_fights.is_empty():
		var mf: Dictionary = rec.most_fights
		rv.add_child(_label("🥊 Most fights: %s — %d" % [mf.name, int(mf.wins) + int(mf.losses) + int(mf.draws) + int(mf.ncs)], 23))
	if not rec.most_wins.is_empty():
		rv.add_child(_label("🏆 Most wins: %s — %d" % [rec.most_wins.name, int(rec.most_wins.wins)], 23))
	if not rec.most_kos.is_empty():
		rv.add_child(_label("💥 Most knockouts: %s — %d" % [rec.most_kos.name, int(rec.most_kos.kos)], 23))
	var oc: Dictionary = rec.oldest_champion
	if int(oc.get("age", 0)) > 0:
		rv.add_child(_label("👴 Oldest world champion: %s — %d years old (%s)" % [String(oc.name), int(oc.age), String(oc.div)], 23))
	content.add_child(_label("GOAT ranking — quality over quantity", 28, GOLD))
	content.add_child(_label("Wins are priced by who was beaten. A 30-0 man who beat the best outranks a 70-win journeyman farmer.", 21, DIM))
	var goat = sim.goat_ranking()
	for i in mini(10, goat.size()):
		var b: Dictionary = goat[i]
		var id: int = b.id
		var bd = sim.goat_breakdown(b)
		_boxer_card(b, "View  ›", func() -> void: open_boxer(id),
			"GOAT #%d · Legacy %d · %s\n%s\nQuality %d · Titles %d · Longevity %d%s" % [i + 1, int(bd.total), "Retired" if b.retired else "Active",
			" · ".join((bd.reasons as Array).slice(0, 3)), int(bd.quality), int(bd.titles), int(bd.longevity),
			" · Unbeaten %d" % int(bd.unbeaten) if float(bd.unbeaten) > 0.0 else ""])
	var alumni = sim.alumni_list()
	if not alumni.is_empty():
		content.add_child(_label("🎓 Alumni — second careers", 28, GOLD))
		var alv = _panel()
		for ab in alumni.slice(0, 10):
			alv.add_child(_label("%s %s — now %s" % [sim.flag_of(String(ab.nation)), String(ab.name), String(ab.alumni_role)], 22))
	content.add_child(_label("Hall of Fame (retired greats)", 28, GOLD))
	var hof = sim.hall_of_fame()
	if hof.is_empty():
		content.add_child(_label("No retirements yet. Greats will be enshrined here.", 24, DIM))
	for i in mini(15, hof.size()):
		var b2: Dictionary = hof[i]
		var v2 = _panel()
		v2.add_child(_label("%s %s — %s\n%d-%d-%d (%d KO) • Earnings %s • Legacy %d" % [
			sim.flag_of(b2.nation), b2.name, Sim.DIVISIONS[b2.div],
			b2.wins, b2.losses, b2.draws, b2.kos, money_str(int(b2.earnings)),
			int(sim.legacy_score(b2))], 24))
		var retired_wks = sim.retirement_weeks(b2)
		var hof_line = "🏛️ Hall of Fame inductee" if sim.hof_inducted.has(b2.name) else ("🏛️ Hall of Fame eligible now" if sim.hof_eligible(b2) else "Retired %s · Hall of Fame voting after three years retired" % ("%.1f years" % (float(retired_wks) / 52.0) if retired_wks < 900 else "long ago"))
		if int(b2.get("comebacks", 0)) > 0:
			hof_line += " · %d comeback%s" % [int(b2.comebacks), "s" if int(b2.comebacks) != 1 else ""]
		v2.add_child(_label(hof_line, 21, DIM))
		var acc = sim.accolades_of(b2)
		if not acc.is_empty():
			v2.add_child(_label("• " + "\n• ".join(acc.slice(0, 6)), 21, DIM))
		var id2: int = b2.id
		v2.add_child(_button("View record", func() -> void: sel_boxer = id2; screen = "boxer"; refresh()))

# --- Create-a-boxer ---
var create_state: Dictionary = {}

func _screen_create() -> void:
	if create_state.is_empty():
		create_state = {"name": "", "nick": "", "nation": 0, "div": 10, "age": 20,
			"stance": 0, "attrs": {}, "personality": {}, "am_wins": 20, "am_losses": 5, "am_medal": 0}
		for k in Sim.ATTRS: create_state.attrs[k] = 50
		for k in Sim.PERSONALITY: create_state.personality[k] = 50
	_section("Create a Boxer", "560-point attribute budget. Personality is free.")
	_section("Identity")
	var name_edit = _line_edit("Name (blank = random)", create_state.name)
	name_edit.text_changed.connect(func(t: String) -> void: create_state.name = t)
	content.add_child(name_edit)
	var nick_edit = _line_edit("Nickname (optional)", create_state.nick)
	nick_edit.text_changed.connect(func(t: String) -> void: create_state.nick = t)
	content.add_child(nick_edit)
	var icon_edit = _line_edit("Icon image URL (optional, https://… .jpg/.png)", String(create_state.get("icon_url", "")))
	icon_edit.text_changed.connect(func(tx: String) -> void: create_state.icon_url = tx)
	content.add_child(icon_edit)
	content.add_child(_label("🖼️ Paste a direct image link and it becomes his icon on profile, stable and rankings. You can change it later on his Career tab.", 21, DIM))
	var nation_labels: Array = []
	for n in sim.NATIONS:
		nation_labels.append("%s %s" % [sim.flag_of(n), n])
	_option_row("Nationality", nation_labels, create_state.nation, func(i: int) -> void: create_state.nation = i)
	var div_labels: Array = []
	for d in Sim.DIVISIONS.size():
		div_labels.append("%s (%s)" % [Sim.DIVISIONS[d], "200lb+" if d == Sim.DIVISIONS.size() - 1 else "%dlb" % int(Sim.DIV_LIMITS_LB[d])])
	_option_row("Division", div_labels, create_state.div, func(i: int) -> void: create_state.div = i)
	content.add_child(_label("🗺️ Home region follows nationality. On a Regional start he fights around home first and graduates by winning.", 22, DIM))
	_option_row("Stance", ["Orthodox", "Southpaw"], create_state.stance, func(i: int) -> void: create_state.stance = i)
	_section("Amateur")
	_slider_row("Age (any age)", 15, 70, create_state.age, func(v: float) -> void: create_state.age = int(v))
	content.add_child(_label("⚠️ Extreme ages are allowed. A 15-year-old is a child in a man's sport and a 60-year-old will decline fast. Your call.", 22, RED))
	_slider_row("Amateur wins", 0, 396, int(create_state.get("am_wins", 20)), func(v: float) -> void: create_state.am_wins = int(v))
	_slider_row("Amateur losses", 0, 60, int(create_state.get("am_losses", 5)), func(v: float) -> void: create_state.am_losses = int(v))
	_option_row("Amateur medal", ["None", "Bronze", "Silver", "Gold"], int(create_state.get("am_medal", 0)),
		func(i: int) -> void: create_state.am_medal = i)
	content.add_child(_label("🎓 A huge amateur record with a medal brings bigger fights sooner, title shots still need 10 pro bouts.", 22, DIM))
	_section("Attributes")
	var spent = 0
	for k in Sim.ATTRS: spent += int(create_state.attrs[k])
	var budget_label = _label("Points: %d / 560" % spent, 28, GREEN if spent <= 560 else RED)
	content.add_child(budget_label)
	for k in Sim.ATTRS:
		var key: String = k
		_slider_row(key.capitalize().replace("_", " "), 20, 95, int(create_state.attrs[key]),
			func(v: float) -> void:
				create_state.attrs[key] = int(v)
				var s = 0
				for kk in Sim.ATTRS: s += int(create_state.attrs[kk])
				budget_label.text = "Points: %d / 560" % s
				budget_label.add_theme_color_override("font_color", GREEN if s <= 560 else RED))
	_section("Personality", "Temper and low discipline mean fouls and PED temptation.")
	for k in Sim.PERSONALITY:
		var key: String = k
		_slider_row(key.capitalize(), 0, 100, int(create_state.personality[key]),
			func(v: float) -> void: create_state.personality[key] = int(v))
	content.add_child(_button("Randomise Attributes & Personality", func() -> void:
		var r = RandomNumberGenerator.new(); r.randomize()
		var total = 0
		for k in Sim.ATTRS:
			create_state.attrs[k] = r.randi_range(35, 75); total += int(create_state.attrs[k])
		while total > 560:
			var k: String = Sim.ATTRS[r.randi() % Sim.ATTRS.size()]
			if int(create_state.attrs[k]) > 25:
				create_state.attrs[k] = int(create_state.attrs[k]) - 1; total -= 1
		for k in Sim.PERSONALITY:
			create_state.personality[k] = r.randi_range(15, 90)
		refresh()))
	content.add_child(_button("✍  Sign Created Boxer (free)", func() -> void:
		var s = 0
		for k in Sim.ATTRS: s += int(create_state.attrs[k])
		if s > 560:
			sim.add_news("Creation failed: over the 560-point budget.")
			screen = "news"; refresh(); return
		var nation = String(sim.NATIONS[create_state.nation])
		var b = sim.make_boxer(create_state.div, 0.4, create_state.age, nation)
		b.name = create_state.name if create_state.name.strip_edges() != "" else b.name
		b.nick = create_state.nick
		b.stance = ["Orthodox", "Southpaw"][create_state.stance]
		b.attrs = create_state.attrs.duplicate()
		for k in Sim.EXT_ATTRS:
			if not b.attrs.has(k):
				b.attrs[k] = clampi(int(round(float(b.attrs.get("speed", 50)) * 0.6 + float(b.attrs.get("ring_iq", 50)) * 0.4)), 20, 95)
		b.personality = create_state.personality.duplicate()
		b.wins = 0; b.losses = 0; b.draws = 0; b.kos = 0; b.ncs = 0
		b.points = 0.0; b.history = []; b.opinions = {}
		b.am_wins = int(create_state.get("am_wins", 20))
		b.am_losses = int(create_state.get("am_losses", 5))
		b.am_medal = ["", "Bronze", "Silver", "Gold"][int(create_state.get("am_medal", 0))]
		b.pedigree = clampi(int(round(float(b.am_wins) * 0.28 - float(b.am_losses) * 1.2 + float(int(create_state.get("am_medal", 0))) * 12.0)), 0, 99)
		b.points = sim.seed_canvas_points(b)
		for body in sim.bodies() + ["RING"]:
			b.body_points[body] = b.points
		b.boxrec_points = sim.seed_boxrec(b)
		b.contract_weeks = 104
		b.appeal = clampi(int(b.appeal) + (25 if sim.is_elite_amateur(b) else 0), 20, 99)
		b.potential = clampi(sim.overall(b) + 14, 50, 99)
		b.mine = true
		b["icon_url"] = String(create_state.get("icon_url", "")).strip_edges()
		b["icon_data"] = ""
		sim.apply_start_level(b)
		sim.boxers.append(b)
		sim.add_news("%s unveils new signing %s %s at %s." % [sim.gym_name, sim.flag_of(nation), b.name, Sim.DIVISIONS[b.div]])
		create_state = {}
		autosave()
		sel_boxer = b.id; screen = "boxer"; refresh(), Color(0.16, 0.35, 0.20)))

func _option_row(title: String, options: Array, selected: int, cb: Callable, parent: Container = null) -> void:
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var lab = _label(title, 23, DIM)
	lab.custom_minimum_size.x = 196
	lab.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	lab.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(lab)
	var ob = OptionButton.new()
	ob.custom_minimum_size = Vector2(0, 68)
	ob.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ob.clip_text = true
	ob.fit_to_longest_item = false
	ob.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	ob.add_theme_font_size_override("font_size", 25)
	ob.get_popup().add_theme_font_size_override("font_size", 26)
	for st in ["normal", "hover", "pressed", "focus"]:
		ob.add_theme_stylebox_override(st, _style(PANEL2, LINE))
	for o in options: ob.add_item(String(o))
	ob.selected = clampi(selected, 0, maxi(0, options.size() - 1))
	ob.item_selected.connect(cb)
	row.add_child(ob)
	(parent if parent != null else content).add_child(row)

func _slider_row(title: String, lo: float, hi: float, val: float, cb: Callable) -> void:
	var box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	var lab = _label("%s: %d" % [title, int(val)], 25)
	box.add_child(lab)
	var s = HSlider.new()
	s.min_value = lo; s.max_value = hi; s.step = 1; s.value = val
	s.custom_minimum_size = Vector2(0, 58)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Fat thumb for thumbs: 54px gold disc.
	var img = Image.create(44, 44, false, Image.FORMAT_RGBA8)
	for y in 44:
		for x in 44:
			var d = Vector2(x - 22, y - 22).length()
			img.set_pixel(x, y, GOLD if d <= 20.0 else Color(0, 0, 0, 0))
	var tex = ImageTexture.create_from_image(img)
	s.add_theme_icon_override("grabber", tex)
	s.add_theme_icon_override("grabber_highlight", tex)
	var track = StyleBoxFlat.new()
	track.bg_color = LINE
	track.set_corner_radius_all(8)
	track.content_margin_top = 8; track.content_margin_bottom = 8
	s.add_theme_stylebox_override("slider", track)
	var fill = StyleBoxFlat.new()
	fill.bg_color = GOLD
	fill.set_corner_radius_all(8)
	fill.content_margin_top = 8; fill.content_margin_bottom = 8
	s.add_theme_stylebox_override("grabber_area", fill)
	s.add_theme_stylebox_override("grabber_area_highlight", fill)
	s.value_changed.connect(func(v: float) -> void:
		lab.text = "%s: %d" % [title, int(v)]; cb.call(v))
	box.add_child(s)
	content.add_child(box)

func open_boxer(id: int) -> void:
	if screen == "boxer" and sel_boxer != -1 and sel_boxer != id:
		boxer_stack.append(sel_boxer)
	sel_boxer = id
	screen = "boxer"
	boxer_tab = "Overview"
	expanded_bout = ""
	refresh()

# --- Boxer detail / record / fight setup ---
func _screen_boxer() -> void:
	var b = sim.by_id(sel_boxer)
	if b.is_empty():
		content.add_child(_label("Boxer not found.", 26)); return
	if not boxer_stack.is_empty():
		var back_id: int = int(boxer_stack[-1])
		var back_b = sim.by_id(back_id)
		content.add_child(_button("⬅ Back to %s" % (back_b.name if not back_b.is_empty() else "previous boxer"), func() -> void:
			boxer_stack.pop_back()
			sel_boxer = back_id
			expanded_bout = ""
			refresh()))
	var nick0 = " \"%s\"" % b.nick if b.nick != "" else ""
	var hero = HBoxContainer.new()
	hero.add_theme_constant_override("separation", 14)
	content.add_child(hero)
	hero.add_child(_boxer_icon(b, 148))
	var hero_v = VBoxContainer.new()
	hero_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero.add_child(hero_v)
	hero_v.add_child(_label("#%d  %s %s%s" % [sim.rank_of(b), sim.flag_of(b.nation), b.name, nick0], 32, GOLD))
	var belts0 = sim.belts_of(b)
	var champ0 = "👑 UNDISPUTED" if sim.is_undisputed(b) else ("★ " + sim.belt_labels(belts0, b).replace(", ", "/") + " CHAMPION" if not belts0.is_empty() else ("☆ " + sim.belt_labels(b.regional_belts, b).replace(", ", "/") if not b.regional_belts.is_empty() else ""))
	if champ0 != "":
		hero_v.add_child(_label(champ0, 23, GOLD))
	var stars0 = sim.boxer_stars(b)
	hero_v.add_child(_chip_row([
		["%d-%d-%d · %d KO" % [b.wins, b.losses, b.draws, b.kos], TXT],
		["OVR %d" % sim.overall(b), GOLD],
		["★".repeat(stars0) if stars0 > 0 else "unrated", GOLD if stars0 > 0 else DIM],
		[Sim.DIVISIONS[int(b.div)], DIM],
		["%s · %d" % [b.nation, b.age], DIM]]))
	_segmented(["Overview", "Record", "Attrs", "Career"],
		["Overview", "Record", "Attrs", "Career"].find(boxer_tab),
		func(i: int) -> void: boxer_tab = ["Overview", "Record", "Attrs", "Career"][i]; refresh())
	var lb = float(b.weight_kg) * 2.20462
	var stones = int(lb) / 14
	var lbs = int(round(lb)) % 14
	var height_in = float(b.height_cm) / 2.54
	var feet = int(height_in) / 12
	var inches = height_in - float(feet * 12)
	if boxer_tab == "Overview":
		var prof = sim.profile_of(b)
		var pv0 = _panel()
		var wld_row = HBoxContainer.new(); wld_row.add_theme_constant_override("separation", 8)
		for pair in [[int(b.wins), Color(0.10, 0.45, 0.16), "%d KOs" % int(b.kos)],
				[int(b.losses), Color(0.55, 0.12, 0.12), "%d KO losses" % int(prof.ko_losses)],
				[int(b.draws), Color(0.35, 0.55, 0.90), "draws"]]:
			var cell = VBoxContainer.new(); cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var big = _button(str(pair[0]), func() -> void: boxer_tab = "Record"; refresh(), pair[1], "secondary")
			big.custom_minimum_size = Vector2(0, 64); big.add_theme_font_size_override("font_size", 34)
			for st in ["normal", "hover", "pressed"]:
				var bs = big.get_theme_stylebox(st).duplicate() as StyleBoxFlat
				bs.bg_color = pair[1]; big.add_theme_stylebox_override(st, bs)
			cell.add_child(big)
			var cap = _label(String(pair[2]), 20, DIM); cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			cell.add_child(cap)
			wld_row.add_child(cell)
		pv0.add_child(wld_row)
		pv0.add_child(_label("division  %s        status  %s\nbouts  %d        rounds  %d        KOs  %.2f%%\ncareer  %s        debut  %s\nalias  %s        sex  %s %s\nnationality  %s %s        stance  %s\nheight  %d' %.1f\" / %dcm        reach  %.0f\" / %dcm\nresidence  %s%s\nbirth place  %s%s" % [
			String(prof.division), String(prof.status), int(prof.bouts), int(prof.rounds_boxed), float(prof.ko_pct),
			String(prof.career), String(prof.debut),
			String(prof.alias) if String(prof.alias) != "" else "—", "♀" if String(prof.sex) == "female" else "♂", String(prof.sex),
			sim.flag_of(b.nation), String(prof.nationality), String(prof.stance),
			feet, inches, int(round(float(prof.height_cm))), float(prof.reach_cm) / 2.54, int(round(float(prof.reach_cm))),
			sim.flag_of(b.nation) + " " if String(prof.residence) != "" else "", String(prof.residence) if String(prof.residence) != "" else "—",
			sim.flag_of(b.nation) + " " if String(prof.birthplace) != "" else "", String(prof.birthplace) if String(prof.birthplace) != "" else "—"], 22, TXT))
		content.add_child(_label("🗺️ %s circuit • Home region: %s • Circuit wins: %d%s" % [sim.circuit_label(b), String(b.get("region", sim.region_of(String(b.nation)))), int(b.get("circuit_wins", 0)), " • 🏆 Circuit champion" if not sim.regional_champion(int(b.div), String(b.get("region", ""))).is_empty() and int(sim.regional_champion(int(b.div), String(b.get("region", ""))).id) == int(b.id) else ""], 24, GOLD))
		var bio_v = _panel()
		bio_v.add_child(_label("📖 Biography", 26, GOLD))
		bio_v.add_child(_label(sim.organic_bio(b), 22))
		var market: Dictionary = b.get("market", {})
		bio_v.add_child(_label("Persona %s · Heat %d · Marketability %d (charisma %d · menace %d · interviews %d · aura %d)\nPopularity: home %d · world %d · Walking weight %.1f kg, cut skill %d" % [
			String(b.get("persona", "Respectful")), int(b.get("heat", 0)), sim.marketability(b),
			int(market.get("charisma", 50)), int(market.get("menace", 50)), int(market.get("interviews", 50)), int(market.get("aura", 50)),
			int(b.get("pop_home", 0)), int(b.get("pop_world", 0)), float(b.get("walking_kg", b.weight_kg)), int(b.get("cut_skill", 50))], 22, DIM))
		var notes: Array = b.get("footnotes", [])
		if not notes.is_empty():
			bio_v.add_child(_label("Career footnotes\n• " + "\n• ".join(notes.slice(maxi(0, notes.size() - 8))), 22, GOLD))
		if b.mine and not b.retired:
			var hype_btn = _button("📣 Hype him (gamble: win soars, lose craters)", func() -> void:
				var res = sim.hype_fighter(sim.by_id(int(b.id)))
				if not bool(res.get("ok", false)): sim.add_news(String(res.get("reason", "")))
				autosave(); refresh(), PANEL, "gold")
			hype_btn.custom_minimum_size = Vector2(0, 64)
			bio_v.add_child(hype_btn)
		for c in sim.callouts:
			if int(c.to_id) == int(b.id) and b.mine:
				var caller = sim.by_id(int(c.from_id))
				if caller.is_empty(): continue
				var cid: int = int(c.id)
				var co_btn = _button("📣 Answer %s's call-out (crowd interest %d)" % [String(caller.name), int(c.interest)], func() -> void:
					var res = sim.accept_callout(cid)
					if not bool(res.get("ok", false)): sim.add_news(String(res.get("reason", "Cannot book that.")))
					autosave(); refresh(), Color(0.45, 0.16, 0.16))
				co_btn.custom_minimum_size = Vector2(0, 64)
				bio_v.add_child(co_btn)
		content.add_child(_label("%s • Age %d (peak %d) • Potential %d\nDominant hand: %s • Weight %d st. %d lb. (%d lb.)\nHeight %d' %.1f\" • Reach %.1f\"\nFitness %d%% • Morale %d%% • Commitment %d%% • Appeal %d%%" % [
			Sim.DIVISIONS[b.div], b.age, b.peak_age, b.potential, String(b.dominant_hand),
			stones, lbs, int(round(lb)), feet, inches, float(b.reach_cm) / 2.54,
			b.fitness, b.morale, int(b.commitment), b.appeal], 24, DIM))
		var amv = _panel()
		amv.add_child(_label("🎓 Amateur pedigree", 26, GOLD))
		amv.add_child(_label("%s • %d amateur title(s) • Pedigree %d/100%s
	Damage load: %d • Training injuries: %d%s%s" % [
			sim.amateur_label(b), int(b.get("am_titles", 0)), int(b.get("pedigree", 0)),
			" • ⭐ ELITE AMATEUR — bigger fights sooner, 10-bout title rule still applies" if sim.is_elite_amateur(b) else "",
			int(b.get("damage", 0.0)), int(b.get("training_injuries", 0)),
			" • 👋 Farewell fight agreed" if bool(b.get("farewell", false)) else "",
			" • 🏥 " + String(b.get("forced_retirement", "")) if String(b.get("forced_retirement", "")) != "" else ""], 23,
			GOLD if sim.is_elite_amateur(b) else TXT))
		if int(b.get("unavailable_weeks", 0)) > 0:
			content.add_child(_label("⚖️ Unavailable through outside-life trouble: %d weeks." % int(b.unavailable_weeks), 25, RED))
		var ev = _panel()
		ev.add_child(_label("Career earnings", 26, GOLD))
		ev.add_child(_label("Current year: %s\nPrevious year: %s\nCareer total: %s" % [
			money_str(int(b.earnings_year)), money_str(int(b.earnings_prev)), money_str(int(b.earnings))], 23))
		var acc = sim.accolades_of(b)
		if not acc.is_empty():
			var av = _panel()
			av.add_child(_label("Professional accolades", 26, GOLD))
			for a_line in acc:
				av.add_child(_label("• " + String(a_line), 23, GOLD))
		if int(b.banned_weeks) > 0:
			content.add_child(_label("🚫 Serving a drug ban: %d weeks left. Tests passed: %d" % [int(b.banned_weeks), int(b.tests_passed)], 25, RED))
		var prom = sim.promoter_of(b)
		if not prom.is_empty():
			content.add_child(_label("🎩 Promoter: %s (%s) • contract %d wks left • corruption %d%%" % [prom.name, String(prom.get("company", prom.nick)), int(b.get("contract_weeks", 0)), int(prom.corruption)], 23, DIM))
		elif sim.is_free_agent(b):
			content.add_child(_label("🆓 FREE AGENT — no promoter. Sign him before someone else does.", 24, GOLD))
		elif b.mine:
			content.add_child(_label("📄 Your contract: %d weeks left." % int(b.get("contract_weeks", 0)), 23, DIM))
		var my_bout = sim.booked_bout_of(b)
		if not my_bout.is_empty():
			var bopp = sim.by_id(int(my_bout.b) if int(my_bout.a) == int(b.id) else int(my_bout.a))
			var due_in = int(my_bout.week_abs) - sim.abs_week()
			var bv2 = _panel()
			bv2.add_child(_label("📅 BOOKED — %s\nvs %s %s • %d rounds • %s\n%s" % [
				String(my_bout.kind), sim.flag_of(bopp.nation) if not bopp.is_empty() else "", bopp.name if not bopp.is_empty() else "TBA",
				int(my_bout.rounds), String(my_bout.venue),
				"🔔 FIGHT WEEK — step into the ring!" if due_in <= 0 else "Fight night %s. Camp training is doubled." % sim.fmt_date_abs(int(my_bout.week_abs))], 25, GOLD))
			if b.mine and due_in <= 0 and not bopp.is_empty():
				var oid2: int = bopp.id
				bv2.add_child(_button("🔔 FIGHT NOW vs %s" % bopp.name, func() -> void:
					_start_booked_fight(b.id, oid2), Color(0.45, 0.16, 0.16)))
		if int(b.brother_id) != -1:
			var bro = sim.by_id(int(b.brother_id))
			if not bro.is_empty():
				var bv = _panel()
				bv.add_child(_label("👬 Brother: %s %s\n%s • #%d • %d-%d-%d" % [sim.flag_of(bro.nation), bro.name,
					Sim.DIVISIONS[bro.div], sim.rank_of(bro), bro.wins, bro.losses, bro.draws], 24, GOLD))
				var bid: int = bro.id
				bv.add_child(_button("View brother", func() -> void: sel_boxer = bid; refresh()))
	if boxer_tab == "Attrs":
		var v = _panel()
		var scout_lvl = sim.scout_level(b)
		v.add_child(_label("Attributes" + (" (arrows = recent change)" if b.mine else " — scouted ranges, level %d/10" % scout_lvl), 26, GOLD))
		if not b.mine:
			v.add_child(_label("🔭 " + sim.scout_report(b), 22, DIM))
			var scout_btn = _button("🔭 Scout him properly", func() -> void:
				var res = sim.scout_fighter(sim.by_id(int(b.id)))
				if not bool(res.get("ok", false)): sim.add_news(String(res.get("reason", "")))
				autosave(); refresh(), PANEL, "ghost")
			scout_btn.custom_minimum_size = Vector2(0, 64)
			v.add_child(scout_btn)
		var agrid = GridContainer.new()
		agrid.columns = 2
		agrid.add_theme_constant_override("h_separation", 10)
		agrid.add_theme_constant_override("v_separation", 10)
		v.add_child(agrid)
		var display_attrs = ["stamina", "dexterity", "agility", "reflexes", "hand_speed", "strength",
			"toughness", "footwork", "cunning", "guarding", "jab", "cross", "hook", "uppercut",
			"power", "speed", "chin", "defence", "ring_iq", "aggression"]
		for k in display_attrs:
			var val: int = int(b.attrs.get(k, 50))
			var delta = int(b.attr_delta.get(k, 0))
			var arrow = ""
			if delta > 0: arrow = " ⬆%d" % delta
			elif delta < 0: arrow = " ⬇%d" % absi(delta)
			if b.mine or scout_lvl >= 10:
				_stat_chip(agrid, k.capitalize().replace("_", " ") + arrow, val)
			else:
				var band = sim.attr_range(b, k)
				_stat_chip(agrid, "%s  %d-%d" % [k.capitalize().replace("_", " "), int(band[0]), int(band[1])], int((int(band[0]) + int(band[1])) / 2), "range")
		var pv = _panel()
		pv.add_child(_label("Personality", 26, GOLD))
		var pgrid = GridContainer.new()
		pgrid.columns = 2
		pgrid.add_theme_constant_override("h_separation", 10)
		pgrid.add_theme_constant_override("v_separation", 10)
		pv.add_child(pgrid)
		for k in Sim.PERSONALITY:
			_stat_chip(pgrid, k.capitalize(), int(b.personality[k]), "")
		# opinions of past opponents
		if not b.opinions.is_empty():
			var ov2 = _panel()
			ov2.add_child(_label("Opinions of fighters he has faced", 26, GOLD))
			var shown = 0
			for key in b.opinions.keys():
				var opp = sim.by_id(int(key))
				if opp.is_empty(): continue
				var val = int(b.opinions[key])
				ov2.add_child(_label("%s %s — %s" % [sim.flag_of(opp.nation), opp.name,
					String(Sim.OPINION_LABELS.get(val, "Indifferent"))], 23,
					GREEN if val > 0 else (RED if val < 0 else DIM)))
				shown += 1
				if shown >= 12: break
	if boxer_tab == "Record":
		# full record, BoxRec table: date | opponent | opp w-l-d | badge | rounds
		var rv = _panel()
		rv.add_child(_label("Box-Pro %d Bouts — %dW-%dL-%dD-%dNC (%d KO)%s" % [
			int(b.wins) + int(b.losses) + int(b.draws) + int(b.ncs), b.wins, b.losses, b.draws, int(b.ncs), b.kos,
			" • 📊 %s" % (("%d BoxRec pts" % int(round(sim.boxrec_points(b)))) if sim.is_rated(b) else "unrated") if sim.boxrec_ratings() else ""], 27, GOLD))
		var hist: Array = b.history.duplicate()
		hist.reverse()
		if hist.is_empty():
			rv.add_child(_label("No professional bouts yet.", 23, DIM))
		else:
			var head = HBoxContainer.new()
			head.add_theme_constant_override("separation", 5)
			for col in [["date", 118], ["opponent", 150], ["w-l-d", 66], ["result", 96], ["rnd", 48]]:
				var hl = _label(String(col[0]), 21, DIM)
				hl.custom_minimum_size.x = int(col[1])
				head.add_child(hl)
			rv.add_child(head)
		for hi in mini(60, hist.size()):
			var h: Dictionary = hist[hi]
			var row_key = "%d:%d" % [int(b.id), hi]
			var row = HBoxContainer.new()
			row.add_theme_constant_override("separation", 5)
			var date_l = _label(Sim.fmt_date_iso(int(h.year), int(h.week)), 19, TXT)
			date_l.autowrap_mode = TextServer.AUTOWRAP_OFF
			date_l.custom_minimum_size.x = 118
			date_l.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			row.add_child(date_l)
			var opp_flag = (sim.flag_of(String(h.opp_nation)) + " ") if h.has("opp_nation") else ""
			var opp_text = opp_flag + String(h.opp_name) + (" ★" if bool(h.get("title", false)) else "")
			var linked = sim.resolve_record_opponent(h, int(b.id))
			if not linked.is_empty():
				var lid: int = int(linked.id)
				var opp_btn = _button(opp_text + " ›", func() -> void: open_boxer(lid), Color(0.13, 0.16, 0.24))
				opp_btn.custom_minimum_size = Vector2(170, 60)
				opp_btn.size_flags_stretch_ratio = 3.0
				opp_btn.autowrap_mode = TextServer.AUTOWRAP_OFF
				opp_btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
				opp_btn.add_theme_font_size_override("font_size", 22)
				opp_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
				row.add_child(opp_btn)
			else:
				var opp_l = _label(opp_text, 23, DIM) # invented seeded name: greyed, no page to open
				opp_l.custom_minimum_size.x = 170
				opp_l.size_flags_stretch_ratio = 3.0
				opp_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				opp_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				row.add_child(opp_l)
			var wld = HBoxContainer.new()
			wld.add_theme_constant_override("separation", 3)
			wld.custom_minimum_size.x = 72
			wld.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			for pair in [[int(h.get("opp_w", 0)), GREEN], [int(h.get("opp_l", 0)), RED], [int(h.get("opp_d", 0)), Color(0.45, 0.65, 1.0)]]:
				var wl = _label(str(pair[0]), 21, pair[1])
				wl.autowrap_mode = TextServer.AUTOWRAP_OFF
				wl.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
				wld.add_child(wl)
			row.add_child(wld)
			var badge_btn = _button(Sim.result_badge(h), func() -> void:
				expanded_bout = "" if expanded_bout == row_key else row_key
				refresh(),
				Color(0.10, 0.45, 0.16) if String(h.result) == "W" else (Color(0.55, 0.12, 0.12) if String(h.result) == "L" else Color(0.30, 0.30, 0.34)))
			badge_btn.custom_minimum_size = Vector2(104, 60)
			badge_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			badge_btn.add_theme_font_size_override("font_size", 20)
			for st in ["normal", "hover", "pressed"]:
				var bsb = badge_btn.get_theme_stylebox(st).duplicate() as StyleBoxFlat
				bsb.content_margin_left = 4; bsb.content_margin_right = 4
				badge_btn.add_theme_stylebox_override(st, bsb)
			badge_btn.autowrap_mode = TextServer.AUTOWRAP_OFF
			row.add_child(badge_btn)
			var rounds_l = _label("%d/%d" % [int(h.round), int(h.get("rounds_total", h.round))], 22, TXT)
			rounds_l.autowrap_mode = TextServer.AUTOWRAP_OFF
			rounds_l.custom_minimum_size.x = 52
			rounds_l.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			row.add_child(rounds_l)
			var chev = _button("+" if expanded_bout != row_key else "–", func() -> void:
				expanded_bout = "" if expanded_bout == row_key else row_key
				refresh())
			chev.custom_minimum_size = Vector2(44, 60)
			chev.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			row.add_child(chev)
			rv.add_child(row)
			var form_dots = ""
			for r0 in sim.form_before(b, hi):
				form_dots += {"W": "🟢", "L": "🔴", "D": "🔵"}.get(String(r0), "⚪")
			var sub_line = "%.1f kg vs %.1f kg" % [float(h.get("weight_kg", b.weight_kg)), float(h.get("opp_weight_kg", b.weight_kg))]
			if form_dots != "": sub_line += "  ·  " + form_dots
			if int(h.get("stars", 0)) > 0: sub_line += "  ·  " + sim.stars_text(int(h.stars))
			var venue_txt = String(h.get("venue", ""))
			if venue_txt != "": sub_line += "  ·  " + venue_txt
			var sub_l = _label(sub_line, 20, DIM)
			sub_l.autowrap_mode = TextServer.AUTOWRAP_OFF
			sub_l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			rv.add_child(sub_l)
			if expanded_bout == row_key:
				var belts_h: Array = h.get("belts", [])
				var detail = "%s • %s" % [String(h.get("div", "")), String(h.method)]
				if not belts_h.is_empty(): detail += "\n🏆 For the %s title(s)" % ", ".join(belts_h)
				if String(h.get("venue", "")) != "": detail += "\n🏟️ %s" % String(h.venue)
				if String(h.get("scores", "")) != "": detail += "\n🧑‍⚖️ Judges: %s" % String(h.scores)
				if String(h.get("referee", "")) != "": detail += " • Referee %s" % String(h.referee)
				if int(h.get("purse", 0)) > 0: detail += "\n💰 Purse %s" % money_str(int(h.purse))
				if int(h.get("stars", 0)) > 0:
					detail += "\n%s bout" % sim.stars_text(int(h.stars))
					var prev = int(h.get("stars_preview", h.get("stars", 0)))
					if prev != int(h.stars): detail += " (billed %s, re-rated after the fight)" % sim.stars_text(prev)
				if String(h.get("notes", "")) != "": detail += "\n📝 %s" % String(h.notes)
				detail += "\nOpponent record on the night: %d-%d-%d" % [int(h.get("opp_w", 0)), int(h.get("opp_l", 0)), int(h.get("opp_d", 0))]
				rv.add_child(_label(detail, 22, DIM))
	if boxer_tab == "Career":
		_icon_editor_panel(b)
	if boxer_tab == "Career" or (boxer_tab == "Overview" and not b.mine):
		if b.mine:
			content.add_child(_label("Training focus (applies each week)", 26, GOLD))
			var grid = GridContainer.new(); grid.columns = 2
			grid.add_theme_constant_override("h_separation", 10)
			grid.add_theme_constant_override("v_separation", 10)
			content.add_child(grid)
			for t in Sim.TRAINING:
				var tt: String = t
				var btn = _button(t, func() -> void: b.training = tt; autosave(); refresh(),
					Color(0.35, 0.28, 0.10) if b.training == t else PANEL)
				btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				grid.add_child(btn)
			content.add_child(_label("🍽️ Diet plan", 26, GOLD))
			var dinfo = sim.diet_info(String(b.diet))
			content.add_child(_label("Current: %s — %s/week. %s" % [b.diet, money_str(int(dinfo.cost)), String(dinfo.desc)], 23, DIM))
			var dgrid = GridContainer.new(); dgrid.columns = 2
			dgrid.add_theme_constant_override("h_separation", 10)
			dgrid.add_theme_constant_override("v_separation", 10)
			content.add_child(dgrid)
			for dname in Sim.DIETS:
				var dd: String = dname
				var dbtn = _button("%s\n%s/wk" % [dname, money_str(int(sim.diet_info(dname).cost))],
					func() -> void:
						b.diet = dd
						sim.add_news("%s switches to the %s diet." % [b.name, dd])
						autosave(); refresh(),
					Color(0.35, 0.28, 0.10) if b.diet == dname else PANEL)
				dbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				dgrid.add_child(dbtn)
			# PED risk button
			if bool(b.ped_using):
				content.add_child(_label("💉 He is on a PED cycle (week %d). Boosted power and stamina. Every test is a coin flip with his career." % int(b.ped_weeks), 24, RED))
				content.add_child(_button("Stop the PED cycle", func() -> void:
					b.ped_using = false; b.ped_weeks = 0; autosave(); refresh(), Color(0.16, 0.35, 0.20)))
			elif int(b.banned_weeks) == 0:
				content.add_child(_button("💉 Put him on PEDs (risky)", func() -> void:
					b.ped_using = true; b.ped_weeks = 0
					sim.add_news("Whispers in the gym about %s's sudden gains..." % b.name)
					autosave(); refresh(), Color(0.40, 0.16, 0.16)))
			content.add_child(_label("Challenge an opponent", 28, GOLD))
			if not sim.available(b):
				content.add_child(_label("Unavailable: %s. Advance weeks." % sim.unavailable_reason(b), 24, RED))
			else:
				var r = sim.rankings(b.div)
				for opp in r:
					if opp.id == b.id or opp.mine: continue
					var check = sim.challenge_check(b, opp)
					var orank = sim.rank_of(opp)
					# Show the ladder around him plus champions, with reasons when blocked.
					if absi(orank - sim.rank_of(b)) > 16 and not sim.is_champion(opp): continue
					var ov = _panel()
					ov.add_child(_label(boxer_line(opp), 23, GOLD if sim.is_champion(opp) else TXT))
					var op = sim.opinion_of(b, opp.id)
					var op_text = ""
					if int(b.brother_id) == opp.id: op_text = "👬 His brother. "
					elif op <= -1: op_text = "🔥 Grudge rematch, bigger purse. "
					elif op >= 1: op_text = "🤝 Mutual respect. "
					if sim.is_undefeated(b) and sim.is_undefeated(opp): op_text += "🔥 Undefeated vs undefeated! "
					var stakes = sim.stakes_for(b, opp)
					var stake_label = "%d rounds • %s" % [sim.rounds_for(b, opp, stakes), String(check.get("kind", "Bout"))]
					if not stakes.is_empty():
						stake_label = "%d rounds for the %s %s title(s)" % [sim.rounds_for(b, opp, stakes), sim.belt_labels(stakes, opp), Sim.DIVISIONS[b.div]]
					ov.add_child(_label("%sPurse %s • %s • %s bout%s" % [op_text, money_str(sim.purse_for(b, opp)), stake_label, sim.stars_text(sim.bout_stars(b, opp)),
						" • opp %s" % (("%d pts" % int(round(sim.boxrec_points(opp)))) if sim.is_rated(opp) else "unrated") if sim.boxrec_ratings() else ""], 22, DIM))
					if bool(check.ok):
						var oid: int = opp.id
						var weeks_ahead = 6 if not stakes.is_empty() else 4
						ov.add_child(_button("📅 Book fight vs %s (%s)" % [opp.name, sim.fmt_date_abs(sim.abs_week() + weeks_ahead)], func() -> void:
							var bout = sim.book_bout(sim.by_id(b.id), sim.by_id(oid), weeks_ahead)
							if bout.is_empty(): sim.add_news("Booking refused by the sanctioning bodies.")
							autosave(); refresh(), Color(0.40, 0.16, 0.16)))
					else:
						ov.add_child(_label(String(check.reason), 22, RED))
				# Cross-division superfight + weight move
				content.add_child(_label("⚖️ Weight & superfights", 28, GOLD))
				content.add_child(_label("Former/current champions can cross divisions to challenge a champion there. It takes promoter money: check Promoters for offers, or pay the sanctioning fee yourself.", 22, DIM))
				var frame_bounds = sim.frame_div_bounds(b)
				content.add_child(_label("Frame: natural %s, can carry %s to %s. Division moves need 78 weeks between them." % [Sim.DIVISIONS[sim.natural_div_of(b)], Sim.DIVISIONS[int(frame_bounds[0])], Sim.DIVISIONS[int(frame_bounds[1])]], 22, DIM))
				var mv = GridContainer.new(); mv.columns = 2
				mv.add_theme_constant_override("h_separation", 10)
				mv.add_theme_constant_override("v_separation", 10)
				content.add_child(mv)
				if int(b.div) > 0:
					var down_btn = _button("⬇ Move down to %s" % Sim.DIVISIONS[int(b.div) - 1], func() -> void:
						sim.move_division(b, int(b.div) - 1, "your call"); autosave(); refresh())
					down_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					mv.add_child(down_btn)
				if int(b.div) < Sim.DIVISIONS.size() - 1:
					var up_btn = _button("⬆ Move up to %s" % Sim.DIVISIONS[int(b.div) + 1], func() -> void:
						sim.move_division(b, int(b.div) + 1, "your call"); autosave(); refresh())
					up_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					mv.add_child(up_btn)
				for d in [int(b.div) - 1, int(b.div) + 1]:
					if d < 0 or d >= Sim.DIVISIONS.size(): continue
					for body in sim.bodies():
						var holder = sim.by_id(sim.champion_of(d, body))
						if holder.is_empty() or holder.mine: continue
						var sv = _panel()
						sv.add_child(_label("👑 %s champion: %s %s (%s)\n%d-%d-%d (%d KO)" % [Sim.DIVISIONS[d], sim.flag_of(holder.nation), holder.name, sim.belt_label(body, holder), holder.wins, holder.losses, holder.draws, holder.kos], 23, GOLD))
						var fee = 250000 + sim.purse_for(b, holder) * 2
						var worthy = sim.is_champion(b) or not b.undisputed_divs.is_empty() or bool(b.get("former_champion", false))
						if not worthy:
							sv.add_child(_label("Only current/former champions get cross-division title shots. Win a belt first.", 22, RED))
						elif int(holder.booked_bout) != -1:
							sv.add_child(_label(sim.unavailable_reason(holder), 22, RED))
						else:
							var hid: int = holder.id
							sv.add_child(_button("🎩 SUPERFIGHT vs %s — fee %s" % [holder.name, money_str(fee)], func() -> void:
								if sim.money < fee:
									sim.add_news("Not enough money for the superfight fee. Rich promoters may offer it instead.")
								else:
									sim.money -= fee
									sim.book_bout(sim.by_id(b.id), sim.by_id(hid), 8, "SUPERFIGHT", 5.0, -1, true)
								autosave(); refresh(), Color(0.40, 0.30, 0.10)))
						break
			content.add_child(_label("👋 Retirement", 26, GOLD))
			content.add_child(_label("Recommend he hangs them up. Age, form, damage, injuries, money and pride all count. He can refuse.", 22, DIM))
			content.add_child(_button("Recommend retirement", func() -> void:
				var r = sim.recommend_retirement(b, false)
				sim.add_news(String(r.msg))
				autosave(); refresh(), Color(0.35, 0.28, 0.10)))
			content.add_child(_button("Recommend retirement after a farewell fight", func() -> void:
				var r2 = sim.recommend_retirement(b, true)
				sim.add_news(String(r2.msg))
				autosave(); refresh(), Color(0.35, 0.28, 0.10)))
			content.add_child(_button("📄 Renew contract (2 years, %s)" % money_str(sim.signing_fee(b) / 2), func() -> void:
				var cost = sim.signing_fee(b) / 2
				if sim.money >= cost:
					sim.money -= cost; b.contract_weeks = 104; b.morale = clampi(int(b.morale) + 6, 0, 100)
					sim.add_news("📄 %s renews with %s for two years (%s)." % [b.name, sim.gym_name, money_str(cost)])
				else:
					sim.add_news("Not enough money to renew %s." % b.name)
				autosave(); refresh(), Color(0.16, 0.35, 0.20)))
			content.add_child(_button("Release from stable", func() -> void:
				sim.release_to_free_agency(b, "released by %s" % sim.gym_name)
				autosave(); screen = "stable"; refresh(), Color(0.35, 0.16, 0.16)))
		else:
			var fee = sim.signing_fee(b)
			if int(b.banned_weeks) > 0:
				content.add_child(_label("Serving a drug ban. Nobody signs him until it ends.", 24, RED))
			elif sim.is_free_agent(b) or sim.rank_of(b) >= 18:
				content.add_child(_button("✍️ Sign %s for %s%s" % [b.name, money_str(fee), " (free agent)" if sim.is_free_agent(b) else " (promoter buyout)"], func() -> void:
					if not sim.sign_boxer(b):
						sim.add_news("Not enough money to sign %s." % b.name); screen = "news"
					autosave(); refresh(),
					Color(0.16, 0.35, 0.20)))
			else:
				content.add_child(_label("Under a promoter contract and too highly ranked to buy out. Wait for his deal to expire, or beat him to take his place.", 24, DIM))
	if boxer_tab == "Career":
		_v3_boxer_panel(b)
		if sim.is_sandbox():
			_sandbox_boxer_panel(b)


func _sb_grid_btn(grid: GridContainer, text: String, cb: Callable, col: Color = PANEL) -> void:
	var btn = _button(text, cb, col)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.add_theme_font_size_override("font_size", 23)
	btn.custom_minimum_size = Vector2(0, 64)
	grid.add_child(btn)

func _screen_sandbox() -> void:
	_section("🧪 Sandbox", "You run the sport. CPU keeps running as normal.")
	var a = sim.by_id(sb_a)
	var b = sim.by_id(sb_b)
	var mv = _panel()
	mv.add_child(_label("🎩 MATCHMAKER", 28, GOLD))
	mv.add_child(_label("Corner A: %s\nCorner B: %s" % [
		"%s %s (%s, %d-%d-%d)" % [sim.flag_of(a.nation), a.name, Sim.DIVISIONS[int(a.div)], a.wins, a.losses, a.draws] if not a.is_empty() else "pick below",
		"%s %s (%s, %d-%d-%d)" % [sim.flag_of(b.nation), b.name, Sim.DIVISIONS[int(b.div)], b.wins, b.losses, b.draws] if not b.is_empty() else "pick below"], 25, GOLD))
	_option_row("Rounds", ["4", "6", "8", "10", "12"], [4, 6, 8, 10, 12].find(sb_rounds),
		func(i: int) -> void: sb_rounds = [4, 6, 8, 10, 12][i])
	var belt_opts: Array = [""] + sim.bodies() + (["RING"] if sim.is_real_world() else []) + Sim.REGIONAL_BELTS
	var belt_labels: Array = ["No belt"]
	for belt in belt_opts.slice(1): belt_labels.append(sim.belt_label(String(belt)) + " title")
	_option_row("Belt at stake", belt_labels, maxi(0, belt_opts.find(sb_belt)),
		func(i: int) -> void: sb_belt = String(belt_opts[i]))
	var venues = sim.all_venues()
	var venue_names: Array = ["Promoter picks"]
	for v in venues: venue_names.append(String(v.name))
	_option_row("Venue", venue_names, maxi(0, venue_names.find(sb_venue)),
		func(i: int) -> void: sb_venue = "" if i == 0 else String(venue_names[i]))
	_option_row("Book ahead (weeks)", ["1", "2", "4", "6", "8"], [1, 2, 4, 6, 8].find(sb_weeks),
		func(i: int) -> void: sb_weeks = [1, 2, 4, 6, 8][i])
	if not a.is_empty() and not b.is_empty() and a.id != b.id:
		mv.add_child(_button("📅 BOOK %s vs %s — %d rounds" % [a.name, b.name, sb_rounds], func() -> void:
			var stakes: Array = [sb_belt] if sb_belt != "" else []
			var bout = sim.sandbox_book(sim.by_id(sb_a), sim.by_id(sb_b), sb_rounds, stakes, sb_venue, sb_weeks)
			if bout.is_empty(): sim.add_news("🧪 Booking refused.")
			autosave(); screen = "cards"; refresh(), Color(0.45, 0.16, 0.16)))
	else:
		mv.add_child(_label("Pick two different fighters below.", 23, DIM))
	_section("Pick fighters")
	var sb_div_labels: Array = []
	for d in Sim.DIVISIONS.size(): sb_div_labels.append(Sim.DIVISIONS[d])
	_option_row("Division", sb_div_labels, sel_div, func(i: int) -> void: sel_div = i; refresh())
	for opp in sim.rankings(sel_div).slice(0, 20):
		var v = _panel()
		v.add_child(_label(boxer_line(opp) + ("  [YOURS]" if opp.mine else ""), 24, GOLD if sim.is_champion(opp) else TXT))
		var oid: int = opp.id
		var row = GridContainer.new()
		row.columns = 3
		row.add_theme_constant_override("h_separation", 8)
		v.add_child(row)
		_sb_grid_btn(row, "Set A", func() -> void: sb_a = oid; refresh(), Color(0.16, 0.35, 0.20))
		_sb_grid_btn(row, "Set B", func() -> void: sb_b = oid; refresh(), Color(0.40, 0.16, 0.16))
		_sb_grid_btn(row, "God-controls", func() -> void: sel_boxer = oid; screen = "boxer"; refresh(), Color(0.35, 0.20, 0.40))
	content.add_child(_button("← Back to Stable", func() -> void: screen = "stable"; refresh()))

## Per-fighter sandbox god-controls, shown on the boxer page in Sandbox.
func _sandbox_boxer_panel(b: Dictionary) -> void:
	_section("🧪 Sandbox controls")
	var v = _panel()
	var g_belts = _expandable("Belts — demote, vacate, award", "sb_belts_%d" % int(b.id), v, true)
	if g_belts == null: g_belts = VBoxContainer.new()
	var g_body = _expandable("Body & career — injure, heal, retire, move", "sb_body_%d" % int(b.id), v)
	if g_body == null: g_body = VBoxContainer.new()
	var g_edit = _expandable("Edit — attributes, morale, age, record, money", "sb_edit_%d" % int(b.id), v)
	if g_edit == null: g_edit = VBoxContainer.new()
	var g_life = _expandable("Transfers & life events", "sb_life_%d" % int(b.id), v)
	if g_life == null: g_life = VBoxContainer.new()
	var held = sim.held_titles(b)
	if not held.is_empty():
		for title in held:
			var belt: String = String(title[1])
			var bl = sim.belt_label(belt, b)
			var row = GridContainer.new(); row.columns = 2
			row.add_theme_constant_override("h_separation", 8)
			g_belts.add_child(row)
			_sb_grid_btn(row, "⬇ Demote: strip %s" % bl, func() -> void:
				var r = sim.sandbox_strip(b, belt, false)
				sim.add_news(String(r.msg)); autosave(); refresh(), Color(0.45, 0.16, 0.16))
			_sb_grid_btn(row, "Vacate %s (elevate next)" % bl, func() -> void:
				var r2 = sim.sandbox_strip(b, belt, true)
				sim.add_news(String(r2.msg)); autosave(); refresh())
	else:
		g_belts.add_child(_label("Holds no belt. Award one:", 22, DIM))
	var award_grid = GridContainer.new(); award_grid.columns = 3
	award_grid.add_theme_constant_override("h_separation", 8)
	g_belts.add_child(award_grid)
	for belt2 in sim.bodies() + (["RING"] if sim.is_real_world() else []) + Sim.REGIONAL_BELTS:
		var bb: String = String(belt2)
		_sb_grid_btn(award_grid, "👑 %s" % sim.belt_label(bb, b).replace("Intercontinental", "Intercont."), func() -> void:
			var r3 = sim.sandbox_award(b, bb)
			sim.add_news(String(r3.msg)); autosave(); refresh(), Color(0.35, 0.28, 0.10))
	var grid = GridContainer.new(); grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	g_body.add_child(grid)
	var grid_edit = GridContainer.new(); grid_edit.columns = 2
	grid_edit.add_theme_constant_override("h_separation", 8)
	grid_edit.add_theme_constant_override("v_separation", 8)
	g_edit.add_child(grid_edit)
	var grid_life = GridContainer.new(); grid_life.columns = 2
	grid_life.add_theme_constant_override("h_separation", 8)
	grid_life.add_theme_constant_override("v_separation", 8)
	g_life.add_child(grid_life)
	_sb_grid_btn(grid, "🤕 Injure (6 wks)", func() -> void: sim.sandbox_injure(b, 6); autosave(); refresh())
	_sb_grid_btn(grid, "🏥 Injure badly (26 wks)", func() -> void: sim.sandbox_injure(b, 26); autosave(); refresh(), Color(0.45, 0.16, 0.16))
	_sb_grid_btn(grid, "✨ Heal fully", func() -> void: sim.sandbox_heal(b); autosave(); refresh(), Color(0.16, 0.35, 0.20))
	if b.retired:
		_sb_grid_btn(grid, "🔙 Unretire", func() -> void: sim.sandbox_unretire(b); autosave(); refresh(), Color(0.16, 0.35, 0.20))
	else:
		_sb_grid_btn(grid, "👋 Force retirement", func() -> void: sim.sandbox_retire(b); autosave(); refresh(), Color(0.45, 0.16, 0.16))
	if int(b.div) > 0:
		_sb_grid_btn(grid, "⬇ Move to %s" % Sim.DIVISIONS[int(b.div) - 1], func() -> void: sim.sandbox_move_division(b, int(b.div) - 1); autosave(); refresh())
	if int(b.div) < Sim.DIVISIONS.size() - 1:
		_sb_grid_btn(grid, "⬆ Move to %s" % Sim.DIVISIONS[int(b.div) + 1], func() -> void: sim.sandbox_move_division(b, int(b.div) + 1); autosave(); refresh())
	_sb_grid_btn(grid_edit, "📈 Attributes +5", func() -> void: sim.sandbox_edit(b, "attrs", 5); autosave(); refresh())
	_sb_grid_btn(grid_edit, "📉 Attributes -5", func() -> void: sim.sandbox_edit(b, "attrs", -5); autosave(); refresh())
	_sb_grid_btn(grid_edit, "😄 Morale +20", func() -> void: sim.sandbox_edit(b, "morale", 20); autosave(); refresh())
	_sb_grid_btn(grid_edit, "😖 Morale -20", func() -> void: sim.sandbox_edit(b, "morale", -20); autosave(); refresh())
	_sb_grid_btn(grid_edit, "🎂 Age +1", func() -> void: sim.sandbox_edit(b, "age", 1); autosave(); refresh())
	_sb_grid_btn(grid_edit, "🧒 Age -1", func() -> void: sim.sandbox_edit(b, "age", -1); autosave(); refresh())
	_sb_grid_btn(grid_edit, "✅ Record +1 win", func() -> void: sim.sandbox_edit(b, "win", 1); autosave(); refresh())
	_sb_grid_btn(grid_edit, "❌ Record +1 loss", func() -> void: sim.sandbox_edit(b, "loss", 1); autosave(); refresh())
	_sb_grid_btn(grid_edit, "💰 +£100k (gym + him)", func() -> void: sim.sandbox_edit(b, "money", 100000); autosave(); refresh())
	_sb_grid_btn(grid_edit, "💸 -£100k", func() -> void: sim.sandbox_edit(b, "money", -100000); autosave(); refresh())
	_sb_grid_btn(grid_life, "✍️ Transfer to my stable", func() -> void: sim.sandbox_transfer(b, -2); autosave(); refresh(), Color(0.16, 0.35, 0.20))
	_sb_grid_btn(grid_life, "🆓 Release to free agency", func() -> void: sim.sandbox_transfer(b, -1); autosave(); refresh())
	for pr in sim.promoters.slice(0, 4):
		var pid: int = int(pr.id)
		_sb_grid_btn(grid_life, "🎩 To %s" % String(pr.get("company", pr.name)), func() -> void: sim.sandbox_transfer(b, pid); autosave(); refresh())
	_sb_grid_btn(grid_life, "🚑 Life event: accident", func() -> void: sim.sandbox_life_event(b, "accident"); autosave(); refresh())
	_sb_grid_btn(grid_life, "⚖️ Life event: legal", func() -> void: sim.sandbox_life_event(b, "legal"); autosave(); refresh())
	_sb_grid_btn(grid_life, "🍾 Life event: fame", func() -> void: sim.sandbox_life_event(b, "fame"); autosave(); refresh())
	_sb_grid_btn(grid_life, "👶 Life event: family", func() -> void: sim.sandbox_life_event(b, "family"); autosave(); refresh())
	_sb_grid_btn(grid_life, "💉 Fail drug test", func() -> void: sim.sandbox_drug_fail(b); autosave(); refresh(), Color(0.45, 0.16, 0.16))
	_sb_grid_btn(grid_life, "🎩 Book him in Matchmaker", func() -> void: sb_a = int(b.id); screen = "sandbox"; refresh(), Color(0.35, 0.20, 0.40))

var editor_state: Dictionary = {}
var expanded_bout: String = "" # "boxerid:index" record row expanded
var boxer_tab: String = "Overview" # v3.2 boxer page tabs
var ui_open: Dictionary = {} # v3.2 expandable sections

func _screen_promoters() -> void:
	_section("📨 Offers", "Accept, decline, or negotiate and risk them walking.")
	if String(sim.get("last_offer_msg")) != "":
		var msg_panel = _panel()
		msg_panel.add_child(_label(String(sim.last_offer_msg), 24, GOLD))
	if sim.offers.is_empty():
		content.add_child(_label("No offers right now. Advance the calendar, win fights, and the phone will ring. Champions and undefeated men get the biggest calls.", 24, DIM))
	else:
		for o in sim.offers:
			var mine = sim.by_id(int(o.mine_id)); var opp = sim.by_id(int(o.opp_id))
			if mine.is_empty() or opp.is_empty(): continue
			var v = _panel()
			var stakes: Array = o.get("stakes", [])
			var expiry = int(o.get("expires_abs", sim.abs_week())) - sim.abs_week()
			v.add_child(_label("%s%s" % [String(o.get("kind", "Bout")).to_upper(),
				"  ⚡SHORT NOTICE" if bool(o.get("short_notice", false)) else ""], 27, GOLD))
			v.add_child(_label("%s offers:\n%s %s (#%d, %s, %d-%d-%d) vs %s %s (#%d, %s, %d-%d-%d)" % [
				String(o.get("from_name", "A promoter")),
				sim.flag_of(mine.nation), mine.name, sim.rank_of(mine), sim.tier_of(mine), mine.wins, mine.losses, mine.draws,
				sim.flag_of(opp.nation), opp.name, sim.rank_of(opp), sim.tier_of(opp), opp.wins, opp.losses, opp.draws], 24))
			v.add_child(_label("Purse %s (signing money %s) • %d rounds • %s %s %s\nFight night %s • Offer expires %s%s\n%s" % [
				money_str(int(o.purse)), money_str(int(o.purse) / 4), int(o.get("rounds", 8)),
				String(o.get("venue", "TBA")), String(o.get("venue_flag", "")), "★".repeat(int(o.get("stars", 3))),
				sim.fmt_date_abs(sim.abs_week() + int(o.weeks)), sim.fmt_date_abs(sim.abs_week() + maxi(0, expiry)),
				"\nFor the %s title(s)" % ", ".join(stakes) if not stakes.is_empty() else "",
				String(o.get("note", ""))], 23, DIM))
			var oid: int = int(o.id)
			var orow = GridContainer.new(); orow.columns = 3
			orow.add_theme_constant_override("h_separation", 8)
			v.add_child(orow)
			orow.add_child(_button("✅ Accept", func() -> void:
				sim.accept_offer(oid); autosave(); refresh(), Color(0.16, 0.35, 0.20)))
			orow.add_child(_button("🤝 Negotiate", func() -> void:
				var res = sim.negotiate_offer(oid)
				sim.add_news(String(res.msg)); autosave(); refresh(), Color(0.35, 0.28, 0.10)))
			orow.add_child(_button("❌ Decline", func() -> void:
				sim.decline_offer(oid); autosave(); refresh(), Color(0.35, 0.16, 0.16)))
	content.add_child(_label("🎩 Promoters", 30, GOLD))
	content.add_child(_label("Uncontrollable rich elites. They pick champions, bankroll superfights, pay step-aside money, poach free agents, and the corrupt ones bend the sport.", 23, DIM))
	for pr in sim.promoters:
		var v = _panel()
		var signed_names: Array = []
		for sid in pr.get("stable", []):
			var sb = sim.by_id(int(sid))
			if not sb.is_empty() and not sb.retired: signed_names.append(sb.name)
		v.add_child(_label("%s (%s)\nWealth %s • Corruption %d%% • Offers made %d%s" % [
			String(pr.name), String(pr.get("company", pr.nick)), money_str(int(pr.wealth)), int(pr.corruption), int(pr.offers_made),
			"\nSigned: " + ", ".join(signed_names.slice(0, 5)) if not signed_names.is_empty() else ""], 24,
			RED if int(pr.corruption) >= 60 else TXT))
	content.add_child(_button("← Back to Stable", func() -> void: screen = "stable"; refresh()))

func _screen_editor() -> void:
	if editor_state.is_empty():
		editor_state = {"belt_name": "", "belt_div": 0, "belt_colour": 0,
			"venue_name": "", "venue_city": "", "venue_nation": 0, "venue_stars": 3, "venue_capacity": 10000}
	_section("🏅 Belts & Stadiums", "They enter the world immediately.")
	content.add_child(_label("New belt", 28, GOLD))
	var belt_edit = _line_edit("Belt name (e.g. Athens Crown)", editor_state.belt_name)
	belt_edit.text_changed.connect(func(t: String) -> void: editor_state.belt_name = t)
	content.add_child(belt_edit)
	_option_row("Belt division", ["All divisions"] + Sim.DIVISIONS, editor_state.belt_div,
		func(i: int) -> void: editor_state.belt_div = i)
	_option_row("Belt colour", ["Gold", "Red", "Blue", "Green", "Purple", "Black"], editor_state.belt_colour,
		func(i: int) -> void: editor_state.belt_colour = i)
	content.add_child(_button("🏅 Create belt", func() -> void:
		var div = int(editor_state.belt_div) - 1
		var colours = ["#e8b830", "#c03030", "#3050c0", "#2a9a4a", "#7a3aa0", "#222222"]
		var cb = sim.add_custom_belt(editor_state.belt_name, div, colours[int(editor_state.belt_colour)])
		if cb.is_empty(): sim.add_news("Belt needs a name.")
		else: editor_state.belt_name = ""
		autosave(); refresh(), Color(0.35, 0.28, 0.10)))
	if not sim.custom_belts.is_empty():
		var bv = _panel()
		bv.add_child(_label("Your belts", 26, GOLD))
		for cb in sim.custom_belts:
			var divs: Array = range(8) if int(cb.div) == -1 else [int(cb.div)]
			for d in divs:
				var holder = sim.by_id(sim.champion_of(d, String(cb.name)))
				bv.add_child(_label("%s %s: %s" % [String(cb.name), Sim.DIVISIONS[d],
					"%s %s" % [sim.flag_of(holder.nation), holder.name] if not holder.is_empty() else "vacant"], 23, GOLD))
	content.add_child(_label("New stadium", 28, GOLD))
	var venue_edit = _line_edit("Stadium name (e.g. Panathenaic Arena)", editor_state.venue_name)
	venue_edit.text_changed.connect(func(t: String) -> void: editor_state.venue_name = t)
	content.add_child(venue_edit)
	var city_edit = _line_edit("City", editor_state.venue_city)
	city_edit.text_changed.connect(func(t: String) -> void: editor_state.venue_city = t)
	content.add_child(city_edit)
	var nation_labels: Array = []
	for n in sim.NATIONS:
		nation_labels.append("%s %s" % [sim.flag_of(n), n])
	_option_row("Country", nation_labels, editor_state.venue_nation,
		func(i: int) -> void: editor_state.venue_nation = i)
	_slider_row("Star rating", 1, 5, editor_state.venue_stars, func(v: float) -> void: editor_state.venue_stars = int(v))
	_slider_row("Capacity", 1000, 60000, editor_state.venue_capacity, func(v: float) -> void: editor_state.venue_capacity = int(v))
	content.add_child(_button("🏟️ Open stadium", func() -> void:
		var v = sim.add_custom_venue(editor_state.venue_name, editor_state.venue_city,
			String(sim.NATIONS[int(editor_state.venue_nation)]), int(editor_state.venue_stars), int(editor_state.venue_capacity))
		if v.is_empty(): sim.add_news("Stadium needs a name.")
		else: editor_state.venue_name = ""
		autosave(); refresh(), Color(0.16, 0.35, 0.20)))
	if not sim.custom_venues.is_empty():
		var vv = _panel()
		vv.add_child(_label("Your stadiums", 26, GOLD))
		for v in sim.custom_venues:
			vv.add_child(_label("%s, %s %s %s • capacity %d" % [String(v.name), String(v.city),
				sim.flag_of(String(v.nation)), "★".repeat(int(v.stars)), int(v.capacity)], 23, GOLD))
	content.add_child(_button("← Back to Stable", func() -> void: screen = "stable"; refresh()))

func _my_side() -> int:
	return 0 if int(fight.get("a", -1)) == fight_mine_id else 1

func _reset_fight_ui() -> void:
	var a = sim.by_id(fight.a)
	var b = sim.by_id(fight.b)
	var mine = a if _my_side() == 0 else b
	var opp = b if _my_side() == 0 else a
	my_plan = sim.recommended_fightplan(mine, opp)
	opp_plan = sim.ai_fightplan(fight, opp, mine, 1 - _my_side())
	my_tactic = String(my_plan.name)
	opp_tactic = String(opp_plan.name)
	fight_stage = "tape"
	fight_result = {}
	playback_t = 0.0
	playback_speed_idx = 1
	playback_paused = false
	confirm_towel = false
	plan_save_name = ""
	count_step = 99
	count_round_seen = -1

func _start_booked_fight(mine_id: int, opp_id: int) -> void:
	_stop_auto()
	var a = sim.by_id(mine_id); var b = sim.by_id(opp_id)
	var bout = sim.booked_bout_of(a)
	if bout.is_empty():
		_start_fight(mine_id, opp_id); return
	var opts = {"stakes": bout.stakes, "div": int(bout.div), "purse_mult": float(bout.purse_mult),
		"bias_id": int(bout.bias_id), "superfight": bool(bout.superfight), "kind": String(bout.kind),
		"venue": String(bout.get("venue", "")), "venue_flag": String(bout.get("venue_flag", ""))}
	a.booked_bout = -1; b.booked_bout = -1; a.booked_opp = -1; b.booked_opp = -1
	sim.booked_bouts.erase(bout)
	fight = sim.new_fight(a, b, int(bout.rounds), bout.stakes, opts)
	fight_mine_id = mine_id
	_reset_fight_ui()
	screen = "fight"
	refresh()

func _start_fight(mine_id: int, opp_id: int) -> void:
	_stop_auto()
	var a = sim.by_id(mine_id); var b = sim.by_id(opp_id)
	var rounds = sim.rounds_for(a, b, sim.stakes_for(a, b))
	fight = sim.new_fight(a, b, rounds)
	fight_mine_id = mine_id
	_reset_fight_ui()
	screen = "fight"
	refresh()

func _form_text(b: Dictionary) -> String:
	var hist: Array = b.get("history", [])
	if hist.is_empty():
		return "-"
	var out: Array = []
	for h in hist.slice(maxi(0, hist.size() - 5)):
		out.append(String((h as Dictionary).get("result", "-")))
	return "".join(out)

func _height_text(cm: float) -> String:
	var inches = int(round(cm / 2.54))
	return "%d'%d\" (%d cm)" % [inches / 12, inches % 12, int(round(cm))]

func _fight_header(a: Dictionary, b: Dictionary, title: String) -> void:
	_section(title)
	var stakes: Array = fight.get("stakes", [])
	content.add_child(_label("%s %s  vs  %s %s" % [sim.flag_of(a.nation), a.name, sim.flag_of(b.nation), b.name], 30, GOLD))
	content.add_child(_label("%s • %d rounds x %d min%s%s" % [sim.div_name(int(fight.get("div", a.div))), fight.rounds_total, int(fight.get("round_minutes", 3)),
		" • For the %s title(s)" % sim.belt_labels(stakes, a) if not stakes.is_empty() else "",
		" • 👊 BARE KNUCKLE" if bool(fight.get("bare_knuckle", false)) else ""], 24, DIM))
	if String(fight.get("venue", "")) != "":
		content.add_child(_label("🏟️ %s" % String(fight.venue), 23, DIM))

func _screen_fight_tape(a: Dictionary, b: Dictionary) -> void:
	_fight_header(a, b, "Tale of the Tape")
	var pv = _panel()
	var grid = GridContainer.new(); grid.columns = 3
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	pv.add_child(grid)
	grid.add_child(_cell(a.name, 25, RED))
	grid.add_child(_cell("", 21, DIM))
	grid.add_child(_cell(b.name, 25, Color(0.45, 0.68, 1.0)))
	var rows = [
		[str(a.age), "AGE", str(b.age)],
		[String(a.get("dominant_hand", "Left")), "HAND", String(b.get("dominant_hand", "Left"))],
		[String(a.get("stance", "Orthodox")), "STANCE", String(b.get("stance", "Orthodox"))],
		["%.1f kg (%.0f lb)" % [float(a.weight_kg), float(a.weight_kg) * 2.20462], "WEIGHT", "%.1f kg (%.0f lb)" % [float(b.weight_kg), float(b.weight_kg) * 2.20462]],
		[_height_text(float(a.height_cm)), "HEIGHT", _height_text(float(b.height_cm))],
		["%.0f\" (%d cm)" % [float(a.reach_cm) / 2.54, int(round(float(a.reach_cm)))], "REACH", "%.0f\" (%d cm)" % [float(b.reach_cm) / 2.54, int(round(float(b.reach_cm)))]],
		["%d-%d-%d · %d KO" % [a.wins, a.losses, a.draws, a.kos], "RECORD", "%d-%d-%d · %d KO" % [b.wins, b.losses, b.draws, b.kos]],
		[_form_text(a), "FORM", _form_text(b)],
		["OVR %d · %s" % [sim.overall(a), sim.style_of(a)], "STYLE", "OVR %d · %s" % [sim.overall(b), sim.style_of(b)]]]
	for row in rows:
		grid.add_child(_cell(String(row[0]), 23, TXT))
		grid.add_child(_cell(String(row[1]), 20, DIM))
		grid.add_child(_cell(String(row[2]), 23, TXT))
	var mine = a if _my_side() == 0 else b
	var opp = b if _my_side() == 0 else a
	var scout = _panel()
	scout.add_child(_label("CORNER SCOUTING", 25, GOLD))
	scout.add_child(_label("Your recommended plan: %s" % sim.fightplan_summary(my_plan), 23))
	var reach_edge = float(mine.reach_cm) - float(opp.reach_cm)
	if absf(reach_edge) >= 5.0:
		scout.add_child(_label("%s has a %d cm reach edge. Range control will matter." % [mine.name if reach_edge > 0 else opp.name, int(round(absf(reach_edge)))], 22, DIM))
	scout.add_child(_label("%s is a %s. Expect his corner to adapt if the first plan fails." % [opp.name, sim.style_of(opp)], 22, DIM))
	content.add_child(_button("PROCEED TO BOUT RULES", func() -> void: fight_stage = "rules"; refresh(), Color(0.16, 0.35, 0.20)))
	content.add_child(_button("SKIP TO THE CORNER", func() -> void: fight_stage = "corner"; refresh()))

func _screen_fight_rules(a: Dictionary, b: Dictionary) -> void:
	_fight_header(a, b, "Bout Rules")
	var pv = _panel()
	var clinch_tol = float(fight.get("ref_clinch_tolerance", 0.64))
	var injury_tol = float(fight.get("ref_injury_tolerance", 0.58))
	var lines = [
		"This is a %d round contest." % int(fight.rounds_total),
		"The ring size is %d feet." % int(fight.get("ring_size", 20)),
		"There is no standing eight count.",
		"The three-knockdown rule is in effect." if bool(fight.get("three_kd_rule", true)) else "The three-knockdown rule is not in effect.",
		"Boxers can be saved by the bell in the last round only.",
		"The referee can stop the fight at any time.",
		"Referee: %s (%s)." % [String(fight.get("referee", "TBA")), String(fight.get("ref_sensitivity", "Standard"))],
		"He has a %s tolerance for clinching and a %s tolerance for visible injuries." % [
			"high" if clinch_tol >= 0.75 else ("low" if clinch_tol <= 0.45 else "moderate"),
			"high" if injury_tol >= 0.72 else ("low" if injury_tol <= 0.42 else "moderate")]]
	for line in lines:
		pv.add_child(_label(line, 24))
	var jv = _panel()
	jv.add_child(_label("JUDGES", 25, GOLD))
	var profiles: Array = fight.get("judge_profiles", [])
	for j in profiles.size():
		var jp: Dictionary = profiles[j]
		jv.add_child(_label("Judge %d: %s — rewards %s." % [j + 1, String(jp.get("name", "Judge")), String(jp.get("taste", "clean work")).to_lower()], 23, DIM))
	content.add_child(_button("PROCEED TO THE CORNER", func() -> void: fight_stage = "corner"; refresh(), Color(0.16, 0.35, 0.20)))

func _health_values(hp: float, body: float, stam: float, side: int) -> Dictionary:
	var fake = fight.duplicate(true)
	if side == 0:
		fake["hp_a"] = hp; fake["body_a"] = body; fake["stam_a"] = stam
	else:
		fake["hp_b"] = hp; fake["body_b"] = body; fake["stam_b"] = stam
	return sim.corner_health(fake, side)

func _fight_health_panel(a: Dictionary, b: Dictionary) -> void:
	var hv = _panel()
	hv.add_child(_label("HEALTH", 26, GOLD))
	var ha = sim.corner_health(fight, 0)
	var hb = sim.corner_health(fight, 1)
	var names = HBoxContainer.new()
	names.add_theme_constant_override("separation", 12)
	hv.add_child(names)
	for nm in [a, b]:
		var nc = _label("%s\nOVR %d • %s" % [nm.name, sim.overall(nm), sim.style_of(nm)], 23, TXT)
		nc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		names.add_child(nc)
	for row in [["CONSCIOUSNESS", ha.consciousness, hb.consciousness], ["CORE", ha.core, hb.core], ["ENERGY", ha.energy, hb.energy]]:
		var g = GridContainer.new(); g.columns = 3
		g.add_theme_constant_override("h_separation", 8)
		hv.add_child(g)
		g.add_child(_cell("%d%%" % int(row[1]), 26, GREEN if int(row[1]) >= int(row[2]) else RED))
		g.add_child(_cell(String(row[0]), 22, DIM))
		g.add_child(_cell("%d%%" % int(row[2]), 26, GREEN if int(row[2]) >= int(row[1]) else RED))
	var inj_a = ", ".join(fight.injuries_a) if not fight.injuries_a.is_empty() else "None"
	var inj_b = ", ".join(fight.injuries_b) if not fight.injuries_b.is_empty() else "None"
	hv.add_child(_label("Injuries — %s: %s" % [a.name, inj_a], 22, DIM))
	hv.add_child(_label("Injuries — %s: %s" % [b.name, inj_b], 22, DIM))
	hv.add_child(_label("Knockdowns: %d – %d   •   Fouls: %d – %d   •   Ring: %d ft" % [fight.kd_a, fight.kd_b, int(fight.fouls_a), int(fight.fouls_b), int(fight.get("ring_size", 20))], 22, DIM))

func _fight_stats_panel(a: Dictionary, b: Dictionary) -> void:
	var pv2 = _panel()
	pv2.add_child(_label("PUNCH STATISTICS (LANDED / THROWN)", 24, GOLD))
	var pg = GridContainer.new(); pg.columns = 3
	pg.add_theme_constant_override("h_separation", 8)
	pg.add_theme_constant_override("v_separation", 6)
	pv2.add_child(pg)
	pg.add_child(_cell(sim.surname_of(String(a.name)), 21, DIM))
	pg.add_child(_cell("", 21, DIM))
	pg.add_child(_cell(sim.surname_of(String(b.name)), 21, DIM))
	for p in Sim.PUNCHES:
		pg.add_child(_cell("%d / %d" % [int(fight.stats_a[p][0]), int(fight.stats_a[p][1])], 24))
		pg.add_child(_cell(String(Sim.PUNCH_LABELS[p]).to_upper(), 21, DIM))
		pg.add_child(_cell("%d / %d" % [int(fight.stats_b[p][0]), int(fight.stats_b[p][1])], 24))
	var tot_a = sim.punch_totals(fight.stats_a)
	var tot_b = sim.punch_totals(fight.stats_b)
	pg.add_child(_cell("%d / %d" % [tot_a[0], tot_a[1]], 25, GOLD))
	pg.add_child(_cell("TOTAL", 22, GOLD))
	pg.add_child(_cell("%d / %d" % [tot_b[0], tot_b[1]], 25, GOLD))

func _fight_scorecards_panel() -> void:
	var sv = _panel()
	sv.add_child(_label("SCORECARDS", 26, GOLD))
	var profiles: Array = fight.get("judge_profiles", [])
	if profiles.size() == 3:
		sv.add_child(_label("J1 %s · J2 %s · J3 %s" % [String(profiles[0].taste), String(profiles[1].taste), String(profiles[2].taste)], 20, DIM))
	var sg = GridContainer.new(); sg.columns = 7
	sg.add_theme_constant_override("h_separation", 4)
	sg.add_theme_constant_override("v_separation", 6)
	sv.add_child(sg)
	for hcell in ["J1", "J2", "J3", "RD", "J1", "J2", "J3"]:
		sg.add_child(_cell(hcell, 21, DIM))
	for r in fight.round:
		for j in 3:
			sg.add_child(_cell(str(int(fight.judges[j][r][0])), 24))
		sg.add_child(_cell(str(r + 1), 22, GOLD))
		for j in 3:
			sg.add_child(_cell(str(int(fight.judges[j][r][1])), 24))
	var totals = sim.judge_totals(fight)
	for j in 3:
		sg.add_child(_cell(str(int(totals[j][0])), 25, GOLD))
	sg.add_child(_cell("TOT", 20, GOLD))
	for j in 3:
		sg.add_child(_cell(str(int(totals[j][1])), 25, GOLD))

func _plan_option(parent: Container, title: String, key: String, options: Array) -> void:
	var selected = options.find(String(my_plan.get(key, "")))
	_option_row(title, options, selected, func(i: int) -> void:
		my_plan[key] = String(options[i])
		if not Sim.PLAN_PRESETS.has(String(my_plan.get("name", ""))) or String(my_plan.name) != "Custom Plan":
			my_plan["name"] = "Custom Plan"
		refresh(), parent)

func _fightplan_editor(a: Dictionary, b: Dictionary) -> void:
	var mine = a if _my_side() == 0 else b
	content.add_child(_label("FIGHTPLAN — %s, round %d" % [mine.name, int(fight.round) + 1], 27, GOLD))
	content.add_child(_label(sim.fightplan_summary(my_plan), 22, DIM))
	var grid = GridContainer.new(); grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	content.add_child(grid)
	for preset in Sim.PLAN_PRESETS:
		var pname: String = preset
		var btn = _button(pname, func() -> void:
			my_plan = sim.default_fightplan(pname)
			refresh(), Color(0.35, 0.28, 0.10) if String(my_plan.get("name", "")) == pname else PANEL)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(btn)
	if not sim.saved_fightplans.is_empty():
		var sv = _panel()
		sv.add_child(_label("SAVED PLANS", 24, GOLD))
		for i in sim.saved_fightplans.size():
			var idx = i
			var saved: Dictionary = sim.saved_fightplans[i]
			var row = HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			sv.add_child(row)
			var load_btn = _button(String(saved.get("name", "Saved Plan")), func() -> void:
				my_plan = sim.normalize_fightplan(sim.saved_fightplans[idx])
				refresh())
			load_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(load_btn)
			var del_btn = _button("Delete", func() -> void:
				sim.saved_fightplans.remove_at(idx)
				autosave(); refresh(), PANEL, "ghost")
			del_btn.custom_minimum_size = Vector2(130, 64)
			row.add_child(del_btn)
	var save_panel = _panel()
	save_panel.add_child(_label("SAVE THIS PLAN", 23, GOLD))
	var name_edit = _line_edit("Plan name", plan_save_name)
	name_edit.text_changed.connect(func(t: String) -> void: plan_save_name = t)
	save_panel.add_child(name_edit)
	save_panel.add_child(_button("Save fightplan", func() -> void:
		var plan_name = plan_save_name.strip_edges()
		if plan_name == "":
			plan_name = String(my_plan.get("name", "Custom Plan"))
		var to_save = sim.normalize_fightplan(my_plan)
		to_save["name"] = plan_name
		var replaced = false
		for i in sim.saved_fightplans.size():
			if String((sim.saved_fightplans[i] as Dictionary).get("name", "")) == plan_name:
				sim.saved_fightplans[i] = to_save
				replaced = true
		if not replaced:
			sim.saved_fightplans.append(to_save)
		my_plan = to_save
		plan_save_name = ""
		autosave(); refresh()))
	var core = _expandable("Core tactics", "fightplan_core", null, true)
	if core != null:
		_plan_option(core, "Stance", "stance", Sim.PLAN_STANCES)
		_plan_option(core, "Preferred range", "range", Sim.PLAN_RANGES)
		_plan_option(core, "Mentality", "mentality", Sim.PLAN_MENTALITIES)
		_plan_option(core, "When hurt", "crisis", Sim.PLAN_CRISIS)
		_plan_option(core, "When ahead", "advantage", Sim.PLAN_ADVANTAGE)
		_plan_option(core, "Clinching", "clinch", Sim.PLAN_CLINCH)
	for range_row in [["Long range tactics", "long"], ["Mid range tactics", "mid"], ["Close range tactics", "close"]]:
		var body = _expandable(String(range_row[0]), "fightplan_" + String(range_row[1]), null, String(range_row[1]) == "mid")
		if body != null:
			var prefix = String(range_row[1])
			_plan_option(body, "Shot selection", prefix + "_shots", Sim.PLAN_SHOTS)
			_plan_option(body, "Work rate", prefix + "_tempo", Sim.PLAN_TEMPOS)
			_plan_option(body, "Targeting", prefix + "_target", Sim.PLAN_TARGETS)
			_plan_option(body, "Response", prefix + "_response", Sim.PLAN_RESPONSES)

func _begin_round() -> void:
	if bool(fight.get("done", false)):
		return
	var a = sim.by_id(fight.a); var b = sim.by_id(fight.b)
	var mine = a if _my_side() == 0 else b
	var opp = b if _my_side() == 0 else a
	opp_plan = sim.ai_fightplan(fight, opp, mine, 1 - _my_side())
	my_plan = sim.normalize_fightplan(my_plan)
	if _my_side() == 0:
		sim.fight_round(fight, my_plan, opp_plan)
	else:
		sim.fight_round(fight, opp_plan, my_plan)
	playback_t = 0.0
	playback_paused = false
	confirm_towel = false
	fight_stage = "ringside"
	refresh()

func _finish_playback() -> void:
	playback_t = 1.0
	fight_stage = "corner"
	var lc: Dictionary = fight.get("last_count", {})
	if not lc.is_empty() and int(lc.get("round", -1)) == int(fight.round):
		count_round_seen = int(fight.round)
		count_step = 0
		count_timer = 0.0
	else:
		count_step = 99
	refresh()

func _sim_to_finish() -> void:
	var guard = 0
	while not bool(fight.get("done", false)) and guard < 30:
		var a = sim.by_id(fight.a); var b = sim.by_id(fight.b)
		var mine = a if _my_side() == 0 else b
		var opp = b if _my_side() == 0 else a
		opp_plan = sim.ai_fightplan(fight, opp, mine, 1 - _my_side())
		if _my_side() == 0:
			sim.fight_round(fight, my_plan, opp_plan)
		else:
			sim.fight_round(fight, opp_plan, my_plan)
		guard += 1
	fight_stage = "corner"
	count_step = 99
	refresh()

func _screen_fight_corner(a: Dictionary, b: Dictionary) -> void:
	_fight_header(a, b, "The Corner")
	content.add_child(_label("🧑‍⚖️ Referee: %s (%s) · Ring %d ft" % [String(fight.get("referee", "TBA")), String(fight.get("ref_sensitivity", "Standard")), int(fight.get("ring_size", 20))], 23, DIM))
	_fight_health_panel(a, b)
	var lc: Dictionary = fight.get("last_count", {})
	if not lc.is_empty() and int(fight.round) > 0:
		var cv = _panel()
		var rise_at = int(lc.get("rise_at", 10))
		var shown = mini(count_step, rise_at) if int(lc.get("round", -1)) == count_round_seen else rise_at
		cv.add_child(_label("🥊 DOWN! %s is on the canvas (round %d)" % [String(lc.name), int(lc.round)], 28, RED))
		var nums: Array = []
		for n in range(1, shown + 1):
			nums.append(str(n))
		var count_label = _label("Referee's count:  " + ("... ".join(nums) if not nums.is_empty() else "..."), 34, GOLD)
		count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cv.add_child(count_label)
		if shown >= rise_at:
			cv.add_child(_label(String(lc.verdict), 24, GOLD if not bool(lc.counted_out) else RED))
		else:
			cv.add_child(_label("He is down... the referee is counting...", 24, DIM))
			cv.add_child(_button("⏩ Skip the count", func() -> void: count_step = 99; refresh()))
	var last: Dictionary = fight.get("last_round", {})
	if not last.is_empty():
		var av = _panel()
		av.add_child(_label("ROUND %d ANALYTICS" % int(last.get("round", fight.round)), 25, GOLD))
		var shares: Array = last.get("range_shares", [0.33, 0.34, 0.33])
		av.add_child(_label("Range: long %d%% · mid %d%% · close %d%%" % [int(round(float(shares[0]) * 100.0)), int(round(float(shares[1]) * 100.0)), int(round(float(shares[2]) * 100.0))], 22, DIM))
		av.add_child(_label("Range control: %s %d%% — %d%% %s" % [sim.surname_of(String(a.name)), int(round(float(last.get("control_a", 0.5)) * 100.0)), int(round(float(last.get("control_b", 0.5)) * 100.0)), sim.surname_of(String(b.name))], 22, DIM))
		av.add_child(_label("Landed: %d/%d vs %d/%d · Damage dealt: %.1f vs %.1f" % [int(last.landed_a), int(last.thrown_a), int(last.landed_b), int(last.thrown_b), float(last.dmg_to_b), float(last.dmg_to_a)], 22, DIM))
		av.add_child(_label("Plans: %s (%s) vs %s (%s)" % [String((last.plan_a as Dictionary).name), String(last.state_a), String((last.plan_b as Dictionary).name), String(last.state_b)], 21, DIM))
	_fight_stats_panel(a, b)
	_fight_scorecards_panel()
	if not fight.log.is_empty():
		var lv = _panel()
		lv.add_child(_label("🎙️ Ringside commentary", 25, GOLD))
		for line in fight.log:
			lv.add_child(_label(line, 23))
	if bool(fight.get("done", false)):
		var result_text = "No contest." if String(fight.method) == "NC" else "%s." % String(fight.method)
		if int(fight.winner) != -1:
			var w = sim.by_id(fight.winner)
			if String(fight.method) == "RTD":
				result_text = "%s earns victory by retirement following round %d" % [w.name, fight.round]
			else:
				result_text = "%s wins by %s in round %d!" % [w.name, fight.method, fight.round]
		content.add_child(_label(result_text, 32, GOLD))
		content.add_child(_label("Post-fight drug testing applies. A failed test overturns the result.", 22, DIM))
		content.add_child(_button("PROCEED TO BOUT EARNINGS", func() -> void:
			if fight_result.is_empty():
				fight_result = sim.apply_result(fight)
			fight_stage = "earnings"
			refresh(), Color(0.16, 0.35, 0.20)))
		return
	var advice_info = sim.corner_advice(fight, _my_side())
	var adv = _panel()
	adv.add_child(_label("CORNER ADVICE", 25, GOLD))
	for line in advice_info.advice:
		adv.add_child(_label("• " + String(line), 23))
	var suggested = String(advice_info.get("suggested", "Balanced"))
	if Sim.PLAN_PRESETS.has(suggested) and String(my_plan.get("name", "")) != suggested:
		adv.add_child(_button("Apply suggested plan: " + suggested, func() -> void:
			my_plan = sim.default_fightplan(suggested)
			refresh()))
	_fightplan_editor(a, b)
	content.add_child(_button("🔔 BEGIN ROUND %d OF %d" % [int(fight.round) + 1, int(fight.rounds_total)], func() -> void: _begin_round(), Color(0.40, 0.16, 0.16)))
	content.add_child(_button("SKIP TO FINISH — sim remaining rounds", func() -> void: _sim_to_finish()))
	if not confirm_towel:
		content.add_child(_button("THROW IN THE TOWEL", func() -> void: confirm_towel = true; refresh(), PANEL, "danger"))
	else:
		content.add_child(_label("Your fighter will lose by retirement. Confirm?", 24, RED))
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		content.add_child(row)
		row.add_child(_button("Yes, retire him", func() -> void:
			sim.throw_towel(fight, _my_side())
			confirm_towel = false
			refresh(), PANEL, "danger"))
		row.add_child(_button("Keep fighting", func() -> void: confirm_towel = false; refresh()))

func _bar_row(parent: Container, title: String, value: float, col: Color) -> Dictionary:
	var lab = _label("%s  %d%%" % [title, int(round(value))], 21, col)
	parent.add_child(lab)
	var bar = ProgressBar.new()
	bar.min_value = 0; bar.max_value = 100; bar.value = value
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 14)
	var bg_sb = StyleBoxFlat.new(); bg_sb.bg_color = Color(0.08, 0.08, 0.11); bg_sb.set_corner_radius_all(8)
	var fill_sb = StyleBoxFlat.new(); fill_sb.bg_color = col; fill_sb.set_corner_radius_all(8)
	bar.add_theme_stylebox_override("background", bg_sb)
	bar.add_theme_stylebox_override("fill", fill_sb)
	parent.add_child(bar)
	return {"label": lab, "bar": bar, "title": title}

func _screen_fight_ringside(a: Dictionary, b: Dictionary) -> void:
	_section("Ringside")
	content.add_child(_label("%s %s  vs  %s %s" % [sim.flag_of(a.nation), a.name, sim.flag_of(b.nation), b.name], 28, GOLD))
	ringside_refs = {}
	var top = _panel()
	var clock = _label("Round %d · 3:00" % int(fight.round), 30, GOLD)
	clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(clock)
	ringside_refs["clock"] = clock
	var cols = HBoxContainer.new()
	cols.add_theme_constant_override("separation", 14)
	top.add_child(cols)
	for side in 2:
		var boxer = a if side == 0 else b
		var col = VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override("separation", 4)
		cols.add_child(col)
		col.add_child(_label(boxer.name, 23, RED if side == 0 else Color(0.45, 0.68, 1.0)))
		ringside_refs["con_%d" % side] = _bar_row(col, "Consciousness", 100, GREEN)
		ringside_refs["core_%d" % side] = _bar_row(col, "Core", 100, Color(0.55, 0.85, 0.45))
		ringside_refs["energy_%d" % side] = _bar_row(col, "Energy", 100, GOLD)
	var ring = RingView.new()
	ring.custom_minimum_size = Vector2(0, 320)
	ring.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ring.name_a = String(a.name)
	ring.name_b = String(b.name)
	content.add_child(ring)
	ringside_refs["ring"] = ring
	var event_panel = _panel()
	var event_label = _label("...Round %d is about to begin..." % int(fight.round), 25, TXT)
	event_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	event_panel.add_child(event_label)
	ringside_refs["event"] = event_label
	var controls = HBoxContainer.new()
	controls.add_theme_constant_override("separation", 8)
	content.add_child(controls)
	var pause_btn = _button("Pause" if not playback_paused else "Resume", func() -> void:
		playback_paused = not playback_paused
		refresh())
	controls.add_child(pause_btn)
	var speed_btn = _button("%dx" % int(PLAYBACK_SPEEDS[playback_speed_idx]), func() -> void:
		playback_speed_idx = (playback_speed_idx + 1) % PLAYBACK_SPEEDS.size()
		refresh())
	controls.add_child(speed_btn)
	controls.add_child(_button("Skip round", func() -> void: _finish_playback()))
	var stats_panel = _panel()
	var stats_label = _label("", 23, DIM)
	stats_panel.add_child(stats_label)
	ringside_refs["stats"] = stats_label
	var compare_label = _label("", 22, GOLD)
	stats_panel.add_child(compare_label)
	ringside_refs["compare"] = compare_label
	_update_ringside()

func _interp_stats(pre: Dictionary, post: Dictionary, t: float) -> Dictionary:
	var out = {}
	for p in Sim.PUNCHES:
		var a0: Array = pre.get(p, [0, 0])
		var a1: Array = post.get(p, [0, 0])
		out[p] = [int(round(lerpf(float(a0[0]), float(a1[0]), t))), int(round(lerpf(float(a0[1]), float(a1[1]), t)))]
	return out

func _power_totals(stats: Dictionary) -> Array:
	var landed = 0
	var thrown = 0
	for p in ["cross_l", "cross_r", "hook_l", "hook_r", "uppercut_l", "uppercut_r"]:
		landed += int(stats[p][0]); thrown += int(stats[p][1])
	return [landed, thrown]

func _update_ringside() -> void:
	if ringside_refs.is_empty() or fight.is_empty():
		return
	var last: Dictionary = fight.get("last_round", {})
	if last.is_empty():
		return
	var pre: Dictionary = last.get("pre", {})
	var t = clampf(playback_t, 0.0, 1.0)
	var seconds_left = int(ceil(float(int(fight.get("round_minutes", 3)) * 60) * (1.0 - t)))
	if ringside_refs.has("clock"):
		(ringside_refs.clock as Label).text = "Round %d of %d · %d:%02d · %dx" % [int(fight.round), int(fight.rounds_total), seconds_left / 60, seconds_left % 60, int(PLAYBACK_SPEEDS[playback_speed_idx])]
	for side in 2:
		var hp = lerpf(float(pre.get("hp_a" if side == 0 else "hp_b", 80.0)), float(last.get("hp_a" if side == 0 else "hp_b", 80.0)), t)
		var body = lerpf(float(pre.get("body_a" if side == 0 else "body_b", 0.0)), float(last.get("body_a" if side == 0 else "body_b", 0.0)), t)
		var stam = lerpf(float(pre.get("stam_a" if side == 0 else "stam_b", 80.0)), float(last.get("stam_a" if side == 0 else "stam_b", 80.0)), t)
		var health = _health_values(hp, body, stam, side)
		for pair in [["con", health.consciousness], ["core", health.core], ["energy", health.energy]]:
			var key = "%s_%d" % [String(pair[0]), side]
			if ringside_refs.has(key):
				var ref: Dictionary = ringside_refs[key]
				(ref.bar as ProgressBar).value = float(pair[1])
				(ref.label as Label).text = "%s  %d%%" % [String(ref.title), int(pair[1])]
	var stats_a = _interp_stats(pre.get("stats_a", {}), last.get("stats_a", {}), t)
	var stats_b = _interp_stats(pre.get("stats_b", {}), last.get("stats_b", {}), t)
	var tot_a = sim.punch_totals(stats_a)
	var tot_b = sim.punch_totals(stats_b)
	var jab_a = int(stats_a.jab_l[0]) + int(stats_a.jab_r[0])
	var jab_b = int(stats_b.jab_l[0]) + int(stats_b.jab_r[0])
	var pow_a = _power_totals(stats_a)
	var pow_b = _power_totals(stats_b)
	if ringside_refs.has("stats"):
		(ringside_refs.stats as Label).text = "Total %d/%d — %d/%d · Jabs %d — %d · Power %d/%d — %d/%d" % [tot_a[0], tot_a[1], tot_b[0], tot_b[1], jab_a, jab_b, pow_a[0], pow_a[1], pow_b[0], pow_b[1]]
	if ringside_refs.has("compare"):
		var acc_a = int(round(100.0 * float(tot_a[0]) / float(maxi(1, int(tot_a[1])))))
		var acc_b = int(round(100.0 * float(tot_b[0]) / float(maxi(1, int(tot_b[1])))))
		(ringside_refs.compare as Label).text = "Work rate %d — %d · Accuracy %d%% — %d%% · Range control %d%% — %d%%" % [tot_a[1], tot_b[1], acc_a, acc_b, int(round(float(last.get("control_a", 0.5)) * 100.0)), int(round(float(last.get("control_b", 0.5)) * 100.0))]
	var events: Array = last.get("events", [])
	var current_event: Dictionary = {}
	var previous_event: Dictionary = {}
	for ev in events:
		if float(ev.at) <= t:
			previous_event = current_event
			current_event = ev
		else:
			break
	if ringside_refs.has("event"):
		(ringside_refs.event as Label).text = String(current_event.get("text", "...there's the bell; into round %d..." % int(fight.round)))
	if ringside_refs.has("ring"):
		var ring = ringside_refs.ring as RingView
		var from_a = Vector2(0.24, 0.72)
		var from_b = Vector2(0.76, 0.28)
		var to_a = from_a
		var to_b = from_b
		if not previous_event.is_empty():
			from_a = Vector2(float(previous_event.pos_a[0]), float(previous_event.pos_a[1]))
			from_b = Vector2(float(previous_event.pos_b[0]), float(previous_event.pos_b[1]))
		if not current_event.is_empty():
			to_a = Vector2(float(current_event.pos_a[0]), float(current_event.pos_a[1]))
			to_b = Vector2(float(current_event.pos_b[0]), float(current_event.pos_b[1]))
			ring.range_text = String(current_event.get("range", ""))
		var local_t = clampf(t * 12.0 - floor(t * 12.0), 0.0, 1.0)
		ring.pos_a = from_a.lerp(to_a, local_t)
		ring.pos_b = from_b.lerp(to_b, local_t)
		ring.queue_redraw()

func _screen_fight_earnings(a: Dictionary, b: Dictionary) -> void:
	_fight_header(a, b, "Bout Earnings")
	if fight_result.is_empty():
		fight_result = sim.apply_result(fight)
	var pv = _panel()
	var winner_name = "Draw / no contest"
	if int(fight_result.get("winner", -1)) != -1:
		winner_name = String(sim.by_id(int(fight_result.winner)).name)
	pv.add_child(_label("%s · %s · Round %d" % [winner_name, String(fight_result.get("method", "")), int(fight.round)], 27, GOLD))
	if bool(fight_result.get("ped_nc", false)):
		pv.add_child(_label("Result overturned after a failed post-fight drug test.", 23, RED))
	var rows = [
		["Gross fight purse", int(fight_result.get("purse", 0))],
		["%s share" % a.name, int(fight_result.get("share_a", 0))],
		["%s share" % b.name, int(fight_result.get("share_b", 0))],
		["Gate", int(fight_result.get("gate", 0))],
		["Gate share to your gym", int(fight_result.get("gate_to_gym", 0))],
		["Total paid to your gym", int(fight_result.get("total_to_gym", 0))]]
	for row in rows:
		var g = GridContainer.new(); g.columns = 2
		g.add_theme_constant_override("h_separation", 12)
		pv.add_child(g)
		var left = _cell(String(row[0]), 23, TXT, HORIZONTAL_ALIGNMENT_LEFT)
		var right = _cell(money_str(int(row[1])), 24, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
		g.add_child(left); g.add_child(right)
	pv.add_child(_label("Fight excitement: %d/100" % int(fight_result.get("excitement", 0)), 22, DIM))
	content.add_child(_button("PROCEED", func() -> void:
		sim.add_news("Purse paid: %s. Gate: %s. Your gym received %s." % [money_str(int(fight_result.get("purse", 0))), money_str(int(fight_result.get("gate", 0))), money_str(int(fight_result.get("total_to_gym", 0)))])
		if bool(fight.get("history", false)):
			sim.boxers = sim.boxers.filter(func(x): return not bool(x.get("history_temp", false)))
			sim._index_dirty = true
			sim.add_news("🏛️ Historical recreation complete. The record books keep the real night; you keep the corner story.")
		fight = {}
		fight_result = {}
		fight_stage = "tape"
		autosave_now()
		screen = "stable"; refresh(), Color(0.16, 0.35, 0.20)))

func _screen_fight() -> void:
	if fight.is_empty():
		screen = "stable"; refresh(); return
	var a = sim.by_id(fight.a); var b = sim.by_id(fight.b)
	if a.is_empty() or b.is_empty():
		fight = {}; screen = "stable"; refresh(); return
	match fight_stage:
		"tape": _screen_fight_tape(a, b)
		"rules": _screen_fight_rules(a, b)
		"ringside": _screen_fight_ringside(a, b)
		"earnings": _screen_fight_earnings(a, b)
		_: _screen_fight_corner(a, b)

## --- v3.0 Public screens -------------------------------------------------
func _screen_history() -> void:
	_section("🏛 Historical Fights", "Real records and form of that night. Pick your corner.")
	for h in sim.history_fights():
		var hh: Dictionary = h
		var v = _panel()
		v.add_child(_label("%s (%d)\n%s • %s • %d rounds" % [String(hh.title), int(hh.year), String(hh.venue), Sim.DIVISIONS[int(hh.div)], int(hh.rounds)], 26, GOLD))
		v.add_child(_label("%s %d-%d-%d (%d KO) vs %s %d-%d-%d (%d KO)\n%s" % [String(hh.a_name), int(hh.a_record[0]), int(hh.a_record[1]), int(hh.a_record[2]), int(hh.a_record[3]), String(hh.b_name), int(hh.b_record[0]), int(hh.b_record[1]), int(hh.b_record[2]), int(hh.b_record[3]), String(hh.blurb)], 22, DIM))
		var hrow = GridContainer.new(); hrow.columns = 2
		hrow.add_theme_constant_override("h_separation", 8)
		v.add_child(hrow)
		hrow.add_child(_button("Corner: %s" % String(hh.a_name), func() -> void: _start_history(hh, "a"), Color(0.35, 0.20, 0.35)))
		hrow.add_child(_button("Corner: %s" % String(hh.b_name), func() -> void: _start_history(hh, "b"), Color(0.20, 0.30, 0.40)))
	content.add_child(_button("← Back", func() -> void: screen = "stable" if in_game else "title"; refresh()))

func _start_history(h: Dictionary, side: String) -> void:
	_stop_auto()
	if not in_game:
		sim.generate_world(40, career_cfg)
		in_game = true
	var a = sim.make_history_boxer(h, "a")
	var b = sim.make_history_boxer(h, "b")
	a["mine"] = side == "a"; b["mine"] = side == "b"
	a["history_temp"] = true; b["history_temp"] = true
	sim.boxers.append(a); sim.boxers.append(b); sim._index_dirty = true
	fight = sim.new_fight(a, b, int(h.rounds), [], {"div": int(h.div), "venue": String(h.venue), "kind": "Historical", "history": true})
	fight_mine_id = int(a.id) if side == "a" else int(b.id)
	hist_fight = h
	_reset_fight_ui()
	screen = "fight"; refresh()

func _screen_library() -> void:
	_section("⭐ Import Fighters", "Any real fighter into this career, or a saved fighter.")
	var q = _line_edit("Real fighter name (e.g. Roberto Duran, Katie Taylor)")
	content.add_child(q)
	content.add_child(_button("Import with seeded record", func() -> void:
		var res = sim.import_real_fighter(q.text, "Seeded")
		sim.add_news(String(res.get("reason", "Imported.")) if not bool(res.get("ok", false)) else "⭐ Imported into this career.")
		autosave(); screen = "news"; refresh(), Color(0.16, 0.35, 0.20)))
	content.add_child(_button("Import at 0-0 (just turned pro)", func() -> void:
		var res = sim.import_real_fighter(q.text, "0-0")
		sim.add_news(String(res.get("reason", "Imported.")) if not bool(res.get("ok", false)) else "⭐ Imported at 0-0.")
		autosave(); screen = "news"; refresh()))
	content.add_child(_label("💾 Fighter library (%d saved)" % sim.fighter_library.size(), 28, GOLD))
	if sim.fighter_library.is_empty():
		content.add_child(_label("Empty. Open any boxer's page and tap Save to Library.", 23, DIM))
	for i in sim.fighter_library.size():
		var entry: Dictionary = sim.fighter_library[i]
		var v = _panel()
		v.add_child(_label("%s — saved from %s (%d)" % [String(entry.name), String(entry.get("from", "?")), int(entry.get("year", 0))], 24))
		var idx = i
		v.add_child(_button("Import into this career", func() -> void:
			sim.import_from_library(idx); autosave(); screen = "news"; refresh(), Color(0.16, 0.35, 0.20)))
	content.add_child(_button("← Back to Stable", func() -> void: screen = "stable"; refresh()))

func _screen_gym() -> void:
	_section("🏋 Gym & Business")
	content.add_child(_label("Gym level %d • Cutman %d • Physio %d • Nutritionist %d • Head coach %d\nBroadcast: %s (£%d/week to %d) • Ticket price £%d" % [sim.gym_level, int(sim.staff.get("cutman", 1)), int(sim.staff.get("physio", 0)), int(sim.staff.get("nutritionist", 0)), int(sim.staff.get("head_coach", 1)), String(sim.broadcast.get("deal", "Local TV")), int(sim.broadcast.get("weekly", 0)), int(sim.broadcast.get("until_year", 0)), sim.ticket_price], 24, DIM))
	var ugrid = GridContainer.new(); ugrid.columns = 2
	ugrid.add_theme_constant_override("h_separation", 8); ugrid.add_theme_constant_override("v_separation", 8)
	content.add_child(ugrid)
	for what in ["gym", "cutman", "physio", "nutritionist", "head_coach", "scout"]:
		var w: String = what
		var ub = _button("⬆ %s" % w.replace("_", " ").capitalize(), func() -> void:
			var res = sim.upgrade_gym(w)
			if not bool(res.get("ok", false)): sim.add_news(String(res.get("reason", "Cannot upgrade.")))
			autosave(); refresh(), PANEL, "ghost")
		ub.custom_minimum_size = Vector2(0, 64)
		ugrid.add_child(ub)
	var cred_v = _panel()
	cred_v.add_child(_label("🏛️ Gym credibility %d/100%s" % [int(sim.credibility),
		" · Era: " + String(sim.world_era.get("name", "Steady years")) if not sim.world_era.is_empty() else ""], 26, GOLD))
	cred_v.add_child(_label("Real title fights and thrillers raise it. Soft touches, broken promises and scandals sink it. It moves your gates.", 22, DIM))
	var ledger: Array = sim.credibility_ledger.duplicate()
	ledger.reverse()
	for e in ledger.slice(0, 8):
		cred_v.add_child(_label("%s %s (%d)" % ["▲" if float(e.delta) >= 0 else "▼", String(e.text), int(e.get("year", sim.year))], 22,
			GREEN if float(e.delta) >= 0 else RED))
	for r in sim.fighter_requests:
		cred_v.add_child(_label("🗣️ " + String(r.text), 23, GOLD))
		var rid: int = int(r.id)
		var rrow = GridContainer.new(); rrow.columns = 3
		rrow.add_theme_constant_override("h_separation", 8); rrow.add_theme_constant_override("v_separation", 8)
		cred_v.add_child(rrow)
		for pair in [["Agree", "agree"], ["Promise (6 mo)", "promise"], ["Refuse", "refuse"]]:
			var how: String = String(pair[1])
			var rb = _button(String(pair[0]), func() -> void:
				var res = sim.respond_request(rid, how)
				if not bool(res.get("ok", false)): sim.add_news(String(res.get("reason", "")))
				autosave(); refresh(), PANEL, "ghost")
			rb.custom_minimum_size = Vector2(0, 64)
			rrow.add_child(rb)
	for p in sim.promises:
		var pb = sim.by_id(int(p.boxer_id))
		cred_v.add_child(_label("🤝 Promised %s: %s by %s" % [String(pb.name) if not pb.is_empty() else "?", String(p.kind), sim.fmt_date_abs(int(p.deadline_abs))], 22, DIM))
	content.add_child(_button("📺 Sign best broadcast deal for this era", func() -> void:
		sim.broadcast_offer(); autosave(); refresh(), Color(0.16, 0.35, 0.20)))
	_option_row("Ticket price", ["£25 — fill the hall", "£50 — standard", "£100 — premium", "£200 — ringside money"],
		[25, 50, 100, 200].find(sim.ticket_price),
		func(i: int) -> void: sim.ticket_price = [25, 50, 100, 200][i]; autosave())
	_option_row("Fight activity", ["🐌 Rare — big fights are events", "Low — pick their spots", "🥊 Normal — modern pace", "Busy — old-school schedule", "🔥 Very Busy — fight every month"],
		Sim.ACTIVITY_LEVELS.find(sim.fight_activity()),
		func(i: int) -> void:
			sim.settings["fight_activity"] = Sim.ACTIVITY_LEVELS[i]
			sim.add_news("📅 Fight activity set to %s. %s" % [Sim.ACTIVITY_LEVELS[i], sim.activity_pace_text()])
			autosave(); refresh())
	content.add_child(_label("How often the whole sport fights: " + sim.activity_pace_text() + " Offers to your stable follow the same pace, and you can always decline or book your own men manually.", 22, DIM))
	content.add_child(_label("Gate money follows hype, bout stars and price: too greedy and the hall empties. Press conferences raise hype, weigh-ins can cost fines and belts.", 22, DIM))
	content.add_child(_button("← Back to Stable", func() -> void: screen = "stable"; refresh()))

func _v3_boxer_panel(b: Dictionary) -> void:
	var v = _panel()
	v.add_child(_label("🥊 Camp & career moves", 25, GOLD))
	v.add_child(_label("Hype %d · Cutman %d" % [int(b.get("hype", 0)), int(b.get("cutman", 50))], 22, DIM))
	if b.mine and not b.retired:
		_option_row("Camp", Sim.CAMPS, maxi(0, Sim.CAMPS.find(String(b.get("camp", "Home gym")))),
			func(i: int) -> void:
				var res = sim.set_camp(sim.by_id(int(b.id)), String(Sim.CAMPS[i]), String(b.get("sparring", "Club level")))
				if not bool(res.get("ok", false)): sim.add_news(String(res.get("reason", "")))
				autosave(); refresh(), v)
		_option_row("Sparring", Sim.SPARRING, maxi(0, Sim.SPARRING.find(String(b.get("sparring", "Club level")))),
			func(i: int) -> void:
				var res = sim.set_camp(sim.by_id(int(b.id)), String(b.get("camp", "Home gym")), String(Sim.SPARRING[i]))
				if not bool(res.get("ok", false)): sim.add_news(String(res.get("reason", "")))
				autosave(); refresh(), v)
	var row = GridContainer.new(); row.columns = 2
	row.add_theme_constant_override("h_separation", 8); row.add_theme_constant_override("v_separation", 8)
	v.add_child(row)
	var lib_btn = _button("💾 Save to Library", func() -> void:
		sim.save_to_library(sim.by_id(int(b.id))); autosave(); refresh(), PANEL, "ghost")
	lib_btn.custom_minimum_size = Vector2(0, 64)
	row.add_child(lib_btn)
	if b.retired:
		var elig = sim.comeback_eligibility(b)
		var layoff_wks = sim.retirement_weeks(b)
		v.add_child(_label("👋 Retired %s · %d retirement%s · %d comeback%s" % [
			"%.1f years ago" % (float(layoff_wks) / 52.0) if layoff_wks < 900 else "long ago",
			int(b.get("retirements", 1)), "s" if int(b.get("retirements", 1)) != 1 else "",
			int(b.get("comebacks", 0)), "s" if int(b.get("comebacks", 0)) != 1 else ""], 22, DIM))
		if bool(elig.ok):
			v.add_child(_label("🔙 Comeback possible: he returns slower and rusty, ranking cut, first fight back vs a journeyman. He may refuse.", 22, DIM))
		else:
			v.add_child(_label("🔙 " + String(elig.reason), 22, DIM))
		var cb_btn = _button("🔙 Invite comeback" if b.mine else "🔥 Offer comeback", func() -> void:
			sim.comeback_offer(sim.by_id(int(b.id))); autosave(); refresh(), PANEL, "gold")
		cb_btn.custom_minimum_size = Vector2(0, 64)
		cb_btn.disabled = not bool(elig.ok)
		row.add_child(cb_btn)
	elif bool(b.get("comeback_pending", false)) or int(b.get("comeback_rust", 0)) > 0:
		v.add_child(_label("🔙 On the comeback trail: rusty for %d more fight%s. First fight back must be a journeyman, novice or losing record." % [int(b.get("comeback_rust", 0)), "s" if int(b.get("comeback_rust", 0)) != 1 else ""], 22, GOLD))
	if b.mine and not b.retired and int(b.get("booked_bout", -1)) == -1:
		var ex_btn = _button("🎭 Exhibition (no record)", func() -> void:
			var pool = sim.rankings(int(b.div), "", String(b.get("gender", "M"))).filter(func(x): return x.id != b.id and not x.mine and sim.available(x))
			if not pool.is_empty():
				sim.exhibition_fight(sim.by_id(int(b.id)), pool[pool.size() - 1])
			autosave(); screen = "news"; refresh(), PANEL, "ghost")
		ex_btn.custom_minimum_size = Vector2(0, 64)
		row.add_child(ex_btn)


# --- v3.5 boxer icons ---------------------------------------------------
## Icon source priority: embedded image data (portable, travels in saves and
## exports), then a user-supplied URL downloaded once and embedded, then
## initials + flag fallback. No bundled photos.
func _initials(name: String) -> String:
	var parts = name.strip_edges().split(" ", false)
	if parts.is_empty(): return "?"
	if parts.size() == 1: return String(parts[0]).left(2).to_upper()
	return (String(parts[0]).left(1) + String(parts[-1]).left(1)).to_upper()

func _texture_from_bytes(raw: PackedByteArray) -> ImageTexture:
	var img = Image.new()
	var err = img.load_png_from_buffer(raw)
	if err != OK: err = img.load_jpg_from_buffer(raw)
	if err != OK: err = img.load_webp_from_buffer(raw)
	if err != OK or img.is_empty(): return null
	if img.get_width() > 256 or img.get_height() > 256:
		var sc = 256.0 / float(maxi(img.get_width(), img.get_height()))
		img.resize(maxi(1, int(img.get_width() * sc)), maxi(1, int(img.get_height() * sc)), Image.INTERPOLATE_LANCZOS)
	return ImageTexture.create_from_image(img)

func _boxer_icon(b: Dictionary, size: int) -> Control:
	var bid = int(b.get("id", -1))
	var tex: Texture2D = icon_cache.get(bid, null)
	if tex == null and String(b.get("icon_data", "")) != "":
		tex = _texture_from_bytes(Marshalls.base64_to_raw(String(b.icon_data)))
		if tex != null: icon_cache[bid] = tex
	if tex == null:
		var url = String(b.get("icon_url", "")).strip_edges()
		if url.begins_with("http") and not icon_failed.has(bid):
			_queue_icon_download(bid, url)
	if tex != null:
		var tr = TextureRect.new()
		tr.texture = tex
		tr.custom_minimum_size = Vector2(size, size)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.clip_contents = true
		tr.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		return tr
	var p = PanelContainer.new()
	p.add_theme_stylebox_override("panel", _style(PANEL2, GOLD, 14))
	p.custom_minimum_size = Vector2(size, size)
	p.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var l = _label("%s\n%s" % [_initials(String(b.name)), sim.flag_of(String(b.nation))],
		int(size * 0.30), GOLD)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	p.add_child(l)
	return p

func _queue_icon_download(bid: int, url: String) -> void:
	for q in icon_queue:
		if int(q[0]) == bid: return
	icon_queue.append([bid, url])
	_pump_icon_queue()

func _pump_icon_queue() -> void:
	if icon_busy or icon_queue.is_empty() or icon_http == null: return
	icon_busy = true
	var job: Array = icon_queue[0]
	var err = icon_http.request(String(job[1]), PackedStringArray(["User-Agent: CANVAS-Boxing/3.6"]))
	if err != OK:
		icon_failed[int(job[0])] = true
		icon_queue.pop_front()
		icon_busy = false
		icon_msg = "Could not start that download. Check the URL is a direct image link."
		_pump_icon_queue()

func _on_icon_downloaded(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	icon_busy = false
	if icon_queue.is_empty(): return
	var job: Array = icon_queue.pop_front()
	var bid = int(job[0])
	var b = sim.by_id(bid)
	var tex: ImageTexture = null
	if result == HTTPRequest.RESULT_SUCCESS and code >= 200 and code < 300 and body.size() > 0 and body.size() < 8_000_000:
		tex = _texture_from_bytes(body)
	if tex == null:
		icon_failed[bid] = true
		icon_msg = "That URL did not return a usable image (use a direct .jpg/.png/.webp link, under 8 MB)."
	else:
		icon_cache[bid] = tex
		if not b.is_empty():
			# Embed a small copy so the icon survives offline, in saves and exports.
			var img = tex.get_image()
			b["icon_data"] = Marshalls.raw_to_base64(img.save_png_to_buffer())
			icon_msg = "Icon set for %s." % String(b.name)
			autosave()
	_pump_icon_queue()
	if screen in ["boxer", "stable", "ranks", "recruit", "legacy"]:
		refresh()

func set_boxer_icon_url(b: Dictionary, url: String) -> void:
	var u = url.strip_edges()
	icon_failed.erase(int(b.id))
	icon_cache.erase(int(b.id))
	b["icon_url"] = u
	b["icon_data"] = ""
	if u == "":
		icon_msg = "Icon removed."
		autosave(); refresh(); return
	if not (u.begins_with("https://") or u.begins_with("http://")):
		icon_msg = "Paste a full image URL starting with https://"
		refresh(); return
	icon_msg = "Downloading icon…"
	_queue_icon_download(int(b.id), u)
	refresh()

func _icon_editor_panel(b: Dictionary) -> void:
	var v = _panel()
	v.add_child(_label("🖼️ Boxer icon", 26, GOLD))
	v.add_child(_label("Paste a direct image URL (.jpg, .png or .webp). It is downloaded once, shrunk, and embedded in your save, so it works offline and travels in exports. Works for custom and real boxers.", 21, DIM))
	var edit = _line_edit("https://example.com/photo.jpg", String(b.get("icon_url", "")))
	v.add_child(edit)
	var bid = int(b.id)
	v.add_child(_button("Set icon from URL", func() -> void:
		var bb = sim.by_id(bid)
		if not bb.is_empty(): set_boxer_icon_url(bb, edit.text), Color(0.16, 0.35, 0.20)))
	if String(b.get("icon_url", "")) != "" or String(b.get("icon_data", "")) != "":
		v.add_child(_button("Remove icon", func() -> void:
			var bb = sim.by_id(bid)
			if not bb.is_empty(): set_boxer_icon_url(bb, ""), Color(0.35, 0.16, 0.16)))
	if icon_msg != "":
		v.add_child(_label(icon_msg, 22, GOLD))

# --- v3.5 save export / import -------------------------------------------
func _export_text() -> String:
	return JSON.stringify(Sim.export_bundle(SLOT_PATHS, VERSION))

func _screen_transfer() -> void:
	_section("Export / Import Saves", "One file with every slot: careers, settings, custom boxers, fighter library and icon images.")
	var have = 0
	for i in SLOT_PATHS.size():
		var sum = Sim.slot_summary(SLOT_PATHS[i])
		if not sum.is_empty():
			have += 1
			content.add_child(_label("Slot %d — %s · %s · stable %d" % [i + 1, sum.save_name,
				Sim.fmt_date(int(sum.year), int(sum.week)), int(sum.stable)], 23, DIM))
	if have == 0:
		content.add_child(_label("No save slots yet. Start a career first, then export it here.", 23, RED))
	content.add_child(_button("⬇️  Export all saves to a file", func() -> void:
		var text = _export_text()
		var paths: Array = []
		var dl = OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
		if dl != "":
			paths.append(dl + "/canvas-boxing-export.json")
		paths.append("user://canvas-boxing-export.json")
		var done: Array = []
		for path in paths:
			var f = FileAccess.open(path, FileAccess.WRITE)
			if f != null:
				f.store_string(text); f.close(); done.append(path)
		transfer_msg = ("Exported %d slot(s), %d KB. File: %s — keep it or send it to another phone, then import it there." % [have, text.length() / 1024, ", ".join(done)]) if not done.is_empty() else "Export failed: could not write the file."
		refresh(), Color(0.16, 0.35, 0.20)))
	content.add_child(_button("📋  Copy export to clipboard", func() -> void:
		DisplayServer.clipboard_set(_export_text())
		transfer_msg = "Export copied. Paste it into a note or message to keep it, or paste it into Import on another device."
		refresh()))
	_section("Import", "Importing overwrites the slots contained in the export. You confirm before anything is written.")
	content.add_child(_button("📂  Import from a file…", func() -> void:
		if import_file_dialog == null:
			import_file_dialog = FileDialog.new()
			import_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
			import_file_dialog.access = FileDialog.ACCESS_FILESYSTEM
			import_file_dialog.filters = PackedStringArray(["*.json ; CANVAS export"])
			import_file_dialog.file_selected.connect(func(path: String) -> void:
				var f = FileAccess.open(path, FileAccess.READ)
				if f == null:
					transfer_msg = "Could not open that file."
				else:
					_stage_import(f.get_as_text()); f.close()
				refresh())
			add_child(import_file_dialog)
		import_file_dialog.popup_centered_ratio(0.9)))
	content.add_child(_button("⬆️  Import canvas-boxing-export.json from Downloads", func() -> void:
		var dl = OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
		var path = (dl + "/canvas-boxing-export.json") if dl != "" else ""
		var f = FileAccess.open(path, FileAccess.READ) if path != "" else null
		if f == null:
			transfer_msg = "No canvas-boxing-export.json found in Downloads. Use the file picker or paste instead."
		else:
			_stage_import(f.get_as_text()); f.close()
		refresh()))
	var paste = TextEdit.new()
	paste.placeholder_text = "…or paste an export here"
	paste.custom_minimum_size = Vector2(0, 150)
	paste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	paste.add_theme_font_size_override("font_size", 20)
	content.add_child(paste)
	content.add_child(_button("Import pasted export", func() -> void:
		_stage_import(paste.text)
		refresh()))
	if not pending_import.is_empty():
		var v = _panel()
		v.add_child(_label("⚠️ Confirm import — this overwrites:", 26, RED))
		for s in pending_import.get("slots", []):
			var sum: Dictionary = s.get("summary", {})
			v.add_child(_label("Slot %d ← %s (%s)" % [int(s.get("slot", 0)) + 1,
				String(sum.get("save_name", "Career")),
				Sim.fmt_date(int(sum.get("year", 2026)), int(sum.get("week", 1)))], 23, TXT))
		v.add_child(_button("✅  Yes, overwrite those slots", func() -> void:
			var res = Sim.apply_export_bundle(pending_import, SLOT_PATHS)
			pending_import = {}
			transfer_msg = "Imported into slot(s) %s. Load from the title screen." % ", ".join((res.written as Array).map(func(x): return str(int(x) + 1))) if bool(res.ok) else "Import failed while writing."
			refresh(), Color(0.16, 0.35, 0.20)))
		v.add_child(_button("Cancel import", func() -> void:
			pending_import = {}
			transfer_msg = "Import cancelled. Nothing was changed."
			refresh(), Color(0.35, 0.16, 0.16)))
	if transfer_msg != "":
		content.add_child(_label(transfer_msg, 23, GOLD))
	content.add_child(_label("CANVAS Boxing v" + VERSION, 22, DIM))
	content.add_child(_button("← Back", func() -> void: screen = "title"; refresh()))

func _stage_import(text: String) -> void:
	var res = Sim.parse_export_bundle(text.strip_edges())
	if bool(res.ok):
		pending_import = res.bundle
		transfer_msg = "Export looks valid. Confirm below to overwrite."
	else:
		pending_import = {}
		transfer_msg = String(res.reason)
