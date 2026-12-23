package com.alganabe.launcher_icon;
import android.app.*;
import android.content.*;
import android.graphics.BitmapFactory;
import android.os.Build;
public class AdhanReceiver extends BroadcastReceiver{
  public void onReceive(Context c,Intent i){
    if(i.getStringExtra("sound")==null) return;
    String kind=i.getStringExtra("kind");
    if("pre".equals(kind)){
      NotificationManager nm=(NotificationManager)c.getSystemService(Context.NOTIFICATION_SERVICE);
      if(Build.VERSION.SDK_INT>=26){
        NotificationChannel ch=new NotificationChannel("prayer_pre_10","تنبيه قبل الصلاة",NotificationManager.IMPORTANCE_HIGH);
        ch.setLockscreenVisibility(Notification.VISIBILITY_PUBLIC); nm.createNotificationChannel(ch);
      }
      Intent open=c.getPackageManager().getLaunchIntentForPackage(c.getPackageName());
      PendingIntent pi=open==null?null:PendingIntent.getActivity(c,3,open,PendingIntent.FLAG_UPDATE_CURRENT|PendingIntent.FLAG_IMMUTABLE);
      Notification.Builder b=Build.VERSION.SDK_INT>=26?new Notification.Builder(c,"prayer_pre_10"):new Notification.Builder(c);
      int icon=c.getResources().getIdentifier("ic_launcher","mipmap",c.getPackageName());
      b.setContentTitle(i.getStringExtra("title")).setContentText(i.getStringExtra("body"))
       .setSmallIcon(android.R.drawable.ic_lock_idle_alarm).setCategory(Notification.CATEGORY_REMINDER)
       .setVisibility(Notification.VISIBILITY_PUBLIC).setPriority(Notification.PRIORITY_HIGH).setAutoCancel(true);
      if(icon!=0) b.setLargeIcon(BitmapFactory.decodeResource(c.getResources(),icon));
      if(pi!=null) b.setContentIntent(pi);
      nm.notify(8800,b.build());
      return;
    }
    Intent s=new Intent(c,AdhanService.class);
    s.putExtra("title",i.getStringExtra("title"));
    s.putExtra("sound",i.getStringExtra("sound"));
    if(Build.VERSION.SDK_INT>=26) c.startForegroundService(s); else c.startService(s);
  }
}
