
package com.alganabe.launcher_icon;
import android.app.*;
import android.content.*;
import android.os.Build;
import org.json.*;
public class AdhanScheduler {
  public static void scheduleAll(Context c, String json){
    c.getSharedPreferences("noor_adhan",Context.MODE_PRIVATE).edit().putString("list",json).apply();
    reschedule(c);
  }
  public static void addOne(Context c, String json){
    try{
      String cur=c.getSharedPreferences("noor_adhan",Context.MODE_PRIVATE).getString("list","[]");
      JSONArray a=new JSONArray(cur); JSONArray b=new JSONArray(json);
      for(int i=0;i<b.length();i++) a.put(b.getJSONObject(i));
      scheduleAll(c,a.toString());
    }catch(Exception e){ scheduleAll(c,json); }
  }
  public static void reschedule(Context c){
    String json=c.getSharedPreferences("noor_adhan",Context.MODE_PRIVATE).getString("list","[]");
    AlarmManager am=(AlarmManager)c.getSystemService(Context.ALARM_SERVICE);
    try{
      JSONArray a=new JSONArray(json); long now=System.currentTimeMillis();
      for(int i=0;i<a.length();i++){
        JSONObject o=a.getJSONObject(i); long t=o.getLong("time"); int id=o.getInt("id");
        Intent in=new Intent(c,AdhanReceiver.class);
        in.putExtra("title",o.optString("title","حان وقت الصلاة"));
        in.putExtra("sound",o.optString("sound","adhan_qatami"));
        in.putExtra("kind",o.optString("kind","adhan"));
        in.putExtra("body",o.optString("body",""));
        PendingIntent pi=PendingIntent.getBroadcast(c,id,in,PendingIntent.FLAG_UPDATE_CURRENT|PendingIntent.FLAG_IMMUTABLE);
        if(t<=now){ am.cancel(pi); continue; }
        Intent show=new Intent(c,AdhanReceiver.class);
        PendingIntent showPi=PendingIntent.getBroadcast(c,900000+id,show,PendingIntent.FLAG_UPDATE_CURRENT|PendingIntent.FLAG_IMMUTABLE);
        // setAlarmClock: exact, wakes device, exempt from exact-alarm permission, shows alarm icon.
        am.setAlarmClock(new AlarmManager.AlarmClockInfo(t,showPi),pi);
      }
    }catch(Exception ignored){}
  }
}
