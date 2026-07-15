import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:printing/printing.dart';

import '../../../../core/helpers/app_dialogs.dart';
import '../../../../core/helpers/app_snack_bar.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_paddings.dart';
import '../../data/services/quote_pdf_service.dart';
import '../cubit/create_quotation_cubit.dart';
import '../cubit/create_quotation_state.dart';
import 'widgets/client_info_card.dart';
import 'widgets/folder_selection_card.dart';
import 'widgets/items_card.dart';
import 'widgets/summary_card.dart';

class CreateQuotation extends StatelessWidget {
  const CreateQuotation({super.key});

  Future<void> _handlePreview(
    BuildContext context,
    CreateQuotationCubit cubit,
  ) async {
    final quote = cubit.buildQuoteFromCurrentInput();
    final pdfBytes = await QuotePdfService.generate(quote);
    if (!context.mounted) return;
    await Printing.layoutPdf(onLayout: (format) async => pdfBytes);
  }

  Future<void> _handleShare(
    BuildContext context,
    CreateQuotationCubit cubit,
  ) async {
    final quote = cubit.buildQuoteFromCurrentInput();
    final pdfBytes = await QuotePdfService.generate(quote);
    await Printing.sharePdf(
      bytes: pdfBytes,
      filename: '${quote.clientName}_quotation.pdf',
    );
  }

  Future<bool> _confirmDiscard(
    BuildContext context,
    CreateQuotationCubit cubit,
  ) async {
    if (!cubit.hasUnsavedData) return true;
    return showConfirmDialog(
      context,
      title: 'Discard Quotation?',
      message:
          'You have unsaved changes. Are you sure you want to discard this quotation?',
      confirmText: 'Discard',
      isDestructive: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CreateQuotationCubit(),
      child: BlocConsumer<CreateQuotationCubit, CreateQuotationState>(
        listener: (context, state) {
          if (state is CreateQuotationError) {
            showCustomSnackBar(
              context,
              message: state.error,
              status: SnackBarStatus.fail,
            );
          } else if (state is CreateQuotationSuccess) {
            showCustomSnackBar(
              context,
              message: 'Quotation saved successfully',
              status: SnackBarStatus.success,
            );
            Navigator.pop(context);
          }
        },
        builder: (context, state) {
          final cubit = context.read<CreateQuotationCubit>();

          return PopScope(
            canPop: false,
            onPopInvoked: (didPop) async {
              if (didPop) return;
              final shouldPop = await _confirmDiscard(context, cubit);
              if (shouldPop && context.mounted) {
                Navigator.pop(context);
              }
            },
            child: Scaffold(
              resizeToAvoidBottomInset: false,
              appBar: AppBar(
                leading: const BackButton(),
                title: const Text('New Quotation'),
                centerTitle: true,
                actions: [
                  IconButton(
                    onPressed: () => _handlePreview(context, cubit),
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                  ),
                  IconButton(
                    onPressed: () => _handleShare(context, cubit),
                    icon: const Icon(Icons.share_outlined),
                  ),
                  if (state is CreateQuotationSaving)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else
                    IconButton(
                      onPressed: cubit.saveQuotation,
                      icon: const Icon(
                        Icons.check,
                        color: AppColors.primaryColor,
                      ),
                    ),
                ],
              ),
              body: SafeArea(
                child: Padding(
                  padding: AppPadding.defaultPadding,
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView(
                          padding: EdgeInsets.only(
                            bottom: MediaQuery.of(context).viewInsets.bottom, // <-- إضافة جديدة
                          ),
                          children: [
                            ClientInfoCard(cubit: cubit),
                            SizedBox(height: 14.h),
                            FolderSelectionCard(cubit: cubit),
                            SizedBox(height: 14.h),
                            ItemsCard(cubit: cubit),
                            SizedBox(height: 14.h),
                          ],
                        ),
                      ),
                      SummaryCard(
                        subtotal: cubit.subtotal,
                        taxAmount: cubit.taxAmount,
                        grandTotal: cubit.grandTotal,
                      ),
                      SizedBox(height: 10.h),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
