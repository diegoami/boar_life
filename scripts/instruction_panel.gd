class_name InstructionPanel
extends PanelContainer
## The panel at the bottom of the screen says what to do now, how, and which
## key does it, on the keyboard and on the pad: exploring; the sow in sight;
## each step of the courtship, with its progress; why she left after a rush;
## and the couple. While F1 is held it lists the debug animation keys instead.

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

@onready var heading: Label = $Rows/Heading
@onready var hint: Label = $Rows/Hint
@onready var status: Label = $Rows/Status
@onready var meter: HBoxContainer = $Rows/Meter
@onready var progress: ProgressBar = $Rows/Meter/Progress
@onready var reading: Label = $Rows/Meter/Reading
@onready var flick: Label = $Rows/Meter/Flick

## What the panel shows: explore, sow, follow, grunt, nudge, rest, rushed,
## couple or debug.
var mode: StringName = &""
var sow_in_sight := false
var flick_glow := 0.0


func _ready() -> void:
	if sow != null:
		sow.ears_flicked.connect(_on_ears_flicked)
	_update()


func _process(delta: float) -> void:
	flick_glow = maxf(flick_glow - delta, 0.0)
	_update()


## The panel's whole text, heading first, as a player reads it.
func text() -> String:
	var lines: Array[String] = [heading.text, hint.text]
	if status.visible:
		lines.append(status.text)
	if meter.visible:
		lines.append(reading.text)
	return "\n".join(lines)


## True while the flick lamp is lit.
func flick_lit() -> bool:
	return meter.visible and flick.visible and flick_glow > 0.0


func _on_ears_flicked() -> void:
	flick_glow = FLICK_GLOW


func _update() -> void:
	var distance := INF
	if boar != null and sow != null:
		distance = Vector2(sow.global_position.x - boar.global_position.x, sow.global_position.z - boar.global_position.z).length()
	sow_in_sight = distance < SIGHT or (sow_in_sight and distance < SIGHT_LOST)
	mode = _mode()
	status.visible = true
	status.modulate = PLAIN
	meter.visible = false
	progress.visible = false
	flick.visible = false
	match mode:
		&"debug":
			_show("Debug animation keys",
				"1 Idle  •  2 Walk  •  3 Run  •  4 / Shift+4 attacks  •  5 / 6 hits  •  7 / 8 deaths  •  9 stun  •  Space reset\n"
				+ "Pad: RT run  •  LT / RB attacks  •  X hit  •  D-pad left / right deaths  •  LB stun  •  A reset")
			_status("Running and attacking frighten the sow.", DIM)
		&"couple":
			_show("She walks with you now",
				"She follows you through the wood, and wanders near you when you stop.\n"
				+ "WASD / left stick  walk   •   3 / hold RT  run   •   mouse / right stick  camera")
			_status("Hold F1 for the debug animation keys", DIM)
		&"follow":
			_show("Courtship 1 of 4 — follow her",
				"Follow her at her pace, %.0f–%.0f m behind: walk when she pulls ahead, stop when you get close.\n" % [sow.comfort_distance, sow.follow_far_distance]
				+ "WASD / left stick  walk   •   let go  stop   •   don't run")
			_follow_status(distance)
			_meter(sow.follow_progress, sow.follow_time)
		&"grunt":
			_show("Courtship 2 of 4 — grunt with her",
				"She stands, and her ears flick in a steady beat (^ ^ over her head). Grunt on each flick.\n"
				+ "E / pad B  grunt   •   %d on the beat in a row; %d misses in a row and she walks on" % [sow.grunts_needed, sow.misses_allowed])
			_grunt_status(distance)
			meter.visible = true
			flick.visible = true
			flick.modulate = Color(1.0, 0.86, 0.45, 1.0) if flick_glow > 0.0 else Color(1.0, 1.0, 1.0, 0.25)
			reading.text = "Her ears:"
		&"nudge":
			_show("Courtship 3 of 4 — nudge her flank",
				"She stands for you. Walk up beside her middle, facing her, and nudge her flank.\n"
				+ "F / pad Y  nudge   •   walk, don't run")
			_nudge_status()
		&"rest":
			_show("Courtship 4 of 4 — rest your head on her back",
				"Keep holding the nudge key, and stand still beside her for %.0f s.\n" % sow.rest_time
				+ "hold F / hold pad Y  rest your head   •   don't move")
			_rest_status()
			_meter(sow.rest_progress, sow.rest_time)
		&"rushed":
			_show("You rushed her",
				"Running or attacking near her frightened her, and she ran off.\n"
				+ "The courtship starts again from step 1: let her settle, then walk up to her gently.")
			_status("Space / let go of RT  walk, not run", WARN)
		&"sow":
			_show("A sow — court her",
				"Walk, don't run: running or attacking near her frightens her away.\n"
				+ "Walk up to her, within about %.0f m, and the courtship begins.\n" % sow.comfort_distance
				+ "WASD / left stick  walk   •   Space / let go of RT  walk, not run")
			_status("She is %.0f m away." % distance, DIM)
		_:
			_show("Explore the wood",
				"Find the wood's five places.   WASD / left stick  walk   •   3 / hold RT  run   •   Space  walk again\n"
				+ "Mouse / right stick  camera   •   hold right mouse / right stick in  free look   •   wheel / D-pad up·down  zoom")
			_status("Hold F1 for the debug animation keys   •   Esc frees the cursor", DIM)


