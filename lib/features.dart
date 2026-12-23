part of 'main.dart';

// ---------- helpers ----------
int juzOf(int surah,int verse){var j=1;for(var i=0;i<30;i++){final st=juzStarts[i];if(surah>st.$1||(surah==st.$1&&verse>=st.$2))j=i+1;}return j;}
int hizbOf(int surah,int verse)=>((juzOf(surah,verse)-1)*2+1).clamp(1,60);
Future<bool> prefBool(String k,bool d) async =>(await SharedPreferences.getInstance()).getBool(k)??d;
void nav(BuildContext c,Widget w)=>Navigator.push(c,MaterialPageRoute(builder:(_)=>w));
void copyText(BuildContext c,String text,[String msg='تم النسخ للمشاركة']) async {
  await Clipboard.setData(ClipboardData(text:text));
  if(c.mounted)ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(msg)));
}
class TogglePref extends StatefulWidget{final String title;final String prefKey;final bool def;final String? subtitle;
  const TogglePref({super.key,required this.title,required this.prefKey,this.def=true,this.subtitle});
  @override State<TogglePref> createState()=>_TogglePrefState();}
class _TogglePrefState extends State<TogglePref>{bool? v;
  @override void initState(){super.initState();prefBool(widget.prefKey,widget.def).then((x){if(mounted)setState(()=>v=x);});}
  @override Widget build(BuildContext context)=>SwitchListTile(title:Text(widget.title),subtitle:widget.subtitle==null?null:Text(widget.subtitle!),
    value:v??widget.def,onChanged:(x)async{setState(()=>v=x);final p=await SharedPreferences.getInstance();await p.setBool(widget.prefKey,x);await schedulePrayerNotifications();});}
class SectionTile extends StatelessWidget{final IconData icon;final String title;final Widget page;final String? subtitle;
  const SectionTile({super.key,required this.icon,required this.title,required this.page,this.subtitle});
  @override Widget build(BuildContext context)=>Card(child:ListTile(leading:Icon(icon,color:green),title:Text(title),
    subtitle:subtitle==null?null:Text(subtitle!),trailing:const Icon(Icons.chevron_left),onTap:()=>nav(context,page)));}

// ---------- home extras ----------
class CircularCountdownCard extends StatefulWidget{const CircularCountdownCard({super.key});
  @override State<CircularCountdownCard> createState()=>_CircularCountdownCardState();}
class _CircularCountdownCardState extends State<CircularCountdownCard>{Timer? timer;DateTime now=DateTime.now();
  @override void initState(){super.initState();timer=Timer.periodic(const Duration(seconds:1),(_){if(mounted)setState(()=>now=DateTime.now());});}
  @override void dispose(){timer?.cancel();super.dispose();}
  @override Widget build(BuildContext context){final next=nextPrayer(now);
    final list=prayerList(now);var prev=list.first.$2.subtract(const Duration(hours:6));
    for(final e in list){if(e.$2.isBefore(now))prev=e.$2;}
    final total=next.$2.difference(prev).inSeconds;final left=next.$2.difference(now).inSeconds;
    final frac=total<=0?0.0:(1-left/total).clamp(0.0,1.0);
    return Card(child:Padding(padding:const EdgeInsets.all(16),child:Row(children:[
      SizedBox(width:110,height:110,child:Stack(alignment:Alignment.center,children:[
        SizedBox(width:110,height:110,child:CircularProgressIndicator(value:frac,strokeWidth:10,color:gold,backgroundColor:green.withValues(alpha:0.2))),
        Column(mainAxisSize:MainAxisSize.min,children:[Text(nextPrayerLabel(now,next),style:const TextStyle(fontWeight:FontWeight.bold,fontSize:18)),Text(DateFormat.Hm().format(next.$2))])])),
      const SizedBox(width:16),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('المتبقي على ${nextPrayerLabel(now,next)}',style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold,color:green)),
        Text(countdownText(next.$2.difference(now)),style:const TextStyle(fontSize:30,fontWeight:FontWeight.bold)),
        Text('${hijriDate(now)}\n${gregorianAr(now)}'),
      ])),
    ])));}}
const dailyAyahs=[(2,152),(94,6),(13,28),(65,3),(40,60),(2,186),(3,139),(14,7)];
const dailyAdhkar=['سبحان الله وبحمده','لا حول ولا قوة إلا بالله','أستغفر الله العظيم وأتوب إليه','اللهم صل وسلم على نبينا محمد','لا إله إلا الله وحده لا شريك له'];
class DailyCard extends StatelessWidget{const DailyCard({super.key});
  @override Widget build(BuildContext context){final day=DateTime.now().difference(DateTime(2026)).inDays.abs();
    final a=dailyAyahs[day%dailyAyahs.length];final names=names99;
    return Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(children:[
      const Text('آية وذكر واسم اليوم',style:TextStyle(fontSize:19,fontWeight:FontWeight.bold,color:green)),
      const SizedBox(height:8),
      Text('﴿${verseTextClean(a.$1,a.$2)}﴾',textAlign:TextAlign.center,style:const TextStyle(fontSize:19,height:1.9)),
      Text('${quran.getSurahNameArabic(a.$1)} ${a.$2}',style:const TextStyle(color:Color(0xFF92400E),fontWeight:FontWeight.bold)),
      const Divider(),
      Text('ذكر اليوم: ${dailyAdhkar[day%dailyAdhkar.length]}',textAlign:TextAlign.center,style:const TextStyle(fontSize:17)),
      Text('من أسماء الله الحسنى: ${names[day%names.length]}',textAlign:TextAlign.center,style:const TextStyle(fontSize:17,color:green,fontWeight:FontWeight.bold)),
      TextButton.icon(icon:const Icon(Icons.share),label:const Text('نسخ للمشاركة'),
        onPressed:()=>copyText(context,'﴿${verseTextClean(a.$1,a.$2)}﴾ [${quran.getSurahNameArabic(a.$1)} ${a.$2}]\nذكر اليوم: ${dailyAdhkar[day%dailyAdhkar.length]}')),
    ])));}}
class QuickTools extends StatelessWidget{const QuickTools({super.key});
  @override Widget build(BuildContext context){final items=toolItems(context).take(8).toList();
    return Card(child:Padding(padding:const EdgeInsets.all(12),child:Column(children:[
      const Text('أدوات سريعة',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold,color:green)),
      GridView.count(crossAxisCount:4,shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),
        children:items.map((e)=>InkWell(onTap:()=>nav(context,e.$3),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
          Icon(e.$1,color:green,size:30),const SizedBox(height:4),Text(e.$2,textAlign:TextAlign.center,style:const TextStyle(fontSize:12))]))).toList()),
    ])));}}

// ---------- tools grid ----------
List<(IconData,String,Widget)> toolItems(BuildContext c)=>[
 (Icons.access_time,'مواقيت الصلاة',const PrayerPage()),
 (Icons.checklist,'متتبع الصلوات',const TrackerPage()),
 (Icons.calendar_month,'التقويم الهجري',const HijriPage()),
 (Icons.menu_book,'القرآن الكريم',const QuranPage()),
 (Icons.auto_stories,'التفاسير الكاملة',const TafsirPage()),
 (Icons.record_voice_over,'حصن المسلم صوت حقيقي',const HisnPage()),
 (Icons.auto_stories,'الختمة',const KhatmaPage()),
 (Icons.explore,'اتجاه القبلة',const QiblaPage()),
 (Icons.mosque,'المساجد القريبة',const MosquesPage()),
 (Icons.fingerprint,'المسبحة',const TasbihPage()),
 (Icons.wb_sunny,'الأذكار',const AdhkarExtraPage()),
 (Icons.contrast,'المظهر نهاري/ليلي',const WallpapersPage()),
 (Icons.card_giftcard,'كروت التهنئة',const CardsPage()),
 (Icons.volunteer_activism,'الأدعية',const DuasPage()),
 (Icons.local_library,'المكتبة الإسلامية',const LibraryPage()),
 (Icons.no_food,'الصيام',const FastingPage()),
 (Icons.nightlight_round,'رمضان',const RamadanPage()),
 (Icons.alarm,'منبه الفجر',const FajrAlarmPage()),
 (Icons.star,'أسماء الله الحسنى',const NamesPage()),
 (Icons.format_quote,'الأحاديث النبوية',const HadithPage()),
 (Icons.headphones,'الاستماع',const AudioPage()),
 (Icons.table_chart,'جدول شهري',const MonthlyTablePage()),
 (Icons.people,'مجتمع الداعين',const DuaCommunityPage()),
 (Icons.share,'حالات واتساب',const CardsPage()),
 (Icons.support_agent,'التواصل والدعم',const ContactPage()),
 (Icons.settings,'الإعدادات',const SettingsPage()),
];
class ToolsGridPage extends StatelessWidget{const ToolsGridPage({super.key});
  @override Widget build(BuildContext context)=>GridView.count(crossAxisCount:3,padding:const EdgeInsets.all(14),
    mainAxisSpacing:10,crossAxisSpacing:10,childAspectRatio:0.95,
    children:toolItems(context).map((e)=>Card(child:InkWell(onTap:()=>nav(context,e.$3),
      child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
        Icon(e.$1,color:green,size:38),const SizedBox(height:8),
        Text(e.$2,textAlign:TextAlign.center,style:const TextStyle(fontWeight:FontWeight.bold))])))).toList());}

