import 'package:byamn/byamn_app.dart';
import 'package:byamn/models/opportunity_models.dart';
import 'package:byamn/shared/utils/screen_util.dart';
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

  testWidgets('PaginationControls handles first, middle, final, and zero pages', (
    WidgetTester tester,
  ) async {
    int prevTaps = 0;
    int nextTaps = 0;

    Future<void> pumpPagination(int page, int totalPages) async {
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp(
            home: Scaffold(
              body: PaginationControls(
                page: page,
                totalPages: totalPages,
                onPrev: () => prevTaps++,
                onNext: () => nextTaps++,
              ),
            ),
          ),
        ),
      );
    }

    // First page (1/3): Prev disabled, Next enabled.
    await pumpPagination(1, 3);
    expect(find.text('Page 1 / 3'), findsOneWidget);
    expect(
      tester.widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Prev')).onPressed,
      isNull,
    );
    expect(
      tester.widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Next')).onPressed,
      isNotNull,
    );
    await tester.tap(find.text('Next'));
    expect(nextTaps, 1);

    // Middle page (2/3): both enabled.
    await pumpPagination(2, 3);
    expect(find.text('Page 2 / 3'), findsOneWidget);
    expect(
      tester.widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Prev')).onPressed,
      isNotNull,
    );
    expect(
      tester.widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Next')).onPressed,
      isNotNull,
    );
    await tester.tap(find.text('Prev'));
    expect(prevTaps, 1);

    // Final page (3/3): Prev enabled, Next disabled.
    await pumpPagination(3, 3);
    expect(find.text('Page 3 / 3'), findsOneWidget);
    expect(
      tester.widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Prev')).onPressed,
      isNotNull,
    );
    expect(
      tester.widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Next')).onPressed,
      isNull,
    );

    // Zero-page data (1/0 -> Page 1 / 1): both disabled.
    await pumpPagination(1, 0);
    expect(find.text('Page 1 / 1'), findsOneWidget);
    expect(
      tester.widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Prev')).onPressed,
      isNull,
    );
    expect(
      tester.widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Next')).onPressed,
      isNull,
    );
  });

  testWidgets('OpportunityCard renders fallback image and responsive layouts', (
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

    // List mode on narrow mobile width (360px) with broken image fallback.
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

    await tester.pumpAndSettle();
    expect(
      find.text('Flutter Architecture & State Management'),
      findsOneWidget,
    );
    expect(find.text('FREE'), findsOneWidget);
    expect(find.text('Flutter'), findsOneWidget);
    expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);

    // Grid mode using standardized mainAxisExtent on tablet width (800px).
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(800, 1024),
        builder: (_, __) => MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 600,
              child: Builder(
                builder: (BuildContext context) => GridView.builder(
                  itemCount: 1,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: AppScreenUtil.adaptiveGridCount(context),
                    mainAxisExtent: 280.h,
                    crossAxisSpacing: 10.w,
                    mainAxisSpacing: 10.h,
                  ),
                  itemBuilder: (_, __) => const OpportunityCard(
                    item: item,
                    viewMode: OpportunityViewMode.grid,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
  });
}
