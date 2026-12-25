class_name InstructionPanel
extends PanelContainer
## The panel at the bottom of the screen says what to do now, how, and which
## key does it, on the keyboard and on the pad: exploring; the sow in sight;
## each step of the courtship, with its progress, and in step 2 a rhythm bar
## whose marker slides to a line on every beat, with GRUNT flashing on it;
## while she is wary, why, and to stop following her and stay back until she
## is calm, that the courtship waits at the step it had reached, and after a
## scare that switched run mode off, that he walks again; and the couple. Then the
## family, stage by stage: take her home to the Wallow; she is making a nest,
## so stay near; wait with her, with the wait's bar, or go back if he has
## wandered off; the piglets are born; and the family follows him.
## While the boar is set to run near her, a warning over it all says so and
## which key walks. While F1 is held it lists the debug animation keys.

## The sow is in sight within this of the boar, and out of it again beyond
## SIGHT_LOST, so the panel does not flicker at the edge.
const SIGHT := 25.0
const SIGHT_LOST := 27.0
## How long the flick lamp stays lit after each ear flick.
const FLICK_GLOW := 0.25
const GOOD := Color(0.72, 0.95, 0.62)
const WARN := Color(1.0, 0.74, 0.42)
const PLAIN := Color(0.9, 0.92, 0.85)
const DIM := Color(0.9, 0.92, 0.85, 0.7)

@export var boar: CharacterBody3D
@export var sow: Sow

## For this long after the courtship begins, or goes on after a scare, the
## panel says so.
const OPENING_TIME := 4.0
## The rhythm bar: its width, and its height. It spans one beat, half a beat
## either side of the line in its middle, where the marker is on the beat.
const RHYTHM_WIDTH := 440.0
const RHYTHM_HEIGHT := 26.0
## GRUNT lights as the marker enters the green window, the window's early
## side before the beat, and stays lit until this long before the window
## closes: a player who answers the flash within 0.2–0.45 s, as a person
## does, is on the beat, and one who watches the marker reach the line needs
## no flash at all (review 015, finding 1: lit 0.1 s before the beat, a
## player answering in 0.35 s missed).
const FLASH_TAIL := 0.05
const LINE := Color(1.0, 0.95, 0.75)
const MARKER := Color(1.0, 1.0, 1.0)
const WINDOW := Color(0.45, 0.85, 0.4, 0.45)
## The window, brighter while the marker is in it.
const WINDOW_LIT := Color(0.55, 1.0, 0.45, 0.8)
const TRACK := Color(0.12, 0.13, 0.11, 0.9)
## The keys that stop the boar and stop it running.
const STOP_KEYS := "Let go of WASD / left stick  stop   •   Space / let go of RT  walk, not run"
## The keys for walking the wood together.
const WALK_KEYS := "WASD / left stick  walk   •   3 / hold RT  run   •   mouse / right stick  camera"
## For this long after the birth the panel says the piglets are born.
const BORN_TIME := 8.0
## The number of piglets, in words.
const NUMBERS: Array[String] = ["no", "one", "two", "three", "four", "five", "six", "seven", "eight"]

@onready var warning: Label = $Rows/Warning
@onready var heading: Label = $Rows/Heading
@onready var hint: Label = $Rows/Hint
@onready var status: Label = $Rows/Status
@onready var meter: HBoxContainer = $Rows/Meter
@onready var progress: ProgressBar = $Rows/Meter/Progress
@onready var reading: Label = $Rows/Meter/Reading
@onready var flick: Label = $Rows/Meter/Flick
## The rhythm bar, built in _ready: its row, the window about the beat, the
## line on the beat, the sliding marker, and the GRUNT flash.
var rhythm := HBoxContainer.new()
var rhythm_window := ColorRect.new()
var rhythm_line := ColorRect.new()
var rhythm_marker := ColorRect.new()
var grunt_flash := Label.new()

