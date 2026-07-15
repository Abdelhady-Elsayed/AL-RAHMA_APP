import 'package:al_rahma_co/core/helpers/app_dialogs.dart';
import 'package:al_rahma_co/core/utils/app_colors.dart';
import 'package:al_rahma_co/features/home/presentation/cubit/home_state.dart';
import 'package:al_rahma_co/features/home/presentation/views/widgets/add_folder_button.dart';
import 'package:al_rahma_co/features/home/presentation/views/widgets/custom_app_bar.dart';
import 'package:al_rahma_co/features/home/presentation/views/widgets/custom_empty_widget.dart';
import 'package:al_rahma_co/features/home/presentation/views/widgets/folder_builder.dart';
import 'package:al_rahma_co/features/home/presentation/views/widgets/quote_builder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/app_snack_bar.dart';

import '../../../../core/helpers/my_navigator.dart';
import '../../../../core/utils/app_text_style.dart';
import '../../../quotation/presentation/views/edit_quotation_view.dart';
import '../../data/models/quote.dart';
import '../../data/models/quote_folder.dart';
import '../cubit/home_cubit.dart';
import 'widgets/custom_floating_button.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HomeCubit()..loadFolders(),
      child: BlocConsumer<HomeCubit, HomeState>(
        listener: (context, state) {
          if (state is HomeError) {
            showCustomSnackBar(
              context,
              message: state.message,
              status: SnackBarStatus.fail,
            );
          }
        },
        builder: (context, state) {
          return Scaffold(
            appBar: const CustomAppBar(),
            floatingActionButton: const CustomFloatingButton(),
            body: _buildBody(state),
          );
        },
      ),
    );
  }

  Widget _buildBody(HomeState state) {
    if (state is HomeLoading || state is HomeInitial) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state is HomeError) {
      return const Center(child: Text('Error Happen, Please try again later '));
    }

    if (state is HomeHasData) {
      final visibleFolders = state.folders
          .where((f) => f.folderName != 'Unfiled')
          .toList();

      if (state.folders.isEmpty) {
        return const CustomEmptyWidget();
      }

      final List<(QuoteFolderModel, QuoteModel)> allQuotes = [
        for (final folder in state.folders)
          for (final quote in folder.quotes) (folder, quote),
      ];


      return SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
              child: Text(
                "ALL Folders (${visibleFolders.length})",
                style: TextStyle(
                  color: AppColors.primaryColor,
                  fontSize: 16.sp,
                  fontWeight: AppFontWeight.bold,
                ),
              ),
            ),
            Container(
              height: 90.h,
              padding: const EdgeInsets.symmetric(horizontal: 22),
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    offset: const Offset(0, 4),
                    blurRadius: 4,
                    spreadRadius: 0,
                    color: AppColors.black.withValues(alpha: 0.25),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 70.h,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (context, index) =>
                            FolderBuilder(folderModel: visibleFolders[index]),
                        separatorBuilder: (context, index) =>
                            SizedBox(width: 8.w),
                        itemCount: visibleFolders.length,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  const AddFolderButton(),
                ],
              ),
            ),
            const Divider(height: 1),
            SizedBox(height: 30.h),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Text(
                "ALL Quotes (${allQuotes.length})",
                style: TextStyle(
                  color: AppColors.primaryColor,
                  fontSize: 16.sp,
                  fontWeight: AppFontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: allQuotes.isEmpty
                  ? const CustomEmptyWidget()
                  : Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 12,
                      ),
                      child: ListView.separated(
                        itemBuilder: (context, index) {
                          final (folder, quote) = allQuotes[index];

                          return QuoteBuilder(
                            quoteData: quote,
                            onTap: () async {
                              await MyNavigator.goTo(
                                context,
                                EditQuotationView(
                                  originFolder: folder,
                                  quote: quote,
                                ),
                              );
                              if (context.mounted) {
                                context.read<HomeCubit>().loadFolders();
                              }
                            },
                            onDelete: () async {
                              final confirmed = await showConfirmDialog(
                                context,
                                title: 'Delete Quotation',
                                message:
                                    'Are you sure you want to delete this quotation? This cannot be undone.',
                                confirmText: 'Delete',
                                isDestructive: true,
                              );
                              if (confirmed && context.mounted) {
                                context.read<HomeCubit>().deleteQuote(
                                  folder,
                                  quote,
                                );
                              }
                            },
                          );
                        },
                        separatorBuilder: (context, index) =>
                            SizedBox(height: 8.h),
                        itemCount: allQuotes.length,
                      ),
                    ),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
