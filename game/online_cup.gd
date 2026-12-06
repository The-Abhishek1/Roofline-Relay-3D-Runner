extends Node

const PROFILE_PATH := "user://online_cup.cfg"

var endpoint := ""
var display_name := ""
var _token := ""
var _profiles := ConfigFile.new()
var _request := HTTPRequest.new()
var busy := false

func _ready() -> void:
	_profiles.load(PROFILE_PATH)
	endpoint = str(_profiles.get_value("online", "endpoint", ProjectSettings.get_setting("roofline/online_endpoint", "")))
	endpoint = normalize(endpoint)
	if not endpoint.is_empty():
		_restore(endpoint)
	_request.timeout = 12.0
	_request.body_size_limit = 65536
	_request.max_redirects = 0
	add_child(_request)

func connected() -> bool:
	return not endpoint.is_empty() and not _token.is_empty()

static func normalize(value: String) -> String:
	var url := value.strip_edges().trim_suffix("/")
	var pattern := RegEx.new()
	pattern.compile("^(https://[A-Za-z0-9][A-Za-z0-9.-]*(?::[0-9]{1,5})?|http://127\\.0\\.0\\.1(?::[0-9]{1,5})?)(?:/[A-Za-z0-9_-]+)*$")
	return url if pattern.search(url) != null else ""

func _restore(url: String) -> void:
	var key := url.sha256_text()
	_token = str(_profiles.get_value(key, "token", ""))
	display_name = str(_profiles.get_value(key, "name", ""))

func connect_profile(url: String, alias: String) -> Dictionary:
	url = normalize(url)
	if url.is_empty():
		return {"error": "Enter the server’s HTTPS address."}
	var previous := endpoint
	endpoint = url
	_restore(url)
	if connected():
		var board := await call_api("/v1/board")
		if board.get("status", 0) != 401:
			if board.has("error"):
				endpoint = previous
				_restore(previous)
			else:
				_save_profile()
			return board
	var profile := await call_api("/v1/session", {"name": alias.strip_edges()})
	if profile.has("error") or not profile.get("token") is String or not profile.get("name") is String:
		endpoint = previous
		_restore(previous)
		return profile if profile.has("error") else {"error": "The Cup server returned an invalid profile."}
	_token = profile["token"]
	display_name = profile["name"]
	_save_profile()
	return await call_api("/v1/board")

func _save_profile() -> void:
	_profiles.set_value("online", "endpoint", endpoint)
	var key := endpoint.sha256_text()
	_profiles.set_value(key, "token", _token)
	_profiles.set_value(key, "name", display_name)
	_profiles.save(PROFILE_PATH)

func call_api(path: String, data: Variant = null) -> Dictionary:
	if busy or endpoint.is_empty():
		return {"error": "No Cup server connection is ready."}
	var headers := PackedStringArray(["Accept: application/json"])
	if not _token.is_empty():
		headers.append("Authorization: Bearer " + _token)
	var method := HTTPClient.METHOD_GET
	var body := ""
	if data != null:
		method = HTTPClient.METHOD_POST
		body = JSON.stringify(data)
		headers.append("Content-Type: application/json")
	busy = true
	var error := _request.request(endpoint + path, headers, method, body)
	if error != OK:
		busy = false
		return {"error": "Unable to contact the Cup server."}
	var reply: Array = await _request.request_completed
	busy = false
	if reply[0] != HTTPRequest.RESULT_SUCCESS:
		return {"error": "Cup server unreachable. Try again."}
	var payload: Variant = JSON.parse_string(reply[3].get_string_from_utf8())
	if not payload is Dictionary:
		return {"error": "The Cup server returned an invalid response."}
	var status: int = reply[1]
	if status != 200:
		return {"error": str(payload.get("error", "Cup request failed.")), "status": status}
	return payload
