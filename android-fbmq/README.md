# Android web bridge: `fbmq_<appId>` bypasses the bridge token (android_sdk 5.8.1)

App = examples/example-app-fbpixel integration (AdjustBridge + registerFacebookSDKJSInterface,
FB pixel mapping), unmodified SDK from Maven Central. The app page embeds a cross-origin iframe
(stand-in for a third-party ad). The iframe:
1. calls `AdjustBridge.trackEvent` without / with a wrong token -> dropped (control: the 5.5.1 fix works);
2. calls `fbmq_<appId>.sendEvent(...)` -> Adjust events with attacker partner params are tracked.
Adjust hosts are blackholed and the app uses an unresolvable url strategy domain; evidence is logcat.
