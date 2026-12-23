
package com.alganabe.launcher_icon;
import android.app.*;
import android.content.*;
import android.media.*;
import android.os.*;
public class AdhanService extends Service{
  MediaPlayer mp; PowerManager.WakeLock wl;
  public IBinder onBind(Intent i){return null;}
  public int onStartCommand(Intent i,int f,int id){
    if(i!=null && "STOP".equals(i.getAction())){ stopSelf(); return START_NOT_STICKY; }
    String title=i!=null?i.getStringExtra("title"):"حان وقت الصلاة";
    String sound=i!=null?i.getStringExtra("sound"):"adhan_qatami";
    NotificationManager nm=(NotificationManager)getSystemService(NOTIFICATION_SERVICE);
    if(Build.VERSION.SDK_INT>=26){
      NotificationChannel ch=new NotificationChannel("adhan_playing","الأذان",NotificationManager.IMPORTANCE_HIGH);
      ch.setSound(null,null); nm.createNotificationChannel(ch);
    }
    Intent stop=new Intent(this,AdhanService.class); stop.setAction("STOP");
    PendingIntent stopPi=PendingIntent.getService(this,1,stop,PendingIntent.FLAG_UPDATE_CURRENT|PendingIntent.FLAG_IMMUTABLE);
    Intent open=getPackageManager().getLaunchIntentForPackage(getPackageName());
    PendingIntent openPi=open==null?null:PendingIntent.getActivity(this,2,open,PendingIntent.FLAG_UPDATE_CURRENT|PendingIntent.FLAG_IMMUTABLE);
    Notification.Builder b=Build.VERSION.SDK_INT>=26?new Notification.Builder(this,"adhan_playing"):new Notification.Builder(this);
    b.setContentTitle(title).setContentText("الله أكبر، حان الآن وقت الصلاة")
     .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
     .setCategory(Notification.CATEGORY_ALARM).setVisibility(Notification.VISIBILITY_PUBLIC)
     .setOngoing(true).addAction(android.R.drawable.ic_media_pause,"إيقاف الأذان",stopPi);
    if(openPi!=null){ b.setContentIntent(openPi); b.setFullScreenIntent(openPi,true); }
    startForeground(777,b.build());
    try{
      PowerManager pm=(PowerManager)getSystemService(POWER_SERVICE);
      wl=pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK,"noor:adhan"); wl.acquire(10*60*1000L);
    }catch(Exception ignored){}
    int res=getResources().getIdentifier(sound,"raw",getPackageName());
    if(res==0) res=getResources().getIdentifier("adhan_qatami","raw",getPackageName());
    if(mp!=null){try{mp.stop();mp.release();}catch(Exception ignored){}}
    mp=MediaPlayer.create(this,res);
    if(mp!=null){
      mp.setAudioAttributes(new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).setContentType(AudioAttributes.CONTENT_TYPE_MUSIC).build());
      mp.setWakeMode(getApplicationContext(),PowerManager.PARTIAL_WAKE_LOCK);
      mp.setOnCompletionListener(m->stopSelf());
      mp.start();
    } else stopSelf();
    return START_NOT_STICKY;
  }
  public void onDestroy(){
    if(mp!=null){try{mp.stop();mp.release();}catch(Exception ignored){} mp=null;}
    if(wl!=null&&wl.isHeld()) wl.release();
    super.onDestroy();
  }
}
