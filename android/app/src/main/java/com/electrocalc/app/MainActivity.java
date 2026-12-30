package com.electrocalc.app;

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.graphics.Color;
import android.net.Uri;
import android.os.Bundle;
import android.webkit.*;
import android.widget.Toast;
import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.util.Collections;

public final class MainActivity extends Activity {
    private static final String HOST = "appassets.androidplatform.net";
    private static final String PAGE = "https://" + HOST + "/assets/index.html";
    private WebView view;

    private boolean isLocal(Uri u) {
        return "https".equals(u.getScheme()) && HOST.equals(u.getHost()) &&
               (u.getPort() == -1 || u.getPort() == 443) && u.getUserInfo() == null &&
               "/assets/index.html".equals(u.getPath()) && u.getQuery() == null;
    }
    private WebResourceResponse intercept(Uri uri) {
        // Calculator embeds diagrams as data:image; no network access is needed for these.
        if ("data".equals(uri.getScheme()) && uri.toString().startsWith("data:image/")) return null;
        if (isLocal(uri)) {
            try {
                return new WebResourceResponse("text/html", "UTF-8", 200, "OK",
                    Collections.singletonMap("Cache-Control", "no-store"),
                    getAssets().open("index.html"));
            } catch (IOException ignored) { }
        }
        // Deny every request except the exact bundled HTML; no file:// content or network.
        return new WebResourceResponse("text/plain", "UTF-8", 404, "Not Found",
            Collections.emptyMap(), new ByteArrayInputStream(new byte[0]));
    }
    private boolean navigate(Uri uri) {
        if (isLocal(uri)) return false;
        String scheme = uri.getScheme();
        if (("https".equalsIgnoreCase(scheme) || "http".equalsIgnoreCase(scheme)) && uri.getHost()!=null && !HOST.equals(uri.getHost())) {
            try { startActivity(new Intent(Intent.ACTION_VIEW, uri).addCategory(Intent.CATEGORY_BROWSABLE)); }
            catch (ActivityNotFoundException e) { Toast.makeText(this, "Не найден браузер для ссылки", Toast.LENGTH_SHORT).show(); }
        }
        return true;
    }
    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().setStatusBarColor(Color.rgb(18,59,50));
        getWindow().setNavigationBarColor(Color.rgb(18,59,50));
        view = new WebView(this);
        view.setBackgroundColor(Color.WHITE);
        WebSettings s = view.getSettings();
        s.setJavaScriptEnabled(true); // calculator logic is the bundled local HTML only
        s.setDomStorageEnabled(true);
        s.setAllowFileAccess(false);
        s.setAllowContentAccess(false);
        s.setAllowFileAccessFromFileURLs(false);
        s.setAllowUniversalAccessFromFileURLs(false);
        s.setMixedContentMode(WebSettings.MIXED_CONTENT_NEVER_ALLOW);
        s.setBlockNetworkLoads(true);
        s.setSupportMultipleWindows(false);
        s.setJavaScriptCanOpenWindowsAutomatically(false);
        s.setSupportZoom(true);
        s.setBuiltInZoomControls(true);
        s.setDisplayZoomControls(false);
        s.setUseWideViewPort(true);
        s.setLoadWithOverviewMode(true);
        view.setWebViewClient(new WebViewClient() {
            @Override public WebResourceResponse shouldInterceptRequest(WebView v, WebResourceRequest r) { return intercept(r.getUrl()); }
            @Override public WebResourceResponse shouldInterceptRequest(WebView v, String url) { return intercept(Uri.parse(url)); }
            @Override public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest r) { return r.isForMainFrame() && r.hasGesture() ? navigate(r.getUrl()) : !isLocal(r.getUrl()); }
            @Override public boolean shouldOverrideUrlLoading(WebView v, String url) { return navigate(Uri.parse(url)); }
        });
        setContentView(view);
        if (state == null || view.restoreState(state) == null) view.loadUrl(PAGE);
    }
    @Override protected void onSaveInstanceState(Bundle out) {
        super.onSaveInstanceState(out);
        if (view != null) view.saveState(out);
    }
    @Override public void onBackPressed() {
        if (view != null && view.canGoBack()) view.goBack(); else super.onBackPressed();
    }
    @Override protected void onDestroy() {
        if (view != null) { view.destroy(); view = null; }
        super.onDestroy();
    }
}