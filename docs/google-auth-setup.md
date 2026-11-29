# Google authentication and Gmail service

Google sign-in is implemented in `src/WOA/Authentication/` using AppAuth.
It is optional and is disabled by default. `GmailService` can send mail when
the user granted the Gmail send scope, but there is currently no email-sending
workflow in the app UI.

## Current configuration

The checked-in physical plist is
[`src/WOA/Resources/Info.plist`](../src/WOA/Resources/Info.plist). It contains:

- `GoogleIOSClientID`, set from the `GOOGLE_IOS_CLIENT_ID` build setting.
- A fixed custom URL scheme for the configured OAuth client ID. The scheme
  must match the reversed client ID.

The Xcode project references `src/Config/Configurations.xcconfig`; that file is
ignored by Git and is not included. Create it locally with the appropriate
`GOOGLE_IOS_CLIENT_ID` value if you use the iOS OAuth client. The client ID must
match the reversed scheme already present in `Info.plist`; changing clients
requires updating that scheme as well. Never commit OAuth credentials or
private keys. Values compiled into `Info.plist` can be read from the app
bundle; installed-app client IDs are not secrets.

The app links AppAuth and has the network client sandbox entitlement needed
for API calls and Google redirects. Google authentication uses only the iOS
OAuth client flow, with its custom URL scheme redirect; no client secret or
loopback listener is used.

## Enable sign-in

The Settings view exposes **Richiedi autenticazione Google**. Configure the
iOS OAuth client ID and matching URL scheme before enabling sign-in.

For Google Cloud, configure an OAuth consent screen and an iOS OAuth client.
The app requests OpenID, email, profile, and
`https://www.googleapis.com/auth/gmail.send` during interactive sign-in. Add
the Gmail API if the Gmail service will be used. Google's console requirements,
testing-user restrictions, and verification rules can change; consult current
Google documentation.

## Sign-in behavior

- With authentication disabled, `AuthGate` shows the app content directly.
- With authentication enabled, startup checks for configured credentials and
  a stored session, then verifies the Google browser session using the default
  browser. The browser check has a 120-second timeout.
- Interactive login requests offline access and asks the user to select an
  account and consent. The app uses its custom URL scheme to receive the
  authorization response.
- Stored sessions from the former Desktop client are discarded; only sessions
  created by the iOS OAuth client are accepted.
- Offline startup is allowed only if an earlier online check or interactive
  sign-in succeeded. The remembered-success flag is in `UserDefaults` and has
  no age limit.
- The logout button calls `signOut()` and removes the local session; it does
  not revoke the Google grant. Browser sign-out while WOA is running does not
  immediately change the app session.

This is a client-side UI gate, not server-side access control for local data.

## Token storage and Gmail service

AppAuth authorization state is archived to the macOS Keychain using the
`google.oauth.authstate` account and the app bundle identifier as service.
Refreshed tokens are persisted. Do not put OAuth tokens in settings JSON,
logs, or source control. The last-successful-startup flag and OAuth client
marker are small `UserDefaults` values, not the token store.

`GmailService.send(to:subject:body:isHTML:cc:bcc:)` requires the granted
`gmail.send` scope, obtains a fresh access token, and sends to the Gmail API.
It reports invalid recipients, missing scope, HTTP errors, and transport
errors. The implementation supports plain text or HTML bodies; it does not
implement attachments.

## Troubleshooting

- **Missing Google client configuration:** inspect the built
  `WOA.app/Contents/Info.plist`; confirm the iOS client ID build setting.
- **Google iOS redirect does not return to WOA:** ensure the URL scheme exactly
  matches the reverse of `GoogleIOSClientID`.
- **Browser authorization cannot reach the app:** ensure the URL scheme
  matches the configured client ID and that WOA is registered for the scheme.
- **Gmail send reports missing scope:** sign in again and grant the Gmail send
  permission.
- **OAuth testing users cannot sign in:** check the consent screen audience
  and test-user configuration in Google Cloud.