// ---------- tracker ----------
class TrackerPage extends StatefulWidget{const TrackerPage({super.key});@override State<TrackerPage> createState()=>_TrackerPageState();}
class _TrackerPageState extends State<TrackerPage>{Map<String,bool> vals={};bool fasting=false;
  String get dayKey=>DateFormat('yyyy-MM-dd').format(DateTime.now());
  @override void initState(){super.initState();_load();}
  Future<void> _load() async {final p=await SharedPreferences.getInstance();
    if(mounted)setState((){for(final n in ['الفجر','الظهر','العصر','المغرب','العشاء'])vals[n]=p.getBool('track_${dayKey}_$n')??false;
      fasting=p.getBool('fast_$dayKey')??false;});}
  Future<void> _set(String n,bool v) async {setState(()=>vals[n]=v);final p=await SharedPreferences.getInstance();await p.setBool('track_${dayKey}_$n',v);}
  @override Widget build(BuildContext context){final done=vals.values.where((e)=>e).length;
    return SimpleScaffold(title:'متتبع الصلوات والصيام',body:ListView(padding:const EdgeInsets.all(16),children:[
      Card(child:Padding(padding:const EdgeInsets.all(16),child:Text('اليوم: ${hijriDate(DateTime.now())}\nأنجزت $done من 5 صلوات',textAlign:TextAlign.center,style:const TextStyle(fontSize:19,fontWeight:FontWeight.bold,height:1.8)))),
      for(final n in ['الفجر','الظهر','العصر','المغرب','العشاء'])
        Card(child:ListTile(title:Text('صلاة $n',style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
          subtitle:Text(DateFormat.Hm().format(prayerList(DateTime.now()).firstWhere((e)=>e.$1==n).$2)),
          trailing:SegmentedButton<bool>(segments:const [ButtonSegment(value:true,label:Text('نعم')),ButtonSegment(value:false,label:Text('لا'))],
            selected:{vals[n]??false},onSelectionChanged:(v)=>_set(n,v.first)))),
      Card(child:SwitchListTile(title:const Text('صمت اليوم'),value:fasting,
        onChanged:(v)async{setState(()=>fasting=v);final p=await SharedPreferences.getInstance();await p.setBool('fast_$dayKey',v);})),
      const Card(child:Padding(padding:EdgeInsets.all(14),child:Text('حافظ على الصلوات الخمس، فهي عماد الدين ونور القلب.',textAlign:TextAlign.center,style:TextStyle(height:1.8)))),
    ]));}}

// ---------- monthly table ----------
class MonthlyTablePage extends StatelessWidget{const MonthlyTablePage({super.key});
  @override Widget build(BuildContext context){final now=DateTime.now();
    return SimpleScaffold(title:'مواقيت شهر كامل',body:SingleChildScrollView(scrollDirection:Axis.horizontal,
      child:SingleChildScrollView(child:DataTable(columns:const [
        DataColumn(label:Text('اليوم')),DataColumn(label:Text('هجري')),DataColumn(label:Text('الفجر')),
        DataColumn(label:Text('الشروق')),DataColumn(label:Text('الظهر')),DataColumn(label:Text('العصر')),
        DataColumn(label:Text('المغرب')),DataColumn(label:Text('العشاء'))],
        rows:List.generate(30,(i){final d=now.add(Duration(days:i));final l=prayerList(d);
          return DataRow(cells:[DataCell(Text(DateFormat('d/M').format(d))),DataCell(Text(hijriDate(d))),
            ...l.map((e)=>DataCell(Text(DateFormat.Hm().format(e.$2))))]);})))));}}

// ---------- 99 names ----------
const names99=['الرحمن','الرحيم','الملك','القدوس','السلام','المؤمن','المهيمن','العزيز','الجبار','المتكبر','الخالق','البارئ','المصور','الغفار','القهار','الوهاب','الرزاق','الفتاح','العليم','القابض','الباسط','الخافض','الرافع','المعز','المذل','السميع','البصير','الحكم','العدل','اللطيف','الخبير','الحليم','العظيم','الغفور','الشكور','العلي','الكبير','الحفيظ','المقيت','الحسيب','الجليل','الكريم','الرقيب','المجيب','الواسع','الحكيم','الودود','المجيد','الباعث','الشهيد','الحق','الوكيل','القوي','المتين','الولي','الحميد','المحصي','المبدئ','المعيد','المحيي','المميت','الحي','القيوم','الواجد','الماجد','الواحد','الأحد','الصمد','القادر','المقتدر','المقدم','المؤخر','الأول','الآخر','الظاهر','الباطن','الوالي','المتعالي','البر','التواب','المنتقم','العفو','الرؤوف','مالك الملك','ذو الجلال والإكرام','المقسط','الجامع','الغني','المغني','المانع','الضار','النافع','النور','الهادي','البديع','الباقي','الوارث','الرشيد','الصبور'];
class NamesPage extends StatelessWidget{const NamesPage({super.key});
  @override Widget build(BuildContext context)=>SimpleScaffold(title:'أسماء الله الحسنى',
    body:GridView.builder(padding:const EdgeInsets.all(14),itemCount:names99.length,
      gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:3,mainAxisSpacing:10,crossAxisSpacing:10),
      itemBuilder:(c,i)=>Card(child:InkWell(onTap:()=>copyText(context,'${names99[i]}\nمن أسماء الله الحسنى'),
        child:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
          Text('${i+1}',style:const TextStyle(color:gold,fontWeight:FontWeight.bold)),
          Text(names99[i],textAlign:TextAlign.center,style:const TextStyle(fontSize:17,fontWeight:FontWeight.bold,color:green))]))))));}

// ---------- adhkar extra categories ----------
const adhkarExtra=<String,List<(String,int)>>{
 'أذكار الصباح والمساء':[('أصبحنا وأصبح الملك لله والحمد لله لا إله إلا الله وحده لا شريك له',1),('سبحان الله وبحمده',100),('رضيت بالله رباً وبالإسلام ديناً وبمحمد ﷺ نبياً',3)],
 'أذكار بعد الصلاة':[('أستغفر الله',3),('اللهم أنت السلام ومنك السلام',1),('سبحان الله',33),('الحمد لله',33),('الله أكبر',33)],
 'أذكار النوم والاستيقاظ':[('باسمك اللهم أموت وأحيا',1),('الحمد لله الذي أحيانا بعد ما أماتنا وإليه النشور',1)],
 'الرقية الشرعية':[('أعوذ بكلمات الله التامات من شر ما خلق',3),('بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم',3),('أعوذ بالله وقدرته من شر ما أجد وأحاذر',7)],
 'أذكار المسجد':[('اللهم افتح لي أبواب رحمتك',1),('اللهم إني أسألك من فضلك',1)],
 'أذكار الطعام والشراب':[('بسم الله',1),('الحمد لله الذي أطعمني هذا ورزقنيه من غير حول مني ولا قوة',1)],
 'أذكار السفر':[('سبحان الذي سخر لنا هذا وما كنا له مقرنين وإنا إلى ربنا لمنقلبون',1),('اللهم أنت الصاحب في السفر والخليفة في الأهل',1)],
 'أذكار الهم والحزن':[('اللهم إني أعوذ بك من الهم والحزن والعجز والكسل والبخل والجبن وضلع الدين وغلبة الرجال',1),('لا إله إلا أنت سبحانك إني كنت من الظالمين',1)],
 'الاستغفار':[('أستغفر الله العظيم الذي لا إله إلا هو الحي القيوم وأتوب إليه',100)],
 'الصلاة على النبي ﷺ':[('اللهم صل وسلم وبارك على نبينا محمد',100)],
};
class AdhkarExtraPage extends StatelessWidget{const AdhkarExtraPage({super.key});
  @override Widget build(BuildContext context){final all={...adhkarData,...adhkarExtra};
    return SimpleScaffold(title:'الأذكار',body:ListView(children:all.keys.map((k)=>
      Card(child:ListTile(leading:const Icon(Icons.wb_sunny,color:green),title:Text(k),
        trailing:const Icon(Icons.chevron_left),
        onTap:()=>nav(context,DhikrListPage(title:k,items:all[k]!))))).toList()));}}

// ---------- khatma / library / cards / community ----------
class KhatmaPage extends StatefulWidget{const KhatmaPage({super.key});@override State<KhatmaPage> createState()=>_KhatmaPageState();}
class _KhatmaPageState extends State<KhatmaPage>{int juz=0;int days=30;
  @override void initState(){super.initState();SharedPreferences.getInstance().then((p){if(mounted)setState((){juz=p.getInt('khatmaJuz')??0;days=p.getInt('khatmaDays')??30;});});}
  Future<void> _save() async {final p=await SharedPreferences.getInstance();await p.setInt('khatmaJuz',juz);await p.setInt('khatmaDays',days);}
  @override Widget build(BuildContext context)=>SimpleScaffold(title:'ختمة القرآن',body:ListView(padding:const EdgeInsets.all(16),children:[
    Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(children:[
      const Icon(Icons.auto_stories,size:56,color:green),
      Text('أنجزت $juz من 30 جزءاً',style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
      const SizedBox(height:10),LinearProgressIndicator(value:juz/30,minHeight:12,color:gold),
      Text('المتبقي ${30-juz} جزءاً • خطتك $days يوماً • يومياً ${((30-juz)/days).toStringAsFixed(1)} جزء'),
    ]))),
    Slider(value:juz.toDouble(),min:0,max:30,divisions:30,label:'$juz',onChanged:(v){setState(()=>juz=v.round());_save();}),
    Wrap(spacing:8,children:[7,15,30,60].map((d)=>ChoiceChip(label:Text('ختمة $d يوم'),selected:days==d,
      onSelected:(_){setState(()=>days=d);_save();})).toList()),
    const SizedBox(height:14),
    ElevatedButton.icon(icon:const Icon(Icons.menu_book),label:const Text('تابع القراءة من آخر موضع'),
      onPressed:()async{final p=await SharedPreferences.getInstance();final last=p.getString('last')??'1:1';final a=last.split(':');
        if(context.mounted)nav(context,ReaderPage(surah:int.parse(a[0]),initialVerse:int.parse(a[1])));}),
    Card(child:ListTile(leading:const Icon(Icons.volunteer_activism,color:green),title:const Text('إهداء الختمة'),
      subtitle:const Text('عن روح المرحوم خميس عاشور الجنابي'),trailing:const Icon(Icons.share),
      onTap:()=>copyText(context,'اللهم اجعل ثواب هذه الختمة صدقة جارية عن روح المرحوم خميس عاشور الجنابي، واغفر له وارحمه واجمعنا به في الفردوس الأعلى.'))),
  ]));}
const libraryData=<String,String>{
 'السيرة النبوية مختصرة':'وُلد النبي محمد ﷺ في مكة عام الفيل، وبُعث رحمة للعالمين، فدعا إلى التوحيد والعدل والرحمة، وهاجر إلى المدينة فأسس مجتمع الإيمان والأخوة، وتوفي ﷺ وقد بلّغ الرسالة وأدى الأمانة.',
 'أحكام الصلاة':'الصلاة عماد الدين، خمس صلوات في اليوم والليلة. شروطها الطهارة واستقبال القبلة ودخول الوقت وستر العورة. أركانها القيام وتكبيرة الإحرام وقراءة الفاتحة والركوع والسجود والتشهد والتسليم.',
 'الطهارة والوضوء':'الوضوء شرط لصحة الصلاة: النية، غسل الوجه واليدين إلى المرفقين، مسح الرأس، وغسل الرجلين إلى الكعبين، مع الترتيب والموالاة.',
 'الصيام وأحكامه':'صوم رمضان ركن من أركان الإسلام، من الفجر إلى المغرب بنية، يمتنع فيه المسلم عن المفطرات، وهو شهر القرآن والقيام والصدقة وليلة القدر.',
 'الزكاة والصدقة':'الزكاة حق المال للفقراء والمساكين إذا بلغ النصاب وحال عليه الحول، والصدقة باب عظيم للأجر، والصدقة الجارية يبقى ثوابها بعد الموت.',
 'الحج والعمرة':'الحج ركن عظيم لمن استطاع إليه سبيلاً، مناسكه الإحرام والطواف والسعي والوقوف بعرفة والمبيت بمزدلفة ومنى ورمي الجمار.',
 'الأخلاق في الإسلام':'حسن الخلق من كمال الإيمان: الصدق والأمانة والرحمة والعفو وصلة الرحم وبر الوالدين وكف الأذى عن الناس.',
 'قصص الأنبياء':'قصص الأنبياء في القرآن عبرة وهداية: نوح وإبراهيم وموسى وعيسى عليهم السلام، كلهم دعوا إلى توحيد الله والصبر والثبات.',
};
class LibraryPage extends StatelessWidget{const LibraryPage({super.key});
  @override Widget build(BuildContext context)=>SimpleScaffold(title:'المكتبة الإسلامية',body:ListView(children:[
    for(final e in libraryData.entries)
      Card(child:ExpansionTile(leading:const Icon(Icons.local_library,color:green),title:Text(e.key),
        children:[Padding(padding:const EdgeInsets.all(16),child:Text(e.value,style:const TextStyle(fontSize:17,height:1.9)))])),
    const SectionTile(icon:Icons.auto_stories,title:'التفاسير الكاملة',subtitle:'الميسّر والجلالين لكل آية دون إنترنت',page:TafsirPage()),
    const SectionTile(icon:Icons.record_voice_over,title:'حصن المسلم - صوت حقيقي',page:HisnPage()),
    const SectionTile(icon:Icons.format_quote,title:'الأحاديث النبوية',page:HadithPage()),
    const SectionTile(icon:Icons.volunteer_activism,title:'الأدعية',page:DuasPage()),
    const SectionTile(icon:Icons.star,title:'أسماء الله الحسنى',page:NamesPage()),
  ]));}
