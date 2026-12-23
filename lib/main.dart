import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart' as material show BorderRadius;
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:adhan/adhan.dart' as adhan;
import 'package:geolocator/geolocator.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/intl.dart';
import 'package:just_audio/just_audio.dart';
import 'package:quran/quran.dart' as quran;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'dart:convert';
import 'dart:io' show GZipCodec, File, Directory, HttpClient;
import 'package:path_provider/path_provider.dart';
import 'package:flutter/services.dart' show rootBundle, Clipboard, ClipboardData, MethodChannel;
import 'package:flutter/gestures.dart' show TapGestureRecognizer;

part 'features.dart';
const green = Color(0xFF075B43);
const gold = Color(0xFFD8B45A);

class AppSettings {
  String language; bool dark; int background; double fontSize; bool notifications;
  String method; String madhab; double lat; double lng; String city; int reciter; int repeat;
  AppSettings({this.language='ar',this.dark=false,this.background=0,this.fontSize=26,this.notifications=true,this.method='muslim_world_league',this.madhab='shafi',this.lat=33.3152,this.lng=44.3661,this.city='بغداد',this.reciter=0,this.repeat=0});
  AppSettings copy()=>AppSettings(language:language,dark:dark,background:background,fontSize:fontSize,notifications:notifications,method:method,madhab:madhab,lat:lat,lng:lng,city:city,reciter:reciter,repeat:repeat);
}
final settingsNotifier = ValueNotifier<AppSettings>(AppSettings());
AppSettings get S => settingsNotifier.value;
Future<void> loadSettings() async {
  final p=await SharedPreferences.getInstance(); final s=AppSettings();
  s.language=p.getString('language')??'ar'; s.dark=p.getBool('dark')??false;
  s.background=(p.getInt('background')??0).clamp(0,17); s.fontSize=p.getDouble('fontSize')??26;
  s.notifications=p.getBool('notifications')??true; s.method=p.getString('method')??s.method;
  s.madhab=p.getString('madhab')??'shafi'; s.lat=p.getDouble('lat')??s.lat; s.lng=p.getDouble('lng')??s.lng;
  s.city=p.getString('city')??s.city; s.reciter=p.getInt('reciter')??0; s.repeat=p.getInt('repeat')??0;
  settingsNotifier.value=s;
}
Future<void> saveSettings() async {
  final p=await SharedPreferences.getInstance(); final s=S;
  await p.setString('language',s.language); await p.setBool('dark',s.dark);
  await p.setInt('background',s.background); await p.setDouble('fontSize',s.fontSize);
  await p.setBool('notifications',s.notifications); await p.setString('method',s.method);
  await p.setString('madhab',s.madhab); await p.setDouble('lat',s.lat); await p.setDouble('lng',s.lng);
  await p.setString('city',s.city); await p.setInt('reciter',s.reciter); await p.setInt('repeat',s.repeat);
}
void updateSettings(void Function(AppSettings) fn){ final s=S.copy(); fn(s); settingsNotifier.value=s; saveSettings(); }

const _tr = <String,Map<String,String>>{
 'home':{'ar':'الرئيسية','en':'Home','de':'Start'},'quran':{'ar':'القرآن','en':'Quran','de':'Koran'},
 'audio':{'ar':'الاستماع','en':'Audio','de':'Audio'},'prayer':{'ar':'الصلاة','en':'Prayer','de':'Gebet'},
 'more':{'ar':'المزيد','en':'More','de':'Mehr'},'settings':{'ar':'الإعدادات','en':'Settings','de':'Einstellungen'},
 'language':{'ar':'اللغة','en':'Language','de':'Sprache'},'dark':{'ar':'الوضع الليلي','en':'Dark mode','de':'Dunkelmodus'},
 'background':{'ar':'الخلفية','en':'Background','de':'Hintergrund'},'font':{'ar':'حجم خط القرآن','en':'Quran font size','de':'Koranschriftgröße'},
 'notifications':{'ar':'تنبيهات الصلاة','en':'Prayer notifications','de':'Gebetsbenachrichtigungen'},
 'calculation':{'ar':'طريقة حساب الصلاة','en':'Calculation method','de':'Berechnungsmethode'},
 'location':{'ar':'الموقع','en':'Location','de':'Standort'},'reciter':{'ar':'القارئ','en':'Reciter','de':'Rezitator'},
 'reset':{'ar':'إعادة تعيين البيانات','en':'Reset data','de':'Daten zurücksetzen'},
 'search':{'ar':'ابحث في الآيات','en':'Search verses','de':'Verse suchen'},
 'bookmarks':{'ar':'العلامات المرجعية','en':'Bookmarks','de':'Lesezeichen'},
 'last':{'ar':'آخر موضع','en':'Last position','de':'Letzte Position'},
 'adhkar':{'ar':'الأذكار','en':'Adhkar','de':'Adhkar'},'tasbih':{'ar':'التسبيح','en':'Tasbih','de':'Tasbih'},
 'qibla':{'ar':'القبلة','en':'Qibla','de':'Qibla'},'duas':{'ar':'الأدعية','en':'Duas','de':'Bittgebete'},
 'hijri':{'ar':'التقويم الهجري','en':'Hijri calendar','de':'Hijri-Kalender'},
 'surahs':{'ar':'السور','en':'Surahs','de':'Suren'},'juz':{'ar':'الأجزاء','en':'Juz','de':'Juz'},
 'repeat':{'ar':'التكرار','en':'Repeat','de':'Wiederholung'},'download':{'ar':'تحميل للاستماع دون إنترنت','en':'Download for offline','de':'Offline herunterladen'},
 'autoLocation':{'ar':'تحديد الموقع تلقائياً','en':'Detect location','de':'Standort erkennen'},
 'appName':{'ar':'نور القرآن','en':'Noor Al-Quran','de':'Noor Al-Quran'},
 'hadith':{'ar':'الأحاديث النبوية','en':'Prophetic Hadith','de':'Hadith'},
 'contact':{'ar':'التواصل والدعم','en':'Contact & Support','de':'Kontakt & Support'},
};
String t(String k)=>_tr[k]?[S.language]??_tr[k]?['ar']??k;
bool get isAr=>S.language=='ar';

List<Color> get bgColors=>const [green,Color(0xFF0E7A5F)];
Color get bgPrimary=>bgColors[0];
Color get bgSecondary=>bgColors[1];


class ReciterInfo{final String name;final quran.Reciter reciter;const ReciterInfo(this.name,this.reciter);}
const reciters=[
 ReciterInfo('مشاري راشد العفاسي',quran.Reciter.arAlafasy),
 ReciterInfo('محمود خليل الحصري',quran.Reciter.arHusary),
 ReciterInfo('ماهر المعيقلي',quran.Reciter.arMaherMuaiqly),
 ReciterInfo('أحمد بن علي العجمي',quran.Reciter.arAhmedAjamy),
 ReciterInfo('علي الحذيفي',quran.Reciter.arHudhaify),
 ReciterInfo('محمد أيوب',quran.Reciter.arMuhammadAyyoub),
 ReciterInfo('محمد جبريل',quran.Reciter.arMuhammadJibreel),
 ReciterInfo('محمد صديق المنشاوي',quran.Reciter.arMinshawi),
 ReciterInfo('أبو بكر الشاطري',quran.Reciter.arShaatree),
];

final player=AudioPlayer();
final notificationsPlugin=FlutterLocalNotificationsPlugin();

Future<void> initNotifications() async {
  if(kIsWeb) return;
  tzdata.initializeTimeZones();
  try{ final name=await FlutterTimezone.getLocalTimezone().timeout(const Duration(seconds:3)); tz.setLocalLocation(tz.getLocation(name)); }catch(_){}
  const android=AndroidInitializationSettings('@mipmap/ic_launcher');
  const ios=DarwinInitializationSettings(requestAlertPermission:true,requestBadgePermission:true,requestSoundPermission:true);
  await notificationsPlugin.initialize(const InitializationSettings(android:android,iOS:ios)).timeout(const Duration(seconds:5));
}
Future<void> requestNotificationPermission() async {
  if(kIsWeb) return;
  final androidPlugin=notificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
  await androidPlugin?.requestNotificationsPermission();
  try{await androidPlugin?.requestExactAlarmsPermission();}catch(_){}
  await notificationsPlugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(alert:true,badge:true,sound:true);
}
adhan.CalculationParameters calcParams(){
  final m=switch(S.method){
    'egyptian'=>adhan.CalculationMethod.egyptian,'karachi'=>adhan.CalculationMethod.karachi,
    'umm_al_qura'=>adhan.CalculationMethod.umm_al_qura,'dubai'=>adhan.CalculationMethod.dubai,
    'qatar'=>adhan.CalculationMethod.qatar,'kuwait'=>adhan.CalculationMethod.kuwait,
    'turkey'=>adhan.CalculationMethod.turkey,'tehran'=>adhan.CalculationMethod.tehran,
    'north_america'=>adhan.CalculationMethod.north_america,_=>adhan.CalculationMethod.muslim_world_league};
  final p=m.getParameters(); p.madhab=S.madhab=='hanafi'?adhan.Madhab.hanafi:adhan.Madhab.shafi; return p;
}
adhan.PrayerTimes prayerFor(DateTime d)=>adhan.PrayerTimes(adhan.Coordinates(S.lat,S.lng),adhan.DateComponents(d.year,d.month,d.day),calcParams());
List<(String,DateTime)> prayerList(DateTime d){final p=prayerFor(d);return [('الفجر',p.fajr),('الشروق',p.sunrise),('الظهر',p.dhuhr),('العصر',p.asr),('المغرب',p.maghrib),('العشاء',p.isha)];}
const adhanVoices=[
 ('qatami','ناصر القطامي','https://archive.org/download/Adhans/AlQtami_Adhan_Fajr.mp3'),
 ('makkah','الحرم المكي - علي ملا','https://archive.org/download/Adhans/mulla.mp3'),
 ('alafasy','مشاري راشد العفاسي','https://archive.org/download/TataCaraAdzan/Adzan%20by%20Mishari%20Rashid%20al%20%27Afasy%202.mp3'),
];
const dhikrReminders=['سبحان الله وبحمده','الحمد لله','الله أكبر','أستغفر الله العظيم وأتوب إليه','لا حول ولا قوة إلا بالله','اللهم صل وسلم على نبينا محمد ﷺ','لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير'];
Future<void> schedulePrayerNotifications() async {
  if(kIsWeb) return;
  try {
    final wp = await SharedPreferences.getInstance();
    final nowW = DateTime.now();
    final list = <Map<String, Object>>[];
    for (var day = 0; day < 3; day++) {
      for (final (name, time) in prayerList(nowW.add(Duration(days: day)))) {
        list.add({'n': name, 't': time.millisecondsSinceEpoch});
      }
    }
    await wp.setString('widgetPrayers', jsonEncode(list));
    await wp.setString('widgetCity', S.city);
    await const MethodChannel('noor.alquran/widget').invokeMethod('updateWidget');
  } catch (_) {}
  await notificationsPlugin.cancelAll();
  final prefs=await SharedPreferences.getInstance();
  final dhikrOn=prefs.getBool('dhikrReminder')??true;
  if(!S.notifications && !dhikrOn && !(prefs.getBool('persistentNotif')??false)) { try{await const MethodChannel('noor.alquran/links').invokeMethod('scheduleAdhan',{'json':'[]'});}catch(_){} return; }
  await requestNotificationPermission();
  var id=1; final now=DateTime.now(); final nativeList=<Map<String,Object>>[];
  if(S.notifications){
    final voice=prefs.getString('adhanVoice')??'qatami';
    final mode=prefs.getString('adhanMode')??'full';
    final sound=mode=='takbirat'?'takbirat_$voice':'adhan_$voice';
    for(var day=0;day<7;day++){
      for(final (name,time) in prayerList(now.add(Duration(days:day)))){
        if(name=='الشروق'||time.isBefore(now)) continue;
        if(!(prefs.getBool('alert_$name')??true)) continue;
        final hh=time.hour.toString().padLeft(2,'0'); final mm=time.minute.toString().padLeft(2,'0');
        if(prefs.getBool('prePrayerNotif')??true) nativeList.add({'id':5000+id,'time':time.subtract(const Duration(minutes:10)).millisecondsSinceEpoch,'title':'الصلاة بعد ١٠ دقائق','body':'صلاة $name الساعة $hh:$mm','sound':sound,'kind':'pre'});
        nativeList.add({'id':id,'time':time.millisecondsSinceEpoch,'title':'حان وقت صلاة $name','sound':sound,'kind':'adhan'});
        if(prefs.getBool('iqamaPopup')??true){final iq=prefs.getInt('iqamaMinutes')??15; nativeList.add({'id':7000+id,'time':time.add(Duration(minutes:iq)).millisecondsSinceEpoch,'title':'إقامة صلاة $name','sound':'takbirat_$voice','kind':'iqama'});}
        id++; // native AlarmClock + full-screen popup handles adhan; exact FLN scheduling could throw and block it
      }
    }
  }
  // Dhikr / adhkar / Friday reminders as native exact alarms (reliable, survive FLN cancelAll)
  var rid=20000;
  void addReminder(DateTime time,String title,String body){
    if(time.isBefore(now))return;
    nativeList.add({'id':rid++,'time':time.millisecondsSinceEpoch,'title':title,'body':body,'sound':'adhan_qatami','kind':'pre'});
  }
  if(dhikrOn){
    final every=prefs.getInt('dhikrEveryHours')??3; var k=0;
    for(var day=0;day<7;day++)for(var hour=8;hour<=21;hour+=every){
      final base=now.add(Duration(days:day));
      addReminder(DateTime(base.year,base.month,base.day,hour),'تذكير بالذكر',dhikrReminders[k++%dhikrReminders.length]);
    }
  }
  if((prefs.getBool('adhkarReminder')??false)||(prefs.getBool('adhkarMorning')??false)||(prefs.getBool('adhkarEvening')??false)){
    for(var day=0;day<7;day++){
      final list=prayerList(now.add(Duration(days:day)));
      addReminder(list[0].$2.add(const Duration(minutes:45)),'أذكار الصباح','حان وقت أذكار الصباح، ابدأ يومك بذكر الله');
      addReminder(list[4].$2.subtract(const Duration(minutes:45)),'أذكار المساء','حان وقت أذكار المساء قبل المغرب');
    }
  }
  if(prefs.getBool('fridayReminder')??true){
    for(var day=0;day<14;day++){
      final base=now.add(Duration(days:day));
      if(base.weekday==DateTime.friday){
        addReminder(DateTime(base.year,base.month,base.day,9),'يوم الجمعة','اقرأ سورة الكهف وأكثر من الصلاة على النبي ﷺ');
        addReminder(DateTime(base.year,base.month,base.day,12,30),'الصلاة على النبي ﷺ','اللهم صل وسلم على نبينا محمد');
      }
    }
  }
  try{await const MethodChannel('noor.alquran/links').invokeMethod('scheduleAdhan',{'json':jsonEncode(nativeList)});}catch(_){}
  // Persistent next-prayer notification (ongoing, chronometer countdown)
  try{
    if(prefs.getBool('persistentNotif')??false){
      final next=nextPrayer(now);
      await const MethodChannel('noor.alquran/links').invokeMethod('showPersistent',{
        'title':'الصلاة القادمة: ${nextPrayerLabel(now,next)}',
        'body':'${S.city} • ${next.$2.hour.toString().padLeft(2,'0')}:${next.$2.minute.toString().padLeft(2,'0')}',
        'when':next.$2.millisecondsSinceEpoch});
    } else {
      await const MethodChannel('noor.alquran/links').invokeMethod('hidePersistent');
    }
  }catch(_){}
}
Future<void> openExternalLink(BuildContext context,String url) async {
  try{
    final ok=await const MethodChannel('noor.alquran/links').invokeMethod<bool>('openUrl',{'url':url});
    if(ok==true) return;
    throw Exception('no handler');
  }catch(_){
    await Clipboard.setData(ClipboardData(text:url));
    if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('تعذر الفتح، تم نسخ الرابط: $url')));
  }
}
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError=(details){FlutterError.presentError(details);};
  ErrorWidget.builder=(details)=>const MaterialApp(home:Scaffold(body:Center(child:Text('نور القرآن',style:TextStyle(fontSize:28,fontWeight:FontWeight.bold)))));
  // Render first frame immediately; never block splash on plugins/storage.
  runApp(const NoorApp());
  unawaited(_deferredInit());
}
Future<void> _deferredInit() async {
  try{await loadSettings().timeout(const Duration(seconds:3));}catch(_){}
  try{await initNotifications().timeout(const Duration(seconds:5));await schedulePrayerNotifications().timeout(const Duration(seconds:8));}catch(_){}
}