## What the panel shows: explore, sow, wary, follow, grunt, nudge, rest,
## rushed, couple, nest, wait, born, family or debug.
var mode: StringName = &""
var sow_in_sight := false
var flick_glow := 0.0
## Seconds since the piglets were born; below zero until then.
var since_birth := -1.0


func _ready() -> void:
	_build_rhythm()
	if sow != null:
		sow.ears_flicked.connect(_on_ears_flicked)
		sow.piglets_born.connect(_on_piglets_born)
	_update()


func _process(delta: float) -> void:
	flick_glow = maxf(flick_glow - delta, 0.0)
	if since_birth >= 0.0:
		since_birth += delta
	_update()


## The panel's whole text, heading first, as a player reads it.
func text() -> String:
	var lines: Array[String] = [heading.text, hint.text]
	if warning.visible:
		lines.push_front(warning.text)
	if status.visible:
		lines.append(status.text)
	if meter.visible:
		lines.append(reading.text)
	if grunt_flash_lit():
		lines.append(grunt_flash.text)
	return "\n".join(lines)


## True while the rhythm bar shows GRUNT: the beat is now.
func grunt_flash_lit() -> bool:
	return rhythm.visible and grunt_flash.modulate.a > 0.5


## Where the rhythm bar's marker is, from 0 at its left end to 1 at its right;
## the line on the beat is at 0.5. -1 while the marker is not shown.
func rhythm_marker_at() -> float:
	if not rhythm.visible or not rhythm_marker.visible:
		return -1.0
	return (rhythm_marker.position.x + rhythm_marker.size.x * 0.5) / RHYTHM_WIDTH


## The rhythm bar's row, under the meter: a label, the bar, and GRUNT.
func _build_rhythm() -> void:
	rhythm.name = "Rhythm"
	rhythm.alignment = BoxContainer.ALIGNMENT_CENTER
	rhythm.add_theme_constant_override(&"separation", 14)
	rhythm.visible = false
	var label := Label.new()
	label.text = "The beat:"
	label.label_settings = hint.label_settings
	rhythm.add_child(label)
	var track := ColorRect.new()
	track.name = "Track"
	track.color = TRACK
	track.custom_minimum_size = Vector2(RHYTHM_WIDTH, RHYTHM_HEIGHT)
	track.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rhythm.add_child(track)
	rhythm_window.color = WINDOW
	track.add_child(rhythm_window)
	rhythm_line.color = LINE
	rhythm_line.size = Vector2(4.0, RHYTHM_HEIGHT + 8.0)
	rhythm_line.position = Vector2(RHYTHM_WIDTH * 0.5 - 2.0, -4.0)
	track.add_child(rhythm_line)
	rhythm_marker.color = MARKER
	rhythm_marker.size = Vector2(12.0, RHYTHM_HEIGHT)
	track.add_child(rhythm_marker)
	var settings := LabelSettings.new()
	settings.font_size = 30
	settings.font_color = Color(1.0, 0.86, 0.35)
	settings.outline_size = 6
	settings.outline_color = Color(0.03, 0.04, 0.03, 0.9)
	grunt_flash.text = "GRUNT!"
	grunt_flash.label_settings = settings
	grunt_flash.custom_minimum_size = Vector2(130.0, 0.0)
	rhythm.add_child(grunt_flash)
	$Rows.add_child(rhythm)


## True while the flick lamp is lit.
func flick_lit() -> bool:
	return meter.visible and flick.visible and flick_glow > 0.0


func _on_ears_flicked() -> void:
	flick_glow = FLICK_GLOW


func _on_piglets_born(_count: int) -> void:
	since_birth = 0.0


