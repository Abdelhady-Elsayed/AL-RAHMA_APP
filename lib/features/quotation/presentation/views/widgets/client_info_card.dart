import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/utils/app_colors.dart';
import '../../cubit/quotation_form_cubit.dart';

class ClientInfoCard extends StatelessWidget {
  const ClientInfoCard({super.key, required this.cubit});
  final QuotationFormCubit cubit;

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: cubit.date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) cubit.setDate(picked);
  }

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: REdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 4),
            blurRadius: 4,
            color: Colors.black.withValues(alpha: 0.1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: cubit.clientNameController,
            decoration: const InputDecoration(
              hintText: 'Client name',
              border: InputBorder.none,
            ),
          ),
          const Divider(),
          TextFormField(
            controller: cubit.subjectController,
            decoration: const InputDecoration(
              hintText: 'Subject',
              border: InputBorder.none,
            ),
          ),
          const Divider(),
          GestureDetector(
            onTap: () => _pickDate(context),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDate(cubit.date),
                  style: const TextStyle(color: AppColors.blackLight),
                ),
                const Icon(
                  Icons.calendar_today,
                  size: 18,
                  color: AppColors.grey,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
