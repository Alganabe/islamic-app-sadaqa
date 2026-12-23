
package com.alganabe.launcher_icon;
import android.content.*;
import android.os.Build;
public class AdhanReceiver extends BroadcastReceiver{
  public void onReceive(Context c,Intent i){
    if(i.getStringExtra("sound")==null) return; // alarm-clock show intent
    Intent s=new Intent(c,AdhanService.class);
    s.putExtra("title",i.getStringExtra("title"));
    s.putExtra("sound",i.getStringExtra("sound"));
    if(Build.VERSION.SDK_INT>=26) c.startForegroundService(s); else c.startService(s);
  }
}