const cardTexts=[
 ('حالة واتساب','﴿أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ﴾\nنور القرآن | صدقة جارية'),
 ('حالة واتساب','اللهم صل وسلم وبارك على نبينا محمد ﷺ'),
 ('تهنئة جمعة','جمعة مباركة، تقبل الله طاعتكم وجعل أيامكم نوراً وبركة.'),
 ('تهنئة رمضان','رمضان مبارك، أعاده الله عليكم بالخير واليمن والبركات.'),
 ('تهنئة عيد','عيدكم مبارك، تقبل الله منا ومنكم صالح الأعمال.'),
 ('دعاء للمتوفين','اللهم اغفر لموتانا وموتى المسلمين وارحمهم واجعل قبورهم روضة من رياض الجنة.'),
 ('صدقة جارية','شارك تطبيق نور القرآن، فالدال على الخير كفاعله، صدقة جارية عن روح خميس عاشور الجنابي.'),
];
class CardsPage extends StatelessWidget{const CardsPage({super.key});
  @override Widget build(BuildContext context)=>SimpleScaffold(title:'كروت التهنئة وحالات واتساب',
    body:ListView.builder(padding:const EdgeInsets.all(14),itemCount:cardTexts.length,itemBuilder:(c,i){
      final e=cardTexts[i];
      return Container(margin:const EdgeInsets.only(bottom:14),height:180,
        decoration:BoxDecoration(borderRadius:material.BorderRadius.circular(22),
          color:S.dark?const Color(0xFF14532D):green),
        child:Stack(children:[
          Center(child:Padding(padding:const EdgeInsets.all(20),child:Column(mainAxisSize:MainAxisSize.min,children:[
            Text(e.$1,style:const TextStyle(color:gold,fontWeight:FontWeight.bold)),
            Text(e.$2,textAlign:TextAlign.center,style:const TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.bold,height:1.8)),
            TextButton.icon(onPressed:()=>copyText(context,e.$2),icon:const Icon(Icons.copy,color:Colors.white),
              label:const Text('نسخ للنشر',style:TextStyle(color:Colors.white))),
          ])))]));}));}
class DuaCommunityPage extends StatefulWidget{const DuaCommunityPage({super.key});@override State<DuaCommunityPage> createState()=>_DuaCommunityPageState();}
class _DuaCommunityPageState extends State<DuaCommunityPage>{List<String> duas=[];final ctrl=TextEditingController();
  @override void initState(){super.initState();SharedPreferences.getInstance().then((p){if(mounted)setState(()=>duas=p.getStringList('communityDuas')??['اللهم اشف مرضانا ومرضى المسلمين','اللهم ارحم موتانا وموتى المسلمين','اللهم فرج هم المهمومين واقض الدين عن المدينين']);});}
  Future<void> _save() async {final p=await SharedPreferences.getInstance();await p.setStringList('communityDuas',duas);}
  @override Widget build(BuildContext context)=>SimpleScaffold(title:'مجتمع الداعين',body:Column(children:[
    const Padding(padding:EdgeInsets.all(14),child:Text('ادعُ لإخوانك بظهر الغيب، دون حساب ودون إنترنت. دعاؤك محفوظ على هاتفك فقط.',textAlign:TextAlign.center,style:TextStyle(height:1.8))),
    Padding(padding:const EdgeInsets.symmetric(horizontal:14),child:Row(children:[
      Expanded(child:TextField(controller:ctrl,decoration:const InputDecoration(hintText:'اكتب دعاءً...',border:OutlineInputBorder()))),
      IconButton(icon:const Icon(Icons.add_circle,color:green,size:36),onPressed:(){if(ctrl.text.trim().isEmpty)return;
        setState(()=>duas.insert(0,ctrl.text.trim()));ctrl.clear();_save();})])),
    Expanded(child:ListView.builder(itemCount:duas.length,itemBuilder:(c,i)=>Card(margin:const EdgeInsets.all(10),
      child:ListTile(title:Text(duas[i],style:const TextStyle(fontSize:18,height:1.8)),
        trailing:Wrap(children:[IconButton(icon:const Icon(Icons.favorite,color:Colors.red),
          onPressed:()=>copyText(context,'آمين يا رب العالمين\n${duas[i]}','قل آمين وتم النسخ')),
          IconButton(icon:const Icon(Icons.share),onPressed:()=>copyText(context,duas[i]))]))))),
  ]));}
class WallpapersPage extends StatelessWidget{const WallpapersPage({super.key});
  @override Widget build(BuildContext context)=>SimpleScaffold(title:'المظهر',
    body:ListView(padding:const EdgeInsets.all(18),children:[
      const Text('اختر مظهر التطبيق فقط: نهاري أبيض أو ليلي داكن، لتبقى الكتابة واضحة.',textAlign:TextAlign.center,style:TextStyle(fontSize:18,height:1.8)),
      const SizedBox(height:18),
      Card(child:ListTile(leading:const Icon(Icons.light_mode,color:gold,size:36),title:const Text('نهاري أبيض'),trailing:!S.dark?const Icon(Icons.check_circle,color:green):null,onTap:()=>updateSettings((s)=>s.dark=false))),
      Card(child:ListTile(leading:const Icon(Icons.dark_mode,color:green,size:36),title:const Text('ليلي داكن'),trailing:S.dark?const Icon(Icons.check_circle,color:green):null,onTap:()=>updateSettings((s)=>s.dark=true))),
    ]));}
class MosquesPage extends StatelessWidget{const MosquesPage({super.key});
  @override Widget build(BuildContext context)=>SimpleScaffold(title:'المساجد القريبة',body:ListView(padding:const EdgeInsets.all(16),children:[
    const Icon(Icons.mosque,size:90,color:green),
    Text('مدينتك الحالية: ${S.city}',textAlign:TextAlign.center,style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
    const Padding(padding:EdgeInsets.all(12),child:Text('ابحث عن أقرب مسجد في خرائط هاتفك، أو غيّر مدينتك من الإعدادات.',textAlign:TextAlign.center,style:TextStyle(height:1.8))),
    ElevatedButton.icon(icon:const Icon(Icons.map),label:const Text('فتح الخرائط: مسجد قريب مني'),
      onPressed:()=>openExternalLink(context,'https://www.google.com/maps/search/${Uri.encodeComponent('مسجد قريب مني ${S.city}')}')),
    const SectionTile(icon:Icons.explore,title:'اتجاه القبلة',page:QiblaPage()),
    const SectionTile(icon:Icons.location_on,title:'تغيير المدينة',page:LocationPage()),
  ]));}

// ---------- fasting / ramadan / fajr / sun times ----------
class FastingPage extends StatelessWidget{const FastingPage({super.key});
  @override Widget build(BuildContext context){final l=prayerList(DateTime.now());
    return SimpleScaffold(title:'الصيام',body:ListView(padding:const EdgeInsets.all(16),children:[
      Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(children:[
        const Icon(Icons.no_food,size:56,color:green),
        Text('الإمساك تقريباً قبل الفجر: ${DateFormat.Hm().format(l[0].$2.subtract(const Duration(minutes:10)))}',style:const TextStyle(fontSize:19,fontWeight:FontWeight.bold)),
        Text('الإفطار عند المغرب: ${DateFormat.Hm().format(l[4].$2)}',style:const TextStyle(fontSize:19,fontWeight:FontWeight.bold)),
        Text(hijriDate(DateTime.now())),
      ]))),
      const SectionTile(icon:Icons.checklist,title:'متتبع الصيام والصلوات',page:TrackerPage()),
      const SectionTile(icon:Icons.volunteer_activism,title:'أدعية الصائم',page:DuasPage()),
      const Card(child:Padding(padding:EdgeInsets.all(16),child:Text('قال ﷺ: «من صام رمضان إيماناً واحتساباً غُفر له ما تقدم من ذنبه» متفق عليه.\nأيام مستحبة: الاثنين والخميس، والأيام البيض 13 و14 و15 من كل شهر هجري.',style:TextStyle(height:1.9,fontSize:17)))),
    ]));}}
class RamadanPage extends StatelessWidget{const RamadanPage({super.key});
  @override Widget build(BuildContext context){final l=prayerList(DateTime.now());
    return SimpleScaffold(title:'رمضان',body:ListView(padding:const EdgeInsets.all(16),children:[
      Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(children:[
        const Icon(Icons.nightlight_round,size:60,color:gold),
        Text(hijriDate(DateTime.now()),style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
        Text('السحور قبل ${DateFormat.Hm().format(l[0].$2)} • الإفطار ${DateFormat.Hm().format(l[4].$2)}'),
        const Text('رمضان شهر القرآن والقيام والصدقة وليلة القدر خير من ألف شهر.',textAlign:TextAlign.center,style:TextStyle(height:1.9)),
      ]))),
      const SectionTile(icon:Icons.auto_stories,title:'ختمة رمضان',page:KhatmaPage()),
      const SectionTile(icon:Icons.checklist,title:'متتبع الصيام',page:TrackerPage()),
      const SectionTile(icon:Icons.volunteer_activism,title:'أدعية رمضان وليلة القدر',page:DuasPage()),
      const Card(child:Padding(padding:EdgeInsets.all(16),child:Text('دعاء ليلة القدر: اللهم إنك عفو تحب العفو فاعف عني.',textAlign:TextAlign.center,style:TextStyle(fontSize:18,height:1.9)))),
    ]));}}
class FajrAlarmPage extends StatefulWidget{const FajrAlarmPage({super.key});@override State<FajrAlarmPage> createState()=>_FajrAlarmPageState();}
class _FajrAlarmPageState extends State<FajrAlarmPage>{int before=30;
  @override void initState(){super.initState();SharedPreferences.getInstance().then((p){if(mounted)setState(()=>before=p.getInt('fajrBefore')??30);});}
  @override Widget build(BuildContext context)=>SimpleScaffold(title:'منبه الفجر',body:ListView(padding:const EdgeInsets.all(16),children:[
    const Icon(Icons.alarm,size:70,color:green),
    const TogglePref(title:'تفعيل منبه الفجر',prefKey:'fajrAlarm',def:false,subtitle:'تنبيه قبل أذان الفجر للقيام والسحور'),
    Text('قبل الفجر بـ $before دقيقة',textAlign:TextAlign.center,style:const TextStyle(fontSize:19,fontWeight:FontWeight.bold)),
    Slider(value:before.toDouble(),min:5,max:90,divisions:17,label:'$before',onChanged:(v)async{
      setState(()=>before=v.round());final p=await SharedPreferences.getInstance();await p.setInt('fajrBefore',before);}),
    const Card(child:Padding(padding:EdgeInsets.all(14),child:Text('تأكد من تفعيل تنبيهات التطبيق وعدم تقييد البطارية حتى يصلك المنبه في وقته.',style:TextStyle(height:1.8)))),
    const SectionTile(icon:Icons.notifications_active,title:'إعدادات التنبيهات',page:NotificationsPage()),
  ]));}