class NoorApp extends StatelessWidget{
  const NoorApp({super.key});
  @override Widget build(BuildContext context)=>ValueListenableBuilder<AppSettings>(
    valueListenable:settingsNotifier,
    builder:(context,s,_){
      final base=s.dark?ThemeData.dark(useMaterial3:true):ThemeData(useMaterial3:true);
      return MaterialApp(
        debugShowCheckedModeBanner:false,title:t('appName'),
        locale:Locale(s.language),
        theme:base.copyWith(
          colorScheme:ColorScheme.fromSeed(seedColor:green,brightness:s.dark?Brightness.dark:Brightness.light,primary:green,secondary:gold,surface:s.dark?const Color(0xFF1C1C1C):Colors.white,onSurface:s.dark?Colors.white:const Color(0xFF111827)),
          scaffoldBackgroundColor:s.dark?const Color(0xFF121212):const Color(0xFFF8FAF9),
          appBarTheme:AppBarTheme(backgroundColor:s.dark?const Color(0xFF0B3D2E):green,foregroundColor:Colors.white),
          navigationBarTheme:NavigationBarThemeData(backgroundColor:s.dark?const Color(0xFF1C1C1C):Colors.white,indicatorColor:gold.withValues(alpha:0.45)),
          cardTheme:CardThemeData(color:s.dark?const Color(0xFF1E1E1E):Colors.white),
          floatingActionButtonTheme:const FloatingActionButtonThemeData(backgroundColor:green,foregroundColor:Colors.white),inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:s.dark?const Color(0xFF1E1E1E):Colors.white,labelStyle:TextStyle(color:s.dark?Colors.white70:const Color(0xFF374151)),hintStyle:TextStyle(color:s.dark?Colors.white54:Colors.black54))),
        builder:(context,child)=>Directionality(textDirection:isAr?ui.TextDirection.rtl:ui.TextDirection.ltr,child:child!),
        home:const MainPage());
    });
}

class MainPage extends StatefulWidget{const MainPage({super.key});@override State<MainPage> createState()=>_MainPageState();}
class _MainPageState extends State<MainPage>{
  int tab=0;
  @override Widget build(BuildContext context){
    final pages=[const HomePage(),const MorePage(),const AdhkarPage(),const QuranPage()];
    return Scaffold(
      appBar:AppBar(centerTitle:true,title:Text(t('appName'),style:const TextStyle(fontWeight:FontWeight.bold)),
        actions:[IconButton(icon:const Icon(Icons.settings),tooltip:t('settings'),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const SettingsPage())))]),
      drawer:Drawer(child:ListView(children:[
        DrawerHeader(decoration:BoxDecoration(gradient:LinearGradient(colors:bgColors)),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[const Icon(Icons.nightlight_round,color:gold,size:48),Text(t('appName'),style:const TextStyle(color:Colors.white,fontSize:24,fontWeight:FontWeight.bold))])),
        ListTile(leading:const Icon(Icons.home),title:Text(t('home')),onTap:(){setState(()=>tab=0);Navigator.pop(context);}),
        ListTile(leading:const Icon(Icons.menu_book),title:Text(t('quran')),onTap:(){setState(()=>tab=3);Navigator.pop(context);}),
        ListTile(leading:const Icon(Icons.headphones),title:Text(t('audio')),onTap:(){Navigator.pop(context);Navigator.push(context,MaterialPageRoute(builder:(_)=>const AudioPage()));}),
        ListTile(leading:const Icon(Icons.access_time),title:Text(t('prayer')),onTap:(){Navigator.pop(context);Navigator.push(context,MaterialPageRoute(builder:(_)=>const PrayerPage()));}),
        ListTile(leading:const Icon(Icons.format_quote),title:Text(t('hadith')),onTap:(){Navigator.pop(context);Navigator.push(context,MaterialPageRoute(builder:(_)=>const HadithPage()));}),
        ListTile(leading:const Icon(Icons.volunteer_activism),title:Text(t('duas')),onTap:(){Navigator.pop(context);Navigator.push(context,MaterialPageRoute(builder:(_)=>const DuasPage()));}),
        ListTile(leading:const Icon(Icons.support_agent),title:Text(t('contact')),onTap:(){Navigator.pop(context);Navigator.push(context,MaterialPageRoute(builder:(_)=>const ContactPage()));}),
        ListTile(leading:const Icon(Icons.settings),title:Text(t('settings')),onTap:(){Navigator.pop(context);Navigator.push(context,MaterialPageRoute(builder:(_)=>const SettingsPage()));}),
      ])),
      body:pages[tab],
      bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(i)=>setState(()=>tab=i),destinations:[
        NavigationDestination(icon:const Icon(Icons.explore),label:'استكشف'),
        NavigationDestination(icon:const Icon(Icons.grid_view),label:t('more')),
        NavigationDestination(icon:const Icon(Icons.wb_sunny),label:t('adhkar')),
        NavigationDestination(icon:const Icon(Icons.menu_book),label:t('quran')),
      ]));
  }
}

String hijriDate(DateTime date){
  // Tabular Islamic calendar conversion.
  var y=date.year,m=date.month,d=date.day;
  if(m<3){y--;m+=12;}
  final a=y~/100; final b=2-a+(a~/4);
  final jd=(365.25*(y+4716)).floor()+(30.6001*(m+1)).floor()+d+b-1524.5;
  final l=jd-1948440+10632; final n=((l-1)~/10631);
  final l2=l-10631*n+354; final j=((10985-l2)~/5316)*((50*l2)~/17719)+(l2~/5670)*((43*l2)~/15238);
  final l3=l2-((30-j)~/15)*((17719*j)~/50)-(j~/16)*((15238*j)~/43)+29;
  final hm=(24*l3)~/709; final hd=l3-(709*hm)~/24; final hy=30*n+j-30;
  const months=['محرم','صفر','ربيع الأول','ربيع الثاني','جمادى الأولى','جمادى الثانية','رجب','شعبان','رمضان','شوال','ذو القعدة','ذو الحجة'];
  return '$hd ${months[(hm-1).clamp(0,11)]} $hy هـ';
}


(String,DateTime) nextPrayer(DateTime now){
  for(final e in prayerList(now)){ if(e.$1!='الشروق'&&e.$2.isAfter(now)) return e; }
  final f=prayerList(now.add(const Duration(days:1))).first; return f;
}
String nextPrayerLabel(DateTime now,(String,DateTime) next)=>
  next.$2.day!=now.day?'${next.$1} غداً':next.$1;
