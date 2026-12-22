#
# © 2026-present https://github.com/cengiz-pz
#

# Runs the device authorization flow (RFC 8628) against a local fake provider.
extends IntegrationTest

const NATIVE_WARNING: String = "Native plugin 'OAuth2Plugin' not found"
const DEEPLINK_WARNING: String = "Deeplink node not found"
const DEVICE_PATH: String = "/device/code"
const TOKEN_PATH: String = "/token"
const TIMEOUT_MSEC: int = 5000

var _server: FakeOAuthServer
var _node: OAuth2
var _events: Array[Array] = []


func before_each() -> void:
	_events.clear()
	_server = FakeOAuthServer.new()
	tree.root.add_child(_server)
	_server.start()

	_node = OAuth2.new()
	_node.provider = OAuth2Config.Provider.CUSTOM
	_node.provider_auth_endpoint = _server.url("/authorize")
	_node.provider_token_endpoint = _server.url(TOKEN_PATH)
	_node.provider_device_authorization_endpoint = _server.url(DEVICE_PATH)
	_node.provider_scopes = PackedStringArray(["openid", "profile"])
	_node.android_client_id = "test-client"
	_node.ios_client_id = "test-client"
	_node.auth_started.connect(func() -> void: _events.append(["auth_started"]))
	_node.auth_success.connect(func(a_data: Dictionary) -> void: _events.append(["auth_success", a_data]))
	_node.auth_error.connect(func(a_message: String) -> void: _events.append(["auth_error", a_message]))
	_node.device_code_received.connect(
		func(a_code: String, a_uri: String, a_uri_complete: String, a_expires_in: int) -> void:
			_events.append(["device_code_received", a_code, a_uri, a_uri_complete, a_expires_in])
	)


func after_each() -> void:
	for __node: Node in [_node, _server]:
		if is_instance_valid(__node):
			__node.free()


func test_device_flow_succeeds_after_pending() -> void:
	_server.respond(DEVICE_PATH, 200, _device_code_response())
	_server.respond(TOKEN_PATH, 428, {"error": "authorization_pending"})
	_server.respond(TOKEN_PATH, 200, {"access_token": "the-token", "token_type": "Bearer"})
	await _start()
	await _wait_for("auth_success")

	assert_eq(_names(), ["auth_started", "device_code_received", "auth_success"])
	assert_eq(
		_event("device_code_received"),
		["device_code_received", "WDJB-MJHT", _server.url("/device"), _server.url("/device?user_code=WDJB-MJHT"), 600]
	)
	assert_eq(_event("auth_success")[1].get("access_token"), "the-token")

	var __device_request: Dictionary = _server.requests_to(DEVICE_PATH)[0]["params"]
	assert_eq(__device_request, {"client_id": "test-client", "scope": "openid profile"})
	var __token_requests: Array[Dictionary] = _server.requests_to(TOKEN_PATH)
	assert_eq(__token_requests.size(), 2, "the token endpoint must be polled until authorization completes")
	assert_eq(
		__token_requests[0]["params"],
		{
			"client_id": "test-client",
			"grant_type": "urn:ietf:params:oauth:grant-type:device_code",
			"device_code": "the-device-code",
		}
	)


func test_client_secret_is_sent_when_set() -> void:
	_node.android_client_secret = "the-secret"
	_node.ios_client_secret = "the-secret"
	_server.respond(DEVICE_PATH, 200, _device_code_response())
	_server.respond(TOKEN_PATH, 200, {"access_token": "the-token"})
	await _start()
	await _wait_for("auth_success")
	assert_eq(_server.requests_to(TOKEN_PATH)[0]["params"].get("client_secret"), "the-secret")
	assert_false(
		_server.requests_to(DEVICE_PATH)[0]["params"].has("client_secret"),
		"the client secret is only sent to the token endpoint"
	)