class SunTimesPage extends StatelessWidget{const SunTimesPage({super.key});
  @override Widget build(BuildContext context){final now=DateTime.now();final l=prayerList(now);
    final sunrise=l[1].$2;final duhaStart=sunrise.add(const Duration(minutes:20));
    final duhaEnd=l[2].$2.subtract(const Duration(minutes:10));
    final tomorrowFajr=prayerList(now.add(const Duration(days:1))).first.$2;
    final night=tomorrowFajr.difference(l[5].$2);
    final qiyam=tomorrowFajr.subtract(Duration(minutes:night.inMinutes~/3));
    Widget row(String t,DateTime d,String note)=>Card(child:ListTile(leading:const Icon(Icons.wb_twilight,color:green),
      title:Text(t,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text(note),
      trailing:Text(DateFormat.Hm().format(d),style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold))));
    return SimpleScaffold(title:'الشروق والضحى وقيام الليل',body:ListView(padding:const EdgeInsets.all(16),children:[
      row('الشروق',sunrise,'نهاية وقت صلاة الفجر'),
      row('بداية الضحى',duhaStart,'بعد الشروق بربع ساعة تقريباً'),
      row('نهاية الضحى',duhaEnd,'قبل الظهر بقليل'),
      row('قيام الليل - الثلث الأخير',qiyam,'أفضل وقت للدعاء والاستغفار'),
      row('فجر الغد',tomorrowFajr,''),
    ]));}
}
// ---------- settings sections ----------
class SettingsSections extends StatelessWidget{const SettingsSections({super.key});
  @override Widget build(BuildContext context)=>Column(children:[
    const SectionTile(icon:Icons.language,title:'اللغة',page:LanguagePage(),subtitle:'العربية / English / Deutsch'),
    const SectionTile(icon:Icons.location_on,title:'المكان وطريقة حساب الصلاة',page:LocationPage(),subtitle:'المدينة، طريقة الحساب، المذهب، التوقيت'),
    const SectionTile(icon:Icons.palette,title:'سمات البرنامج والخلفيات',page:WallpapersPage()),
    const SectionTile(icon:Icons.mosque,title:'الأذان',page:AdhanSettingsPage(),subtitle:'تنبيه كل صلاة، الصوت، إيقاف بقلب الهاتف'),
    const SectionTile(icon:Icons.favorite,title:'يوم الجمعة والصلاة على النبي ﷺ',page:FridayPage()),
    const SectionTile(icon:Icons.widgets,title:'الويدجت والإشعارات المستمرة',page:NotificationsPage()),
    const SectionTile(icon:Icons.checklist,title:'متتبع الصلوات والصيام',page:TrackerPage()),
    const SectionTile(icon:Icons.wb_twilight,title:'الشروق والضحى وقيام الليل',page:SunTimesPage()),
    const SectionTile(icon:Icons.wb_sunny,title:'إعدادات الأذكار',page:AdhkarSettingsPage()),
    const SectionTile(icon:Icons.help,title:'شرح ومساعدة',page:HelpPage()),
    const SectionTile(icon:Icons.info,title:'عن البرنامج',page:AboutPage()),
    const SectionTile(icon:Icons.warning_amber,title:'هل لا يعمل تطبيق الأذان؟',page:TroubleshootPage()),
  ]);}
class LanguagePage extends StatelessWidget{const LanguagePage({super.key});
  @override Widget build(BuildContext context)=>SimpleScaffold(title:'اللغة',body:ListView(children:[
    for(final e in [('ar','العربية'),('en','English'),('de','Deutsch')])
      ListTile(title:Text(e.$2),trailing:S.language==e.$1?const Icon(Icons.check_circle,color:gold):null,
        onTap:()=>updateSettings((s)=>s.language=e.$1)),
  ]));}
class IqamaMinutesTile extends StatefulWidget{const IqamaMinutesTile({super.key});@override State<IqamaMinutesTile> createState()=>_IqamaMinutesTileState();}
class _IqamaMinutesTileState extends State<IqamaMinutesTile>{int mins=15;
  @override void initState(){super.initState();SharedPreferences.getInstance().then((p){if(mounted)setState(()=>mins=p.getInt('iqamaMinutes')??15);});}
  @override Widget build(BuildContext context)=>ListTile(title:const Text('الإقامة بعد الأذان'),subtitle:Text('$mins دقيقة'),
    trailing:DropdownButton<int>(value:mins,items:const [10,15,20,25,30].map((e)=>DropdownMenuItem(value:e,child:Text('$e دقيقة'))).toList(),
      onChanged:(v)async{if(v!=null){setState(()=>mins=v);final p=await SharedPreferences.getInstance();await p.setInt('iqamaMinutes',v);await schedulePrayerNotifications();}}));}
class AdhanSettingsPage extends StatefulWidget{const AdhanSettingsPage({super.key});@override State<AdhanSettingsPage> createState()=>_AdhanSettingsPageState();}
class _AdhanSettingsPageState extends State<AdhanSettingsPage>{double vol=0.8;String voice='qatami';String mode='full';String? playing;
  @override void initState(){super.initState();SharedPreferences.getInstance().then((p){if(mounted)setState((){vol=p.getDouble('adhanVolume')??0.8;voice=p.getString('adhanVoice')??'qatami';mode=p.getString('adhanMode')??'full';});});}
  Future<void> _save() async {final p=await SharedPreferences.getInstance();await p.setString('adhanVoice',voice);await p.setString('adhanMode',mode);await schedulePrayerNotifications();}
  Future<void> _preview(String id,String url) async {
    try{
      if(playing==id){await player.stop();if(mounted)setState(()=>playing=null);return;}
      await player.stop();await player.setUrl(url);await player.setVolume(vol);
      if(mode=='takbirat'){await player.setClip(start:Duration.zero,end:const Duration(seconds:28));}
      await player.play();if(mounted)setState(()=>playing=id);
    }catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذرت المعاينة، تأكد من الإنترنت. صوت الأذان نفسه يعمل مع الإشعار دون إنترنت.')));}
  }
  @override Widget build(BuildContext context)=>SimpleScaffold(title:'إعدادات الأذان',body:ListView(padding:const EdgeInsets.all(14),children:[
    const Text('صوت الأذان',style:TextStyle(fontSize:19,fontWeight:FontWeight.bold,color:green)),
    for(final v in adhanVoices)
      Card(child:RadioListTile<String>(value:v.$1,groupValue:voice,title:Text(v.$2),
        subtitle:const Text('اضغط السماعة للمعاينة'),
        secondary:IconButton(icon:Icon(playing==v.$1?Icons.stop_circle:Icons.play_circle,color:green,size:34),onPressed:()=>_preview(v.$1,v.$3)),
        onChanged:(x)async{if(x!=null){setState(()=>voice=x);await _save();}})),
    const Divider(),
    const Text('نوع التنبيه',style:TextStyle(fontSize:19,fontWeight:FontWeight.bold,color:green)),
    Card(child:RadioListTile<String>(value:'full',groupValue:mode,title:const Text('أذان كامل'),onChanged:(x)async{if(x!=null){setState(()=>mode=x);await _save();}})),
    Card(child:RadioListTile<String>(value:'takbirat',groupValue:mode,title:const Text('تكبيرات فقط'),subtitle:const Text('الله أكبر في بداية الأذان فقط'),onChanged:(x)async{if(x!=null){setState(()=>mode=x);await _save();}})),
    const Divider(),
    const Text('تنبيه كل صلاة',style:TextStyle(fontSize:19,fontWeight:FontWeight.bold,color:green)),
    for(final n in ['الفجر','الظهر','العصر','المغرب','العشاء'])
      TogglePref(title:'تنبيه صلاة $n',prefKey:'alert_$n'),
    const Divider(),
    Text('مستوى صوت المعاينة: ${(vol*100).round()}%'),
    Slider(value:vol,min:0,max:1,divisions:10,onChanged:(v)async{setState(()=>vol=v);player.setVolume(v);
      final p=await SharedPreferences.getInstance();await p.setDouble('adhanVolume',v);}),
    const TogglePref(title:'الاهتزاز مع الأذان',prefKey:'adhanVibrate'),
    const TogglePref(title:'تنبيه قبل الصلاة بعشر دقائق',prefKey:'prePrayerNotif',subtitle:'الصلاة بعد ١٠ دقائق مع اسم الصلاة ووقتها'),
    const TogglePref(title:'منبثق الإقامة بالشعار',prefKey:'iqamaPopup',subtitle:'يظهر ملء الشاشة عند وقت الإقامة'),
    const IqamaMinutesTile(),
    const Divider(),
    const Text('تجربة الأذان خارج التطبيق',style:TextStyle(fontSize:19,fontWeight:FontWeight.bold,color:green)),
    const Padding(padding:EdgeInsets.symmetric(vertical:8),child:Text('اضغط الزر ثم أغلق التطبيق واقفل الشاشة، وسيؤذن بعد دقيقة واحدة. فعّل المنبهات الدقيقة وأوقف تقييد البطارية حتى لا يؤخر الهاتف الأذان.',style:TextStyle(height:1.8))),
    ElevatedButton.icon(icon:const Icon(Icons.alarm),label:const Text('تجربة الأذان بعد دقيقة'),onPressed:() async {
      final prefs=await SharedPreferences.getInstance();
      final v=prefs.getString('adhanVoice')??'qatami'; final md=prefs.getString('adhanMode')??'full';
      final sound=md=='takbirat'?'takbirat_$v':'adhan_$v';
      final when=DateTime.now().add(const Duration(minutes:1));
      try{await schedulePrayerNotifications();}catch(_){}
      bool ok=false; try{ok=await const MethodChannel('noor.alquran/links').invokeMethod<bool>('scheduleAdhan',{'json':jsonEncode([{'id':9999,'time':when.millisecondsSinceEpoch,'title':'تجربة الأذان','sound':sound}]),'append':true})??false;}catch(_){}
      if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(ok?'تمت الجدولة، أغلق التطبيق واقفل الشاشة وانتظر دقيقة':'تعذرت الجدولة، فعّل الأذونات بالأسفل')));
    }),
    ElevatedButton.icon(icon:const Icon(Icons.fullscreen),label:const Text('تفعيل ظهور الأذان ملء الشاشة (مهم)'),onPressed:() async {try{await const MethodChannel('noor.alquran/links').invokeMethod('openSettings',{'type':'fullScreen'});}catch(_){}}),
    const Padding(padding:EdgeInsets.symmetric(vertical:6),child:Text('فعّل بالترتيب: ١) ظهور ملء الشاشة ٢) الإشعارات ٣) المنبهات الدقيقة ٤) إيقاف تقييد البطارية، ثم جرّب بعد دقيقة واقفل الهاتف.',style:TextStyle(height:1.8,fontWeight:FontWeight.bold))),
    OutlinedButton.icon(icon:const Icon(Icons.alarm_on),label:const Text('تفعيل المنبهات الدقيقة'),onPressed:() async {try{await const MethodChannel('noor.alquran/links').invokeMethod('openSettings',{'type':'exact'});}catch(_){}}),
    OutlinedButton.icon(icon:const Icon(Icons.battery_saver),label:const Text('إيقاف تقييد البطارية عن التطبيق'),onPressed:() async {try{await const MethodChannel('noor.alquran/links').invokeMethod('openSettings',{'type':'battery'});}catch(_){}}),
    OutlinedButton.icon(icon:const Icon(Icons.notifications),label:const Text('إعدادات إشعارات التطبيق'),onPressed:() async {try{await const MethodChannel('noor.alquran/links').invokeMethod('openSettings',{'type':'notifications'});}catch(_){}}),
    const SectionTile(icon:Icons.alarm,title:'منبه الفجر',page:FajrAlarmPage()),
    const SectionTile(icon:Icons.warning_amber,title:'الأذان لا يعمل؟ الحلول',page:TroubleshootPage()),
  ]));}