int iqamaOffset(String name)=>switch(name){'الفجر'=>20,'الظهر'=>15,'العصر'=>15,'المغرب'=>10,'العشاء'=>15,_=>0};
String gregorianAr(DateTime d){
  const months=['يناير','فبراير','مارس','أبريل','مايو','يونيو','يوليو','أغسطس','سبتمبر','أكتوبر','نوفمبر','ديسمبر'];
  const days=['الاثنين','الثلاثاء','الأربعاء','الخميس','الجمعة','السبت','الأحد'];
  return '${days[d.weekday-1]} ${d.day} ${months[d.month-1]} ${d.year} م';
}
String countdownText(Duration d){
  if(d.isNegative)d=Duration.zero;
  final h=d.inHours,m=d.inMinutes%60,sec=d.inSeconds%60;
  return '${h.toString().padLeft(2,'0')}:${m.toString().padLeft(2,'0')}:${sec.toString().padLeft(2,'0')}';
}
class LiveClockHeader extends StatefulWidget{const LiveClockHeader({super.key});@override State<LiveClockHeader> createState()=>_LiveClockHeaderState();}
class _LiveClockHeaderState extends State<LiveClockHeader>{
  late DateTime now; Timer? timer;
  @override void initState(){super.initState();now=DateTime.now();timer=Timer.periodic(const Duration(seconds:1),(_){if(mounted)setState(()=>now=DateTime.now());});}
  @override void dispose(){timer?.cancel();super.dispose();}
  @override Widget build(BuildContext context){
    final next=nextPrayer(now);
    return Column(children:[
      Row(mainAxisAlignment:MainAxisAlignment.center,children:[const Icon(Icons.location_on,color:gold),Text(S.city,style:TextStyle(color:S.dark?Colors.white:green,fontSize:20,fontWeight:FontWeight.bold))]),
      const SizedBox(height:6),
      Text(hijriDate(now),style:TextStyle(color:S.dark?Colors.white:const Color(0xFF111827),fontSize:17)),
      Text(gregorianAr(now),style:TextStyle(color:S.dark?Colors.white70:const Color(0xFF4B5563),fontSize:15)),
      const SizedBox(height:8),
      Text(DateFormat('HH:mm:ss').format(now),style:TextStyle(color:S.dark?Colors.white:green,fontSize:64,fontWeight:FontWeight.bold,letterSpacing:2)),
      Text('﴿إِنَّ الصَّلَاةَ كَانَتْ عَلَى الْمُؤْمِنِينَ كِتَابًا مَّوْقُوتًا﴾',textAlign:TextAlign.center,style:TextStyle(color:S.dark?gold:const Color(0xFF92400E),fontSize:17,height:1.7)),
      const SizedBox(height:10),
      Container(padding:const EdgeInsets.symmetric(horizontal:18,vertical:10),decoration:BoxDecoration(color:S.dark?const Color(0xFF1E3A32):const Color(0xFFE6F4EA),borderRadius:material.BorderRadius.circular(16),border:Border.all(color:gold)),
        child:Text('الصلاة القادمة: ${nextPrayerLabel(now,next)}  ${DateFormat.Hm().format(next.$2)}\nالمتبقي: ${countdownText(next.$2.difference(now))}',
          textAlign:TextAlign.center,style:TextStyle(color:S.dark?Colors.white:green,fontSize:19,fontWeight:FontWeight.bold,height:1.6))),
    ]);
  }
}
class PrayerTable extends StatelessWidget{const PrayerTable({super.key});
  @override Widget build(BuildContext context){
    final now=DateTime.now(); final next=nextPrayer(now);
    return Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(children:[
      Text('${t('prayer')} - ${S.city}',style:TextStyle(color:S.dark?gold:green,fontSize:21,fontWeight:FontWeight.bold)),
      const Divider(),
      const Row(children:[Expanded(child:Text('الصلاة',style:TextStyle(fontWeight:FontWeight.bold))),Text('الأذان',style:TextStyle(fontWeight:FontWeight.bold)),SizedBox(width:44),Text('الإقامة',style:TextStyle(fontWeight:FontWeight.bold))]),
      ...prayerList(now).map((e){
        final isNext=e.$1==next.$1&&e.$2==next.$2;
        final iq=e.$2.add(Duration(minutes:iqamaOffset(e.$1)));
        return Container(margin:const EdgeInsets.symmetric(vertical:3),padding:const EdgeInsets.symmetric(horizontal:10,vertical:9),
          decoration:BoxDecoration(color:isNext?(S.dark?const Color(0xFF1E3A32):const Color(0xFFE6F4EA)):null,borderRadius:material.BorderRadius.circular(12),border:isNext?Border.all(color:gold,width:2):null),
          child:Row(children:[Expanded(child:Text(e.$1,style:TextStyle(fontSize:18,fontWeight:isNext?FontWeight.bold:FontWeight.normal))),
            Text(DateFormat.Hm().format(e.$2),style:const TextStyle(fontSize:17,fontWeight:FontWeight.bold)),const SizedBox(width:44),
            Text(e.$1=='الشروق'?'—':DateFormat.Hm().format(iq),style:const TextStyle(fontSize:17))]));
      }),
    ])));
  }
}

class HomePage extends StatefulWidget{const HomePage({super.key});@override State<HomePage> createState()=>_HomePageState();}
class _HomePageState extends State<HomePage>{
  String? last;
  @override void initState(){super.initState();SharedPreferences.getInstance().then((p){if(mounted)setState(()=>last=p.getString('last'));});}
  @override Widget build(BuildContext context){
    return ListView(padding:const EdgeInsets.all(18),children:[
      const LiveClockHeader(),
      const SizedBox(height:16),
      const PrayerTable(),
      const SizedBox(height:12),const CircularCountdownCard(),const DailyCard(),const QuickTools(),
      if(last!=null)Card(child:ListTile(leading:Icon(Icons.bookmark,color:bgPrimary),title:Text(t('last')),subtitle:Text(last!),trailing:const Icon(Icons.chevron_left),onTap:(){
        final parts=last!.split(':');Navigator.push(context,MaterialPageRoute(builder:(_)=>ReaderPage(surah:int.parse(parts[0]),initialVerse:int.parse(parts[1]))));
      })),
      const SizedBox(height:20),
      Container(padding:const EdgeInsets.symmetric(horizontal:22,vertical:24),
        decoration:BoxDecoration(color:Colors.black.withValues(alpha:0.38),borderRadius:material.BorderRadius.circular(24),border:Border.all(color:gold,width:1.6)),
        child:Column(children:[
          const Icon(Icons.volunteer_activism,color:gold,size:38),
          const SizedBox(height:10),
          const Text('صدقة جارية',textAlign:TextAlign.center,style:TextStyle(color:gold,fontSize:27,fontWeight:FontWeight.bold)),
          const SizedBox(height:8),
          const Text('عن روح المرحوم',textAlign:TextAlign.center,style:TextStyle(color:Colors.white70,fontSize:16)),
          const SizedBox(height:4),
          const Text('خميس عاشور الجنابي',textAlign:TextAlign.center,style:TextStyle(color:Colors.white,fontSize:25,fontWeight:FontWeight.bold,height:1.5)),
          const Padding(padding:EdgeInsets.symmetric(vertical:14),child:Divider(color:gold,thickness:1,indent:50,endIndent:50)),
          const Text('نسأل الله أن يجعل هذا العمل في ميزان حسناته،\nوأن يغفر له ويرحمه ويسكنه فسيح جناته.',textAlign:TextAlign.center,style:TextStyle(color:Colors.white,fontSize:17,height:1.9)),
          const SizedBox(height:8),
          const Text('اللهم اجعل ثوابه صدقة جارية له إلى يوم الدين',textAlign:TextAlign.center,style:TextStyle(color:gold,fontSize:15,height:1.8)),
        ])),
      const SizedBox(height:10),
    ]);
  }
}

class PrayerTimesCard extends StatelessWidget{
  final DateTime date;const PrayerTimesCard({super.key,required this.date});
  @override Widget build(BuildContext context)=>Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(children:[
    Text('${t('prayer')} - ${S.city}',style:const TextStyle(color:green,fontSize:21,fontWeight:FontWeight.bold)),const Divider(),
    ...prayerList(date).map((e)=>ListTile(dense:true,leading:const Icon(Icons.access_time,color:green),title:Text(e.$1),trailing:Text(DateFormat.Hm().format(e.$2),style:const TextStyle(fontWeight:FontWeight.bold)))),
  ])));
}

const juzStarts=[(1,1),(2,142),(2,253),(3,93),(4,24),(4,148),(5,82),(6,111),(7,88),(8,41),(9,93),(11,6),(12,53),(15,1),(17,1),(18,75),(21,1),(23,1),(25,21),(27,56),(29,46),(33,31),(36,28),(39,32),(41,47),(46,1),(51,31),(58,1),(67,1),(78,1)];
String normalize(String s)=>s.replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'),'').replaceAll('إ','ا').replaceAll('أ','ا').replaceAll('آ','ا').replaceAll('ى','ي').replaceAll('ة','ه').replaceAll(RegExp(r'[^\u0621-\u064A0-9 ]'),' ').replaceAll(RegExp(r' +'),' ').trim();

class QuranPage extends StatefulWidget{const QuranPage({super.key});@override State<QuranPage> createState()=>_QuranPageState();}
class _QuranPageState extends State<QuranPage> with SingleTickerProviderStateMixin{
  late final TabController tabs=TabController(length:3,vsync:this);
  List<(int,int,String)> results=[]; bool searching=false;
  Future<void> search(String query) async {
    final q=normalize(query); if(q.length<2)return;
    setState(()=>searching=true);
    final found=await compute(_searchQuran,q);
    if(mounted)setState((){results=found;searching=false;});
  }
  @override Widget build(BuildContext context)=>SimpleScaffold(title:t('quran'),body:Column(children:[
    Padding(padding:const EdgeInsets.fromLTRB(12,12,12,0),child:Row(children:[
      Expanded(child:Card(child:ListTile(leading:const Icon(Icons.menu_book,color:green),title:const Text('فتح المصحف'),subtitle:const Text('قراءة بالتجويد والعلامات'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ReaderPage(surah:1)))))),
      Expanded(child:Card(child:ListTile(leading:const Icon(Icons.headphones,color:green),title:const Text('استماع وتنزيل'),subtitle:Text(reciters[S.reciter].name),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const AudioPage()))))),
    ])),
    TabBar(controller:tabs,tabs:[Tab(text:t('surahs')),Tab(text:t('juz')),Tab(text:t('bookmarks'))]),
    Padding(padding:const EdgeInsets.all(12),child:TextField(decoration:InputDecoration(hintText:t('search'),prefixIcon:const Icon(Icons.search),border:const OutlineInputBorder()),onSubmitted:search)),
    if(searching)const LinearProgressIndicator(),
    if(results.isNotEmpty)Expanded(child:ListView.builder(itemCount:results.length,itemBuilder:(c,i){final r=results[i];return Card(child:ListTile(title:Text('${quran.getSurahNameArabic(r.$1)} ${r.$2}'),subtitle:Text(r.$3,maxLines:2,overflow:TextOverflow.ellipsis),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ReaderPage(surah:r.$1,initialVerse:r.$2)))));})),
    if(results.isEmpty)Expanded(child:TabBarView(controller:tabs,children:[
      ListView.builder(itemCount:114,itemBuilder:(c,i)=>Card(child:ListTile(
        leading:CircleAvatar(backgroundColor:green,foregroundColor:Colors.white,child:Text('${i+1}')),
        title:Text(quran.getSurahNameArabic(i+1),style:const TextStyle(fontSize:19,fontWeight:FontWeight.bold)),
        subtitle:Text('${quran.getVerseCount(i+1)} آية • ${quran.getPlaceOfRevelation(i+1)=='Makkah'?'مكية':'مدنية'}'),
        onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ReaderPage(surah:i+1)))))),
      ListView.builder(itemCount:30,itemBuilder:(c,i){final s=juzStarts[i];return Card(child:ListTile(leading:CircleAvatar(backgroundColor:green,foregroundColor:Colors.white,child:Text('${i+1}')),title:Text('الجزء ${i+1}'),subtitle:Text('${quran.getSurahNameArabic(s.$1)} ${s.$2}'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ReaderPage(surah:s.$1,initialVerse:s.$2)))));}),
      const BookmarksList(),
    ])),
  ]));
}
List<(int,int,String)> _searchQuran(String q){
  final out=<(int,int,String)>[];
  for(var s=1;s<=114;s++){for(var v=1;v<=quran.getVerseCount(s);v++){final text=quran.getVerse(s,v);if(normalize(text).contains(q)){out.add((s,v,text));if(out.length>=60)return out;}}}
  return out;
}
class BookmarksList extends StatefulWidget{const BookmarksList({super.key});@override State<BookmarksList> createState()=>_BookmarksListState();}
class _BookmarksListState extends State<BookmarksList>{
  List<String> items=[];
  @override void initState(){super.initState();SharedPreferences.getInstance().then((p){if(mounted)setState(()=>items=p.getStringList('bookmarks')??[]);});}
  @override Widget build(BuildContext context)=>items.isEmpty?const Center(child:Text('لا توجد علامات مرجعية')):
    ListView.builder(itemCount:items.length,itemBuilder:(c,i){final p=items[i].split(':');final s=int.parse(p[0]),v=int.parse(p[1]);
      return Card(child:ListTile(title:Text('${quran.getSurahNameArabic(s)} $v'),subtitle:Text(quran.getVerse(s,v),maxLines:2,overflow:TextOverflow.ellipsis),
        trailing:IconButton(icon:const Icon(Icons.delete),onPressed:()async{items.removeAt(i);final prefs=await SharedPreferences.getInstance();await prefs.setStringList('bookmarks',items);setState((){});}),
        onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ReaderPage(surah:s,initialVerse:v)))));});
}


