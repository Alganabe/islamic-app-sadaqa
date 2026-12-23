
package com.alganabe.launcher_icon;
import android.content.*;
public class BootReceiver extends BroadcastReceiver{
  public void onReceive(Context c,Intent i){ AdhanScheduler.reschedule(c); }
}
