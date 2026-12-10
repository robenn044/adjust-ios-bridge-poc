# Adjust iOS web bridge PoC (ios_sdk v5.8.2, unmodified via SPM)

Minimal hybrid app integrated like adjust/ios_sdk examples/AdjustExample-WebView. A third-party
page opened in the app's WKWebView calls the bridge's `Adjust.setTestOptions`, tears down the
app's SDK, wipes its persisted state and redirects all SDK telemetry to the attacker origin.

- App/: the victim app (ObjC, WKWebView + AdjustBridge, native "Buy Premium" event).
- server/attacker_server.py: attacker origin (serves partner.html, records SDK requests,
  returns a session `deeplink`).
- UITests/: drives tap link -> wait -> native purchase.
- CI: three simulator scenarios (control / attack / attack-optout), Adjust hosts blocked, video +
  device log + received requests uploaded as artifacts; plus an unsigned .ipa for sideloading.

No traffic is sent to Adjust: the legit config uses an unresolvable url strategy domain and
Adjust production hostnames are blackholed on the runner.