class DhikrIntervalTile extends StatefulWidget{const DhikrIntervalTile({super.key});@override State<DhikrIntervalTile> createState()=>_DhikrIntervalTileState();}
class _DhikrIntervalTileState extends State<DhikrIntervalTile>{int every=3;
  @override void initState(){super.initState();SharedPreferences.getInstance().then((p){if(mounted)setState(()=>every=p.getInt('dhikrEveryHours')??3);});}
  @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.symmetric(horizontal:16,vertical:4),
    child:DropdownButtonFormField<int>(value:every,decoration:const InputDecoration(labelText:'تذكير الذكر كل',border:OutlineInputBorder()),
      items:const [DropdownMenuItem(value:1,child:Text('ساعة')),DropdownMenuItem(value:2,child:Text('ساعتين')),DropdownMenuItem(value:3,child:Text('3 ساعات')),DropdownMenuItem(value:6,child:Text('6 ساعات'))],
      onChanged:(v)async{if(v!=null){setState(()=>every=v);final p=await SharedPreferences.getInstance();await p.setInt('dhikrEveryHours',v);await schedulePrayerNotifications();}}));}
class NotificationsPage extends StatelessWidget{const NotificationsPage({super.key});
  @override Widget build(BuildContext context)=>SimpleScaffold(title:'الويدجت والإشعارات',body:ListView(padding:const EdgeInsets.all(14),children:[
    ElevatedButton.icon(icon:const Icon(Icons.notifications_active),label:const Text('إرسال إشعار تجريبي الآن'),onPressed:()async{
      await requestNotificationPermission();
      try{await const MethodChannel('noor.alquran/links').invokeMethod('testNotification');}catch(_){}
      await schedulePrayerNotifications();
    }),
    const TogglePref(title:'إشعار مستمر بموعد الصلاة القادمة',prefKey:'persistentNotif',def:false,subtitle:'يبقى ظاهراً في شريط الإشعارات'),
    const TogglePref(title:'تنبيهات الصلاة',prefKey:'prayerNotifMain'),
    const TogglePref(title:'إشعار تذكير الذكر',prefKey:'dhikrReminder',subtitle:'ذكر يصلك خلال اليوم من 8 صباحاً إلى 9 مساءً'),
    const DhikrIntervalTile(),
    const TogglePref(title:'تذكير أذكار الصباح والمساء',prefKey:'adhkarReminder',def:false),
    const TogglePref(title:'تذكير يوم الجمعة والصلاة على النبي ﷺ',prefKey:'fridayReminder'),
    Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(children:[
      const Icon(Icons.widgets,size:50,color:green),
      const Text('ويدجت الشاشة الرئيسية',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
      Text('الصلاة القادمة: ${nextPrayer(DateTime.now()).$1} ${DateFormat.Hm().format(nextPrayer(DateTime.now()).$2)}'),
      const Text('الويدجت جاهز: اضغط مطولاً على الشاشة الرئيسية ← الويدجتات ← نور القرآن ← «الصلاة القادمة»، وسيعرض الصلاة القادمة ووقتها والعد التنازلي.',textAlign:TextAlign.center,style:TextStyle(height:1.8)),
    ]))),
  ]));}
class FridayPage extends StatefulWidget{const FridayPage({super.key});@override State<FridayPage> createState()=>_FridayPageState();}
class _FridayPageState extends State<FridayPage>{int count=0;
  @override Widget build(BuildContext context)=>SimpleScaffold(title:'يوم الجمعة والصلاة على النبي ﷺ',
    body:ListView(padding:const EdgeInsets.all(16),children:[
      const TogglePref(title:'تذكير يوم الجمعة',prefKey:'fridayReminder',subtitle:'قراءة سورة الكهف والصلاة على النبي ﷺ'),
      Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(children:[
        const Text('اللهم صل وسلم وبارك على نبينا محمد',textAlign:TextAlign.center,style:TextStyle(fontSize:22,fontWeight:FontWeight.bold,height:1.9)),
        Text('$count',style:const TextStyle(fontSize:44,fontWeight:FontWeight.bold,color:green)),
        ElevatedButton(onPressed:()=>setState(()=>count++),child:const Text('صلِّ على النبي ﷺ')),
        TextButton(onPressed:()=>setState(()=>count=0),child:const Text('تصفير')),
      ]))),
      ElevatedButton.icon(icon:const Icon(Icons.menu_book),label:const Text('قراءة سورة الكهف'),
        onPressed:()=>nav(context,const ReaderPage(surah:18))),
    ]));}
class AdhkarSettingsPage extends StatelessWidget{const AdhkarSettingsPage({super.key});
  @override Widget build(BuildContext context)=>SimpleScaffold(title:'إعدادات الأذكار',body:ListView(padding:const EdgeInsets.all(14),children:[
    const TogglePref(title:'تذكير أذكار الصباح',prefKey:'adhkarMorning',def:false),
    const TogglePref(title:'تذكير أذكار المساء',prefKey:'adhkarEvening',def:false),
    const TogglePref(title:'اهتزاز عند إتمام الذكر',prefKey:'adhkarVibrate'),
    const SectionTile(icon:Icons.wb_sunny,title:'فتح الأذكار',page:AdhkarExtraPage()),
  ]));}
class HelpPage extends StatelessWidget{const HelpPage({super.key});
  @override Widget build(BuildContext context)=>SimpleScaffold(title:'شرح ومساعدة',body:ListView(padding:const EdgeInsets.all(14),children:[
    for(final e in [
      ('الشاشة الرئيسية','الموقع بالأعلى، ساعة حية، عد تنازلي دائري، جدول الأذان والإقامة، آية وذكر اليوم، وأدوات سريعة.'),
      ('القرآن الكريم','افتح المصحف أو استمع للتلاوة، ابحث في الآيات، ضع علامات، وتابع من آخر موضع. وضع آية آية يعرض كل آية ببطاقة مع مشاركة وتلاوة.'),
      ('الختمة','حدد عدد الأجزاء المنجزة وخطة الأيام، وأهدِ ثوابها لمن تحب.'),
      ('المتتبع','سجل صلواتك وصيامك كل يوم بنعم/لا.'),
      ('الإعدادات','اللغة، المدينة وطريقة الحساب، الخلفيات، الأذان، التنبيهات، وكل ذلك مجاناً دون حساب.'),
    ])Card(child:ExpansionTile(title:Text(e.$1,style:const TextStyle(fontWeight:FontWeight.bold)),
        children:[Padding(padding:const EdgeInsets.all(16),child:Text(e.$2,style:const TextStyle(height:1.9,fontSize:16)))])),
  ]));}
class AboutPage extends StatelessWidget{const AboutPage({super.key});
  @override Widget build(BuildContext context)=>SimpleScaffold(title:'عن البرنامج',body:ListView(padding:const EdgeInsets.all(16),children:[
    const Icon(Icons.mosque,size:90,color:gold),
    const Text('نور القرآن | Noor Al-Quran',textAlign:TextAlign.center,style:TextStyle(fontSize:24,fontWeight:FontWeight.bold)),
    const Text('تطبيق إسلامي مجاني لوجه الله، دون إعلانات ودون اشتراكات ودون تسجيل دخول.\n\nصدقة جارية عن روح المرحوم خميس عاشور الجنابي، نسأل الله أن يجعل هذا العمل في ميزان حسناته وأن يغفر له ويرحمه ويسكنه فسيح جناته.',
      textAlign:TextAlign.center,style:TextStyle(fontSize:17,height:1.9)),
    const SectionTile(icon:Icons.support_agent,title:'التواصل والدعم',page:ContactPage()),
    const SectionTile(icon:Icons.share,title:'شارك التطبيق',page:CardsPage()),
  ]));}
class TroubleshootPage extends StatelessWidget{const TroubleshootPage({super.key});
  @override Widget build(BuildContext context)=>SimpleScaffold(title:'هل لا يعمل تطبيق الأذان؟',
    body:ListView(padding:const EdgeInsets.all(16),children:[
      for(final e in ['تأكد من تفعيل تنبيهات التطبيق من إعدادات الهاتف.','أوقف تقييد البطارية عن التطبيق حتى لا يؤخر النظام التنبيه.','تأكد أن المدينة وطريقة الحساب والمذهب صحيحة من إعدادات المكان.','تأكد من تفعيل تنبيه كل صلاة من إعدادات الأذان.','أعد تشغيل الهاتف بعد تحديث التطبيق.','إذا تغير موقعك، حدّد الموقع تلقائياً من صفحة الصلاة.'])
        Card(child:ListTile(leading:const Icon(Icons.check_circle,color:green),title:Text(e,style:const TextStyle(height:1.7)))),
      const SectionTile(icon:Icons.mosque,title:'إعدادات الأذان',page:AdhanSettingsPage()),
      const SectionTile(icon:Icons.location_on,title:'إعدادات المكان والحساب',page:LocationPage()),
    ]));}

