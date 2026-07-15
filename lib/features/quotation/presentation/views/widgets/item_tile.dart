import 'package:al_rahma_co/features/home/data/models/quote_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/utils/app_colors.dart';

class ItemTile extends StatelessWidget {
  const ItemTile({super.key, required this.item, required this.onTap, required this.onDelete});
  final QuoteItemModel item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: REdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.description, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.sp)),
                  SizedBox(height: 4.h),
                  Text(
                    'Qty: ${item.quantity}   Rate: \$${item.unitPrice.toStringAsFixed(2)}',
                    style: TextStyle(color: AppColors.grey, fontSize: 12.sp),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                Text('\$${item.totalPrice.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp)),
                IconButton(onPressed: onDelete, icon: const Icon(Icons.delete_outline, color: AppColors.error)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}