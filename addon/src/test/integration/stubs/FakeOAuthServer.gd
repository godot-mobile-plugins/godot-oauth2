#
# © 2026-present https://github.com/cengiz-pz
#

# Minimal local HTTP server that plays the role of an OAuth 2.0 provider in integration tests.
# Each path answers with the next queued response; the last response for a path is repeated.
class_name FakeOAuthServer extends Node

var requests: Array[Dictionary] = []

var _server: TCPServer = TCPServer.new()
var _responses: Dictionary = {}
var _connections: Array[Dictionary] = []


func start() -> int:
	var __error: Error = _server.listen(0, "127.0.0.1")
	if __error != OK:
		push_error("FakeOAuthServer could not listen: %d" % __error)
		return 0
	return _server.get_local_port()


func url(a_path: String) -> String:
	return "http://127.0.0.1:%d%s" % [_server.get_local_port(), a_path]


## Queues a JSON response for requests to [param a_path].
func respond(a_path: String, a_status: int, a_body: Dictionary) -> void:
	if not _responses.has(a_path):
		_responses[a_path] = []
	_responses[a_path].append({"status": a_status, "body": a_body})


func requests_to(a_path: String) -> Array[Dictionary]:
	var __matching: Array[Dictionary] = []
	for __request in requests:
		if __request["path"] == a_path:
			__matching.append(__request)
	return __matching


func _exit_tree() -> void:
	for __connection in _connections:
		__connection["peer"].disconnect_from_host()
	_server.stop()


func _process(_delta: float) -> void:
	while _server.is_connection_available():
		_connections.append({"peer": _server.take_connection(), "data": PackedByteArray()})

	for __connection in _connections.duplicate():
		var __peer: StreamPeerTCP = __connection["peer"]
		__peer.poll()
		if __peer.get_status() != StreamPeerTCP.STATUS_CONNECTED:
			_connections.erase(__connection)
			continue
		var __available: int = __peer.get_available_bytes()
		if __available > 0:
			__connection["data"].append_array(__peer.get_data(__available)[1])
		var __request: Dictionary = _parse_request(__connection["data"])
		if not __request.is_empty():
			requests.append(__request)
			_send_response(__peer, __request["path"])
			__peer.disconnect_from_host()
			_connections.erase(__connection)


func _parse_request(a_data: PackedByteArray) -> Dictionary:
	var __text: String = a_data.get_string_from_utf8()
	var __header_end: int = __text.find("\r\n\r\n")
	if __header_end == -1:
		return {}
	var __lines: PackedStringArray = __text.substr(0, __header_end).split("\r\n")
	var __content_length: int = 0
	for __line in __lines:
		if __line.to_lower().begins_with("content-length:"):
			__content_length = __line.split(":")[1].strip_edges().to_int()
	var __body: String = __text.substr(__header_end + 4)
	if __body.to_utf8_buffer().size() < __content_length:
		return {}
	var __params: Dictionary = {}
	for __pair in __body.split("&", false):
		var __parts: PackedStringArray = __pair.split("=")
		__params[__parts[0].uri_decode()] = __parts[1].uri_decode() if __parts.size() > 1 else ""
	return {"path": __lines[0].split(" ")[1], "params": __params}


func _send_response(a_peer: StreamPeerTCP, a_path: String) -> void:
	var __queue: Array = _responses.get(a_path, [])
	var __response: Dictionary = {"status": 404, "body": {"error": "not_found"}}
	if not __queue.is_empty():
		__response = __queue[0] if __queue.size() == 1 else __queue.pop_front()
	var __body: PackedByteArray = JSON.stringify(__response["body"]).to_utf8_buffer()
	var __head: String = (
		"HTTP/1.1 %d Fake\r\nContent-Type: application/json\r\nContent-Length: %d\r\nConnection: close\r\n\r\n"
		% [__response["status"], __body.size()]
	)
	a_peer.put_data(__head.to_utf8_buffer())
	a_peer.put_data(__body)
