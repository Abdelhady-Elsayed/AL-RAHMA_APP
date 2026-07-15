import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/helpers/app_dialogs.dart';
import '../../cubit/quotation_form_cubit.dart';
import 'add_folder_chip.dart';
import 'selectable_folder_chip.dart';

class FolderSelectionCard extends StatelessWidget {
  const FolderSelectionCard({super.key, required this.cubit});
  final QuotationFormCubit cubit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: REdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
      child: SizedBox(
        height: 55.h,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: cubit.folders.length + 1,
          separatorBuilder: (context, index) => SizedBox(width: 8.w),
          itemBuilder: (context, index) {
            if (index == cubit.folders.length) {
              return AddFolderChip(
                onTap: () async {
                  final name = await showAddFolderDialog(context);
                  if (name != null && name.isNotEmpty) {
                    cubit.addNewFolder(name);
                  }
                },
              );
            }
            final folder = cubit.folders[index];
            final isSelected = cubit.selectedFolder?.key == folder.key;
            return SelectableFolderChip(
              folderName: folder.folderName,
              isSelected: isSelected,
              onTap: () => cubit.selectFolder(isSelected ? null : folder),
            );
          },
        ),
      ),
    );
  }
}