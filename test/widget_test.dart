import 'package:byamn/byamn_app.dart';
import 'package:byamn/models/opportunity_models.dart';
import 'package:byamn/shared/widgets/opportunity_card.dart';
import 'package:byamn/shared/widgets/pagination_controls.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('BYAMN app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const ByAmnApp());
    await tester.pumpAndSettle(const Duration(milliseconds: 400));

    expect(find.textContaining('BYAMN'), findsWidgets);
  });

  testWidgets('PaginationControls disables boundary buttons accurately', (
    WidgetTester tester,
  ) async {
    int prevTaps = 0;
    int nextTaps = 0;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          home: Scaffold(
            body: PaginationControls(
              page: 1,
              totalPages: 3,
              onPrev: () => prevTaps++,
              onNext: () => nextTaps++,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Page 1 / 3'), findsOneWidget);
    final OutlinedButton prevButton = tester.widget(
      find.widgetWithText(OutlinedButton, 'Prev'),
    );
    final OutlinedButton nextButton = tester.widget(
      find.widgetWithText(OutlinedButton, 'Next'),
    );
    expect(prevButton.onPressed, isNull);
    expect(nextButton.onPressed, isNotNull);

    await tester.tap(find.text('Next'));
    expect(nextTaps, 1);
    expect(prevTaps, 0);
  });

  testWidgets('OpportunityCard renders list mode without horizontal overflow', (
    WidgetTester tester,
  ) async {
    const OpportunityItem item = OpportunityItem(
      id: 'c1',
      title: 'Flutter Architecture & State Management',
      provider: 'BYAMN Academy',
      category: 'Mobile',
      duration: '4 Weeks',
      rating: 4.8,
      tags: <String>['Flutter', 'Provider'],
      url: 'https://byamn.in',
      type: OpportunityType.course,
      imageUrl: 'https://invalid.local/course.png',
      location: 'Remote',
      summary: 'Build clean, responsive Flutter applications.',
      isFree: true,
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 360,
              child: OpportunityCard(
                item: item,
                viewMode: OpportunityViewMode.list,
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    expect(
      find.text('Flutter Architecture & State Management'),
      findsOneWidget,
    );
    expect(find.text('FREE'), findsOneWidget);
    expect(find.text('Flutter'), findsOneWidget);
  });
}