func _update() -> void:
	var distance := INF
	if boar != null and sow != null:
		distance = Vector2(sow.global_position.x - boar.global_position.x, sow.global_position.z - boar.global_position.z).length()
	sow_in_sight = distance < SIGHT or (sow_in_sight and distance < SIGHT_LOST)
	mode = _mode()
	# A scare switched run mode off, unless he has put it on again.
	var walks_again: bool = sow != null and boar != null and sow.stopped_his_run \
		and not (boar.has_method(&"is_run_mode") and boar.is_run_mode())
	var walk_again := " You walk again now." if walks_again else ""
	status.visible = true
	status.modulate = PLAIN
	meter.visible = false
	progress.visible = false
	flick.visible = false
	rhythm.visible = false
	match mode:
		&"debug":
			_show("Debug animation keys",
				"1 Idle  •  2 Walk  •  3 Run  •  4 / Shift+4 attacks  •  5 / 6 hits  •  7 / 8 deaths  •  9 stun  •  Space reset\n"
				+ "Pad: RT run  •  LT / RB attacks  •  X hit  •  D-pad left / right deaths  •  LB stun  •  A reset")
			_status("Running and attacking frighten the sow.", DIM)
		&"couple":
			_show("She walks with you now",
				"Take her home to the Wallow, and stand still there with her: she will make a nest.\n" + WALK_KEYS)
			_home_status()
		&"nest":
			_show("She is making a nest — stay near",
				"She gathers grass and twigs at the Wallow, wherever you are.\n" + "Then the wait counts only while you are within %.0f m of the nest: stay near.\n" % sow.wait_near + WALK_KEYS)
			_near_status("She is building it: the nest grows as she gathers.")
			_meter(sow.gather_progress, sow.gather_time)
		&"wait":
			_show("Wait with her at the nest",
				"She rests on the nest. The wait counts only while you stay within %.0f m of it.\n" % sow.wait_near + WALK_KEYS)
			_near_status("You are near: the wait goes on.")
			_meter(sow.wait_progress, sow.wait_time)
		&"born":
			var count := _number(sow.litter_size)
			_show("The piglets are born!",
				"%s striped piglets, at the nest. Walk on: she follows you, and they follow her.\n" % count.capitalize() + WALK_KEYS)
			_status("Your family: the sow and %s piglets." % count, GOOD)
		&"family":
			_show("Your family follows you",
				"She follows you, and her %s piglets follow her in a line. Walk or run the wood together.\n" % _number(sow.litter_size) + WALK_KEYS)
			_status("Hold F1 for the debug animation keys", DIM)
		&"follow":
			_show("Courtship 1 of 4 — follow her",
				"She leads you through her home. Walk after her, %.0f–%.0f m behind: the bar fills while you walk.\n" % [sow.follow_near_distance, sow.follow_far_distance]
				+ "WASD / left stick  walk after her   •   don't run: running or attacking frightens her")
			_follow_status(distance)
			_meter(sow.follow_progress, sow.follow_time)
		&"grunt":
			_show("Courtship 2 of 4 — grunt with her",
				"Her ears flick on a steady beat. Grunt as the marker reaches the line: GRUNT lights as it enters the green.\n"
				+ "E / pad B  grunt   •   %d on the beat; %d misses in a row start them again   •   stay %.0f–%.0f m from her" % [sow.grunts_needed, sow.misses_allowed, ceilf(sow.step_ahead_distance), sow.follow_far_distance])
			_grunt_status(distance)
			meter.visible = true
			flick.visible = true
			flick.modulate = Color(1.0, 0.86, 0.45, 1.0) if flick_glow > 0.0 else Color(1.0, 1.0, 1.0, 0.25)
			reading.text = "Her ears:"
			_show_rhythm()
		&"nudge":
			_show("Courtship 3 of 4 — nudge her flank",
				"She stands for you. Walk onto the yellow ring beside her, face her, and nudge her flank.\n"
				+ "F / pad Y  nudge   •   walk, don't run")
			_nudge_status()
		&"rest":
			_show("Courtship 4 of 4 — rest your head on her back",
				"Keep holding the nudge key, and stand still on the ring beside her for %.0f s.\n" % sow.rest_time
				+ "hold F / hold pad Y  rest your head   •   don't move")
			_rest_status()
			_meter(sow.rest_progress, sow.rest_time)
		&"rushed":
			_show("You rushed her — she is wary",
				"Running or attacking near her frightened her.%s\n%s\n" % [walk_again, _kept()]
				+ _stay_back() + "\n" + STOP_KEYS)
			_wary_status(distance)
		&"wary":
			_show("She is wary of you",
				("Running or attacking near her frightened her.%s\n%s\n" % [walk_again, _kept()] if walks_again or sow.resume_step > 0 else "")
				+ _stay_back() + "\n" + STOP_KEYS)
			_wary_status(distance)
		&"sow":
			var begins := "begins" if sow.resume_step <= 0 else "goes on from step %d of 4" % sow.resume_step
			_show("A sow — court her",
				"Walk, don't run: running or attacking near her frightens her away.\n"
				+ "Walk up to her, within about %.0f m, and the courtship %s.\n" % [sow.comfort_distance, begins]
				+ "WASD / left stick  walk   •   Space / let go of RT  walk, not run")
			_status("She is calm: walk up to her slowly. She is %.0f m away." % distance, GOOD)
		_:
			_show("Explore the wood",
				"Find the wood's five places.   WASD / left stick  walk   •   3 / hold RT  run   •   Space  walk again\n"
				+ "Mouse / right stick  camera   •   hold right mouse / right stick in  free look   •   wheel / D-pad up·down  zoom")
			_status("Hold F1 for the debug animation keys   •   Esc frees the cursor   •   P / Start  demo", DIM)
	_warn_if_running()


