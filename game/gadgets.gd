extends RefCounted

const Endless = preload("res://game/endless.gd")

const NONE := "none"
const SHIELD := "impact_shield"
const MAGNET := "pulse_magnet"
const FOCUS := "focus_drive"
const OVERDRIVE := "overdrive"
const MAX_LEVEL := 3
const LEVEL_NAMES := ["Mk I", "Mk II", "Mk III"]
const FOCUS_SECONDS := 5.0
const FOCUS_PACE := 0.7
const OVERDRIVE_SECONDS := 4.0
const OVERDRIVE_SPEED := 4.0
const OVERDRIVE_MULTIPLIER := 2

const CATALOG := {
	SHIELD: {
		"name": "Impact Shield", "cost": 0, "charge": 7, "icon": "shield", "color": Color("#d7b5ff"),
		"upgrades": [85, 150],
	},
	MAGNET: {
		"name": "Pulse Magnet", "cost": 120, "charge": 9, "icon": "magnet", "color": Color("#9beafe"),
		"upgrades": [100, 165],
	},
	FOCUS: {
		"name": "Focus Drive", "cost": 180, "charge": 8, "icon": "events", "color": Color("#ffd08b"),
		"upgrades": [110, 175],
	},
	OVERDRIVE: {
		"name": "Overdrive", "cost": 240, "charge": 8, "icon": "overdrive", "color": Color("#ff9f82"),
		"upgrades": [120, 185],
	},
}

var id: String
var level: int
var charge := 0
var activations := 0
var focus_until := 0.0
var overdrive_until := 0.0

func _init(gadget_id: String, fitted_level: int = 1) -> void:
	id = gadget_id
	level = clampi(fitted_level, 1, MAX_LEVEL)

func capacity() -> int:
	return charge_required(id, level)

func collect() -> void:
	charge = mini(charge + 1, capacity())

func ready() -> bool:
	return charge >= capacity()

func spend() -> void:
	charge = 0
	activations += 1

func focus_remaining(time: float) -> float:
	return maxf(focus_until - time, 0.0)

func overdrive_remaining(time: float) -> float:
	return maxf(overdrive_until - time, 0.0)

static func upgrade_price(gadget_id: String, current_level: int) -> int:
	return CATALOG[gadget_id]["upgrades"][current_level - 1] if current_level < MAX_LEVEL else 0

static func charge_required(gadget_id: String, fitted_level: int) -> int:
	return int(CATALOG[gadget_id]["charge"]) - fitted_level + 1

static func shield_hits(fitted_level: int) -> int:
	return 2 if fitted_level == MAX_LEVEL else 1

static func duration(gadget_id: String, fitted_level: int) -> float:
	var extra := fitted_level - 1.0
	match gadget_id:
		MAGNET: return Endless.MAGNET_DURATION + extra
		FOCUS: return FOCUS_SECONDS + extra
		OVERDRIVE: return OVERDRIVE_SECONDS + extra
	return 0.0

static func description(gadget_id: String, fitted_level: int) -> String:
	var seconds := int(duration(gadget_id, fitted_level))
	match gadget_id:
		SHIELD:
			return "Blocks %s from rails or beams." % ("two hits" if shield_hits(fitted_level) == 2 else "one hit")
		MAGNET:
			return "Pulls regular packages across lanes for %ds." % seconds
		FOCUS:
			return "%d%% running speed for %ds." % [roundi(FOCUS_PACE * 100), seconds]
		OVERDRIVE:
			return "+%d m/s and ×%d package points for %ds." % [int(OVERDRIVE_SPEED), OVERDRIVE_MULTIPLIER, seconds]
	return ""
