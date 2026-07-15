import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../utils/app_assets.dart';


class DefaultFlag extends StatelessWidget {
  const DefaultFlag({super.key});

  @override
  Widget build(BuildContext context) {
    return  Container(
      width: double.infinity,
      height: 298.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomRight: Radius.circular(20.r),
          bottomLeft: Radius.circular(20.r),
        ),
        image: DecorationImage(
            image: AssetImage(AppImages.flag),
            fit: BoxFit.cover
        )
      ),
    );
  }
}