func _mode() -> StringName:
	if Input.is_action_pressed(&"debug_keys"):
		return &"debug"
	if sow == null:
		return &"explore"
	if sow.bonded:
		match sow.family_stage:
			Sow.Family.NESTING:
				return &"nest"
			Sow.Family.WAITING:
				return &"wait"
			Sow.Family.FAMILY:
				return &"born" if since_birth >= 0.0 and since_birth < BORN_TIME else &"family"
		return &"couple"
	match sow.courtship_step:
		1:
			return &"follow"
		2:
			return &"grunt"
		3:
			return &"nudge"
		4:
			return &"rest"
	if not sow_in_sight:
		return &"explore"
	if sow.state == WaryAnimal.State.WARY:
		return &"rushed" if sow.frightened else &"wary"
	return &"sow"


## That a scare keeps the step reached, and how to go on from it.
func _kept() -> String:
	if sow.resume_step <= 0:
		return "Once she is calm, walk up to her again and the courtship begins."
	return "The courtship waits at step %d of 4: once she is calm, walk up to her again to go on." % sow.resume_step


## What to do while she is wary: the first slice's settle rule, in words.
func _stay_back() -> String:
	return "Stop following her and stay back, more than %.0f m off, until she calms down; then walk up to her gently." % sow.settle_distance


## Why she is still wary, from what the boar is doing now.
func _wary_status(distance: float) -> void:
	var to_her := Vector2(sow.global_position.x - boar.global_position.x, sow.global_position.z - boar.global_position.z)
	var coming := Vector2(boar.velocity.x, boar.velocity.z).dot(to_her.normalized()) if to_her.length() > 0.01 else 0.0
	if coming >= sow.following_speed:
		_status("You are following her: stop, or she keeps moving off.", WARN)
	elif distance <= sow.settle_distance:
		_status("Too close: back off to more than %.0f m, and wait." % sow.settle_distance, WARN)
	else:
		_status("Stay still: she is calming down.", PLAIN)


## The running warning, over everything else while the boar is set to run
## with the sow in sight and not yet his.
func _warn_if_running() -> void:
	var running: bool = boar != null and boar.has_method(&"is_run_mode") and boar.is_run_mode()
	warning.visible = running and sow != null and not sow.bonded and sow_in_sight and mode != &"debug"
	warning.text = "You are running: she runs from a running boar. Press Space (or let go of RT) to walk."


func _show(title: String, body: String) -> void:
	heading.text = title
	hint.text = body


