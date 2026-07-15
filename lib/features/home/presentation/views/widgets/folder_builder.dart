import 'package:al_rahma_co/core/helpers/my_navigator.dart';
import 'package:al_rahma_co/core/utils/app_colors.dart';
import 'package:al_rahma_co/features/home/data/models/quote_folder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/utils/app_text_style.dart';
import '../../cubit/home_cubit.dart';
import '../folder_details_view.dart';

class FolderBuilder extends StatelessWidget {
  const FolderBuilder({super.key, required this.folderModel});
  final QuoteFolderModel folderModel;
  @override
  Widget build(BuildContext context) {
    return  GestureDetector(
      onTap: () async{
       await MyNavigator.goTo(context, FolderDetailsView(folder: folderModel));
        if (context.mounted) {
          context.read<HomeCubit>().loadFolders();
        }
      },
      child: Container(
          decoration: BoxDecoration(
            color: AppColors.tertiaryColor,
            borderRadius: BorderRadius.circular(20.r),
            boxShadow: [
              BoxShadow(
                offset:const Offset(0, 4),
                blurRadius: 4,
                spreadRadius: 0,
                color: AppColors.black.withValues(alpha: 0.25),
              ),
            ],
          ),
          padding: REdgeInsets.all(13),
        child: Center(
          child:Text(
            folderModel.folderName,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: AppFontWeight.medium,
            )
          )
        )
      ),
    );
  }
}