// ---------- location dataset (offline) ----------
// (countryAr, countryEn, cityAr, cityEn, lat, lng, timezone)
const locationData=<(String,String,String,String,double,double,String)>[
 // Germany: 16 state capitals + major cities
 ('ألمانيا','Germany','برلين','Berlin',52.52,13.405,'Europe/Berlin'),
 ('ألمانيا','Germany','هامبورغ','Hamburg',53.5511,9.9937,'Europe/Berlin'),
 ('ألمانيا','Germany','ميونخ - بافاريا','Munich Bavaria',48.1372,11.5756,'Europe/Berlin'),
 ('ألمانيا','Germany','شتوتغارت - بادن فورتمبيرغ','Stuttgart Baden-Wuerttemberg',48.7758,9.1829,'Europe/Berlin'),
 ('ألمانيا','Germany','دوسلدورف - شمال الراين','Duesseldorf North Rhine-Westphalia',51.2277,6.7735,'Europe/Berlin'),
 ('ألمانيا','Germany','فيسبادن - هيسن','Wiesbaden Hesse',50.0782,8.2398,'Europe/Berlin'),
 ('ألمانيا','Germany','ماينتس - راينلاند بفالز','Mainz Rhineland-Palatinate',49.9929,8.2473,'Europe/Berlin'),
 ('ألمانيا','Germany','ساربروكن - سارلاند','Saarbruecken Saarland',49.2402,6.9969,'Europe/Berlin'),
 ('ألمانيا','Germany','هانوفر - ساكسونيا السفلى','Hannover Lower Saxony',52.3759,9.732,'Europe/Berlin'),
 ('ألمانيا','Germany','كيل - شليسفيغ هولشتاين','Kiel Schleswig-Holstein',54.3233,10.1228,'Europe/Berlin'),
 ('ألمانيا','Germany','شفيرين - مكلنبورغ','Schwerin Mecklenburg-Vorpommern',53.6355,11.4012,'Europe/Berlin'),
 ('ألمانيا','Germany','بوتسدام - براندنبورغ','Potsdam Brandenburg',52.4009,13.0591,'Europe/Berlin'),
 ('ألمانيا','Germany','دريسدن - ساكسونيا','Dresden Saxony',51.0504,13.7373,'Europe/Berlin'),
 ('ألمانيا','Germany','ماغديبورغ - ساكسونيا أنهالت','Magdeburg Saxony-Anhalt',52.1205,11.6276,'Europe/Berlin'),
 ('ألمانيا','Germany','إرفورت - تورينغن','Erfurt Thuringia',50.9848,11.0299,'Europe/Berlin'),
 ('ألمانيا','Germany','بريمن','Bremen',53.0793,8.8017,'Europe/Berlin'),
 ('ألمانيا','Germany','كولونيا','Cologne Koeln',50.9375,6.9603,'Europe/Berlin'),
 ('ألمانيا','Germany','فرانكفورت','Frankfurt',50.1109,8.6821,'Europe/Berlin'),
 ('ألمانيا','Germany','إيسن','Essen',51.4556,7.0116,'Europe/Berlin'),
 ('ألمانيا','Germany','لايبزيغ','Leipzig',51.3397,12.3731,'Europe/Berlin'),
 ('ألمانيا','Germany','دورتموند','Dortmund',51.5136,7.4653,'Europe/Berlin'),
 ('ألمانيا','Germany','نورنبيرغ','Nuremberg Nuernberg',49.4521,11.0767,'Europe/Berlin'),
 ('ألمانيا','Germany','دويسبورغ','Duisburg',51.4344,6.7623,'Europe/Berlin'),
 ('ألمانيا','Germany','بوخوم','Bochum',51.4818,7.2162,'Europe/Berlin'),
 ('ألمانيا','Germany','فوبرتال','Wuppertal',51.2562,7.1508,'Europe/Berlin'),
 ('ألمانيا','Germany','بيليفيلد','Bielefeld',52.0302,8.5325,'Europe/Berlin'),
 ('ألمانيا','Germany','بون','Bonn',50.7374,7.0982,'Europe/Berlin'),
 ('ألمانيا','Germany','مونستر','Muenster',51.9607,7.6261,'Europe/Berlin'),
 ('ألمانيا','Germany','كارلسروه','Karlsruhe',49.0069,8.4037,'Europe/Berlin'),
 ('ألمانيا','Germany','مانهايم','Mannheim',49.4875,8.466,'Europe/Berlin'),
 ('ألمانيا','Germany','أوغسبورغ','Augsburg',48.3705,10.8978,'Europe/Berlin'),
 ('ألمانيا','Germany','غلسنكيرشن','Gelsenkirchen',51.5177,7.0857,'Europe/Berlin'),
 ('ألمانيا','Germany','فرايبورغ','Freiburg',47.999,7.8421,'Europe/Berlin'),
 ('ألمانيا','Germany','لوبيك','Luebeck',53.8655,10.6866,'Europe/Berlin'),
 ('ألمانيا','Germany','آخن','Aachen',50.7753,6.0839,'Europe/Berlin'),
 ('ألمانيا','Germany','ريغنسبورغ','Regensburg',49.0195,12.0974,'Europe/Berlin'),
 ('ألمانيا','Germany','كاسل','Kassel',51.3127,9.4797,'Europe/Berlin'),
 ('ألمانيا','Germany','روستوك','Rostock',54.0924,12.0991,'Europe/Berlin'),
 // Iraq provinces
 ('العراق','Iraq','بغداد','Baghdad',33.3152,44.3661,'Asia/Baghdad'),
 ('العراق','Iraq','البصرة','Basra',30.5085,47.7804,'Asia/Baghdad'),
 ('العراق','Iraq','الموصل - نينوى','Mosul Nineveh',36.34,43.13,'Asia/Baghdad'),
 ('العراق','Iraq','أربيل','Erbil',36.1901,44.0094,'Asia/Baghdad'),
 ('العراق','Iraq','السليمانية','Sulaymaniyah',35.5613,45.4309,'Asia/Baghdad'),
 ('العراق','Iraq','كركوك','Kirkuk',35.4681,44.3922,'Asia/Baghdad'),
 ('العراق','Iraq','النجف','Najaf',31.99,44.33,'Asia/Baghdad'),
 ('العراق','Iraq','كربلاء','Karbala',32.616,44.0249,'Asia/Baghdad'),
 ('العراق','Iraq','الحلة - بابل','Hillah Babylon',32.4637,44.4209,'Asia/Baghdad'),
 ('العراق','Iraq','الناصرية - ذي قار','Nasiriyah Dhi Qar',31.0525,46.257,'Asia/Baghdad'),
 ('العراق','Iraq','العمارة - ميسان','Amarah Maysan',31.8356,47.1444,'Asia/Baghdad'),
 ('العراق','Iraq','الكوت - واسط','Kut Wasit',32.5128,45.8183,'Asia/Baghdad'),
 ('العراق','Iraq','الديوانية - القادسية','Diwaniyah Qadisiyah',31.9892,44.925,'Asia/Baghdad'),
 ('العراق','Iraq','السماوة - المثنى','Samawah Muthanna',31.318,45.281,'Asia/Baghdad'),
 ('العراق','Iraq','الرمادي - الأنبار','Ramadi Anbar',33.4206,43.3079,'Asia/Baghdad'),
 ('العراق','Iraq','الفلوجة','Fallujah',33.3506,43.7839,'Asia/Baghdad'),
 ('العراق','Iraq','تكريت - صلاح الدين','Tikrit Saladin',34.6075,43.678,'Asia/Baghdad'),
 ('العراق','Iraq','بعقوبة - ديالى','Baqubah Diyala',33.745,44.6439,'Asia/Baghdad'),
 ('العراق','Iraq','دهوك','Duhok',36.8671,42.9885,'Asia/Baghdad'),
 ('العراق','Iraq','زاخو','Zakho',37.1443,42.6816,'Asia/Baghdad'),
 // Arab countries major cities
 ('السعودية','Saudi Arabia','مكة المكرمة','Makkah',21.4225,39.8262,'Asia/Riyadh'),
 ('السعودية','Saudi Arabia','المدينة المنورة','Madinah',24.4672,39.6111,'Asia/Riyadh'),
 ('السعودية','Saudi Arabia','الرياض','Riyadh',24.7136,46.6753,'Asia/Riyadh'),
 ('السعودية','Saudi Arabia','جدة','Jeddah',21.5433,39.1728,'Asia/Riyadh'),
 ('السعودية','Saudi Arabia','الدمام','Dammam',26.4207,50.0888,'Asia/Riyadh'),
 ('مصر','Egypt','القاهرة','Cairo',30.0444,31.2357,'Africa/Cairo'),
 ('مصر','Egypt','الإسكندرية','Alexandria',31.2001,29.9187,'Africa/Cairo'),
 ('مصر','Egypt','الجيزة','Giza',30.0131,31.2089,'Africa/Cairo'),
 ('الأردن','Jordan','عمان','Amman',31.9454,35.9284,'Asia/Amman'),
 ('سوريا','Syria','دمشق','Damascus',33.5138,36.2765,'Asia/Damascus'),
 ('سوريا','Syria','حلب','Aleppo',36.2021,37.1343,'Asia/Damascus'),
 ('لبنان','Lebanon','بيروت','Beirut',33.8938,35.5016,'Asia/Beirut'),
 ('فلسطين','Palestine','القدس','Jerusalem',31.7683,35.2137,'Asia/Jerusalem'),
 ('فلسطين','Palestine','غزة','Gaza',31.5017,34.4668,'Asia/Gaza'),
 ('الكويت','Kuwait','مدينة الكويت','Kuwait City',29.3759,47.9774,'Asia/Kuwait'),
 ('قطر','Qatar','الدوحة','Doha',25.2854,51.531,'Asia/Qatar'),
 ('الإمارات','UAE','دبي','Dubai',25.2048,55.2708,'Asia/Dubai'),
 ('الإمارات','UAE','أبوظبي','Abu Dhabi',24.4539,54.3773,'Asia/Dubai'),
 ('عمان','Oman','مسقط','Muscat',23.588,58.3829,'Asia/Muscat'),
 ('البحرين','Bahrain','المنامة','Manama',26.2285,50.586,'Asia/Bahrain'),
 ('اليمن','Yemen','صنعاء','Sanaa',15.3694,44.191,'Asia/Aden'),
 ('ليبيا','Libya','طرابلس','Tripoli',32.8966,13.13,'Africa/Tripoli'),
 ('تونس','Tunisia','تونس','Tunis',36.8065,10.1815,'Africa/Tunis'),
 ('الجزائر','Algeria','الجزائر العاصمة','Algiers',36.7538,3.0588,'Africa/Algiers'),
 ('المغرب','Morocco','الرباط','Rabat',33.9716,-6.8498,'Africa/Casablanca'),
 ('المغرب','Morocco','الدار البيضاء','Casablanca',33.5731,-7.5898,'Africa/Casablanca'),
 ('السودان','Sudan','الخرطوم','Khartoum',15.5007,32.5599,'Africa/Khartoum'),
 // Europe / world
 ('النمسا','Austria','فيينا','Vienna',48.2082,16.3738,'Europe/Vienna'),
 ('سويسرا','Switzerland','زيورخ','Zurich',47.3769,8.5417,'Europe/Zurich'),
 ('هولندا','Netherlands','أمستردام','Amsterdam',52.3676,4.9041,'Europe/Amsterdam'),
 ('بلجيكا','Belgium','بروكسل','Brussels',50.8503,4.3517,'Europe/Brussels'),
 ('فرنسا','France','باريس','Paris',48.8566,2.3522,'Europe/Paris'),
 ('بريطانيا','United Kingdom','لندن','London',51.5074,-0.1278,'Europe/London'),
 ('السويد','Sweden','ستوكهولم','Stockholm',59.3293,18.0686,'Europe/Stockholm'),
 ('النرويج','Norway','أوسلو','Oslo',59.9139,10.7522,'Europe/Oslo'),
 ('الدنمارك','Denmark','كوبنهاغن','Copenhagen',55.6761,12.5683,'Europe/Copenhagen'),
 ('إسبانيا','Spain','مدريد','Madrid',40.4168,-3.7038,'Europe/Madrid'),
 ('إيطاليا','Italy','روما','Rome',41.9028,12.4964,'Europe/Rome'),
 ('تركيا','Turkey','إسطنبول','Istanbul',41.0082,28.9784,'Europe/Istanbul'),
 ('تركيا','Turkey','أنقرة','Ankara',39.9334,32.8597,'Europe/Istanbul'),
 ('أمريكا','USA','نيويورك','New York',40.7128,-74.006,'America/New_York'),
 ('أمريكا','USA','شيكاغو','Chicago',41.8781,-87.6298,'America/Chicago'),
 ('أمريكا','USA','لوس أنجلوس','Los Angeles',34.0522,-118.2437,'America/Los_Angeles'),
 ('كندا','Canada','تورونتو','Toronto',43.6532,-79.3832,'America/Toronto'),
 ('أستراليا','Australia','سيدني','Sydney',-33.8688,151.2093,'Australia/Sydney'),
 ('ماليزيا','Malaysia','كوالالمبور','Kuala Lumpur',3.139,101.6869,'Asia/Kuala_Lumpur'),
 ('إندونيسيا','Indonesia','جاكرتا','Jakarta',-6.2088,106.8456,'Asia/Jakarta'),
 ('باكستان','Pakistan','كراتشي','Karachi',24.8608,67.0011,'Asia/Karachi'),
 ('الهند','India','نيودلهي','New Delhi',28.6139,77.209,'Asia/Kolkata'),
];
class LocationPage extends StatefulWidget{const LocationPage({super.key});@override State<LocationPage> createState()=>_LocationPageState();}
class _LocationPageState extends State<LocationPage>{String query='';String? country;
  @override Widget build(BuildContext context){
    final countries=<String>{for(final e in locationData)e.$1}.toList();
    final q=query.trim().toLowerCase();
    final results=locationData.where((e)=>(country==null||e.$1==country)&&
      (q.isEmpty||e.$1.contains(query)||e.$3.contains(query)||e.$2.toLowerCase().contains(q)||e.$4.toLowerCase().contains(q))).toList();
    return SimpleScaffold(title:'المكان وطريقة حساب الصلاة',body:ListView(padding:const EdgeInsets.all(14),children:[
      Card(child:Padding(padding:const EdgeInsets.all(14),child:Text(
        'المكان الحالي: ${S.city}\nالإحداثيات: ${S.lat.toStringAsFixed(4)} ، ${S.lng.toStringAsFixed(4)}\nالنطاق الزمني للهاتف يطبق تلقائياً مع التوقيت الصيفي.',
        style:const TextStyle(height:1.8,fontSize:16)))),
      ElevatedButton.icon(icon:const Icon(Icons.my_location),label:const Text('تحديد الموقع تلقائياً'),
        onPressed:()async{final err=await detectLocation();
          if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(err??'تم تحديد موقعك: ${S.city}')));setState((){});}),
      const SizedBox(height:12),
      TextField(decoration:const InputDecoration(hintText:'ابحث بالعربية أو الإنجليزية: دوسلدورف / Berlin / بغداد',
        prefixIcon:Icon(Icons.search),border:OutlineInputBorder()),
        onChanged:(v)=>setState(()=>query=v)),
      const SizedBox(height:10),
      Wrap(spacing:6,children:[ChoiceChip(label:const Text('كل الدول'),selected:country==null,
          onSelected:(_)=>setState(()=>country=null)),
        ...countries.map((c)=>ChoiceChip(label:Text(c),selected:country==c,
          onSelected:(_)=>setState(()=>country=c)))]),
      const SizedBox(height:10),
      const TogglePref(title:'التوقيت الصيفي تلقائياً',prefKey:'dstAuto',subtitle:'يتبع توقيت الهاتف والمنطقة'),
      DropdownButtonFormField<String>(value:S.method,decoration:const InputDecoration(labelText:'طريقة الحساب',border:OutlineInputBorder()),
        items:const [('muslim_world_league','رابطة العالم الإسلامي'),('egyptian','الهيئة المصرية'),('karachi','كراتشي'),('umm_al_qura','أم القرى - السعودية'),('dubai','دبي - الإمارات'),('qatar','قطر'),('kuwait','الكويت'),('turkey','تركيا'),('tehran','طهران'),('north_america','أمريكا الشمالية')]
          .map((e)=>DropdownMenuItem(value:e.$1,child:Text(e.$2))).toList(),
        onChanged:(v)async{if(v!=null){updateSettings((s)=>s.method=v);await schedulePrayerNotifications();setState((){});}}),
      const SizedBox(height:10),
      DropdownButtonFormField<String>(value:S.madhab,decoration:const InputDecoration(labelText:'المذهب - حساب العصر',border:OutlineInputBorder()),
        items:const [DropdownMenuItem(value:'shafi',child:Text('الشافعي - المالكي - الحنبلي')),DropdownMenuItem(value:'hanafi',child:Text('الحنفي'))],
        onChanged:(v)async{if(v!=null){updateSettings((s)=>s.madhab=v);await schedulePrayerNotifications();setState((){});}}),
      const SizedBox(height:10),
            const Divider(),
      Text('المدن (${results.length})',style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold,color:green)),
      ...results.map((e)=>Card(child:ListTile(
        leading:const Icon(Icons.location_city,color:green),
        title:Text('${e.$3} - ${e.$1}'),
        subtitle:Text('${e.$4}, ${e.$2} • ${e.$7}'),
        trailing:S.city==e.$3?const Icon(Icons.check_circle,color:gold):null,
        onTap:()async{updateSettings((s){s.city=e.$3;s.lat=e.$5;s.lng=e.$6;});
          await schedulePrayerNotifications();setState((){});
          if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('تم اختيار ${e.$3}')));}))),
    ]));}}