func _status(line: String, colour: Color) -> void:
	status.text = line
	status.modulate = colour


func _meter(value: float, full: float) -> void:
	meter.visible = true
	progress.visible = true
	progress.max_value = full
	progress.value = value
	reading.text = "%.0f / %.0f s" % [floorf(value), full]


func _follow_status(distance: float) -> void:
	if sow.step_time < OPENING_TIME and distance <= sow.follow_far_distance:
		# Begun, or going on after a scare: not a fault (review 009, round 02,
		# finding 3: the opening line showed on a fall back to step 1).
		_status(("The courtship goes on from step 1" if sow.courtship_resumed else "The courtship has begun")
			+ ": walk after her as she leads you.", GOOD)
	elif distance > sow.follow_far_distance:
		_status("Too far — catch up: walk towards her. The bar drains.", WARN)
	elif sow.stepping_ahead or distance < sow.follow_near_distance:
		_status("Close — she steps on ahead. Keep walking after her.", PLAIN)
	elif sow.boar_still_time > sow.wait_after:
		_status("She waits for you — walk after her: the bar fills only while you walk.", WARN)
	else:
		_status("Good — %.0f m behind her. Keep walking after her." % distance, GOOD)


func _grunt_status(distance: float) -> void:
	var tally := "On the beat %s    Misses %s" % [_pips(sow.good_grunts, sow.grunts_needed), _pips(sow.misses_in_a_row, sow.misses_allowed)]
	var verdict := sow.grunt_verdict if sow.grunt_verdict_time_left > 0.0 else &""
	if sow.step_time < OPENING_TIME and sow.courtship_resumed and verdict == &"":
		_status("The courtship goes on from step 2: grunt when the marker reaches the line.    " + tally, GOOD)
	elif distance > sow.follow_far_distance:
		_status("Too far — she cannot hear you. Come within %.0f m.    %s" % [sow.follow_far_distance, tally], WARN)
	elif sow.stepping_ahead:
		_status("Too close — she steps away. Stop, and stay %.0f–%.0f m from her.    %s" % [ceilf(sow.step_ahead_distance), sow.follow_far_distance, tally], WARN)
	elif verdict == &"hit":
		_status("On the beat!    " + tally, GOOD)
	elif verdict == &"miss":
		_status("Off the beat — a miss (%d of %d).    %s" % [sow.misses_in_a_row, sow.misses_allowed, tally], WARN)
	elif verdict == &"twice":
		_status("Two grunts on one beat — that beat is a miss (%d of %d). One grunt a beat.    %s" % [sow.misses_in_a_row, sow.misses_allowed, tally], WARN)
	elif verdict == &"silent":
		_status("No grunt on that beat — a miss (%d of %d).    %s" % [sow.misses_in_a_row, sow.misses_allowed, tally], WARN)
	elif verdict == &"again":
		_status("%d misses in a row — the grunts on the beat start again from none.    %s" % [sow.misses_allowed, tally], WARN)
	else:
		_status("Grunt when the marker reaches the line.    " + tally, PLAIN)


## The rhythm bar: the window about the beat, and the marker, which slides
## from the left end to the line in the middle on every beat and on to the
## right end half a beat after it; GRUNT lights, and the window brightens,
## while the marker is in the window.
func _show_rhythm() -> void:
	rhythm.visible = true
	var beat := sow.beat_interval
	var window_left := (0.5 - sow.beat_early / beat) * RHYTHM_WIDTH
	var window_right := (0.5 + sow.beat_late / beat) * RHYTHM_WIDTH
	rhythm_window.position = Vector2(window_left, 0.0)
	rhythm_window.size = Vector2(window_right - window_left, RHYTHM_HEIGHT)
	# Seconds from the nearest beat, as the sow counts it; before the first
	# comes near, none shows.
	var offset := sow.beat_offset()
	var shown := offset != INF
	rhythm_marker.visible = shown
	if shown:
		rhythm_marker.position = Vector2((0.5 + offset / beat) * RHYTHM_WIDTH - rhythm_marker.size.x * 0.5, 0.0)
	var lit := shown and offset >= -sow.beat_early and offset <= sow.beat_late - FLASH_TAIL
	grunt_flash.modulate = Color(1.0, 1.0, 1.0, 1.0 if lit else 0.12)
	rhythm_window.color = WINDOW_LIT if lit else WINDOW
	var verdict := sow.grunt_verdict if sow.grunt_verdict_time_left > 0.0 else &""
	rhythm_marker.color = GOOD if verdict == &"hit" else WARN if verdict != &"" else MARKER