String verseTextClean(int surah,int verse){
  var text=quran.getVerse(surah,verse);
  if(verse==1&&surah!=1&&surah!=9){
    final words=text.split(' ');
    if(words.length>4){
      final head=normalize(words.take(4).join(' ').replaceAll('ٱ','ا'));
      if(head.contains('بسم')&&head.contains('الرحمن')) text=words.skip(4).join(' ');
    }
  }
  return text;
}
List<TextSpan> tajweedSpans(String text,double fontSize,{void Function()? onTap}){
  final spans=<TextSpan>[];
  for(final w in text.split(' ')){
    final n=normalize(w.replaceAll('ٱ','ا'));
    final isAllah=n=='الله'||n=='لله'||n=='بالله';
    spans.add(TextSpan(text:'$w ',recognizer:onTap==null?null:(TapGestureRecognizer()..onTap=onTap),style:TextStyle(fontSize:fontSize,height:2.1,color:isAllah?const Color(0xFFB91C1C):(S.dark?Colors.white:const Color(0xFF1F2937)),fontWeight:isAllah?FontWeight.bold:FontWeight.normal)));
  }
  return spans;
}
class ReaderPage extends StatefulWidget{final int surah;final int initialVerse;const ReaderPage({super.key,required this.surah,this.initialVerse=1});@override State<ReaderPage> createState()=>_ReaderPageState();}
class _ReaderPageState extends State<ReaderPage>{
  late int surah=widget.surah; Set<String> bookmarks={}; bool ayahCards=false;
  static const perPage=10;
  late int page=(widget.initialVerse-1)~/perPage;
  int get pageCount=>(quran.getVerseCount(surah)+perPage-1)~/perPage;
  @override void initState(){super.initState();_load();_saveLast(widget.initialVerse);}
  Future<void> _load() async {final p=await SharedPreferences.getInstance();if(mounted)setState(()=>bookmarks=(p.getStringList('bookmarks')??[]).toSet());}
  Future<void> _saveLast(int verse) async {final p=await SharedPreferences.getInstance();await p.setString('last','$surah:$verse');if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم حفظ موضع القراءة الحالي'),duration:Duration(seconds:1)));}
  Future<void> _toggleBookmark(int verse) async {
    final key='$surah:$verse'; bookmarks.contains(key)?bookmarks.remove(key):bookmarks.add(key);
    final p=await SharedPreferences.getInstance();await p.setStringList('bookmarks',bookmarks.toList());setState((){});
  }
  void _goSurah(int delta){final n=surah+delta;if(n<1||n>114)return;setState((){surah=n;page=0;});_saveLast(1);}
  @override Widget build(BuildContext context)=>ValueListenableBuilder<AppSettings>(valueListenable:settingsNotifier,builder:(context,s,_){
    final total=quran.getVerseCount(surah);
    final start=page*perPage+1; final end=math.min(total,start+perPage-1);
    final spans=<TextSpan>[];
    for(var v=start;v<=end;v++){
      final vv=v;spans.addAll(tajweedSpans(verseTextClean(surah,v),s.fontSize,onTap:()=>showAyahOptions(context,surah,vv,()=>_toggleBookmark(vv),bookmarks.contains('$surah:$vv'))));
      spans.add(TextSpan(text:'${quran.getVerseEndSymbol(v,arabicNumeral:true)}  ',recognizer:TapGestureRecognizer()..onTap=()=>showAyahOptions(context,surah,vv,()=>_toggleBookmark(vv),bookmarks.contains('$surah:$vv')),style:TextStyle(fontSize:s.fontSize*0.85,color:const Color(0xFF92400E),fontWeight:FontWeight.bold)));
    }
    return Scaffold(appBar:AppBar(title:Text('سورة ${quran.getSurahNameArabic(surah)}'),leading:backButton(context),actions:[
      IconButton(icon:const Icon(Icons.text_decrease),onPressed:()=>updateSettings((x)=>x.fontSize=(x.fontSize-2).clamp(18,44))),
      IconButton(icon:const Icon(Icons.text_increase),onPressed:()=>updateSettings((x)=>x.fontSize=(x.fontSize+2).clamp(18,44))),
      IconButton(icon:Icon(bookmarks.contains('$surah:$start')?Icons.bookmark:Icons.bookmark_border),onPressed:()=>_toggleBookmark(start)),
      IconButton(icon:Icon(ayahCards?Icons.view_agenda:Icons.view_day),tooltip:'آية آية',onPressed:()=>setState(()=>ayahCards=!ayahCards)),
      IconButton(icon:const Icon(Icons.share),tooltip:'مشاركة/نسخ',onPressed:()async{await Clipboard.setData(ClipboardData(text:'سورة ${quran.getSurahNameArabic(surah)} $start: ${verseTextClean(surah,start)}'));if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم نسخ الآية للمشاركة')));}),
      IconButton(icon:const Icon(Icons.play_circle),tooltip:'قراءة الصفحة كاملة',onPressed:()async{
        try{
          await player.stop();
          await player.setLoopMode(LoopMode.off);
          final sources=<AudioSource>[];
          for(var v=start;v<=end;v++){
            final f=await OfflineAudio.file(surah,v);
            sources.add(await f.exists()?AudioSource.file(f.path):AudioSource.uri(Uri.parse(quran.getAudioURLByVerse(surah,v,reciter:reciters[S.reciter].reciter)),headers:const {'User-Agent':'NoorAlQuran/1.0'}));
          }
          await player.setAudioSource(ConcatenatingAudioSource(children:sources));
          await player.play();
        }catch(e){
          if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذر تشغيل الصفحة، تحقق من الإنترنت')));
        }}),
      IconButton(icon:const Icon(Icons.download_for_offline),tooltip:'تنزيل هذه الصفحة دون إنترنت',onPressed:()async{
        if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('جارٍ تنزيل صوت الصفحة مضغوطاً...')));
        try{
          final bytes=await OfflineAudio.download(surah,start,end);
          if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('تم تنزيل الصفحة دون إنترنت (${OfflineAudio.formatSize(bytes)})')));
        }catch(e){
          if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذر التنزيل، تحقق من الإنترنت')));
        }}),
    ]),body:Column(children:[
      Expanded(child:SingleChildScrollView(padding:const EdgeInsets.all(12),child:Container(
        decoration:BoxDecoration(color:S.dark?const Color(0xFF1E1E1E):const Color(0xFFFFFBEB),borderRadius:material.BorderRadius.circular(18),
          border:Border.all(color:const Color(0xFFB45309),width:3),
          boxShadow:[BoxShadow(color:Colors.black.withValues(alpha:0.35),blurRadius:14,offset:const Offset(0,6))]),
        child:Container(margin:const EdgeInsets.all(7),padding:const EdgeInsets.symmetric(horizontal:18,vertical:16),
          decoration:BoxDecoration(borderRadius:material.BorderRadius.circular(12),border:Border.all(color:const Color(0xFFD8B45A),width:1.6)),
          child:Column(children:[
            Container(padding:const EdgeInsets.symmetric(horizontal:26,vertical:8),
              decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF075B43),Color(0xFF0E7490),Color(0xFF075B43)]),borderRadius:material.BorderRadius.circular(30),border:Border.all(color:gold,width:1.6)),
              child:Text('سورة ${quran.getSurahNameArabic(surah)}',style:const TextStyle(color:Colors.white,fontSize:23,fontWeight:FontWeight.bold))),
            Padding(padding:const EdgeInsets.only(top:8),child:Text('الجزء ${juzOf(surah,start)}  •  الحزب ${hizbOf(surah,start)}  •  سورة ${quran.getSurahNameArabic(surah)}',style:const TextStyle(color:Color(0xFF92400E),fontWeight:FontWeight.bold))),
            if(surah!=1&&surah!=9&&page==0)...[
              const SizedBox(height:14),
              Text(quran.basmala,textAlign:TextAlign.center,style:TextStyle(fontSize:s.fontSize+2,height:1.8,color:const Color(0xFF075B43),fontWeight:FontWeight.bold)),
            ],
            const SizedBox(height:8),const Text('انقر أي آية لسماعها وعرض تفسيرها وسبب نزولها',textAlign:TextAlign.center,style:TextStyle(color:Color(0xFF92400E),fontWeight:FontWeight.bold)),const SizedBox(height:12),
            if(ayahCards)Column(children:[
              for(var v=start;v<=end;v++)Card(color:S.dark?const Color(0xFF262626):Colors.white,child:Padding(padding:const EdgeInsets.all(12),child:Column(children:[
                GestureDetector(onTap:()=>showAyahOptions(context,surah,v,()=>_toggleBookmark(v),bookmarks.contains('$surah:$v')),child:RichText(textAlign:TextAlign.center,textDirection:ui.TextDirection.rtl,text:TextSpan(children:[...tajweedSpans(verseTextClean(surah,v),s.fontSize),TextSpan(text:quran.getVerseEndSymbol(v,arabicNumeral:true),style:TextStyle(fontSize:s.fontSize*0.85,color:const Color(0xFF92400E),fontWeight:FontWeight.bold))]))),
                Row(mainAxisAlignment:MainAxisAlignment.center,children:[
                  IconButton(icon:Icon(bookmarks.contains('$surah:$v')?Icons.bookmark:Icons.bookmark_border),onPressed:()=>_toggleBookmark(v)),
                  IconButton(icon:const Icon(Icons.share),onPressed:()async{await Clipboard.setData(ClipboardData(text:'${verseTextClean(surah,v)} [${quran.getSurahNameArabic(surah)} $v]'));if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم نسخ الآية')));}),
                  IconButton(icon:const Icon(Icons.play_circle),onPressed:()async{await player.setUrl(quran.getAudioURLByVerse(surah,v,reciter:reciters[S.reciter].reciter));await player.play();}),
                ])
              ])))
            ])
            else RichText(textAlign:TextAlign.justify,textDirection:ui.TextDirection.rtl,text:TextSpan(children:spans)),
            const SizedBox(height:16),
            Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
              Text('الآيات $start - $end',style:const TextStyle(color:Color(0xFF92400E),fontWeight:FontWeight.bold)),
              Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:3),decoration:BoxDecoration(border:Border.all(color:gold),borderRadius:material.BorderRadius.circular(14)),
                child:Text('${page+1} / $pageCount',style:const TextStyle(color:Color(0xFF92400E),fontWeight:FontWeight.bold))),
              Text('$total آية',style:const TextStyle(color:Color(0xFF92400E),fontWeight:FontWeight.bold)),
            ]),
          ]))))),
      Padding(padding:const EdgeInsets.all(10),child:Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
        ElevatedButton.icon(onPressed:page>0?(){setState(()=>page--);_saveLast(page*perPage+1);}:null,icon:const Icon(Icons.arrow_forward),label:const Text('الصفحة السابقة')),
        IconButton(icon:const Icon(Icons.skip_next),tooltip:'السورة السابقة',onPressed:surah>1?()=>_goSurah(-1):null),
        IconButton(icon:const Icon(Icons.skip_previous),tooltip:'السورة التالية',onPressed:surah<114?()=>_goSurah(1):null),
        ElevatedButton.icon(onPressed:page<pageCount-1?(){setState(()=>page++);_saveLast(page*perPage+1);}:null,icon:const Icon(Icons.arrow_back),label:const Text('الصفحة التالية')),
      ])),
    ]));
  });
}


