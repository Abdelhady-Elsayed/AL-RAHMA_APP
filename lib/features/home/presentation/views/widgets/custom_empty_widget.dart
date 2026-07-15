import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../../core/utils/app_assets.dart';
import '../../../../../core/utils/app_colors.dart';

class CustomEmptyWidget extends StatelessWidget {
  const CustomEmptyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Text(
                    'There are no Fils yet,\nPress the button\n To add New File ',
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: AppColors.blackLight,
                      fontWeight: FontWeight.w300,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  SizedBox(height: 63.08.h),

                  SvgPicture.asset(
                    AppImages.emptyIcon,
                    width: 304.w,
                    height: 224.h,
                  ),
                  SizedBox(height: 147.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
