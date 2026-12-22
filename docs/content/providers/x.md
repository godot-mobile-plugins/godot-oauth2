---
title: X
icon: fontawesome/brands/x-twitter
---

# <img src="../images/icon.png" width="16"> X

We can access the [X Developer Console](https://developer.x.com/en/portal/dashboard)

Follow these steps to configure your app:

- Create a Project and an App.
- In the App's **User authentication settings**, enable OAuth 2.0.
- Set the type of App to **Native App**. Native apps are public clients, so no Client Secret is needed.
- Add the app's redirect URI (for example `mygame://auth/callback`) as a Callback URI.
- Copy the OAuth 2.0 Client ID.

## Notes

- PKCE is required (enabled by default).
- Leave the client secret empty. A client secret is only used by confidential clients (Web App, Automated App or bot), and X expects those to send it in an `Authorization` header, which this plugin does not do.
- Callback URIs must exactly match the redirect URI configured on the OAuth2 node.
- X does not return an `id_token`, so the session is not saved automatically. Call `save_session()` with an identifier of your choice, for example the user ID returned by the `https://api.x.com/2/users/me` endpoint.
- The `offline.access` scope is needed for X to issue a refresh token. Without it, the access token expires after two hours.

Default scopes: tweet.read, users.read, offline.access.