int globalVerseNumber(int surah,int verse){var n=verse;for(var i=1;i<surah;i++)n+=quran.getVerseCount(i);return n;}
class OfflineAudio{
  static Future<Directory> _dir() async {
    final base=await getApplicationDocumentsDirectory();
    final d=Directory('${base.path}/offline_audio/${S.reciter}');
    if(!await d.exists())await d.create(recursive:true);
    return d;
  }
  static Future<File> file(int surah,int verse) async => File('${(await _dir()).path}/${surah}_$verse.mp3');
  static String formatSize(int bytes){
    if(bytes<=0)return '0 بايت';
    if(bytes<1024)return '$bytes بايت';
    if(bytes<1024*1024)return '${(bytes/1024).toStringAsFixed(0)} كيلوبايت';
    return '${(bytes/1024/1024).toStringAsFixed(1)} ميغابايت';
  }
  static Future<int> download(int surah,int from,int to,{void Function(int done,int total)? onProgress}) async {
    var total=0; final client=HttpClient();
    try{
      for(var v=from;v<=to;v++){
        final f=await file(surah,v);
        if(await f.exists()&&await f.length()>0){total+=await f.length();}
        else{
          Object? err; var ok=false;
          for(final bitrate in [64,128]){
            try{
              final url=quran.getAudioURLByVerse(surah,v,reciter:reciters[S.reciter].reciter,bitrate:bitrate);
              final req=await client.getUrl(Uri.parse(url));
              req.headers.set('User-Agent','NoorAlQuran/1.0');
              final res=await req.close().timeout(const Duration(seconds:30));
              if(res.statusCode!=200)throw Exception('HTTP ${res.statusCode}');
              final tmp=File('${f.path}.part');
              final sink=tmp.openWrite();
              await res.pipe(sink);
              if(await tmp.length()==0)throw Exception('empty');
              await tmp.rename(f.path); ok=true; break;
            }catch(e){err=e;}
          }
          if(!ok)throw err??Exception('download failed');
          total+=await f.length();
        }
        onProgress?.call(v-from+1,to-from+1);
      }
    }finally{client.close(force:true);}
    return total;
  }
  static Future<int> surahBytes(int surah) async {
    final d=await _dir(); var total=0;
    await for(final e in d.list()){if(e is File&&e.path.split('/').last.startsWith('${surah}_'))total+=await e.length();}
    return total;
  }
  static Future<int> surahCount(int surah) async {
    final d=await _dir(); var n=0;
    await for(final e in d.list()){if(e is File&&e.path.split('/').last.startsWith('${surah}_')&&e.path.endsWith('.mp3'))n++;}
    return n;
  }
  static Future<int> totalBytes() async {
    final base=await getApplicationDocumentsDirectory();
    final d=Directory('${base.path}/offline_audio'); var total=0;
    if(await d.exists())await for(final e in d.list(recursive:true)){if(e is File)total+=await e.length();}
    return total;
  }
  static Future<void> deleteSurah(int surah) async {
    final d=await _dir();
    await for(final e in d.list()){if(e is File&&e.path.split('/').last.startsWith('${surah}_'))await e.delete();}
  }
  static Future<void> deleteAll() async {
    final base=await getApplicationDocumentsDirectory();
    final d=Directory('${base.path}/offline_audio');
    if(await d.exists())await d.delete(recursive:true);
  }
}
Future<void> playAyahAudio(BuildContext context,int surah,int verse) async {
  try{
    final local=await OfflineAudio.file(surah,verse);
    if(await local.exists()&&await local.length()>0){
      await player.stop(); await player.setLoopMode(LoopMode.off);
      await player.setAudioSource(AudioSource.file(local.path));
      await player.play(); return;
    }
  }catch(_){}
  final reciter=reciters[S.reciter].reciter;
  final urls=[quran.getAudioURLByVerse(surah,verse,reciter:reciter),
    'https://cdn.islamic.network/quran/audio/128/ar.alafasy/${globalVerseNumber(surah,verse)}.mp3'];
  Object? err;
  for(final url in urls){try{
    await player.stop();
    await player.setAudioSource(AudioSource.uri(Uri.parse(url),headers:const {'User-Agent':'NoorAlQuran/1.0'})).timeout(const Duration(seconds:20));
    await player.play();return;
  }catch(e){err=e;}}
  if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('تعذر تشغيل الآية، تحقق من الإنترنت ($err)')));
}
const tafsirShort=<String,String>{
 '1:1':'يبتدئ العبد بذكر اسم الله مستعيناً به، فهو الرحمن واسع الرحمة، الرحيم بعباده المؤمنين.',
 '1:2':'الثناء الكامل لله وحده، رب العالمين كلهم وخالقهم ومدبر أمرهم.',
 '1:5':'إياك وحدك نعبد، وإياك وحدك نستعين على عبادتك وعلى أمورنا كلها.',
 '1:6':'اهدنا وثبتنا على الطريق المستقيم الموصل إلى رضاك وجنتك.',
 '2:152':'اذكروا الله بالطاعة والشكر يذكركم بفضله، واشكروا نعمه ولا تكفروها.',
 '2:186':'الله قريب من عباده، يجيب دعاء من دعاه إذا أطاعه وآمن به.',
 '2:255':'آية الكرسي: الله لا معبود بحق إلا هو، الحي الكامل الحياة، القائم بتدبير خلقه، لا ينام ولا يغفل.',
 '2:286':'لا يكلف الله نفساً إلا ما تطيق، ولها ثواب عملها وعليها وزر ما اكتسبت.',
 '13:28':'بذكر الله تطمئن القلوب وتسكن، ففيه حياة القلب وراحته.',
 '14:7':'من شكر نعم الله زاده الله منها، ومن كفرها فعذابه شديد.',
 '40:60':'ادعوني أستجب لكم، ومن استكبر عن عبادتي فسيذل ويدخل النار.',
 '65:3':'من توكل على الله كفاه ما أهمه، والله بالغ أمره قد جعل لكل شيء قدراً.',
 '94:5':'مع الضيق والشدة يسر وفرج، فلا يدوم عسر.',
 '94:6':'تأكيد أن مع العسر يسراً، فاصبر واحتسب.',
 '112:1':'قل: الله واحد لا شريك له في ذاته وصفاته وأفعاله.',
 '112:2':'الله السيد الكامل الذي تقصده الخلائق في حوائجها، وهو غني عنهم.',
 '113:1':'استعذ برب الفلق من شر ما خلق من إنس وجن وحيوان وغيرها.',
 '114:1':'استعذ برب الناس وملكهم وإلههم من وسوسة الشيطان.',
};
const nuzulShort=<String,String>{
 '2:144':'نزلت في تحويل القبلة من بيت المقدس إلى الكعبة، وكان النبي ﷺ يحب ذلك ويقلب وجهه في السماء.',
 '2:187':'نزلت لبيان إباحة الأكل والشرب والجماع ليلة الصيام حتى الفجر، بعد أن كان بعض الصحابة يتحرجون.',
 '2:222':'سأل الصحابة عن الحيض، فنزلت الآية ببيان أنه أذى واعتزال النساء في المحيض.',
 '5:3':'نزلت يوم عرفة في حجة الوداع، وفيها إكمال الدين وإتمام النعمة.',
 '33:37':'نزلت في زواج النبي ﷺ من زينب بنت جحش بعد طلاق زيد لها، لإبطال عادة التبني.',
 '58:1':'نزلت في خولة بنت ثعلبة حين ظاهر منها زوجها، فاشتكت إلى الله فسمع الله قولها.',
 '66:1':'نزلت في تحريم النبي ﷺ على نفسه بعض ما أحل الله له ابتغاء مرضاة أزواجه.',
 '80:1':'نزلت عتاباً في شأن عبد الله بن أم مكتوم الأعمى حين جاء يطلب العلم والنبي ﷺ مشغول بدعوة صناديد قريش.',
 '93:1':'نزلت تسلية للنبي ﷺ بعد فترة انقطع فيها الوحي، فقال المشركون ودّع محمداً ربه.',
 '96:1':'أول ما نزل من القرآن في غار حراء: اقرأ باسم ربك الذي خلق.',
 '108:1':'نزلت بشارة للنبي ﷺ بالكوثر، نهر في الجنة، رداً على من عيّره بقطع النسل.',
 '111:1':'نزلت في أبي لهب حين قال للنبي ﷺ تباً لك، لما دعا قريشاً إلى التوحيد.',
};
void showAyahOptions(BuildContext context,int surah,int verse,VoidCallback onBookmark,bool bookmarked){
  final place=quran.getPlaceOfRevelation(surah)=='Makkah'?'مكية':'مدنية';
  playAyahAudio(context,surah,verse);
  showModalBottomSheet<void>(context:context,showDragHandle:true,builder:(c)=>SafeArea(child:SingleChildScrollView(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Text('سورة ${quran.getSurahNameArabic(surah)} - الآية $verse',textAlign:TextAlign.center,style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold,color:green)),
    const SizedBox(height:10),
    Text('﴿${verseTextClean(surah,verse)}﴾',textAlign:TextAlign.center,style:TextStyle(fontSize:S.fontSize,height:2)),
    const SizedBox(height:12),
    Wrap(alignment:WrapAlignment.center,spacing:8,children:[
      FilledButton.icon(onPressed:()=>playAyahAudio(c,surah,verse),icon:const Icon(Icons.play_arrow),label:const Text('استماع')),
      OutlinedButton.icon(onPressed:()=>player.pause(),icon:const Icon(Icons.pause),label:const Text('إيقاف')),
      OutlinedButton.icon(onPressed:onBookmark,icon:Icon(bookmarked?Icons.bookmark:Icons.bookmark_border),label:const Text('علامة')),
      OutlinedButton.icon(onPressed:()async{await Clipboard.setData(ClipboardData(text:'﴿${verseTextClean(surah,verse)}﴾ [${quran.getSurahNameArabic(surah)} $verse]'));if(c.mounted)ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content:Text('تم نسخ الآية للمشاركة')));},icon:const Icon(Icons.share),label:const Text('مشاركة')),
    ]),
    const Divider(height:28),
    const Text('تفسير الآية',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold,color:green)),
    FutureBuilder<String>(future:TafsirData.text('muyassar',surah,verse),builder:(c,snap)=>SelectableText(snap.data??'جارٍ تحميل التفسير الكامل...',style:const TextStyle(fontSize:17,height:1.9))),
    const Text('المصدر: التفسير الميسّر، مجمع الملك فهد. لكل الآيات دون إنترنت.',style:TextStyle(color:Colors.grey)),
    const SizedBox(height:8),
    FilledButton.icon(onPressed:()=>nav(c,TafsirPage(surah:surah,verse:verse)),icon:const Icon(Icons.menu_book),label:const Text('افتح خانة التفاسير الكاملة (الميسّر والجلالين)')),
    const SizedBox(height:14),
    const Text('متى / سبب نزولها',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold,color:green)),
    Text('سورة $place.',style:const TextStyle(fontSize:17,height:1.9)),
    FutureBuilder<String>(future:AsbabData.text(surah,verse),builder:(c,snap)=>SelectableText(snap.data??'جارٍ التحميل...',style:const TextStyle(fontSize:17,height:1.9))),
    const Text('المصدر: صحيح أسباب النزول لإبراهيم محمد العلي، على منهج الواحدي والسيوطي. ما لا سبب ثابت له يُذكر صراحة.',style:TextStyle(color:Colors.grey)),
  ]))));
}