func _nudge_status() -> void:
	var missed := "Out of reach. " if sow.nudge_missed_time_left > 0.0 else ""
	if missed == "" and sow.step_time < OPENING_TIME and sow.courtship_resumed and sow.nudge_fault() != &"":
		_status("The courtship goes on from step 3: walk onto the yellow ring beside her.", GOOD)
		return
	match sow.nudge_fault():
		&"far":
			_status(missed + "Walk onto the yellow ring beside her: your snout is %.1f m from her flank." % sow.flank_geometry().y, WARN)
		&"side":
			_status(missed + "Walk onto the yellow ring beside her middle, not at her head or tail.", WARN)
		&"facing":
			_status(missed + "Turn to face her: take a step towards her.", WARN)
		_:
			_status("In reach, the ring is green — nudge now: F / pad Y.", GOOD)


func _rest_status() -> void:
	var holding: bool = boar.has_method(&"is_resting") and boar.is_resting()
	if sow.step_time < OPENING_TIME and sow.courtship_resumed and not holding:
		_status("The courtship goes on from step 4: on the ring, hold F / pad Y.", GOOD)
	elif sow.nudge_fault() != &"":
		_status("Move back onto the ring beside her flank, facing her.", WARN)
	elif not holding:
		_status("Hold F / pad Y.", WARN)
	elif Vector2(boar.velocity.x, boar.velocity.z).length() >= Sow.STILL_SPEED:
		_status("Stand still.", WARN)
	else:
		_status("Resting — keep still.", GOOD)


## On the way home: how far the Wallow is, or, there, to stand still.
func _home_status() -> void:
	var middle := Vector2(sow.home.global_position.x, sow.home.global_position.z) if sow.home != null else Vector2.ZERO
	var away := Vector2(boar.global_position.x, boar.global_position.z).distance_to(middle)
	var hers := Vector2(sow.global_position.x, sow.global_position.z).distance_to(middle)
	if sow.at_home():
		_status("You are home at the Wallow: stand still, and she begins her nest.", GOOD)
	elif away <= sow.home_reach:
		# He is home and she is not: her distance is the one that matters
		# (review 011, finding 3).
		_status("You are at the Wallow, but she is %.0f m from its middle: stand still, and she comes in." % hers, PLAIN)
	else:
		_status("The Wallow is %.0f m away. Bring her within %.0f m of its middle." % [away, sow.home_reach], PLAIN)


## At the nest: whether he is near enough, and if not, to go back.
func _near_status(near: String) -> void:
	var away := sow.boar_from_nest()
	if away <= sow.wait_near:
		_status(near, GOOD)
	elif mode == &"wait":
		_status("You have wandered off, %.0f m from the nest: go back within %.0f m — the wait is paused." % [away, sow.wait_near], WARN)
	else:
		# While she gathers nothing depends on where he is; the wait after
		# does (review 011, finding 4).
		_status("%.0f m from the nest: she gathers on without you; the wait after counts only within %.0f m." % [away, sow.wait_near], PLAIN)


func _number(count: int) -> String:
	return NUMBERS[count] if count >= 0 and count < NUMBERS.size() else str(count)


func _pips(count: int, of: int) -> String:
	var pips := ""
	for index in range(of):
		# Only characters the web build's font has: it lacks ● and ○.
		pips += " •" if index < count else " –"
	return pips
