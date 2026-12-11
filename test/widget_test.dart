import 'package:almakharja_clan/app.dart';
import 'package:almakharja_clan/core/services/app_state.dart';
import 'package:almakharja_clan/core/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('shows the clan home content', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    final AppState appState = AppState(StorageService());
    await appState.init();

    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: appState,
        child: const AlMakharjaApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final Finder splashTitle = find.text('عشيرة المخارجة - تجنينت');
    expect(splashTitle, findsWidgets);

    // splash لقطة سريعة: ننتظر الانتقال إلى الهيكل
    await tester.pump(const Duration(milliseconds: 1900));
    expect(find.text('آخر أخبار العشيرة'), findsOneWidget);
    expect(find.byIcon(Icons.home), findsWidgets);
  });
}
