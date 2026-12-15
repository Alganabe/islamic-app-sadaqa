import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_app_sadaqa/main.dart';
void main(){testWidgets('app starts',(tester)async{await tester.pumpWidget(const NoorApp());expect(find.text('التطبيق الإسلامي'),findsWidgets);});}