// ---------- Complete tafsir (offline bundled) ----------
class TafsirData{
  static final Map<String,Map<String,Map<String,String>>> _cache={};
  static Future<Map<String,Map<String,String>>> load(String edition) async {
    if(_cache.containsKey(edition))return _cache[edition]!;
    final b64=await rootBundle.loadString('assets/tafsir/$edition.b64');
    final decoded=utf8.decode(GZipCodec().decode(base64Decode(b64.trim())));
    final raw=jsonDecode(decoded) as Map<String,dynamic>;
    final out=<String,Map<String,String>>{};
    raw.forEach((s,v){out[s]=(v as Map<String,dynamic>).map((k,val)=>MapEntry(k,val.toString()));});
    _cache[edition]=out;return out;
  }
  static Future<String> text(String edition,int surah,int verse) async {
    final all=await load(edition);final m=all['$surah']??{};
    if(m.containsKey('$verse'))return m['$verse']!;
    // Jalalayn sometimes comments on a group of ayahs under the first ayah.
    for(var v=verse-1;v>=1;v--){if(m.containsKey('$v'))return '${m['$v']}\n\n(هذا التفسير في الجلالين يشرح مجموعة الآيات بدءاً من الآية $v)';}
    return 'لا يوجد نص تفسير لهذه الآية في هذه الطبعة.';
  }
}
class AsbabData{
  static Map<String,Map<String,String>>? _cache;
  static Future<String> text(int surah,int verse) async {
    if(_cache==null){
      final b64=await rootBundle.loadString('assets/tafsir/asbab.b64');
      final raw=jsonDecode(utf8.decode(GZipCodec().decode(base64Decode(b64.trim())))) as Map<String,dynamic>;
      _cache=raw.map((k,v)=>MapEntry(k,(v as Map<String,dynamic>).map((a,t)=>MapEntry(a,t.toString()))));
    }
    return _cache!['$surah']?['$verse']??nuzulShort['$surah:$verse']??
      'لا يوجد سبب نزول خاص ثابت لهذه الآية في المصادر المعتمدة داخل التطبيق، فلا ننسب لها سبباً بلا مصدر. نزلت في سياق سورتها العام.';
  }
}
class AsbabCard extends StatelessWidget{final int surah;final int verse;const AsbabCard({super.key,required this.surah,required this.verse});
  @override Widget build(BuildContext context)=>Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    const Text('سبب نزول الآية',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold,color:green)),
    const SizedBox(height:10),
    FutureBuilder<String>(future:AsbabData.text(surah,verse),builder:(c,snap)=>
      SelectableText(snap.data??'جارٍ التحميل...',style:const TextStyle(fontSize:17,height:1.9))),
    const SizedBox(height:8),
    const Text('المصدر: صحيح أسباب النزول، دراسة حديثية لإبراهيم محمد العلي، على منهج الواحدي والسيوطي في جمع الروايات. ما لا سبب ثابت له يُذكر صراحة دون اختلاق.',style:TextStyle(color:Colors.grey)),
  ])));}
