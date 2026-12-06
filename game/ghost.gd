extends RefCounted

const FORMAT := 1
const SAMPLE_MS := 50
const STRIDE := 13
const MAX_FRAMES := 2400

var frames := PackedByteArray()
var pickups := PackedInt32Array()

func capture(time: int, distance: float, x: float, height: float, sliding: bool,
		finish: bool = false) -> void:
	var offset := frames.size()
	if offset >= MAX_FRAMES * STRIDE:
		return
	if offset != 0:
		var previous := frames.decode_u32(offset - STRIDE)
		if time <= previous or (not finish and time < previous + SAMPLE_MS):
			return
	# Milliseconds, centimeters down the track, millimeters sideways and above it, then stance.
	frames.resize(offset + STRIDE)
	frames.encode_u32(offset, time)
	frames.encode_u32(offset + 4, roundi(distance * 100.0))
	frames.encode_s16(offset + 8, roundi(x * 1000.0))
	frames.encode_u16(offset + 10, roundi(height * 1000.0))
	frames.encode_u8(offset + 12, int(sliding))

func capture_pickup(time: int, id: int) -> void:
	pickups.append(time)
	pickups.append(id)

static func valid(data: PackedByteArray, time: int, finish: float) -> bool:
	if data.size() < STRIDE * 2 or data.size() > MAX_FRAMES * STRIDE or data.size() % STRIDE != 0:
		return false
	if data.decode_u32(0) != 0 or data.decode_u32(4) != 0:
		return false
	var previous_time := -1
	var previous_distance := 0
	var finish_cm := roundi(finish * 100.0)
	for offset in range(0, data.size(), STRIDE):
		var stamp := data.decode_u32(offset)
		var distance := data.decode_u32(offset + 4)
		if stamp <= previous_time or distance < previous_distance or distance > finish_cm:
			return false
		if absi(data.decode_s16(offset + 8)) > 3000 or data.decode_u16(offset + 10) > 4000:
			return false
		if data.decode_u8(offset + 12) > 1:
			return false
		previous_time = stamp
		previous_distance = distance
	return previous_time == time and previous_distance == finish_cm

static func sample(data: PackedByteArray, time: int) -> Vector4:
	var before_frame := _frame_before(data, time, 0)
	var after_frame := before_frame + STRIDE
	var before := data.decode_u32(before_frame)
	var after := data.decode_u32(after_frame)
	var blend := clampf(float(time - before) / (after - before), 0.0, 1.0)
	return Vector4(
		lerpf(data.decode_u32(before_frame + 4), data.decode_u32(after_frame + 4), blend) * 0.01,
		lerpf(data.decode_s16(before_frame + 8), data.decode_s16(after_frame + 8), blend) * 0.001,
		lerpf(data.decode_u16(before_frame + 10), data.decode_u16(after_frame + 10), blend) * 0.001,
		float(data.decode_u8((before_frame if blend < 0.5 else after_frame) + 12))
	)

static func time_at_distance(data: PackedByteArray, distance: float) -> int:
	var centimeters := roundi(distance * 100.0)
	var before_frame := _frame_before(data, centimeters - 1, 4)
	var after_frame := before_frame + STRIDE
	var before := data.decode_u32(before_frame + 4)
	var after := data.decode_u32(after_frame + 4)
	var blend := clampf(float(centimeters - before) / maxf(1.0, after - before), 0.0, 1.0)
	return roundi(lerpf(data.decode_u32(before_frame), data.decode_u32(after_frame), blend))

static func _frame_before(data: PackedByteArray, value: int, field: int) -> int:
	var first := 0
	var last := floori(float(data.size()) / STRIDE) - 1
	while last - first > 1:
		var middle := first + ((last - first) >> 1)
		if data.decode_u32(middle * STRIDE + field) <= value:
			first = middle
		else:
			last = middle
	return first * STRIDE
