package com.alganabe.launcher_icon;

import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.provider.Settings;
import android.speech.tts.TextToSpeech;
import android.app.*;
import android.os.*;
import java.util.*;
import java.util.Locale;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodChannel;

public class LauncherIconPlugin implements FlutterPlugin {
    private MethodChannel channel;
    private TextToSpeech tts;
    private boolean ttsReady=false;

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
            } else if ("scheduleAdhan".equals(call.method)) {
                if (Boolean.TRUE.equals(call.argument("append"))) AdhanScheduler.addOne(context, call.argument("json")); else AdhanScheduler.scheduleAll(context, call.argument("json"));
                result.success(true);
            } else if ("speak".equals(call.method)) {
                String text = call.argument("text");
                if (tts == null) {
                    tts = new TextToSpeech(context, status -> {
                        ttsReady = status == TextToSpeech.SUCCESS;
                        if (ttsReady) { tts.setLanguage(new Locale("ar")); tts.setSpeechRate(0.85f); tts.speak(text, TextToSpeech.QUEUE_FLUSH, null, "noor"); }
                    });
                } else {
                    tts.setLanguage(new Locale("ar")); tts.setSpeechRate(0.85f);
                    tts.speak(text, TextToSpeech.QUEUE_FLUSH, null, "noor");
                }
                result.success(true);
            } else if ("stopSpeak".equals(call.method)) {
                if (tts != null) tts.stop();
                result.success(true);
            } else if ("showPersistent".equals(call.method) || "hidePersistent".equals(call.method) || "testNotification".equals(call.method)) {
                NotificationManager nm=(NotificationManager)context.getSystemService(Context.NOTIFICATION_SERVICE);
                if ("hidePersistent".equals(call.method)) { if(nm!=null) nm.cancel(8801); result.success(true); }
                else if (nm==null) { result.success(false); }
                else {
                    boolean persistent="showPersistent".equals(call.method);
                    String chId=persistent?"next_prayer_persistent":"prayer_pre_10";
                    if (Build.VERSION.SDK_INT>=26) {
                        NotificationChannel ch=new NotificationChannel(chId,persistent?"الصلاة القادمة":"تنبيه قبل الصلاة",
                            persistent?NotificationManager.IMPORTANCE_LOW:NotificationManager.IMPORTANCE_HIGH);
                        ch.setLockscreenVisibility(Notification.VISIBILITY_PUBLIC); nm.createNotificationChannel(ch);
                    }
                    Intent open=context.getPackageManager().getLaunchIntentForPackage(context.getPackageName());
                    PendingIntent pi=open==null?null:PendingIntent.getActivity(context,4,open,PendingIntent.FLAG_UPDATE_CURRENT|PendingIntent.FLAG_IMMUTABLE);
                    Notification.Builder b=Build.VERSION.SDK_INT>=26?new Notification.Builder(context,chId):new Notification.Builder(context);
                    int icon=context.getResources().getIdentifier("ic_launcher","mipmap",context.getPackageName());
                    b.setSmallIcon(android.R.drawable.ic_lock_idle_alarm).setVisibility(Notification.VISIBILITY_PUBLIC);
                    if (icon!=0) b.setLargeIcon(android.graphics.BitmapFactory.decodeResource(context.getResources(),icon));
                    if (pi!=null) b.setContentIntent(pi);
                    if (persistent) {
                        long when=((Number)call.argument("when")).longValue();
                        b.setContentTitle((String)call.argument("title")).setContentText((String)call.argument("body"))
                         .setOngoing(true).setAutoCancel(false).setWhen(when).setShowWhen(true)
                         .setUsesChronometer(true);
                        if (Build.VERSION.SDK_INT>=24) b.setChronometerCountDown(true);
                        nm.notify(8801,b.build());
                    } else {
                        b.setContentTitle("إشعار تجريبي").setContentText("الإشعارات تعمل، بارك الله فيك")
                         .setPriority(Notification.PRIORITY_HIGH).setAutoCancel(true);
                        nm.notify(8802,b.build());
                    }
                    result.success(true);
                }
            } else if ("adhanStatus".equals(call.method)) {
                Map<String,Object> m=new HashMap<>();
                NotificationManager nm=(NotificationManager)context.getSystemService(Context.NOTIFICATION_SERVICE);
                m.put("notifications", nm!=null && nm.areNotificationsEnabled());
                AlarmManager am=(AlarmManager)context.getSystemService(Context.ALARM_SERVICE);
                m.put("exact", Build.VERSION.SDK_INT<31 || (am!=null && am.canScheduleExactAlarms()));
                m.put("fullScreen", Build.VERSION.SDK_INT<34 || (nm!=null && nm.canUseFullScreenIntent()));
                PowerManager pm=(PowerManager)context.getSystemService(Context.POWER_SERVICE);
                m.put("battery", pm!=null && pm.isIgnoringBatteryOptimizations(context.getPackageName()));
                result.success(m);
            } else if ("openSettings".equals(call.method)) {
                String type = call.argument("type");
                try {
                    Intent intent;
                    if ("fullScreen".equals(type) && android.os.Build.VERSION.SDK_INT >= 34) {
                        intent = new Intent(Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT, Uri.parse("package:" + context.getPackageName()));
                    } else if ("exact".equals(type) && android.os.Build.VERSION.SDK_INT >= 31) {
                        intent = new Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, Uri.parse("package:" + context.getPackageName()));
                    } else if ("battery".equals(type)) {
                        intent = new Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS, Uri.parse("package:" + context.getPackageName()));
                    } else if ("notifications".equals(type) && android.os.Build.VERSION.SDK_INT >= 26) {
                        intent = new Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS);
                        intent.putExtra(Settings.EXTRA_APP_PACKAGE, context.getPackageName());
                    } else {
                        intent = new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:" + context.getPackageName()));
                    }
                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                    context.startActivity(intent);
                    result.success(true);
                } catch (Exception e) { result.success(false); }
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
