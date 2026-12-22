---
title: GitHub
icon: fontawesome/brands/github
---

# <img src="../images/icon.png" width="16"> GitHub

We can access the [GitHub Developer Console](https://github.com/settings/developers) 

Follow these steps to configure your app:

- Create a New OAuth App.
- Set application name and homepage URL.
- Set Authorization callback URL (redirect URI).
- Copy Client ID and Client Secret.

## Notes

- PKCE is optional (disabled by default).
- Custom URI schemes are supported.
- Supports the [device flow](../features/device-flow.md) once **Device Flow** is enabled in the OAuth app settings.

Default scopes: read:user, user:email.