class AudioPage extends StatefulWidget{const AudioPage({super.key});@override State<AudioPage> createState()=>_AudioPageState();}
class _AudioPageState extends State<AudioPage>{
  int surah=1; int verse=1; bool ayahMode=false; bool busy=false; String? message;
  int downloadedBytes=0; int downloadedCount=0; int totalDownloadedBytes=0; bool downloading=false; String? downloadProgress;
  @override void initState(){super.initState();_refreshDownloads();}
  Future<void> _refreshDownloads() async {
    final b=await OfflineAudio.surahBytes(surah);
    final n=await OfflineAudio.surahCount(surah);
    final t=await OfflineAudio.totalBytes();
    if(mounted)setState((){downloadedBytes=b;downloadedCount=n;totalDownloadedBytes=t;});
  }
  Future<void> _downloadSurah() async {
    setState((){downloading=true;downloadProgress='جارٍ التنزيل...';});
    try{
      final bytes=await OfflineAudio.download(surah,1,quran.getVerseCount(surah),onProgress:(done,total){
        if(mounted)setState(()=>downloadProgress='جارٍ تنزيل السورة: $done من $total آية');
      });
      if(mounted)setState(()=>message='تم تنزيل سورة ${quran.getSurahNameArabic(surah)} دون إنترنت (${OfflineAudio.formatSize(bytes)})');
    }catch(e){
      if(mounted)setState(()=>message='تعذر إكمال التنزيل، تحقق من الإنترنت ثم حاول مرة أخرى');
    }
    if(mounted)setState((){downloading=false;downloadProgress=null;});
    await _refreshDownloads();
  }
  Future<void> play({bool cache=false}) async {
    setState((){busy=true;message='جارٍ تحميل التلاوة...';});
    final reciter=reciters[S.reciter].reciter;
    final urls=<String>[
      ayahMode?quran.getAudioURLByVerse(surah,verse,reciter:reciter):quran.getAudioURLBySurah(surah,reciter:reciter),
      ayahMode?'https://cdn.islamic.network/quran/audio/128/ar.alafasy/${globalVerseNumber(surah,verse)}.mp3':'https://cdn.islamic.network/quran/audio-surah/128/ar.alafasy/$surah.mp3',
    ];
    Object? err;
    for(final url in urls){try{
      await player.stop();
      await player.setLoopMode((S.repeat==1&&!ayahMode)||(S.repeat==2&&ayahMode)?LoopMode.one:LoopMode.off);
      await player.setAudioSource(AudioSource.uri(Uri.parse(url),headers:const {'User-Agent':'NoorAlQuran/1.0'})).timeout(const Duration(seconds:25));
      await player.play();
      if(mounted)setState(()=>message=cache?'بدأ التشغيل والحفظ المؤقت للاستماع':'يُشغّل الآن: ${reciters[S.reciter].name} - سورة ${quran.getSurahNameArabic(surah)}');
      err=null;break;
    }catch(e){err=e;}}
    if(err!=null&&mounted)setState(()=>message='تعذر تشغيل التلاوة، تحقق من الإنترنت ثم حاول مرة أخرى');
    if(mounted)setState(()=>busy=false);
  }
  @override Widget build(BuildContext context)=>SimpleScaffold(title:t('audio'),body:ListView(padding:const EdgeInsets.all(18),children:[
    Text('اختر القارئ والسورة ثم اضغط زر التشغيل الكبير',textAlign:TextAlign.center,style:TextStyle(fontSize:17,fontWeight:FontWeight.bold,color:S.dark?gold:green)),const SizedBox(height:14),
    DropdownButtonFormField<int>(value:S.reciter,style:TextStyle(color:S.dark?Colors.white:Colors.black,fontSize:17),dropdownColor:S.dark?const Color(0xFF262626):Colors.white,decoration:InputDecoration(labelText:t('reciter'),border:const OutlineInputBorder()),
      items:List.generate(reciters.length,(i)=>DropdownMenuItem(value:i,child:Text(reciters[i].name))),
      onChanged:(v){if(v!=null)updateSettings((s)=>s.reciter=v);setState((){});_refreshDownloads();}),
    const SizedBox(height:12),
    DropdownButtonFormField<int>(value:surah,style:TextStyle(color:S.dark?Colors.white:Colors.black,fontSize:17),dropdownColor:S.dark?const Color(0xFF262626):Colors.white,decoration:const InputDecoration(labelText:'السورة',border:OutlineInputBorder()),
      items:List.generate(114,(i)=>DropdownMenuItem(value:i+1,child:Text('${i+1} - ${quran.getSurahNameArabic(i+1)}'))),
      onChanged:(v){if(v!=null)setState((){surah=v;verse=1;});_refreshDownloads();}),
    SwitchListTile(title:const Text('تلاوة آية آية'),value:ayahMode,onChanged:(v)=>setState(()=>ayahMode=v)),
    if(ayahMode)Row(children:[const Text('الآية'),Expanded(child:Slider(value:verse.toDouble(),min:1,max:quran.getVerseCount(surah).toDouble(),divisions:math.max(1,quran.getVerseCount(surah)-1),label:'$verse',onChanged:(v)=>setState(()=>verse=v.round()))),Text('$verse')]),
    SegmentedButton<int>(segments:const [ButtonSegment(value:0,label:Text('بدون تكرار')),ButtonSegment(value:1,label:Text('تكرار السورة')),ButtonSegment(value:2,label:Text('تكرار الآية'))],
      selected:{S.repeat},onSelectionChanged:(v){updateSettings((s)=>s.repeat=v.first);setState((){});}),
    const SizedBox(height:18),
    StreamBuilder<PlayerState>(stream:player.playerStateStream,builder:(c,snap){
      final playing=snap.data?.playing??false;
      return Row(mainAxisAlignment:MainAxisAlignment.center,children:[
        IconButton(iconSize:42,onPressed:(){if(ayahMode&&verse>1){verse--;}else if(surah>1){surah--;verse=1;}setState((){});play();},icon:const Icon(Icons.skip_next)),
        IconButton(iconSize:72,color:green,onPressed:busy?null:()async{playing?await player.pause():await play();setState((){});},icon:Icon(playing?Icons.pause_circle:Icons.play_circle)),
        IconButton(iconSize:42,onPressed:(){if(ayahMode&&verse<quran.getVerseCount(surah)){verse++;}else if(surah<114){surah++;verse=1;}setState((){});play();},icon:const Icon(Icons.skip_previous)),
      ]);}),
    if(busy)const LinearProgressIndicator(),
    if(message!=null)Padding(padding:const EdgeInsets.all(10),child:Text(message!,textAlign:TextAlign.center)),
    const Divider(height:32),
    const Text('التنزيل للاستماع دون إنترنت (صوت مضغوط 64kbps لمساحة صغيرة)',textAlign:TextAlign.center,style:TextStyle(fontSize:16,fontWeight:FontWeight.bold,color:green)),
    const SizedBox(height:8),
    Text('المنزّل من هذه السورة: $downloadedCount من ${quran.getVerseCount(surah)} آية - ${OfflineAudio.formatSize(downloadedBytes)}',textAlign:TextAlign.center),
    Text('مجموع كل التنزيلات: ${OfflineAudio.formatSize(totalDownloadedBytes)}',textAlign:TextAlign.center),
    if(downloadProgress!=null)Padding(padding:const EdgeInsets.all(8),child:Text(downloadProgress!,textAlign:TextAlign.center)),
    if(downloading)const LinearProgressIndicator(),
    const SizedBox(height:8),
    ElevatedButton.icon(onPressed:downloading?null:_downloadSurah,icon:const Icon(Icons.download_for_offline),label:const Text('تنزيل السورة كاملة دون إنترنت')),
    const SizedBox(height:8),
    OutlinedButton.icon(onPressed:downloading||downloadedBytes==0?null:()async{await OfflineAudio.deleteSurah(surah);await _refreshDownloads();if(mounted)setState(()=>message='تم حذف تنزيل هذه السورة');},icon:const Icon(Icons.delete_outline),label:const Text('حذف تنزيل هذه السورة')),
    OutlinedButton.icon(onPressed:downloading||totalDownloadedBytes==0?null:()async{await OfflineAudio.deleteAll();await _refreshDownloads();if(mounted)setState(()=>message='تم حذف كل التنزيلات');},icon:const Icon(Icons.delete_sweep_outlined),label:const Text('حذف كل التنزيلات')),
    const SizedBox(height:16),
    Card(color:green,child:ListTile(leading:const Icon(Icons.headphones,color:Colors.white),title:Text(reciters[S.reciter].name,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),subtitle:Text('سورة ${quran.getSurahNameArabic(surah)}',style:const TextStyle(color:Colors.white70)),
      trailing:IconButton(icon:const Icon(Icons.skip_previous,color:Colors.white),tooltip:'السورة التالية',onPressed:surah<114?(){setState((){surah++;verse=1;});play();}:null))),
  ]));
}

const cities=[('بغداد',33.3152,44.3661),('مكة المكرمة',21.4225,39.8262),('المدينة المنورة',24.4672,39.6111),('برلين',52.5200,13.4050),('دوسلدورف',51.2277,6.7735),('القاهرة',30.0444,31.2357),('الرياض',24.7136,46.6753)];
Future<String?> detectLocation() async {
  try{
    if(!await Geolocator.isLocationServiceEnabled())return 'خدمة الموقع غير مفعلة';
    var perm=await Geolocator.checkPermission();
    if(perm==LocationPermission.denied)perm=await Geolocator.requestPermission();
    if(perm==LocationPermission.denied||perm==LocationPermission.deniedForever)return 'لم يتم منح إذن الموقع';
    final pos=await Geolocator.getCurrentPosition(locationSettings:const LocationSettings(accuracy:LocationAccuracy.medium));
    updateSettings((s){s.lat=pos.latitude;s.lng=pos.longitude;s.city='موقعي الحالي';});
    await schedulePrayerNotifications();return null;
  }catch(_){return 'تعذر تحديد الموقع';}
}
class PrayerPage extends StatefulWidget{const PrayerPage({super.key});@override State<PrayerPage> createState()=>_PrayerPageState();}
class _PrayerPageState extends State<PrayerPage>{
  String? error; bool busy=false;
  @override Widget build(BuildContext context)=>SimpleScaffold(title:t('prayer'),body:ListView(padding:const EdgeInsets.all(18),children:[
    const LiveClockHeader(),const SizedBox(height:16),const PrayerTable(),const SizedBox(height:12),
    SwitchListTile(title:Text(t('notifications')),value:S.notifications,onChanged:(v)async{updateSettings((s)=>s.notifications=v);await schedulePrayerNotifications();setState((){});}),
  ]));
}

const adhkarData=<String,List<(String,int)>>{
 'أذكار الصباح':[('أصبحنا وأصبح الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير',1),('اللهم بك أصبحنا وبك أمسينا وبك نحيا وبك نموت وإليك النشور',1),('رضيت بالله رباً، وبالإسلام ديناً، وبمحمد صلى الله عليه وسلم نبياً',3),('سبحان الله وبحمده',100),('لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير',10)],
 'أذكار المساء':[('أمسينا وأمسى الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير',1),('اللهم بك أمسينا وبك أصبحنا وبك نحيا وبك نموت وإليك المصير',1),('رضيت بالله رباً، وبالإسلام ديناً، وبمحمد صلى الله عليه وسلم نبياً',3),('سبحان الله وبحمده',100),('أعوذ بكلمات الله التامات من شر ما خلق',3)],
 'أذكار النوم':[('باسمك اللهم أموت وأحيا',1),('اللهم قني عذابك يوم تبعث عبادك',3),('سبحان الله',33),('الحمد لله',33),('الله أكبر',34)],
 'أذكار الاستيقاظ':[('الحمد لله الذي أحيانا بعد ما أماتنا وإليه النشور',1),('لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير، الحمد لله وسبحان الله والله أكبر',1)],
 'أذكار بعد الصلاة':[('أستغفر الله',3),('اللهم أنت السلام ومنك السلام تباركت يا ذا الجلال والإكرام',1),('سبحان الله',33),('الحمد لله',33),('الله أكبر',33)],
};

