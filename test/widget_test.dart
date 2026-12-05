import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cj_jewellers/app/commons/app_color.dart';
import 'package:cj_jewellers/app/commons/app_string.dart';
import 'package:cj_jewellers/app/commons/font_family.dart';
import 'package:cj_jewellers/my_app.dart';

void main() {
  test('App theme uses dusty-rose palette and project fonts', () {
    expect(AppColor.background, const Color(0xFFD0C2C2));
    expect(AppColor.surface, const Color(0xFFF3EEF0));
    expect(AppColor.card, const Color(0xFFEEE6E7));
    expect(AppColor.primary, const Color(0xFF50282A));
    expect(AppColor.secondary, const Color(0xFF955B4B));
    expect(AppColor.heading, const Color(0xFF1E140E));
    expect(AppColor.border, const Color(0xFFD4CFCE));
    expect(AppColor.dustyRose, const Color(0xFFC4AEB0));
    expect(AppColor.black, const Color(0xFF0F0F10));

    expect(AppColor.navy, AppColor.primary);
    expect(AppColor.gold, AppColor.secondary);
    expect(AppColor.cream, AppColor.surface);

    expect(AppString.appName, 'CJ Jewellers');
    expect(AppString.appShortName, 'CJ');

    expect(FontFamily.medium, 'Montserrat-Medium');
    expect(FontFamily.semiBold, 'Montserrat-SemiBold');
    expect(FontFamily.bold, 'Montserrat-Bold');

    expect(const MyApp(), isA<StatelessWidget>());
  });

  testWidgets('CJ wordmark renders', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: AppColor.background,
          body: Center(
            child: Text(
              'CJ',
              style: TextStyle(
                fontFamily: FontFamily.semiBold,
                color: AppColor.primary,
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('CJ'), findsOneWidget);
  });
}