func test_verification_url_field_is_accepted() -> void:
	# Google returns "verification_url" instead of "verification_uri".
	var __response: Dictionary = _device_code_response()
	__response.erase("verification_uri")
	__response.erase("verification_uri_complete")
	__response["verification_url"] = "https://www.google.com/device"
	_server.respond(DEVICE_PATH, 200, __response)
	_server.respond(TOKEN_PATH, 200, {"access_token": "the-token"})
	await _start()
	await _wait_for("auth_success")
	assert_eq(
		_event("device_code_received"), ["device_code_received", "WDJB-MJHT", "https://www.google.com/device", "", 600]
	)


func test_access_denied_emits_auth_error() -> void:
	_server.respond(DEVICE_PATH, 200, _device_code_response())
	_server.respond(TOKEN_PATH, 403, {"error": "access_denied", "error_description": "The user said no"})
	await _start()
	await _wait_for("auth_error")
	assert_eq(_event("auth_error"), ["auth_error", "The user said no"])
	assert_false("auth_success" in _names())


func test_expired_token_emits_auth_error() -> void:
	_server.respond(DEVICE_PATH, 200, _device_code_response())
	_server.respond(TOKEN_PATH, 400, {"error": "expired_token"})
	await _start()
	await _wait_for("auth_error")
	assert_true(_event("auth_error")[1].begins_with("Device code expired"), str(_event("auth_error")))


func test_device_code_request_error_emits_auth_error() -> void:
	_server.respond(DEVICE_PATH, 401, {"error": "invalid_client", "error_description": "Unknown client"})
	await _start()
	await _wait_for("auth_error")
	assert_eq(_event("auth_error"), ["auth_error", "Device authorization request failed: Unknown client"])
	assert_false("device_code_received" in _names())


func test_cancel_auth_stops_polling() -> void:
	_server.respond(DEVICE_PATH, 200, _device_code_response())
	_server.respond(TOKEN_PATH, 428, {"error": "authorization_pending"})
	await _start()
	await _wait_for("device_code_received")
	_node.cancel_auth()
	var __polls: int = _server.requests_to(TOKEN_PATH).size()
	await wait_frames(30)
	assert_true(_server.requests_to(TOKEN_PATH).size() <= __polls + 1, "polling must stop after cancel_auth()")
	assert_eq(_names(), ["auth_started", "device_code_received"])


func test_unsupported_provider_emits_auth_error() -> void:
	_node.provider = OAuth2Config.Provider.DISCORD
	await _start()
	assert_eq(_names(), ["auth_error"])
	assert_eq(_event("auth_error"), ["auth_error", "Device flow is not supported by the configured provider"])
	assert_true(_server.requests.is_empty())


func test_missing_client_id_emits_auth_error() -> void:
	_node.android_client_id = ""
	_node.ios_client_id = ""
	await _start()
	assert_eq(_names(), ["auth_error"])
	assert_true(_event("auth_error")[1].begins_with("Configuration Invalid"), str(_event("auth_error")))


func _device_code_response() -> Dictionary:
	return {
		"device_code": "the-device-code",
		"user_code": "WDJB-MJHT",
		"verification_uri": _server.url("/device"),
		"verification_uri_complete": _server.url("/device?user_code=WDJB-MJHT"),
		"expires_in": 600,
		"interval": 0,
	}


func _start() -> void:
	tree.root.add_child(_node)
	await wait_frames()
	expect_warning(NATIVE_WARNING)
	expect_warning(DEEPLINK_WARNING)
	_node.authorize_device()


func _wait_for(a_event: String) -> void:
	var __deadline: int = Time.get_ticks_msec() + TIMEOUT_MSEC
	while not a_event in _names() and Time.get_ticks_msec() < __deadline:
		await wait_frames()
	assert_true(a_event in _names(), "timed out waiting for %s; events: %s" % [a_event, _names()])


func _names() -> Array:
	return _events.map(func(a_event: Array) -> String: return a_event[0])


func _event(a_name: String) -> Array:
	for __event in _events:
		if __event[0] == a_name:
			return __event
	return []