const duaCategories=<String,List<String>>{
 'أدعية للوالدين والمتوفين':[
  'اللهم اغفر لوالدنا خميس عاشور الجنابي وارحمه وعافه واعف عنه، وأكرم نزله ووسع مدخله، واجعل قبره روضة من رياض الجنة.',
  'اللهم اغفر لي ولوالدي وللمؤمنين والمؤمنات الأحياء منهم والأموات.',
  'اللهم اجعل قبره نوراً وسروراً، وافتح له باباً إلى الجنة لا يُسد.',
  'اللهم آنس وحشته وارحم غربته، وتجاوز عن سيئاته، واجمعنا به في الفردوس الأعلى.',
  'رب ارحمهما كما ربياني صغيراً.',
  'اللهم من مات من المسلمين فاغفر له وارحمه واعف عنه وأكرم نزله.'],
 'أدعية من القرآن':[
  'ربنا آتنا في الدنيا حسنة وفي الآخرة حسنة وقنا عذاب النار.',
  'ربنا لا تزغ قلوبنا بعد إذ هديتنا وهب لنا من لدنك رحمة إنك أنت الوهاب.',
  'رب اشرح لي صدري ويسر لي أمري واحلل عقدة من لساني يفقهوا قولي.',
  'ربنا ظلمنا أنفسنا وإن لم تغفر لنا وترحمنا لنكونن من الخاسرين.',
  'حسبنا الله ونعم الوكيل.',
  'ربنا أفرغ علينا صبراً وثبت أقدامنا وانصرنا على القوم الكافرين.'],
 'العفو والعافية':[
  'اللهم إني أسألك العفو والعافية في الدنيا والآخرة.',
  'اللهم عافني في بدني، اللهم عافني في سمعي، اللهم عافني في بصري، لا إله إلا أنت.',
  'اللهم إني أعوذ بك من البرص والجنون والجذام ومن سيئ الأسقام.',
  'اللهم رب الناس أذهب البأس، اشف أنت الشافي، لا شفاء إلا شفاؤك شفاءً لا يغادر سقماً.',
  'يا مقلب القلوب ثبت قلبي على دينك.',
  'اللهم مصرف القلوب صرف قلوبنا على طاعتك.'],
 'الرزق وقضاء الحاجة':[
  'اللهم اكفني بحلالك عن حرامك، وأغنني بفضلك عمن سواك.',
  'اللهم إني أعوذ بك من الهم والحزن، والعجز والكسل، والبخل والجبن، وضلع الدين وغلبة الرجال.',
  'لا إله إلا أنت سبحانك إني كنت من الظالمين.',
  'اللهم لا سهل إلا ما جعلته سهلاً، وأنت تجعل الحزن إذا شئت سهلاً.',
  'اللهم ارزقني رزقاً حلالاً طيباً واسعاً مباركاً فيه.',
  'يا حي يا قيوم برحمتك أستغيث، أصلح لي شأني كله ولا تكلني إلى نفسي طرفة عين.'],
 'الهداية والثبات':[
  'اللهم اهدنا فيمن هديت، وعافنا فيمن عافيت، وتولنا فيمن توليت، وبارك لنا فيما أعطيت.',
  'اللهم إني أسألك الهدى والتقى والعفاف والغنى.',
  'اللهم أعني على ذكرك وشكرك وحسن عبادتك.',
  'اللهم حبب إلينا الإيمان وزينه في قلوبنا، وكره إلينا الكفر والفسوق والعصيان.',
  'اللهم اجعل القرآن العظيم ربيع قلوبنا ونور صدورنا وجلاء أحزاننا وذهاب همومنا.',
  'اللهم إني أسألك علماً نافعاً ورزقاً طيباً وعملاً متقبلاً.'],
 'الاستغفار والتوبة':[
  'أستغفر الله العظيم الذي لا إله إلا هو الحي القيوم وأتوب إليه.',
  'اللهم أنت ربي لا إله إلا أنت، خلقتني وأنا عبدك، وأنا على عهدك ووعدك ما استطعت، أعوذ بك من شر ما صنعت، أبوء لك بنعمتك علي وأبوء بذنبي فاغفر لي، فإنه لا يغفر الذنوب إلا أنت.',
  'رب اغفر لي وتب علي إنك أنت التواب الرحيم.',
  'اللهم اغفر لي ذنبي كله، دقه وجله، وأوله وآخره، وعلانيته وسره.',
  'اللهم إنك عفو تحب العفو فاعف عني.',
  'أستغفر الله وأتوب إليه في اليوم مائة مرة.'],
 'السفر والخروج من البيت':[
  'بسم الله، توكلت على الله، ولا حول ولا قوة إلا بالله.',
  'الله أكبر، الله أكبر، الله أكبر، سبحان الذي سخر لنا هذا وما كنا له مقرنين، وإنا إلى ربنا لمنقلبون. اللهم إنا نسألك في سفرنا هذا البر والتقوى، ومن العمل ما ترضى.',
  'اللهم أنت الصاحب في السفر، والخليفة في الأهل، اللهم اصحبنا في سفرنا واخلفنا في أهلنا.',
  'أعوذ بكلمات الله التامات من شر ما خلق.',
  'اللهم احفظني ومن معي في سفرنا، وردنا إلى أهلنا سالمين غانمين.',
  'توكلت على الحي الذي لا يموت، والحمد لله الذي لم يتخذ ولداً ولم يكن له شريك في الملك.'],
 'الصلاة على النبي ﷺ':[
  'اللهم صل وسلم وبارك على نبينا محمد وعلى آله وصحبه أجمعين.',
  'اللهم صل على محمد وعلى آل محمد، كما صليت على إبراهيم وعلى آل إبراهيم، إنك حميد مجيد. اللهم بارك على محمد وعلى آل محمد، كما باركت على إبراهيم وعلى آل إبراهيم، إنك حميد مجيد.',
  'اللهم رب هذه الدعوة التامة والصلاة القائمة، آت محمداً الوسيلة والفضيلة، وابعثه مقاماً محموداً الذي وعدته.',
  'جزى الله عنا نبينا محمداً ما هو أهله.',
  'اللهم صل على محمد عدد ما ذكره الذاكرون، وصل على محمد عدد ما غفل عن ذكره الغافلون.',
  'اللهم اجمعنا بنبينا محمد ﷺ في الفردوس الأعلى واسقنا من حوضه شربة لا نظمأ بعدها أبداً.'],
};
const hadithData=<String,List<(String,String)>>{
 'الإيمان والنية':[
  ('إنما الأعمال بالنيات، وإنما لكل امرئ ما نوى','متفق عليه'),
  ('بني الإسلام على خمس: شهادة أن لا إله إلا الله وأن محمداً رسول الله، وإقام الصلاة، وإيتاء الزكاة، والحج، وصوم رمضان','متفق عليه'),
  ('لا يؤمن أحدكم حتى يحب لأخيه ما يحب لنفسه','متفق عليه'),
  ('الدين النصيحة','رواه مسلم'),
  ('من كان يؤمن بالله واليوم الآخر فليقل خيراً أو ليصمت','متفق عليه'),
  ('المسلم من سلم المسلمون من لسانه ويده','متفق عليه')],
 'الصلاة والعبادة':[
  ('أرأيتم لو أن نهراً بباب أحدكم يغتسل منه كل يوم خمس مرات، هل يبقى من درنه شيء؟ قالوا: لا يبقى من درنه شيء، قال: فذلك مثل الصلوات الخمس، يمحو الله بهن الخطايا','متفق عليه'),
  ('أحب الأعمال إلى الله أدومها وإن قل','متفق عليه'),
  ('الطهور شطر الإيمان، والحمد لله تملأ الميزان','رواه مسلم'),
  ('من صلى البردين دخل الجنة','متفق عليه'),
  ('أقرب ما يكون العبد من ربه وهو ساجد، فأكثروا الدعاء','رواه مسلم'),
  ('عليك بكثرة السجود لله، فإنك لا تسجد لله سجدة إلا رفعك الله بها درجة وحط عنك بها خطيئة','رواه مسلم')],
 'القرآن والذكر':[
  ('خيركم من تعلم القرآن وعلمه','رواه البخاري'),
  ('اقرؤوا القرآن فإنه يأتي يوم القيامة شفيعاً لأصحابه','رواه مسلم'),
  ('كلمتان خفيفتان على اللسان، ثقيلتان في الميزان، حبيبتان إلى الرحمن: سبحان الله وبحمده، سبحان الله العظيم','متفق عليه'),
  ('لأن أقول: سبحان الله، والحمد لله، ولا إله إلا الله، والله أكبر، أحب إلي مما طلعت عليه الشمس','رواه مسلم'),
  ('من قرأ حرفاً من كتاب الله فله به حسنة، والحسنة بعشر أمثالها','رواه الترمذي'),
  ('مثل الذي يذكر ربه والذي لا يذكر ربه مثل الحي والميت','متفق عليه')],
 'الأخلاق والمعاملة':[
  ('إنما بعثت لأتمم مكارم الأخلاق','رواه أحمد'),
  ('تبسمك في وجه أخيك لك صدقة','رواه الترمذي'),
  ('من غدا إلى المسجد أو راح أعد الله له في الجنة نزلاً كلما غدا أو راح','متفق عليه'),
  ('اتق الله حيثما كنت، وأتبع السيئة الحسنة تمحها، وخالق الناس بخلق حسن','رواه الترمذي'),
  ('لا تحاسدوا ولا تناجشوا ولا تباغضوا ولا تدابروا، وكونوا عباد الله إخواناً','متفق عليه'),
  ('الكلمة الطيبة صدقة','متفق عليه')],
 'الصدقة والبر':[
  ('الصدقة تطفئ الخطيئة كما يطفئ الماء النار','رواه الترمذي'),
  ('ما نقصت صدقة من مال','رواه مسلم'),
  ('من بنى مسجداً يبتغي به وجه الله بنى الله له مثله في الجنة','متفق عليه'),
  ('إذا مات الإنسان انقطع عمله إلا من ثلاث: صدقة جارية، أو علم ينتفع به، أو ولد صالح يدعو له','رواه مسلم'),
  ('أحب الناس إلى الله أنفعهم للناس','رواه الطبراني'),
  ('من نفس عن مؤمن كربة من كرب الدنيا نفس الله عنه كربة من كرب يوم القيامة','رواه مسلم')],
 'الدعاء والاستغفار':[
  ('الدعاء هو العبادة','رواه الترمذي'),
  ('والله إني لأستغفر الله وأتوب إليه في اليوم أكثر من سبعين مرة','رواه البخاري'),
  ('من لزم الاستغفار جعل الله له من كل هم فرجاً، ومن كل ضيق مخرجاً، ورزقه من حيث لا يحتسب','رواه أبو داود'),
  ('سيد الاستغفار أن تقول: اللهم أنت ربي لا إله إلا أنت، خلقتني وأنا عبدك...','رواه البخاري'),
  ('لا حول ولا قوة إلا بالله كنز من كنوز الجنة','متفق عليه'),
  ('من قال سبحان الله وبحمده في يوم مائة مرة حطت خطاياه وإن كانت مثل زبد البحر','متفق عليه')],
};
class MorePage extends StatelessWidget{const MorePage({super.key});
  @override Widget build(BuildContext context)=>const ToolsGridPage();
}
Widget backButton(BuildContext context)=>IconButton(icon:const Icon(Icons.arrow_forward),tooltip:'رجوع',onPressed:()=>Navigator.maybePop(context));
class SimpleScaffold extends StatelessWidget{final String title;final Widget body;const SimpleScaffold({super.key,required this.title,required this.body});
  @override Widget build(BuildContext context){final canPop=Navigator.of(context).canPop();
    return Scaffold(appBar:canPop?AppBar(title:Text(title),leading:backButton(context)):null,body:body);}}
class AdhkarPage extends StatelessWidget{const AdhkarPage({super.key});
  @override Widget build(BuildContext context)=>SimpleScaffold(title:t('adhkar'),body:ListView(children:adhkarData.keys.map((k)=>Card(child:ListTile(title:Text(k),trailing:const Icon(Icons.chevron_left),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>DhikrListPage(title:k,items:adhkarData[k]!)))))).toList()));}
class DhikrListPage extends StatefulWidget{final String title;final List<(String,int)> items;const DhikrListPage({super.key,required this.title,required this.items});@override State<DhikrListPage> createState()=>_DhikrListPageState();}
class _DhikrListPageState extends State<DhikrListPage>{
  late List<int> counts=List.filled(widget.items.length,0);
  @override Widget build(BuildContext context)=>SimpleScaffold(title:widget.title,body:ListView.builder(itemCount:widget.items.length,itemBuilder:(c,i){
    final item=widget.items[i];
    return Card(margin:const EdgeInsets.all(10),child:Padding(padding:const EdgeInsets.all(16),child:Column(children:[
      Text(item.$1,textAlign:TextAlign.center,style:const TextStyle(fontSize:20,height:1.9)),const SizedBox(height:10),
      ElevatedButton(onPressed:counts[i]<item.$2?()=>setState(()=>counts[i]++):null,child:Text('${counts[i]} / ${item.$2}')),
    ])));
  }));
}
class TasbihPage extends StatefulWidget{const TasbihPage({super.key});@override State<TasbihPage> createState()=>_TasbihPageState();}
class _TasbihPageState extends State<TasbihPage>{
  int count=0,total=0,target=33;String dhikr='سبحان الله';
  @override void initState(){super.initState();SharedPreferences.getInstance().then((p){if(mounted)setState(()=>total=p.getInt('tasbihTotal')??0);});}
  @override Widget build(BuildContext context)=>SimpleScaffold(title:t('tasbih'),body:Padding(padding:const EdgeInsets.all(20),child:Column(children:[
    Wrap(spacing:8,children:['سبحان الله','الحمد لله','الله أكبر','أستغفر الله','لا إله إلا الله'].map((d)=>ChoiceChip(label:Text(d),selected:dhikr==d,onSelected:(_)=>setState((){dhikr=d;count=0;}))).toList()),
    const SizedBox(height:20),SegmentedButton<int>(segments:const [ButtonSegment(value:33,label:Text('33')),ButtonSegment(value:100,label:Text('100')),ButtonSegment(value:1000,label:Text('1000'))],selected:{target},onSelectionChanged:(v)=>setState(()=>target=v.first)),
    const Spacer(),Text(dhikr,style:const TextStyle(fontSize:30,color:green,fontWeight:FontWeight.bold)),
    GestureDetector(onTap:()async{setState((){count++;total++;if(count>=target)count=0;});final p=await SharedPreferences.getInstance();await p.setInt('tasbihTotal',total);},
      child:Container(width:220,height:220,decoration:BoxDecoration(shape:BoxShape.circle,gradient:LinearGradient(colors:bgColors)),alignment:Alignment.center,child:Text('$count',style:const TextStyle(color:Colors.white,fontSize:64,fontWeight:FontWeight.bold)))),
    const SizedBox(height:16),Text('المجموع: $total'),const Spacer(),
    OutlinedButton(onPressed:()=>setState(()=>count=0),child:const Text('تصفير العداد')),
  ])));
}
class QiblaPage extends StatelessWidget{const QiblaPage({super.key});
  @override Widget build(BuildContext context){
    final direction=adhan.Qibla(adhan.Coordinates(S.lat,S.lng)).direction;
    return SimpleScaffold(title:t('qibla'),body:StreamBuilder<CompassEvent>(stream:FlutterCompass.events,builder:(c,snap){
      final heading=snap.data?.heading;
      final rotate=heading==null?direction:direction-heading;
      return Center(child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
        Transform.rotate(angle:rotate*math.pi/180,child:const Icon(Icons.navigation,size:180,color:green)),
        Text('اتجاه القبلة: ${direction.toStringAsFixed(1)}°',style:const TextStyle(fontSize:24,fontWeight:FontWeight.bold)),
        Text(heading==null?'البوصلة غير متاحة على هذا الجهاز، استخدم الدرجة مع بوصلة الهاتف':'أدر الهاتف حتى يشير السهم إلى الأعلى'),
        Text(S.city),
      ]));
    }));
  }
}

