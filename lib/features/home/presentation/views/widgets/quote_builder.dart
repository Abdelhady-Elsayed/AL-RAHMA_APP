import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/utils/app_colors.dart';
import '../../../../../core/utils/app_text_style.dart';
import '../../../data/models/quote.dart';

class QuoteBuilder extends StatelessWidget {
  const QuoteBuilder({
    super.key,
    required this.quoteData,
    required this.onTap,
    required this.onDelete
  });

  final QuoteModel quoteData;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';


  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.tertiaryColor,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              offset:const Offset(0, 4),
              blurRadius: 4,
              spreadRadius: 0,
              color: Colors.black.withValues(alpha: 0.25),
            ),
          ],
        ),
        padding: REdgeInsets.all(13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quoteData.clientName,
                    style: TextStyle(
                      fontWeight: AppFontWeight.regular,
                      fontSize: 12.sp,
                      color: AppColors.blackLight,
                    ),
                  ),
                  SizedBox(height: 13.h),
                  Text(
                    quoteData.subject,
                    style: TextStyle(
                      fontWeight: AppFontWeight.light,
                      fontSize: 14.sp,
                      color: AppColors.black,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 20.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _formatDate(quoteData.date),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: AppFontWeight.regular,
                      fontSize: 12.sp,
                      color: AppColors.blackLight,
                    ),
                  ),
                  IconButton(
                      onPressed: onDelete,
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.error,
                      )
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
