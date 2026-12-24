---
title: Device Flow
icon: fontawesome/solid/tv
---

# <img src="../images/icon.png" width="20"> Device Flow

The device authorization flow ([RFC 8628](https://datatracker.ietf.org/doc/html/rfc8628)) lets users sign in on a second device, such as their phone or computer, instead of in your game. Use it where typing a password or opening a browser is impractical, for example on TVs, consoles and kiosks, or when no redirect URI is available.

The device flow needs no browser, no redirect URI and no `Deeplink` node, so it also works on desktop platforms.

## How it works

1. Call `authorize_device()`. The plugin asks the provider for a device code.
2. The `device_code_received` signal gives you a short `user_code` and a `verification_uri`. Show both to the user.
3. The user opens the verification URI on another device, signs in and enters the code.
4. Meanwhile the plugin polls the provider's token endpoint at the interval the provider asks for.
5. When the user approves, `auth_success` is emitted with the token data. If the user denies the request, or the code expires first, `auth_error` is emitted.

```gdscript
@onready var oauth2: OAuth2 = $OAuth2

func _ready() -> void:
	oauth2.device_code_received.connect(_on_device_code_received)
	oauth2.auth_success.connect(_on_auth_success)
	oauth2.auth_error.connect(_on_auth_error)

func _on_sign_in_button_pressed() -> void:
	oauth2.authorize_device()

func _on_device_code_received(user_code: String, verification_uri: String,
		verification_uri_complete: String, expires_in: int) -> void:
	$CodeLabel.text = "Go to %s and enter %s" % [verification_uri, user_code]

func _on_auth_success(token_data: Dictionary) -> void:
	print("Signed in: ", token_data.get("access_token"))

func _on_auth_error(error_msg: String) -> void:
	print("Sign-in failed: ", error_msg)
```

`verification_uri_complete` is the verification URI with the code already included, or an empty string if the provider does not supply one. It is well suited to a QR code, so the user can scan it instead of typing the code.

## Cancelling

Call `cancel_auth()` to stop polling, for example when the user closes the sign-in screen. No signal is emitted after cancelling.

## Provider support

| Provider | Device flow | Setup |
| :--- | :---: | :--- |
| Google | :material-checkbox-marked: | Create an OAuth client of type **TVs and Limited Input devices**. Google requires the client secret for this client type. |
| GitHub | :material-checkbox-marked: | Enable **Device Flow** in the OAuth app settings. |
| Auth0 | :material-checkbox-marked: | Enable the **Device Code** grant for the application and set the Provider Domain. |
| Custom | :material-checkbox-marked: | Set `provider_device_authorization_endpoint` to the provider's device authorization endpoint. |
| Apple, Discord, X | :material-close: | These providers do not offer the device flow. |

When the configured provider has no device authorization endpoint, `authorize_device()` emits `auth_error` with "Device flow is not supported by the configured provider".

## Credentials

The device flow uses the same credentials as `authorize()`: the client ID and client secret for the current platform (`android_*` or `ios_*`). The client secret, when set, is sent to the token endpoint only.