class DuasPage extends StatelessWidget{const DuasPage({super.key});
  @override Widget build(BuildContext context)=>SimpleScaffold(title:t('duas'),body:ListView(children:[
    Card(color:const Color(0xFFECFDF5),child:ListTile(leading:const Icon(Icons.record_voice_over,color:green,size:32),
      title:const Text('حصن المسلم كاملاً - صوت حقيقي',style:TextStyle(fontWeight:FontWeight.bold)),
      subtitle:const Text('267 دعاءً وذكراً بصوت بشري مسجل، ليس ذكاءً اصطناعياً'),
      trailing:const Icon(Icons.chevron_left),
      onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const HisnPage())))),
    ...duaCategories.keys.map((k)=>Card(child:ListTile(leading:const Icon(Icons.volunteer_activism,color:green),
      title:Text(k),subtitle:Text('${duaCategories[k]!.length} أدعية'),trailing:const Icon(Icons.chevron_left),
      onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>DuaListPage(title:k,items:duaCategories[k]!)))))),
  ]));
}
class DuaListPage extends StatelessWidget{final String title;final List<String> items;const DuaListPage({super.key,required this.title,required this.items});
  @override Widget build(BuildContext context)=>SimpleScaffold(title:title,body:ListView.builder(itemCount:items.length,itemBuilder:(c,i)=>RealAudioCard(text:items[i])));}
class HadithPage extends StatelessWidget{const HadithPage({super.key});
  @override Widget build(BuildContext context)=>SimpleScaffold(title:t('hadith'),body:ListView(children:[
    const Card(margin:EdgeInsets.all(12),child:Padding(padding:EdgeInsets.all(16),child:Text('قال رسول الله ﷺ\nالصوت الحقيقي يظهر فقط حيث يوجد تسجيل بشري موثّق، ولا يُستخدم صوت ذكاء اصطناعي',textAlign:TextAlign.center,style:TextStyle(fontSize:22,fontWeight:FontWeight.bold,color:green)))),
    ...hadithData.keys.map((k)=>Card(child:ListTile(leading:const Icon(Icons.format_quote,color:green),title:Text(k),subtitle:Text('${hadithData[k]!.length} أحاديث'),trailing:const Icon(Icons.chevron_left),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>HadithListPage(title:k,items:hadithData[k]!)))))),
  ]));}
class HadithListPage extends StatelessWidget{final String title;final List<(String,String)> items;const HadithListPage({super.key,required this.title,required this.items});
  @override Widget build(BuildContext context)=>SimpleScaffold(title:title,body:ListView.builder(itemCount:items.length,itemBuilder:(c,i)=>RealAudioCard(text:'«${items[i].$1}»',subtitle:items[i].$2)));}
class ContactPage extends StatelessWidget{const ContactPage({super.key});
  Future<void> _open(BuildContext context,String url)=>openExternalLink(context,url);
  @override Widget build(BuildContext context)=>SimpleScaffold(title:t('contact'),body:ListView(padding:const EdgeInsets.all(16),children:[
    FutureBuilder<String>(future:rootBundle.loadString('assets/icon.b64'),builder:(c,snap){
      if(!snap.hasData)return const Icon(Icons.mosque,size:110,color:gold);
      return ClipRRect(borderRadius:material.BorderRadius.circular(28),child:Image.memory(base64Decode(snap.data!.trim()),width:170,height:170,fit:BoxFit.cover));
    }),
    const SizedBox(height:14),
    const Text('نور القرآن | Noor Al-Quran',textAlign:TextAlign.center,style:TextStyle(fontSize:24,fontWeight:FontWeight.bold,color:green)),
    const SizedBox(height:6),
    const Text('صدقة جارية عن روح المرحوم خميس عاشور الجنابي\nنسأل الله أن يجعل هذا العمل في ميزان حسناته',textAlign:TextAlign.center,style:TextStyle(height:1.8)),
    const SizedBox(height:20),
    Card(child:ListTile(leading:const Icon(Icons.camera_alt,color:green),title:const Text('إنستغرام نور القرآن'),subtitle:const Text('@noor.alquran.app'),trailing:const Icon(Icons.open_in_new),onTap:()=>_open(context,'https://www.instagram.com/noor.alquran.app'))),
    Card(child:ListTile(leading:const Icon(Icons.alternate_email,color:green),title:const Text('ثريدز نور القرآن'),subtitle:const Text('@noor.alquran.app'),trailing:const Icon(Icons.open_in_new),onTap:()=>_open(context,'https://www.threads.com/@noor.alquran.app'))),
    Card(child:ListTile(leading:const Icon(Icons.facebook,color:green),title:const Text('فيسبوك نور القرآن'),subtitle:const Text('تابعنا على فيسبوك'),trailing:const Icon(Icons.open_in_new),onTap:()=>_open(context,'https://www.facebook.com/share/1KZiruDGBw/'))),
    const Card(child:ListTile(leading:Icon(Icons.volunteer_activism,color:green),title:Text('دعم التطبيق'),subtitle:Text('قريباً: رابط الدعم سيُضاف هنا. دعاؤكم ومشاركتكم للتطبيق صدقة جارية.'))),
    const Card(child:Padding(padding:EdgeInsets.all(16),child:Text('شارك التطبيق مع من تحب، فالدال على الخير كفاعله.',textAlign:TextAlign.center,style:TextStyle(fontSize:17,height:1.8)))),
  ]));}
class HijriPage extends StatelessWidget{const HijriPage({super.key});
  @override Widget build(BuildContext context){
    final now=DateTime.now();
    return SimpleScaffold(title:t('hijri'),body:ListView.builder(itemCount:30,itemBuilder:(c,i){final d=now.add(Duration(days:i));return Card(child:ListTile(title:Text(hijriDate(d)),subtitle:Text(DateFormat('yyyy-MM-dd').format(d))));}));
  }
}

class SettingsPage extends StatefulWidget{const SettingsPage({super.key});@override State<SettingsPage> createState()=>_SettingsPageState();}
class _SettingsPageState extends State<SettingsPage>{
  @override Widget build(BuildContext context)=>ValueListenableBuilder<AppSettings>(valueListenable:settingsNotifier,builder:(context,s,_)=>
    SimpleScaffold(title:'الإعدادات العامة',body:ListView(padding:const EdgeInsets.all(16),children:[const SettingsSections(),const SizedBox(height:12),
      DropdownButtonFormField<String>(value:s.language,decoration:InputDecoration(labelText:t('language'),border:const OutlineInputBorder()),
        items:const [DropdownMenuItem(value:'ar',child:Text('العربية')),DropdownMenuItem(value:'en',child:Text('English')),DropdownMenuItem(value:'de',child:Text('Deutsch'))],
        onChanged:(v){if(v!=null)updateSettings((x)=>x.language=v);}),
      SwitchListTile(title:Text(t('dark')),value:s.dark,onChanged:(v)=>updateSettings((x)=>x.dark=v)),
      const SizedBox(height:8),const Text('المظهر',style:TextStyle(fontWeight:FontWeight.bold,fontSize:17)),
      SegmentedButton<bool>(segments:const [ButtonSegment(value:false,icon:Icon(Icons.light_mode),label:Text('نهاري أبيض')),ButtonSegment(value:true,icon:Icon(Icons.dark_mode),label:Text('ليلي داكن'))],
        selected:{s.dark},onSelectionChanged:(v)=>updateSettings((x)=>x.dark=v.first)),
      const SizedBox(height:16),Text('${t('font')}: ${s.fontSize.round()}'),
      Slider(value:s.fontSize,min:18,max:44,divisions:13,label:'${s.fontSize.round()}',onChanged:(v)=>updateSettings((x)=>x.fontSize=v)),
      SwitchListTile(title:Text(t('notifications')),value:s.notifications,onChanged:(v)async{updateSettings((x)=>x.notifications=v);await schedulePrayerNotifications();}),
      DropdownButtonFormField<String>(value:s.method,decoration:InputDecoration(labelText:t('calculation'),border:const OutlineInputBorder()),
        items:const [('muslim_world_league','رابطة العالم الإسلامي'),('egyptian','الهيئة المصرية'),('karachi','كراتشي'),('umm_al_qura','أم القرى'),('dubai','دبي'),('qatar','قطر'),('kuwait','الكويت'),('turkey','تركيا'),('tehran','طهران'),('north_america','أمريكا الشمالية')]
          .map((e)=>DropdownMenuItem(value:e.$1,child:Text(e.$2))).toList(),
        onChanged:(v)async{if(v!=null){updateSettings((x)=>x.method=v);await schedulePrayerNotifications();}}),
      DropdownButtonFormField<String>(value:s.madhab,decoration:const InputDecoration(labelText:'حساب العصر',border:OutlineInputBorder()),
        items:const [DropdownMenuItem(value:'shafi',child:Text('الجمهور')),DropdownMenuItem(value:'hanafi',child:Text('الحنفي'))],
        onChanged:(v)async{if(v!=null){updateSettings((x)=>x.madhab=v);await schedulePrayerNotifications();}}),
      const SizedBox(height:12),
      DropdownButtonFormField<String>(value:cities.any((c)=>c.$1==s.city)?s.city:null,decoration:InputDecoration(labelText:t('location'),border:const OutlineInputBorder()),
        items:cities.map((c)=>DropdownMenuItem(value:c.$1,child:Text(c.$1))).toList(),
        onChanged:(v)async{final c=cities.firstWhere((e)=>e.$1==v);updateSettings((x){x.city=c.$1;x.lat=c.$2;x.lng=c.$3;});await schedulePrayerNotifications();}),
      OutlinedButton.icon(onPressed:()async{final err=await detectLocation();if(context.mounted&&err!=null)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(err)));},icon:const Icon(Icons.my_location),label:Text(t('autoLocation'))),
      const SizedBox(height:12),
      DropdownButtonFormField<int>(value:s.reciter,decoration:InputDecoration(labelText:t('reciter'),border:const OutlineInputBorder()),
        items:List.generate(reciters.length,(i)=>DropdownMenuItem(value:i,child:Text(reciters[i].name))),
        onChanged:(v){if(v!=null)updateSettings((x)=>x.reciter=v);}),
      const SizedBox(height:20),
      OutlinedButton.icon(icon:const Icon(Icons.restart_alt,color:Colors.red),label:Text(t('reset'),style:const TextStyle(color:Colors.red)),
        onPressed:()async{
          final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:Text(t('reset')),content:const Text('سيتم حذف الإعدادات والعلامات وآخر موضع وعداد التسبيح.'),actions:[
            TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('إلغاء')),
            FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('حذف'))]));
          if(ok==true){final p=await SharedPreferences.getInstance();await p.clear();settingsNotifier.value=AppSettings();await saveSettings();await schedulePrayerNotifications();}
        }),
      const SizedBox(height:16),
      const Card(child:Padding(padding:EdgeInsets.all(16),child:Text('صدقة جارية\nإهداء إلى روح المرحوم خميس عاشور الجنابي\nنسأل الله أن يجعل هذا العمل في ميزان حسناته، وأن يغفر له ويرحمه ويسكنه فسيح جناته.',textAlign:TextAlign.center,style:TextStyle(height:1.8)))),
    ])));
}
