package com.alganabe.launcher_icon;
import android.app.*;
import android.content.*;
import android.graphics.*;
import android.os.*;
import android.view.*;
import android.widget.*;
public class AdhanActivity extends Activity {
  BroadcastReceiver done;
  protected void onCreate(Bundle b){
    super.onCreate(b);
    if(Build.VERSION.SDK_INT>=27){ setShowWhenLocked(true); setTurnScreenOn(true); }
    getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON|WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED|WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON|WindowManager.LayoutParams.FLAG_DISMISS_KEYGUARD);
    if(Build.VERSION.SDK_INT>=26){ KeyguardManager km=(KeyguardManager)getSystemService(KEYGUARD_SERVICE); if(km!=null) km.requestDismissKeyguard(this,null); }
    String title=getIntent().getStringExtra("title"); if(title==null) title="حان وقت الصلاة";
    LinearLayout root=new LinearLayout(this); root.setOrientation(LinearLayout.VERTICAL); root.setGravity(Gravity.CENTER);
    root.setBackgroundColor(Color.rgb(6,61,43)); root.setPadding(64,64,64,64);
    ImageView logo=new ImageView(this);
    int icon=getResources().getIdentifier("ic_launcher","mipmap",getPackageName());
    if(icon!=0) logo.setImageResource(icon);
    root.addView(logo,new LinearLayout.LayoutParams(420,420));
    TextView t=new TextView(this); t.setText(title); t.setTextColor(Color.WHITE); t.setTextSize(36); t.setGravity(Gravity.CENTER); t.setPadding(0,48,0,16); root.addView(t);
    TextView s=new TextView(this); s.setText("الله أكبر، الله أكبر"); s.setTextColor(Color.rgb(255,215,130)); s.setTextSize(26); s.setGravity(Gravity.CENTER); root.addView(s);
    Button stop=new Button(this); stop.setText("إيقاف الأذان"); stop.setTextSize(22);
    LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(-1,170); lp.topMargin=80; root.addView(stop,lp);
    stop.setOnClickListener(v->{ Intent i=new Intent(this,AdhanService.class); i.setAction("STOP"); startService(i); finish(); });
    setContentView(root);
    done=new BroadcastReceiver(){ public void onReceive(Context c,Intent i){ finish(); } };
    if(Build.VERSION.SDK_INT>=33) registerReceiver(done,new IntentFilter("com.alganabe.ADHAN_DONE"),Context.RECEIVER_NOT_EXPORTED); else registerReceiver(done,new IntentFilter("com.alganabe.ADHAN_DONE"));
  }
  protected void onDestroy(){ if(done!=null) try{unregisterReceiver(done);}catch(Exception ignored){} super.onDestroy(); }
}
