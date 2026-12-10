package com.example.fbmqpoc;

import android.app.Activity;
import android.os.Bundle;
import android.util.Log;
import android.webkit.ConsoleMessage;
import android.webkit.WebChromeClient;
import android.webkit.WebView;
import android.webkit.WebViewClient;

import com.adjust.sdk.webbridge.AdjustBridge;
import com.adjust.sdk.webbridge.AdjustBridgeInstance;

// Integration copied from adjust/android_sdk examples/example-app-fbpixel/MainActivity.java.
public class MainActivity extends Activity {
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        WebView webView = new WebView(this);
        setContentView(webView);
        webView.getSettings().setJavaScriptEnabled(true);
        webView.setWebViewClient(new WebViewClient());
        webView.setWebChromeClient(new WebChromeClient() {
            public boolean onConsoleMessage(ConsoleMessage m) {
                Log.d("PoC-Console", m.sourceId() + ":" + m.lineNumber() + " " + m.message());
                return true;
            }
        });
        AdjustBridgeInstance instance = AdjustBridge.registerAndGetInstance(getApplication(), webView);
        instance.registerFacebookSDKJSInterface();
        webView.loadUrl("file:///android_asset/app.html");
    }

    @Override
    protected void onDestroy() {
        AdjustBridge.unregister();
        super.onDestroy();
    }
}
