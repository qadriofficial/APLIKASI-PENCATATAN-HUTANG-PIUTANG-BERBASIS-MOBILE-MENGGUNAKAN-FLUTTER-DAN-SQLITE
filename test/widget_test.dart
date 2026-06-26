import 'package:debttrack/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('App loads home shell after splash', (WidgetTester tester) async {
    await tester.pumpWidget(const DebtTrackApp());
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pump();
    expect(find.textContaining('Ikhtisar keuangan'), findsOneWidget);
  });
}
