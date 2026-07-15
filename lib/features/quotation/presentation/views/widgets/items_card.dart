import 'package:al_rahma_co/core/utils/app_text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/utils/app_colors.dart';
import '../../cubit/quotation_form_cubit.dart';
import 'add_item_form.dart';
import 'item_tile.dart';

class ItemsCard extends StatelessWidget {
  const ItemsCard({super.key, required this.cubit});
  final QuotationFormCubit cubit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: REdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 4),
            blurRadius: 4,
            color: AppColors.black.withValues(alpha: 0.1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Items (${cubit.items.length})',
                style: TextStyle(fontSize: 16.sp, fontWeight: AppFontWeight.bold),
              ),
              if (!cubit.isAddingItem)
                TextButton.icon(
                  onPressed: cubit.showAddItemForm,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Item'),
                ),
            ],
          ),
          if (cubit.isAddingItem) ...[
            SizedBox(height: 10.h),
            AddItemForm(cubit: cubit),
          ],
          if (cubit.items.isNotEmpty) ...[
            SizedBox(height: 12.h),
            ...cubit.items.asMap().entries.map(
              (entry) => Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: ItemTile(
                  item: entry.value,
                  onTap: () => cubit.showEditItemForm(entry.key),
                  onDelete: () => cubit.removeItem(entry.key),
                ),
              ),
            ),
          ] else if (!cubit.isAddingItem) ...[
            SizedBox(height: 12.h),
            Text(
              'No items added yet',
              style: TextStyle(color: AppColors.grey, fontSize: 13.sp),
            ),
          ],
        ],
      ),
    );
  }
}