func _mode() -> StringName:
	if Input.is_action_pressed(&"debug_keys"):
		return &"debug"
	if sow == null:
		return &"explore"
	if sow.bonded:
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
	if sow.rush_time_left > 0.0:
		return &"rushed"
	if sow_in_sight:
		return &"sow"
	return &"explore"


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
	if sow.state == WaryAnimal.State.WARY:
		_status("Too close — she moves off. Stop, and let her go ahead: the progress drains.", WARN)
	elif distance > sow.follow_far_distance:
		_status("Too far — she is losing interest. Catch up: the progress drains.", WARN)
	elif distance < sow.comfort_distance:
		_status("Close — stop now, or she moves off.", WARN)
	else:
		_status("Good — %.0f m behind her. Keep with her." % distance, GOOD)


func _grunt_status(distance: float) -> void:
	var tally := "On the beat %s    Misses %s" % [_pips(sow.good_grunts, sow.grunts_needed), _pips(sow.misses_in_a_row, sow.misses_allowed)]
	if distance > sow.follow_far_distance:
		_status("Too far — she cannot hear you. Come within %.0f m.    %s" % [sow.follow_far_distance, tally], WARN)
	elif sow.grunt_verdict_time_left > 0.0 and sow.grunt_verdict == &"hit":
		_status("On the beat!    " + tally, GOOD)
	elif sow.grunt_verdict_time_left > 0.0 and sow.grunt_verdict == &"miss":
		_status("Off the beat — a miss.    " + tally, WARN)
	else:
		_status(tally, PLAIN)


func _nudge_status() -> void:
	var missed := "Out of reach. " if sow.nudge_missed_time_left > 0.0 else ""
	match sow.nudge_fault():
		&"far":
			_status(missed + "Come closer: your snout is %.1f m from her flank." % sow.flank_geometry().y, WARN)
		&"side":
			_status(missed + "Move to her side, beside her middle, not her head or tail.", WARN)
		&"facing":
			_status(missed + "Turn to face her.", WARN)
		_:
			_status("In reach — nudge now: F / pad Y.", GOOD)


func _rest_status() -> void:
	var holding: bool = boar.has_method(&"is_resting") and boar.is_resting()
	if sow.nudge_fault() != &"":
		_status("Move back beside her flank.", WARN)
	elif not holding:
		_status("Hold F / pad Y.", WARN)
	elif Vector2(boar.velocity.x, boar.velocity.z).length() >= Sow.STILL_SPEED:
		_status("Stand still.", WARN)
	else:
		_status("Resting — keep still.", GOOD)


func _pips(count: int, of: int) -> String:
	var pips := ""
	for index in range(of):
		pips += "●" if index < count else "○"
	return pips
