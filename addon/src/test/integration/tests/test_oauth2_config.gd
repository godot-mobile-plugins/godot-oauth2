#
# © 2026-present https://github.com/cengiz-pz
#

# Checks the built-in provider presets.
extends IntegrationTest


func test_existing_provider_values_are_unchanged() -> void:
	# Provider values are stored as integers in scenes, so new presets must be appended.
	assert_eq(OAuth2Config.Provider.CUSTOM, 0)
	assert_eq(OAuth2Config.Provider.GOOGLE, 1)
	assert_eq(OAuth2Config.Provider.APPLE, 2)
	assert_eq(OAuth2Config.Provider.DISCORD, 3)
	assert_eq(OAuth2Config.Provider.GITHUB, 4)
	assert_eq(OAuth2Config.Provider.AUTH0, 5)
	assert_eq(OAuth2Config.Provider.X, 6)


func test_every_preset_has_endpoints() -> void:
	for __provider: int in OAuth2Config.Provider.values():
		if __provider == OAuth2Config.Provider.CUSTOM:
			continue
		var __name: String = OAuth2Config.Provider.keys()[__provider]
		var __config: ProviderConfig = OAuth2Config.get_config(__provider)
		assert_false(__config.get_auth_endpoint().is_empty(), "%s must have an auth endpoint" % __name)
		assert_false(__config.get_token_endpoint().is_empty(), "%s must have a token endpoint" % __name)


func test_x_preset() -> void:
	var __config: ProviderConfig = OAuth2Config.get_config(OAuth2Config.Provider.X)
	assert_eq(__config.get_auth_endpoint(), "https://x.com/i/oauth2/authorize")
	assert_eq(__config.get_token_endpoint(), "https://api.x.com/2/oauth2/token")
	assert_eq(__config.get_scopes(), ["tweet.read", "users.read", "offline.access"])
	assert_true(__config.is_pkce_enabled(), "X requires PKCE")
	assert_eq(__config.get_params(), {})


func test_device_authorization_endpoints() -> void:
	assert_eq(
		OAuth2Config.get_config(OAuth2Config.Provider.GOOGLE).get_device_authorization_endpoint(),
		"https://oauth2.googleapis.com/device/code"
	)
	assert_eq(
		OAuth2Config.get_config(OAuth2Config.Provider.GITHUB).get_device_authorization_endpoint(),
		"https://github.com/login/device/code"
	)
	var __auth0: ProviderConfig = OAuth2Config.get_config(OAuth2Config.Provider.AUTH0)
	__auth0.set_domain("example.auth0.com")
	assert_eq(__auth0.get_device_authorization_endpoint(), "https://example.auth0.com/oauth/device/code")
	for __provider: int in [OAuth2Config.Provider.APPLE, OAuth2Config.Provider.DISCORD, OAuth2Config.Provider.X]:
		assert_eq(
			OAuth2Config.get_config(__provider).get_device_authorization_endpoint(),
			"",
			"%s does not support the device flow" % OAuth2Config.Provider.keys()[__provider]
		)


func test_editor_preset_fills_device_endpoint() -> void:
	var __node: OAuth2 = OAuth2.new()
	__node.provider = OAuth2Config.Provider.GITHUB
	assert_eq(__node.provider_device_authorization_endpoint, "https://github.com/login/device/code")
	__node.provider = OAuth2Config.Provider.CUSTOM
	assert_eq(__node.provider_device_authorization_endpoint, "", "switching to CUSTOM must clear the endpoint")
	__node.free()


func test_get_config_returns_independent_copies() -> void:
	var __first: ProviderConfig = OAuth2Config.get_config(OAuth2Config.Provider.X)
	__first.get_scopes().append("follows.read")
	var __second: ProviderConfig = OAuth2Config.get_config(OAuth2Config.Provider.X)
	assert_eq(__second.get_scopes(), ["tweet.read", "users.read", "offline.access"], "presets must not be modified")
