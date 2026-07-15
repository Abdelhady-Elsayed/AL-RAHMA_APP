import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/utils/app_colors.dart';
import '../../../../../core/utils/app_text_style.dart';

class CustomTextFormField extends StatelessWidget {
  const CustomTextFormField({
    super.key,
    required this.controller,
    required this.hintText, this.validator,
  });
  final TextEditingController controller;
  final String hintText;
  final String? Function(String?)? validator;
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      validator: validator,
      controller: controller,
      style: TextStyle(
        color: AppColors.black,
        fontWeight: AppFontWeight.regular,
        fontSize: 14.sp,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.white,
        hintText: hintText,
        hintStyle: TextStyle(
          fontWeight: AppFontWeight.light,
          fontSize: 14.sp,
          color: AppColors.grey,
        ),
        border: borderBuilder(),
        enabledBorder: borderBuilder(),
        focusedBorder: borderBuilder(color: AppColors.primaryColor),
        errorBorder: borderBuilder(color: AppColors.error),
        focusedErrorBorder: borderBuilder(color: AppColors.error),
      ),
    );
  }

  InputBorder borderBuilder({Color color = AppColors.greyLight}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(15.r),
        borderSide: BorderSide(color: color),
      );
}
