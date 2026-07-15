import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/helpers/app_dialogs.dart';
import '../../../../../core/utils/app_colors.dart';
import '../../cubit/home_cubit.dart';

class AddFolderButton extends StatelessWidget {
  const AddFolderButton({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final name = await showAddFolderDialog(context);
        if (name != null && name.isNotEmpty) {
          context.read<HomeCubit>().addFolder(name);
        }
      },
      child: Container(
        width: 45.h,
        height: 45.h,
        decoration: BoxDecoration(
          color: AppColors.secondaryColor,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Icon(
          Icons.add,
          color: AppColors.black,
          size: 24.sp,
        ),
      ),
    );
  }
}
