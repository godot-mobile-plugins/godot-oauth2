#
# © 2026-present https://github.com/cengiz-pz
#

# Checks how the OAuth2 node behaves when the mobile (Android/iOS) part of the plugin is
# missing, as on a desktop build: it must report the missing native plugin and fail safely.
extends IntegrationTest

const SINGLETON_NAME: String = "OAuth2Plugin"
const NATIVE_WARNING: String = "Native plugin '%s' not found" % SINGLETON_NAME
const DEEPLINK_WARNING: String = "Deeplink node not found"

var _node: OAuth2


func before_each() -> void:
	_node = OAuth2.new()


func after_each() -> void:
	if is_instance_valid(_node):
		_node.free()
	_node = null


func test_native_singleton_is_not_available() -> void:
	assert_false(Engine.has_singleton(SINGLETON_NAME), "no native plugin is expected in headless desktop Godot")


func test_ready_warns_about_missing_native_plugin_and_deeplink() -> void:
	await _add_node()
	expect_warning(NATIVE_WARNING)
	expect_warning(DEEPLINK_WARNING)


func test_ready_wires_deeplink_node_from_path() -> void:
	var __deeplink: Deeplink = Deeplink.new()
	__deeplink.name = "Deeplink"
	tree.root.add_child(__deeplink)
	_node.android_deeplink_path = NodePath("/root/Deeplink")
	_node.ios_deeplink_path = NodePath("/root/Deeplink")
	tree.root.add_child(_node)
	await wait_frames()
	expect_warning(NATIVE_WARNING)
	assert_true(__deeplink.deeplink_received.get_connections().size() == 1, "OAuth2 must listen to deeplink_received")
	__deeplink.free()


func test_initialize_wires_deeplink_node_once() -> void:
	await _add_node()
	expect_warning(NATIVE_WARNING)
	expect_warning(DEEPLINK_WARNING)
	var __deeplink: Deeplink = Deeplink.new()
	_node.initialize(__deeplink)
	_node.initialize(__deeplink)
	assert_eq(__deeplink.deeplink_received.get_connections().size(), 1, "initialize() must not connect twice")
	__deeplink.free()


func test_stored_token_is_empty() -> void:
	await _add_node()
	expect_warning(NATIVE_WARNING)
	expect_warning(DEEPLINK_WARNING)
	assert_eq(_node.get_stored_token(), "")
	assert_eq(_node.get_stored_token_for(OAuth2Config.Provider.GITHUB, "user"), "")


func test_no_active_sessions() -> void:
	await _add_node()
	expect_warning(NATIVE_WARNING)
	expect_warning(DEEPLINK_WARNING)
	assert_eq(_node.get_all_active_sessions(), [])
	assert_eq(_node.get_active_sessions(OAuth2Config.Provider.GOOGLE), [])


func test_session_changes_are_safe_without_storage() -> void:
	await _add_node()
	expect_warning(NATIVE_WARNING)
	expect_warning(DEEPLINK_WARNING)
	_node.save_session({"access_token": "token", "expires_in": 60}, "user")
	_node.clear_tokens()
	_node.remove_active_sessions(OAuth2Config.Provider.DISCORD)
	_node.remove_all_active_sessions()
	assert_eq(_node.get_all_active_sessions(), [])


func test_authorize_without_client_id_emits_auth_error() -> void:
	await _add_node()
	expect_warning(NATIVE_WARNING)
	expect_warning(DEEPLINK_WARNING)
	var __errors: Array[String] = []
	var __started: Array[bool] = []
	_node.auth_error.connect(func(a_message: String) -> void: __errors.append(a_message))
	_node.auth_started.connect(func() -> void: __started.append(true))
	_node.authorize()
	assert_eq(__errors.size(), 1, "auth_error must be emitted once")
	if __errors.size() == 1:
		assert_true(__errors[0].begins_with("Configuration Invalid"), "unexpected error: %s" % __errors[0])
	assert_true(__started.is_empty(), "auth_started must not be emitted for an invalid configuration")


func test_cancel_auth_is_safe_without_session() -> void:
	await _add_node()
	expect_warning(NATIVE_WARNING)
	expect_warning(DEEPLINK_WARNING)
	_node.browser_mode = OAuth2.BrowserMode.IN_APP
	_node.cancel_auth()
	_node.browser_mode = OAuth2.BrowserMode.EXTERNAL
	_node.cancel_auth()


func test_signals_are_declared() -> void:
	var __expected: Dictionary = {
		"auth_started": [],
		"auth_success": [TYPE_DICTIONARY],
		"auth_error": [TYPE_STRING],
		"auth_cancelled": [],
	}
	var __actual: Dictionary = {}
	for __signal in _node.get_signal_list():
		if __expected.has(__signal.name):
			__actual[__signal.name] = __signal.args.map(func(a_arg: Dictionary) -> int: return a_arg.type)
	for __name: String in __expected:
		assert_true(__actual.has(__name), "%s signal must exist" % __name)
		if __actual.has(__name):
			assert_eq(__actual[__name], __expected[__name], "%s signal arguments" % __name)


func _add_node() -> void:
	tree.root.add_child(_node)
	await wait_frames()
