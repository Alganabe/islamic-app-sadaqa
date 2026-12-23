package com.alganabe.launcher_icon;
import android.app.*;
import android.content.*;
import android.content.pm.ServiceInfo;
import android.graphics.BitmapFactory;
import android.media.*;
import android.os.*;
public class AdhanService extends Service{
  MediaPlayer mp; PowerManager.WakeLock wl;
  public IBinder onBind(Intent i){return null;}
  void finishAll(){ sendBroadcast(new Intent("com.alganabe.ADHAN_DONE").setPackage(getPackageName())); stopForeground(true); stopSelf(); }
  public int onStartCommand(Intent i,int f,int id){
    if(i!=null && "STOP".equals(i.getAction())){ if(mp!=null){try{mp.stop();}catch(Exception ignored){}} finishAll(); return START_NOT_STICKY; }
    String title=i!=null&&i.getStringExtra("title")!=null?i.getStringExtra("title"):"حان وقت الصلاة";
    String sound=i!=null&&i.getStringExtra("sound")!=null?i.getStringExtra("sound"):"adhan_qatami";
    NotificationManager nm=(NotificationManager)getSystemService(NOTIFICATION_SERVICE);
    if(Build.VERSION.SDK_INT>=26){
      NotificationChannel ch=new NotificationChannel("adhan_popup_v2","الأذان ملء الشاشة",NotificationManager.IMPORTANCE_HIGH);
      ch.setSound(null,null); ch.enableVibration(true); ch.setLockscreenVisibility(Notification.VISIBILITY_PUBLIC); nm.createNotificationChannel(ch);
    }
    Intent stop=new Intent(this,AdhanService.class); stop.setAction("STOP");
    PendingIntent stopPi=PendingIntent.getService(this,1,stop,PendingIntent.FLAG_UPDATE_CURRENT|PendingIntent.FLAG_IMMUTABLE);
    Intent popup=new Intent(this,AdhanActivity.class); popup.putExtra("title",title);
    popup.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK|Intent.FLAG_ACTIVITY_CLEAR_TOP|Intent.FLAG_ACTIVITY_SINGLE_TOP);
    PendingIntent popupPi=PendingIntent.getActivity(this,2,popup,PendingIntent.FLAG_UPDATE_CURRENT|PendingIntent.FLAG_IMMUTABLE);
    Notification.Builder b=Build.VERSION.SDK_INT>=26?new Notification.Builder(this,"adhan_popup_v2"):new Notification.Builder(this);
    int icon=getResources().getIdentifier("ic_launcher","mipmap",getPackageName());
    b.setContentTitle(title).setContentText("الله أكبر، حان الآن وقت الصلاة")
     .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
     .setCategory(Notification.CATEGORY_ALARM).setVisibility(Notification.VISIBILITY_PUBLIC)
     .setPriority(Notification.PRIORITY_MAX).setOngoing(true).setAutoCancel(false)
     .setContentIntent(popupPi).setFullScreenIntent(popupPi,true)
     .addAction(android.R.drawable.ic_media_pause,"إيقاف الأذان",stopPi);
    if(icon!=0) b.setLargeIcon(BitmapFactory.decodeResource(getResources(),icon));
    if(Build.VERSION.SDK_INT>=29) startForeground(777,b.build(),ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK);
    else startForeground(777,b.build());
    // Direct launch attempt (alarm/FGS exemptions); fullScreenIntent above is the reliable locked-screen path.
    try{ startActivity(popup); }catch(Exception ignored){}
    try{ PowerManager pm=(PowerManager)getSystemService(POWER_SERVICE); wl=pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK,"noor:adhan"); wl.acquire(10*60*1000L);}catch(Exception ignored){}
    try{ Vibrator v=(Vibrator)getSystemService(VIBRATOR_SERVICE); if(v!=null) v.vibrate(new long[]{0,600,300,600},-1);}catch(Exception ignored){}
    int res=getResources().getIdentifier(sound,"raw",getPackageName());
    if(res==0) res=getResources().getIdentifier("adhan_qatami","raw",getPackageName());
    if(mp!=null){try{mp.stop();mp.release();}catch(Exception ignored){}}
    mp=MediaPlayer.create(this,res);
    if(mp!=null){
      mp.setAudioAttributes(new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).setContentType(AudioAttributes.CONTENT_TYPE_MUSIC).build());
      mp.setWakeMode(getApplicationContext(),PowerManager.PARTIAL_WAKE_LOCK);
      mp.setOnCompletionListener(m->finishAll()); mp.start();
    } else finishAll();
    return START_NOT_STICKY;
  }
  public void onDestroy(){ if(mp!=null){try{mp.stop();mp.release();}catch(Exception ignored){} mp=null;} if(wl!=null&&wl.isHeld()) wl.release(); super.onDestroy(); }
}
