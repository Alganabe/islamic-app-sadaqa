package com.alganabe.launcher_icon;

import android.content.Context;
import android.content.Intent;
import android.net.Uri;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodChannel;

public class LauncherIconPlugin implements FlutterPlugin {
    private MethodChannel channel;

    @Override
    public void onAttachedToEngine(FlutterPluginBinding binding) {
        final Context context = binding.getApplicationContext();
        channel = new MethodChannel(binding.getBinaryMessenger(), "noor.alquran/links");
        channel.setMethodCallHandler((call, result) -> {
            if ("openUrl".equals(call.method)) {
                String url = call.argument("url");
                try {
                    Intent intent = new Intent(Intent.ACTION_VIEW, Uri.parse(url));
                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                    context.startActivity(intent);
                    result.success(true);
                } catch (Exception e) {
                    result.success(false);
                }
            } else {
                result.notImplemented();
            }
        });
    }

    @Override
    public void onDetachedFromEngine(FlutterPluginBinding binding) {
        if (channel != null) channel.setMethodCallHandler(null);
    }
}
