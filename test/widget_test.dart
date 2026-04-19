import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dem_ngay_het_yeu/app.dart';

void main() {
  testWidgets('starts on splash and navigates to seeded home', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const DemNgayHetYeuApp());

    expect(find.text('Dem Ngay Het Yeu'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();

    expect(find.text('Đếm ngược'), findsOneWidget);
    expect(find.text('Ngay dau tien'), findsOneWidget);
  });
}
