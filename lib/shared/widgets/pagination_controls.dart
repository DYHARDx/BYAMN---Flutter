import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PaginationControls extends StatelessWidget {
  const PaginationControls({
    required this.page,
    required this.totalPages,
    required this.onPrev,
    required this.onNext,
    super.key,
  });

  final int page;
  final int totalPages;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final int safeTotal = totalPages < 1 ? 1 : totalPages;

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: <Widget>[
        OutlinedButton(
          onPressed: page > 1 ? onPrev : null,
          child: const Text('Prev'),
        ),
        SizedBox(width: 8.w),
        Text(
          'Page $page / $safeTotal',
          style: TextStyle(fontSize: 13.sp),
        ),
        SizedBox(width: 8.w),
        OutlinedButton(
          onPressed: page < safeTotal ? onNext : null,
          child: const Text('Next'),
        ),
      ],
    );
  }
}
