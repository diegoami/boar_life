class_name Place
extends Area3D
## A named spot in the wood. The boar discovers it the first time it walks in.
## Only the boar's physics layer is in the mask, so trees and stones inside the
## area never trigger it.

signal discovered(place: Place)

@export var place_name := ""
@export_enum("oak", "wallow", "beeches", "stones", "ferns") var landmark := "oak"
## Scattered trees and rocks keep this far from the centre, so the place stays open.
@export var clear_radius := 8.0

var found := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(_body: Node3D) -> void:
	if found:
		return
	found = true
	discovered.emit(self)
