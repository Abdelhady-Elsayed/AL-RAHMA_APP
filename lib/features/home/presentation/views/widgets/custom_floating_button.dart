import 'package:al_rahma_co/core/helpers/my_navigator.dart';
import 'package:al_rahma_co/core/utils/app_assets.dart';
import 'package:al_rahma_co/core/utils/app_colors.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../quotation/presentation/views/create_quotation_view.dart';
import '../../cubit/home_cubit.dart';

class CustomFloatingButton extends StatelessWidget {
  const CustomFloatingButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () async {
        await MyNavigator.goTo(context, CreateQuotation());
        if (context.mounted) {
          context.read<HomeCubit>().loadFolders();
        }
      },
      shape: const CircleBorder(),
      hoverColor: AppColors.primaryColor,
      backgroundColor: AppColors.secondaryColor,
      child: SvgPicture.asset(AppImages.newFileIcon, height: 24.h, width: 24.w),
    );
  }
}
