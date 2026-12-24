<div align="center">

![](https://raw.githubusercontent.com/godot-mobile-plugins/godot-oauth2/main/demo/assets/oauth2-android.png) &nbsp;&nbsp;&nbsp;&nbsp;&nbsp; ![](https://raw.githubusercontent.com/godot-mobile-plugins/godot-oauth2/main/demo/assets/oauth2-ios.png)

</div>

<div align="center">
	<a href="https://github.com/godot-mobile-plugins/godot-oauth2"><img src="https://img.shields.io/github/stars/godot-mobile-plugins/godot-oauth2?label=Stars&style=plastic" height="32"/></a>
	<img src="https://img.shields.io/github/v/release/godot-mobile-plugins/godot-oauth2?label=Latest%20Release&style=plastic" height="32"/>
	<img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-oauth2/latest/total?label=Downloads&style=plastic" height="32"/>
	<img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-oauth2/total?label=Total%20Downloads&style=plastic" height="32"/>
</div>

<br>

<table>
	<tr>
		<td width="99999" align="center">Development of this project is entirely funded by the community. <b><a href="https://github.com/sponsors/cengiz-pz">Consider donating to support!</a></b></td>
	</tr>
</table>

<br>

# <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-oauth2/main/addon/src/main/icon.png" width="24"> Godot OAuth 2.0 Plugin

A Godot plugin that provides a unified GDScript interface for OAuth 2.0 authentication flows on Android and iOS.

It supports popular OAuth providers via presets (Google, Apple, GitHub, Discord, Auth0, X) as well as fully custom OAuth2 providers, with built-in PKCE, deep link handling, and secure token storage through native platform integrations.

**Key Features**:

- Unified OAuth 2.0 API for Android and iOS
- Built-in provider presets (Google, Apple, GitHub, Discord, Auth0, X)
- Custom OAuth2 provider support
- PKCE (Proof Key for Code Exchange) support
- **Device flow** (RFC 8628) for TVs, consoles and other devices without a convenient browser
- **In-App Browser authentication** (Chrome Custom Tab on Android, ASWebAuthenticationSession on iOS)
- Deep link–based redirect handling
- Secure token storage via native platform plugins
- Session-based token management
- Editor-friendly configuration via exported properties

<a name="demo"></a>

## <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-oauth2/main/addon/src/main/icon.png" width="20"> Demo

Try the **demo app** located in the `demo` directory.

<p align="center">
	<img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-oauth2/main/docs/assets/demo_screenshot_ios_111.png" width="252">
</p>

<a name="installation"></a>

## <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-oauth2/main/addon/src/main/icon.png" width="20"> Installation

> **Before installing:** uninstall any previous version of this plugin. If installing both Android and iOS versions in the same project, ensure both use the same addon interface version.

**Via GMP Menu (recommended)**
1. If your project doesn't have [GMP Menu](https://github.com/godot-mobile-plugins/gmp-menu) yet, download its archive from [GitHub](https://github.com/godot-mobile-plugins/gmp-menu/releases) or the [Godot Asset Store](https://store.godotengine.org/asset/cengiz/gmp-menu) and copy the contents of its `res` folder into your project's root directory. Enable **GMP Menu** under **Project → Project Settings → Plugins** if it isn't enabled.
2. Select **OAuth2 Plugin** from the editor's **GMP** menu. The menu lists each plugin version with the Godot versions it supports.
3. Select a version and an archive type (Android, iOS or Multi), click **Download**, then click **Install**.
4. Enable the plugin under **Project → Project Settings → Plugins**.

**Manually**
1. Download the Android, iOS or Multi (both) archive from [GitHub](https://github.com/godot-mobile-plugins/godot-oauth2/releases).
2. Unzip it. Copy the contents of its `res` folder (`addons`, and `ios` for iOS) into your project's root directory, merging with existing folders. Older archives have no `res` folder: copy their contents as they are.
3. Enable the plugin under **Project → Project Settings → Plugins**.

**Via the Godot Asset Store (Godot 4.7 and later)**
1. Search for `OAuth` in the Godot Editor's **Asset Store** tab, select the Android, iOS or Multi version and click **Download**. You can also download the archive from the [Asset Store page](https://store.godotengine.org/asset/cengiz/oauth2-plugin) and install it manually.
2. In the install dialog, keep the default install folder (project root) and **Ignore asset root** checked, then click **Install**.
3. Enable the plugin under **Project → Project Settings → Plugins**.

**Via AssetLib (Godot 4.6 and earlier)**
1. Search for `OAuth` in the Godot Editor's AssetLib and click **Download**. AssetLib has v1.1, which supports Godot 4.6; for other Godot versions, use GMP Menu or install manually. (AssetLib Links: [Android](https://godotengine.org/asset-library/asset/4601), [iOS](https://godotengine.org/asset-library/asset/4602))
2. In the install dialog, keep the default install folder (project root) and **Ignore asset root** checked, then click **Install**.
3. Enable the plugin under **Project → Project Settings → Plugins**.

> If the installer warns about conflicting files when adding a second platform, you can safely ignore it — both platforms share the same addon code.

**Dependencies**

Depends on the [Deeplink Plugin](https://github.com/godot-mobile-plugins/godot-deeplink), which is required to receive OAuth redirect callbacks via custom URI schemes.

<a name="quick-start"></a>

## <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-oauth2/main/addon/src/main/icon.png" width="20"> Quick Start

- Add an `OAuth2` node to your main scene or to an autoload/global scene.

- Set the **Browser Mode** in the inspector: `EXTERNAL` (default, system browser) or `IN_APP` (Chrome Custom Tab on Android / ASWebAuthenticationSession on iOS).

- Add a `Deeplink` node to your scene and configure your redirect URI.
  > **Note:** A `Deeplink` node is required in all cases **except** iOS with `IN_APP` mode, where the OS intercepts the redirect internally.

- Assign the `Deeplink` node path in the `OAuth2` node inspector.

- Configure provider settings (preset or custom).

- Connect to `OAuth2` signals.

- Call `authorize()` to start authentication. Call `cancel_auth()` to cancel an in-progress in-app session (safe no-op in `EXTERNAL` mode).

- Use the `OAuth2` node’s public methods to initiate authorization and manage sessions.

- Listen to signals to handle success, errors, and cancellations.

Example:

```gdscript
@onready var oauth2 := $OAuth2

func _ready():
	oauth2.auth_started.connect(_on_auth_started)
	oauth2.auth_success.connect(_on_auth_success)
	oauth2.auth_error.connect(_on_auth_error)
	oauth2.auth_cancelled.connect(_on_auth_cancelled)

func login():
	oauth2.authorize()

func cancel_login():
	oauth2.cancel_auth()  # safe to call in EXTERNAL mode (no-op)

func _on_auth_started():
	print("Authentication started")

func _on_auth_success(token_data: Dictionary):
	print("Authentication success:", token_data)

func _on_auth_error(msg: String):
	print("Authentication error:", msg)

func _on_auth_cancelled():
	print("Authentication cancelled")
```

<br>

<a name="in-app-browser"></a>

## <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-oauth2/main/addon/src/main/icon.png" width="20"> In-App Browser Authentication

The plugin supports two browser modes, selectable via the `browser_mode` exported property on the `OAuth2` node.

| Mode | Value | Description |
| :--- | :--- | :--- |
| System Browser | `BrowserMode.EXTERNAL` | Opens the provider page in the default system browser. Requires a `Deeplink` node on both platforms. |
| In-App Browser | `BrowserMode.IN_APP` | Opens a sandboxed browser inside the app. See platform details below. |

### Android — Chrome Custom Tab

In `IN_APP` mode on Android, the plugin opens a **Chrome Custom Tab** (`androidx.browser`), presented as a full-screen overlay inside the app. The redirect URI travels through the Android intent system exactly as in `EXTERNAL` mode, so **a `Deeplink` node is still required**.

### iOS — ASWebAuthenticationSession

In `IN_APP` mode on iOS, the plugin uses **ASWebAuthenticationSession** (`AuthenticationServices`, iOS 12+). The OS intercepts the redirect URI internally via a completion block, so **no `Deeplink` node is needed** on iOS in this mode.

An additional property controls session privacy on iOS:

| Property | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `ios_ephemeral_browser_session` | `bool` | `false` | When `true`, opens the session in private-browsing mode — no cookies or credentials are shared with Safari. Set to `false` to enable SSO (users skip re-entering their password when already signed in to the provider in Safari). Has no effect on Android or in `EXTERNAL` mode. |

### Deeplink node requirements at a glance

| Platform | `EXTERNAL` mode | `IN_APP` mode |
| :--- | :---: | :---: |
| Android | Required | Required |
| iOS | Required | **Not required** |

### Cancelling an in-app session

Call `cancel_auth()` to dismiss an in-progress in-app browser session. This is safe to call in `EXTERNAL` mode as well — it is a no-op when no in-app session is active.

```
func _on_cancel_button_pressed():
	oauth2.cancel_auth()
```

### Signals emitted in IN_APP mode

In addition to `auth_success` and `auth_error`, the `auth_cancelled` signal is emitted when the user closes the in-app browser without completing authentication. This maps to the user tapping **Cancel** in the Chrome Custom Tab or dismissing the ASWebAuthenticationSession sheet.

<br>

<a name="device-flow"></a>

## <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-oauth2/main/addon/src/main/icon.png" width="20"> Device Flow

Call `authorize_device()` to let users sign in on a second device, such as their phone, instead of in your game. The `device_code_received` signal gives you a code and a URL to show; the plugin then polls the provider and emits `auth_success` once the user approves. No browser, redirect URI or `Deeplink` node is needed.

```
func _ready():
	oauth2.device_code_received.connect(_on_device_code_received)
	oauth2.authorize_device()

func _on_device_code_received(user_code, verification_uri, verification_uri_complete, expires_in):
	$CodeLabel.text = "Go to %s and enter %s" % [verification_uri, user_code]
```

The Google, GitHub and Auth0 presets support the device flow. For a custom provider, set `provider_device_authorization_endpoint`. See the [Device Flow documentation](https://godot-mobile-plugins.github.io/godot-oauth2/features/device-flow/) for provider setup.

<br>

<a name="documentation"></a>

# <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-oauth2/main/addon/src/main/icon.png" width="24"> Documentation

Explore the plugin documentation for a deep dive into features:

- [https://godot-mobile-plugins.github.io/godot-oauth2](https://godot-mobile-plugins.github.io/godot-oauth2/)

<br>

<a name="all-plugins"></a>

# <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-oauth2/main/addon/src/main/icon.png" width="24"> All Plugins

| ✦ | Plugin | Android | iOS | Latest Release | Downloads | Stars |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-admob/main/addon/src/main/icon.png" width="20"> | [Admob](https://github.com/godot-mobile-plugins/godot-admob) | ✅ | ✅ | <a href="https://github.com/godot-mobile-plugins/godot-admob/releases"><img src="https://img.shields.io/github/release-date/godot-mobile-plugins/godot-admob?label=%20" /><img src="https://img.shields.io/github/v/release/godot-mobile-plugins/godot-admob?label=%20" hspace="4" /></a> | <a href="#"><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-admob/latest/total?label=latest" /><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-admob/total?label=total" hspace="4" /></a> | <a href="https://github.com/godot-mobile-plugins/godot-admob/stargazers"><img src="https://img.shields.io/github/stars/godot-mobile-plugins/godot-admob?style=plastic&label=%20" /></a> |
| <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-connection-state/main/addon/src/icon.png" width="20"> | [Connection State](https://github.com/godot-mobile-plugins/godot-connection-state) | ✅ | ✅ | <a href="https://github.com/godot-mobile-plugins/godot-connection-state/releases"><img src="https://img.shields.io/github/release-date/godot-mobile-plugins/godot-connection-state?label=%20" /><img src="https://img.shields.io/github/v/release/godot-mobile-plugins/godot-connection-state?label=%20" hspace="4" /></a> | <a href="#"><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-connection-state/latest/total?label=latest" /><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-connection-state/total?label=total" hspace="4" /></a> | <a href="https://github.com/godot-mobile-plugins/godot-connection-state/stargazers"><img src="https://img.shields.io/github/stars/godot-mobile-plugins/godot-connection-state?style=plastic&label=%20" /></a> |
| <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-deeplink/main/addon/src/main/icon.png" width="20"> | [Deeplink](https://github.com/godot-mobile-plugins/godot-deeplink) | ✅ | ✅ | <a href="https://github.com/godot-mobile-plugins/godot-deeplink/releases"><img src="https://img.shields.io/github/release-date/godot-mobile-plugins/godot-deeplink?label=%20" /><img src="https://img.shields.io/github/v/release/godot-mobile-plugins/godot-deeplink?label=%20" hspace="4" /></a> | <a href="#"><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-deeplink/latest/total?label=latest" /><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-deeplink/total?label=total" hspace="4" /></a> | <a href="https://github.com/godot-mobile-plugins/godot-deeplink/stargazers"><img src="https://img.shields.io/github/stars/godot-mobile-plugins/godot-deeplink?style=plastic&label=%20" /></a> |
| <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-firebase/main/addon/src/main/icon.png" width="20"> | [Firebase](https://github.com/godot-mobile-plugins/godot-firebase) | ✅ | ✅ | <a href="https://github.com/godot-mobile-plugins/godot-firebase/releases"><img src="https://img.shields.io/github/release-date/godot-mobile-plugins/godot-firebase?label=%20" /><img src="https://img.shields.io/github/v/release/godot-mobile-plugins/godot-firebase?label=%20" hspace="4" /></a> | <a href="#"><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-firebase/latest/total?label=latest" /><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-firebase/total?label=total" hspace="4" /></a> | <a href="https://github.com/godot-mobile-plugins/godot-firebase/stargazers"><img src="https://img.shields.io/github/stars/godot-mobile-plugins/godot-firebase?style=plastic&label=%20" /></a> |
| <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-inapp-review/main/addon/src/icon.png" width="20"> | [In-App Review](https://github.com/godot-mobile-plugins/godot-inapp-review) | ✅ | ✅ | <a href="https://github.com/godot-mobile-plugins/godot-inapp-review/releases"><img src="https://img.shields.io/github/release-date/godot-mobile-plugins/godot-inapp-review?label=%20" /><img src="https://img.shields.io/github/v/release/godot-mobile-plugins/godot-inapp-review?label=%20" hspace="4" /></a> | <a href="#"><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-inapp-review/latest/total?label=latest" /><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-inapp-review/total?label=total" hspace="4" /></a> | <a href="https://github.com/godot-mobile-plugins/godot-inapp-review/stargazers"><img src="https://img.shields.io/github/stars/godot-mobile-plugins/godot-inapp-review?style=plastic&label=%20" /></a> |
| <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/addon/src/main/icon.png" width="20"> | [Native Camera](https://github.com/godot-mobile-plugins/godot-native-camera) | ✅ | ✅ | <a href="https://github.com/godot-mobile-plugins/godot-native-camera/releases"><img src="https://img.shields.io/github/release-date/godot-mobile-plugins/godot-native-camera?label=%20" /><img src="https://img.shields.io/github/v/release/godot-mobile-plugins/godot-native-camera?label=%20" hspace="4" /></a> | <a href="#"><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-native-camera/latest/total?label=latest" /><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-native-camera/total?label=total" hspace="4" /></a> | <a href="https://github.com/godot-mobile-plugins/godot-native-camera/stargazers"><img src="https://img.shields.io/github/stars/godot-mobile-plugins/godot-native-camera?style=plastic&label=%20" /></a> |
| <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-notification-scheduler/main/addon/src/icon.png" width="20"> | [Notification Scheduler](https://github.com/godot-mobile-plugins/godot-notification-scheduler) | ✅ | ✅ | <a href="https://github.com/godot-mobile-plugins/godot-notification-scheduler/releases"><img src="https://img.shields.io/github/release-date/godot-mobile-plugins/godot-notification-scheduler?label=%20" /><img src="https://img.shields.io/github/v/release/godot-mobile-plugins/godot-notification-scheduler?label=%20" hspace="4" /></a> | <a href="#"><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-notification-scheduler/latest/total?label=latest" /><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-notification-scheduler/total?label=total" hspace="4" /></a> | <a href="https://github.com/godot-mobile-plugins/godot-notification-scheduler/stargazers"><img src="https://img.shields.io/github/stars/godot-mobile-plugins/godot-notification-scheduler?style=plastic&label=%20" /></a> |
| <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-oauth2/main/addon/src/main/icon.png" width="20"> | [OAuth 2.0](https://github.com/godot-mobile-plugins/godot-oauth2) | ✅ | ✅ | <a href="https://github.com/godot-mobile-plugins/godot-oauth2/releases"><img src="https://img.shields.io/github/release-date/godot-mobile-plugins/godot-oauth2?label=%20" /><img src="https://img.shields.io/github/v/release/godot-mobile-plugins/godot-oauth2?label=%20" hspace="4" /></a> | <a href="#"><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-oauth2/latest/total?label=latest" /><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-oauth2/total?label=total" hspace="4" /></a> | <a href="https://github.com/godot-mobile-plugins/godot-oauth2/stargazers"><img src="https://img.shields.io/github/stars/godot-mobile-plugins/godot-oauth2?style=plastic&label=%20" /></a> |
| <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-qr/main/addon/src/main/icon.png" width="20"> | [QR](https://github.com/godot-mobile-plugins/godot-qr) | ✅ | ✅ | <a href="https://github.com/godot-mobile-plugins/godot-qr/releases"><img src="https://img.shields.io/github/release-date/godot-mobile-plugins/godot-qr?label=%20" /><img src="https://img.shields.io/github/v/release/godot-mobile-plugins/godot-qr?label=%20" hspace="4" /></a> | <a href="#"><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-qr/latest/total?label=latest" /><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-qr/total?label=total" hspace="4" /></a> | <a href="https://github.com/godot-mobile-plugins/godot-qr/stargazers"><img src="https://img.shields.io/github/stars/godot-mobile-plugins/godot-qr?style=plastic&label=%20" /></a> |
| <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-share/main/addon/src/icon.png" width="20"> | [Share](https://github.com/godot-mobile-plugins/godot-share) | ✅ | ✅ | <a href="https://github.com/godot-mobile-plugins/godot-share/releases"><img src="https://img.shields.io/github/release-date/godot-mobile-plugins/godot-share?label=%20" /><img src="https://img.shields.io/github/v/release/godot-mobile-plugins/godot-share?label=%20" hspace="4" /></a> | <a href="#"><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-share/latest/total?label=latest" /><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-share/total?label=total" hspace="4" /></a> | <a href="https://github.com/godot-mobile-plugins/godot-share/stargazers"><img src="https://img.shields.io/github/stars/godot-mobile-plugins/godot-share?style=plastic&label=%20" /></a> |
| <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-vision/main/addon/src/main/icon.png" width="20"> | [Vision](https://github.com/godot-mobile-plugins/godot-vision) | ✅ | ✅ | <a href="https://github.com/godot-mobile-plugins/godot-vision/releases"><img src="https://img.shields.io/github/release-date/godot-mobile-plugins/godot-vision?label=%20" /><img src="https://img.shields.io/github/v/release/godot-mobile-plugins/godot-vision?label=%20" hspace="4" /></a> | <a href="#"><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-vision/latest/total?label=latest" /><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-vision/total?label=total" hspace="4" /></a> | <a href="https://github.com/godot-mobile-plugins/godot-vision/stargazers"><img src="https://img.shields.io/github/stars/godot-mobile-plugins/godot-vision?style=plastic&label=%20" /></a> |

<br>

<a name="credits"></a>

# <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-oauth2/main/addon/src/main/icon.png" width="24"> Credits

Developed by [Cengiz](https://github.com/cengiz-pz)

Based on [Godot Mobile Plugin Template v9](https://github.com/godot-mobile-plugins/godot-plugin-template/tree/v9)

Original repository: [Godot OAuth 2.0 Plugin](https://github.com/godot-mobile-plugins/godot-oauth2)

<br>

<a name="contributing"></a>

# <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-oauth2/main/addon/src/main/icon.png" width="24"> Contributing

Contributions are welcome. Please see the [contributing guide](https://godot-mobile-plugins.github.io/godot-oauth2/contributing/) in the repository for details.

<br>

# 💖 Support the Project

If this plugin has helped you, consider supporting its development! Every bit of support helps keep the plugin updated and bug-free.

| ✦ | Ways to Help | How to do it |
| :--- | :--- | :--- |
|✨⭐| **Spread the Word** | [Star this repo](https://github.com/godot-mobile-plugins/godot-oauth2/stargazers) to help others find it. |
|💡✨| **Give Feedback** | [Open an issue](https://github.com/godot-mobile-plugins/godot-oauth2/issues) or [suggest a feature](https://github.com/godot-mobile-plugins/godot-oauth2/issues/new). |
|🧩| **Contribute** | [Submit a PR](https://github.com/godot-mobile-plugins/godot-oauth2?tab=contributing-ov-file) to help improve the codebase. |
|❤️| **Buy a Coffee** | Support the maintainers on GitHub Sponsors or other platforms. |

<br>

## ⭐ Star History

[![Star History Chart](https://api.star-history.com/svg?repos=godot-mobile-plugins/godot-oauth2&type=date&theme=dark&legend=top-left)](https://www.star-history.com/?repos=godot-mobile-plugins%2Fgodot-oauth2&type=date&theme=dark&legend=top-left)