class TafsirPage extends StatefulWidget{final int surah;final int verse;const TafsirPage({super.key,this.surah=1,this.verse=1});@override State<TafsirPage> createState()=>_TafsirPageState();}
class _TafsirPageState extends State<TafsirPage>{
  late int surah=widget.surah;late int verse=widget.verse;String edition='muyassar';String query='';
  List<(int,int,String)> results=[];bool searching=false;
  String get editionName=>edition=='muyassar'?'التفسير الميسّر':'تفسير الجلالين';
  Future<void> _search() async {
    final q=query.trim();if(q.isEmpty){setState(()=>results=[]);return;}
    final m=RegExp(r'^(\d{1,3})\s*[:：\-\s]\s*(\d{1,3})$').firstMatch(q);
    if(m!=null){final s=int.parse(m.group(1)!),v=int.parse(m.group(2)!);
      if(s>=1&&s<=114&&v>=1&&v<=quran.getVerseCount(s)){setState((){surah=s;verse=v;results=[];});return;}}
    // surah name + optional ayah number
    for(var s=1;s<=114;s++){if(normalize(q).contains(normalize(quran.getSurahNameArabic(s)))){
      final num=RegExp(r'(\d+)').firstMatch(q);final v=num==null?1:int.parse(num.group(1)!).clamp(1,quran.getVerseCount(s));
      setState((){surah=s;verse=v;results=[];});return;}}
    setState(()=>searching=true);
    final all=await TafsirData.load('muyassar');final nq=normalize(q);final out=<(int,int,String)>[];
    for(var s=1;s<=114&&out.length<60;s++){
      for(var v=1;v<=quran.getVerseCount(s)&&out.length<60;v++){
        final ayah=verseTextClean(s,v);final taf=all['$s']?['$v']??'';
        if(normalize(ayah).contains(nq)||normalize(taf).contains(nq))out.add((s,v,ayah));
      }
    }
    if(mounted)setState((){results=out;searching=false;});
  }
  void _move(int d){var v=verse+d,s=surah;
    if(v>quran.getVerseCount(s)){if(s<114){s++;v=1;}else{v=quran.getVerseCount(s);}}
    if(v<1){if(s>1){s--;v=quran.getVerseCount(s);}else{v=1;}}
    setState((){surah=s;verse=v;});}
  @override Widget build(BuildContext context)=>SimpleScaffold(title:'التفاسير الكاملة',body:ListView(padding:const EdgeInsets.all(14),children:[
    const Card(child:Padding(padding:EdgeInsets.all(14),child:Text('تفسير كامل لكل آيات القرآن الكريم دون إنترنت: التفسير الميسّر (مجمع الملك فهد) لكل 6236 آية، وتفسير الجلالين للمحلي والسيوطي. ابحث برقم مثل 2:255 أو باسم السورة ورقم الآية أو بكلمة من الآية أو التفسير.',style:TextStyle(height:1.8,fontSize:16)))),
    const SizedBox(height:10),
    Row(children:[Expanded(child:TextField(decoration:const InputDecoration(hintText:'ابحث: 2:255 أو البقرة 255 أو كلمة...',border:OutlineInputBorder(),prefixIcon:Icon(Icons.search)),
      onChanged:(v)=>query=v,onSubmitted:(_)=>_search())),
      const SizedBox(width:8),FilledButton(onPressed:_search,child:Text(searching?'...':'بحث'))]),
    if(results.isNotEmpty)...[const SizedBox(height:10),
      Text('نتائج البحث (${results.length})',style:const TextStyle(fontWeight:FontWeight.bold,color:green)),
      for(final r in results)Card(child:ListTile(title:Text('${quran.getSurahNameArabic(r.$1)} - الآية ${r.$2}'),
        subtitle:Text(r.$3,maxLines:2,overflow:TextOverflow.ellipsis),
        onTap:()=>setState((){surah=r.$1;verse=r.$2;results=[];})))],
    const SizedBox(height:12),
    Row(children:[
      Expanded(flex:3,child:DropdownButtonFormField<int>(value:surah,decoration:const InputDecoration(labelText:'السورة',border:OutlineInputBorder()),
        items:List.generate(114,(i)=>DropdownMenuItem(value:i+1,child:Text('${i+1}. ${quran.getSurahNameArabic(i+1)}'))),
        onChanged:(v){if(v!=null)setState((){surah=v;verse=1;});})),
      const SizedBox(width:8),
      Expanded(flex:2,child:DropdownButtonFormField<int>(value:verse,decoration:const InputDecoration(labelText:'الآية',border:OutlineInputBorder()),
        items:List.generate(quran.getVerseCount(surah),(i)=>DropdownMenuItem(value:i+1,child:Text('الآية ${i+1}'))),
        onChanged:(v){if(v!=null)setState(()=>verse=v);})),
    ]),
    const SizedBox(height:10),
    SegmentedButton<String>(segments:const [
      ButtonSegment(value:'muyassar',icon:Icon(Icons.menu_book),label:Text('التفسير الميسّر')),
      ButtonSegment(value:'jalalayn',icon:Icon(Icons.auto_stories),label:Text('تفسير الجلالين'))],
      selected:{edition},onSelectionChanged:(v)=>setState(()=>edition=v.first)),
    const SizedBox(height:12),
    Card(color:S.dark?const Color(0xFF1E1E1E):const Color(0xFFFFFBEB),child:Padding(padding:const EdgeInsets.all(18),child:Column(children:[
      Text('سورة ${quran.getSurahNameArabic(surah)} - الآية $verse',style:const TextStyle(fontSize:19,fontWeight:FontWeight.bold,color:green)),
      const SizedBox(height:10),
      Text('﴿${verseTextClean(surah,verse)}﴾',textAlign:TextAlign.center,style:TextStyle(fontSize:S.fontSize,height:2)),
      Wrap(alignment:WrapAlignment.center,spacing:8,children:[
        FilledButton.icon(onPressed:()=>playAyahAudio(context,surah,verse),icon:const Icon(Icons.play_arrow),label:const Text('استماع للآية')),
        OutlinedButton.icon(onPressed:()=>player.pause(),icon:const Icon(Icons.pause),label:const Text('إيقاف')),
        OutlinedButton.icon(onPressed:()=>copyText(context,'﴿${verseTextClean(surah,verse)}﴾ [${quran.getSurahNameArabic(surah)} $verse]'),icon:const Icon(Icons.share),label:const Text('نسخ')),
      ]),
    ]))),
    const SizedBox(height:10),
    FutureBuilder<String>(future:TafsirData.text(edition,surah,verse),builder:(c,snap){
      if(!snap.hasData)return const Padding(padding:EdgeInsets.all(30),child:Center(child:CircularProgressIndicator()));
      return Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        Text(editionName,style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold,color:green)),
        const SizedBox(height:10),
        SelectableText(snap.data!,style:const TextStyle(fontSize:18,height:2)),
        const SizedBox(height:12),
        Text(edition=='muyassar'?'المصدر: التفسير الميسّر، مجمع الملك فهد لطباعة المصحف الشريف.':'المصدر: تفسير الجلالين، جلال الدين المحلي وجلال الدين السيوطي.',style:const TextStyle(color:Colors.grey)),
        OutlinedButton.icon(onPressed:()=>copyText(context,'${verseTextClean(surah,verse)} [${quran.getSurahNameArabic(surah)} $verse]\n\n$editionName:\n${snap.data}'),icon:const Icon(Icons.copy),label:const Text('نسخ الآية والتفسير')),
      ])));
    }),
    const SizedBox(height:10),
    AsbabCard(surah:surah,verse:verse),
    const SizedBox(height:10),
    Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
      ElevatedButton.icon(onPressed:()=>_move(-1),icon:const Icon(Icons.arrow_forward),label:const Text('الآية السابقة')),
      ElevatedButton.icon(onPressed:()=>_move(1),icon:const Icon(Icons.arrow_back),label:const Text('الآية التالية')),
    ]),
  ]));
}

// ---------- Real human dua audio (Hisn al-Muslim recordings) ----------
class HisnAudio{
  static List<Map<String,dynamic>>? _items;
  static Future<List<Map<String,dynamic>>> load() async {
    if(_items!=null)return _items!;
    final raw=jsonDecode(await rootBundle.loadString('assets/hisn.json')) as List<dynamic>;
    _items=raw.map((e)=>Map<String,dynamic>.from(e as Map)).toList();return _items!;
  }
  static Future<String?> urlFor(String text) async {
    // Qur'anic duas: real recitation by Mishary Rashid Alafasy (EveryAyah)
    const quranic={'ربنا اتنا في الدنيا حسنه':'002201','ربنا لا تزغ قلوبنا':'003008','رب اشرح لي صدري':'020025','ربنا ظلمنا انفسنا':'007023','حسبنا الله ونعم الوكيل':'003173','ربنا افرغ علينا صبرا':'002250','رب ارحمهما كما ربياني صغيرا':'017024'};
    final n0=normalize(text);
    for(final e in quranic.entries){if(n0.startsWith(e.key))return 'https://everyayah.com/data/Alafasy_128kbps/${e.value}.mp3';}
    final items=await load();final nt=normalize(text);final tokens=nt.split(' ').where((e)=>e.length>1).toSet();
    String? best;double bestScore=0;
    for(final it in items){
      final nh=normalize(it['text'].toString());
      double score;
      if(nh.contains(nt)||nt.contains(nh))score=1;
      else{
        final ht=nh.split(' ').where((e)=>e.length>1).toSet();
        final inter=tokens.intersection(ht).length;
        score=inter==0?0:(2*inter)/(tokens.length+ht.length);
        // short duas fully contained in a recording count as a match
        if(tokens.isNotEmpty&&inter/tokens.length>=0.9&&tokens.length>=3)score=0.95;
      }
      if(score>bestScore){bestScore=score;best=it['audio'].toString();}
    }
    return bestScore>=0.72?best:null;
  }
}
class HisnPage extends StatefulWidget{const HisnPage({super.key});@override State<HisnPage> createState()=>_HisnPageState();}
class _HisnPageState extends State<HisnPage>{String q='';
  @override Widget build(BuildContext context)=>SimpleScaffold(title:'حصن المسلم - صوت حقيقي',body:Column(children:[
    const Padding(padding:EdgeInsets.all(14),child:Text('كل الأدعية والأذكار هنا بصوت بشري حقيقي مسجل من حصن المسلم للشيخ سعيد بن علي بن وهف القحطاني، وليس صوت ذكاء اصطناعي. يحتاج التشغيل إلى إنترنت.',textAlign:TextAlign.center,style:TextStyle(height:1.8,fontSize:16))),
    Padding(padding:const EdgeInsets.symmetric(horizontal:14),child:TextField(
      decoration:const InputDecoration(hintText:'ابحث في أدعية حصن المسلم...',border:OutlineInputBorder(),prefixIcon:Icon(Icons.search)),
      onChanged:(v)=>setState(()=>q=v))),
    Expanded(child:FutureBuilder<List<Map<String,dynamic>>>(future:HisnAudio.load(),builder:(c,snap){
      if(!snap.hasData)return const Center(child:CircularProgressIndicator());
      final items=snap.data!.where((e)=>q.trim().isEmpty||normalize(e['text'].toString()).contains(normalize(q))).toList();
      return ListView.builder(itemCount:items.length,itemBuilder:(c,i)=>RealAudioCard(
        text:items[i]['text'].toString(),audioUrl:items[i]['audio'].toString(),
        subtitle:'حصن المسلم • تكرار ${items[i]['repeat']??1}'));
    })),
  ]));
}
class RealAudioCard extends StatefulWidget{final String text;final String? subtitle;final String? audioUrl;
  const RealAudioCard({super.key,required this.text,this.subtitle,this.audioUrl});
  @override State<RealAudioCard> createState()=>_RealAudioCardState();}
class _RealAudioCardState extends State<RealAudioCard>{bool playing=false;bool busy=false;String? url;bool checked=false;
  @override void initState(){super.initState();_resolve();}
  Future<void> _resolve() async {url=widget.audioUrl??await HisnAudio.urlFor(widget.text);if(mounted)setState(()=>checked=true);}
  Future<void> _toggle() async {
    if(url==null){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('لا يوجد تسجيل بصوت حقيقي لهذا النص بعد، ولن يُستخدم صوت ذكاء اصطناعي. جرّب قسم حصن المسلم.')));return;}
    if(playing){await player.stop();if(mounted)setState(()=>playing=false);return;}
    setState(()=>busy=true);
    try{
      await player.stop();
      await player.setAudioSource(AudioSource.uri(Uri.parse(url!),headers:const {'User-Agent':'NoorAlQuran/1.0'})).timeout(const Duration(seconds:25));
      await player.play();if(mounted)setState(()=>playing=true);
      player.playerStateStream.firstWhere((s)=>s.processingState==ProcessingState.completed).then((_){if(mounted)setState(()=>playing=false);});
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('تعذر تشغيل الصوت الحقيقي، تحقق من الإنترنت ($e)')));
    }finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Card(margin:const EdgeInsets.all(10),child:InkWell(onTap:_toggle,child:Padding(padding:const EdgeInsets.all(18),child:Column(children:[
    Text(widget.text,textAlign:TextAlign.center,style:const TextStyle(fontSize:20,height:1.9)),
    if(widget.subtitle!=null)...[const SizedBox(height:10),Text(widget.subtitle!,style:const TextStyle(color:Color(0xFF92400E),fontWeight:FontWeight.bold))],
    const SizedBox(height:8),
    if(busy||!checked)const CircularProgressIndicator()
    else Icon(url==null?Icons.volume_off:(playing?Icons.stop_circle:Icons.play_circle),color:url==null?Colors.grey:green,size:36),
    Text(!checked?'جارٍ البحث عن تسجيل حقيقي...':url==null?'لا يوجد تسجيل حقيقي لهذا النص بعد':playing?'صوت حقيقي - اضغط للإيقاف':'اضغط لسماع صوت حقيقي (حصن المسلم)',
      textAlign:TextAlign.center,style:TextStyle(color:url==null?Colors.grey:green,fontWeight:FontWeight.bold)),
  ]))));
}
