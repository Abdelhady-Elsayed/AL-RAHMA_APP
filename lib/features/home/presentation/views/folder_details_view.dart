import 'package:al_rahma_co/core/helpers/app_dialogs.dart';
import 'package:al_rahma_co/features/home/data/models/quote_folder.dart';
import 'package:al_rahma_co/features/home/presentation/views/widgets/custom_empty_widget.dart';
import 'package:al_rahma_co/features/home/presentation/views/widgets/custom_floating_button.dart';
import 'package:al_rahma_co/features/home/presentation/views/widgets/quote_builder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/helpers/app_snack_bar.dart';
import '../../../../core/helpers/my_navigator.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_style.dart';
import '../../../quotation/presentation/views/edit_quotation_view.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';

class FolderDetailsView extends StatelessWidget {
  const FolderDetailsView({super.key, required this.folder});
  final QuoteFolderModel folder;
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
            appBar: AppBar(
              leading: const BackButton(),
              title: Text(folder.folderName),
              centerTitle: true,
              actions: [
                IconButton(
                  onPressed: () async {
                    final confirmed = await showConfirmDialog(
                      context,
                      title: 'Delete Folder',
                      message:
                          'Are you sure you want to delete "${folder.folderName}"? All quotations inside will be deleted too.',
                      confirmText: 'Delete',
                      isDestructive: true,
                    );
                    if (confirmed) {
                      await context.read<HomeCubit>().deleteFolder(folder);
                      if (context.mounted) Navigator.pop(context);
                    }
                  },
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.error,
                  ),
                ),
              ],
            ),
            floatingActionButton: const CustomFloatingButton(),
            body: _buildBody(context, state),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, HomeState state) {
    if (state is HomeLoading || state is HomeInitial) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state is HomeError) {
      return const Center(child: Text('Error Happen, Please try again later '));
    }

    if (state is HomeHasData) {
      return SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 15.h),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Text(
                "ALL Quotes (${folder.quotes.length})",
                style: TextStyle(
                  color: AppColors.primaryColor,
                  fontSize: 16.sp,
                  fontWeight: AppFontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: folder.quotes.isEmpty
                  ? const CustomEmptyWidget()
                  : Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 12,
                      ),
                      child: ListView.separated(
                        itemBuilder: (context, index) {
                          final quote = folder.quotes[index];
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
                        itemCount: folder.quotes.length,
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
