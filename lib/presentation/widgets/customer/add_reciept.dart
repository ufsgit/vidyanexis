import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/constants/app_styles.dart';
import 'package:vidyanexis/controller/customer_details_provider.dart';
import 'package:vidyanexis/controller/report_upload_provider.dart';
import 'package:vidyanexis/controller/settings_provider.dart';
import 'package:vidyanexis/http/http_urls.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_button_widget.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_text_field.dart';

class RecieptCreationWidget extends StatefulWidget {
  final bool isEdit;
  final String customerId;
  final String recieptId;
  final String? initialReportPath;
  const RecieptCreationWidget(
      {super.key,
      required this.recieptId,
      required this.isEdit,
      required this.customerId,
      this.initialReportPath});

  @override
  State<RecieptCreationWidget> createState() => _RecieptCreationWidgetState();
}

class _RecieptCreationWidgetState extends State<RecieptCreationWidget> {
  bool _isSaving = false;
  String? _existingReportPath;

  @override
  void initState() {
    super.initState();
    String? path = widget.initialReportPath?.trim();
    if (widget.isEdit && (path == null || path.isEmpty)) {
      final customerDetailsProvider =
          Provider.of<CustomerDetailsProvider>(context, listen: false);
      for (final r in customerDetailsProvider.receiptList) {
        if (r.receiptId.toString() == widget.recieptId &&
            r.reportPath.trim().isNotEmpty) {
          path = r.reportPath.trim();
          break;
        }
      }
    }
    _existingReportPath = (path != null && path.isNotEmpty) ? path : null;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Provider.of<ReportUploadProvider>(context, listen: false).clearFile();
    });
  }

  String _extractFileName(String path) {
    final cleaned = path.split('?').first;
    final parts = cleaned.split('/');
    return parts.isNotEmpty && parts.last.isNotEmpty ? parts.last : cleaned;
  }

  String _extractFileExtension(String path) {
    final fileName = _extractFileName(path);
    final dotIndex = fileName.lastIndexOf('.');
    if (dotIndex != -1 && dotIndex < fileName.length - 1) {
      return fileName.substring(dotIndex + 1).toLowerCase();
    }
    return '';
  }

  Future<void> _openExistingDocument(String reportPath) async {
    final String path = reportPath.trim();
    final String fullUrl =
        path.startsWith('http') ? path : HttpUrls.imgBaseUrl + path;
    final Uri uri = Uri.parse(fullUrl);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open document')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error opening document: $e')),
        );
      }
    }
  }

  void _showMissingDetailsDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Cannot save',
            style: TextStyle(
              color: AppColors.appViolet,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            message,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 16,
            ),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(
                'OK',
                style: TextStyle(
                  color: AppColors.appViolet,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleSave(
    CustomerDetailsProvider customerDetailsProvider,
    ReportUploadProvider reportUploadProvider,
    SettingsProvider settingsProvider,
  ) async {
    if (_isSaving || customerDetailsProvider.isSavingReciept) return;

    final amount = customerDetailsProvider.recieptAmountController.text.trim();
    if (amount.isEmpty) {
      _showMissingDetailsDialog('Missing Details');
      return;
    }

    // Permission 227: document is mandatory when menuIsViewMap[227] == 1
    final bool isDocumentMandatory =
        (settingsProvider.menuIsViewMap[227] ?? 0) == 1;
    final bool hasDocument = reportUploadProvider.selectedFileBytes != null ||
        (_existingReportPath != null && _existingReportPath!.isNotEmpty);
    if (isDocumentMandatory && !hasDocument) {
      _showMissingDetailsDialog('Please attach a document before saving.');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      String? uploadedFilePath;
      if (reportUploadProvider.selectedFileBytes != null) {
        uploadedFilePath = await reportUploadProvider.uploadFileOnly(
            widget.customerId, context);
      } else if (_existingReportPath != null &&
          _existingReportPath!.isNotEmpty) {
        uploadedFilePath = _existingReportPath;
      }
      if (!mounted) return;

      await customerDetailsProvider.saveReciept(
        widget.recieptId,
        widget.customerId,
        context,
        filePath: uploadedFilePath,
      );
      reportUploadProvider.clearFile();
    } catch (e) {
      debugPrint('Error saving receipt: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final customerDetailsProvider =
        Provider.of<CustomerDetailsProvider>(context);
    final reportUploadProvider = Provider.of<ReportUploadProvider>(context);
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final bool isSavingNow =
        _isSaving || customerDetailsProvider.isSavingReciept;
    final bool isDocumentMandatory =
        (settingsProvider.menuIsViewMap[227] ?? 0) == 1;

    return PopScope(
      canPop: !isSavingNow,
      child: AlertDialog(
        scrollable: true,
        backgroundColor: Colors.white,
        title: Row(
          children: [
            Text(
              widget.isEdit ? 'Edit Reciept' : 'Add Reciept',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: AppColors.textBlack,
              ),
            ),
            const Spacer(),
            IconButton(
                onPressed: isSavingNow
                    ? null
                    : () {
                        reportUploadProvider.clearFile();
                        customerDetailsProvider.clearRecieptDetails();
                        Navigator.pop(context);
                      },
                icon: const Icon(Icons.close))
          ],
        ),
        content: Container(
          color: Colors.white,
          width: AppStyles.isWebScreen(context)
              ? MediaQuery.of(context).size.width / 2
              : MediaQuery.of(context).size.width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Basic details',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textGrey1,
                ),
              ),
              const SizedBox(height: 16.0),
              CustomTextField(
                  readOnly: false,
                  height: 54,
                  controller: customerDetailsProvider.recieptAmountController,
                  hintText: 'Amount*',
                  labelText: '',
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  keyboardType: TextInputType.number),
              const SizedBox(height: 16.0),
              CustomTextField(
                readOnly: false,
                height: 54,
                controller: customerDetailsProvider.recieptDescriptionController,
                hintText: 'Description',
                labelText: '',
                minLines: 3,
                keyboardType: TextInputType.multiline,
              ),
              const SizedBox(height: 16.0),
              RichText(
                text: TextSpan(
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textGrey1,
                  ),
                  children: [
                    const TextSpan(text: 'Document / Report'),
                    if (isDocumentMandatory)
                      const TextSpan(
                        text: ' *',
                        style: TextStyle(color: Colors.red),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8.0),
              // Container used to select document
              if (reportUploadProvider.selectedFileName != null)
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppColors.appViolet.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: AppColors.appViolet.withOpacity(0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.appViolet.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          reportUploadProvider.selectedFileExtension
                                      ?.toLowerCase() ==
                                  'pdf'
                              ? Icons.picture_as_pdf
                              : (['jpg', 'jpeg', 'png'].contains(
                                      reportUploadProvider.selectedFileExtension
                                          ?.toLowerCase())
                                  ? Icons.image
                                  : Icons.description),
                          color: AppColors.appViolet,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              reportUploadProvider.selectedFileName!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textBlack,
                              ),
                            ),
                            if (reportUploadProvider.selectedFileBytes != null)
                              Text(
                                '${(reportUploadProvider.selectedFileBytes!.length / 1024).toStringAsFixed(1)} KB',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  color: AppColors.textGrey2,
                                ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove',
                        icon:
                            const Icon(Icons.close, color: Colors.red, size: 20),
                        onPressed:
                            (reportUploadProvider.isUploading || isSavingNow)
                                ? null
                                : () {
                                    reportUploadProvider.clearFile();
                                  },
                      ),
                    ],
                  ),
                )
              else if (_existingReportPath != null &&
                  _existingReportPath!.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppColors.appViolet.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: AppColors.appViolet.withOpacity(0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.appViolet.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          _extractFileExtension(_existingReportPath!) == 'pdf'
                              ? Icons.picture_as_pdf
                              : (['jpg', 'jpeg', 'png'].contains(
                                      _extractFileExtension(
                                          _existingReportPath!))
                                  ? Icons.image
                                  : Icons.description),
                          color: AppColors.appViolet,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _extractFileName(_existingReportPath!),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textBlack,
                              ),
                            ),
                            Text(
                              'Existing attached document',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: AppColors.textGrey2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'View Document',
                        icon: const Icon(Icons.visibility_outlined,
                            color: Colors.teal, size: 20),
                        onPressed: isSavingNow
                            ? null
                            : () => _openExistingDocument(_existingReportPath!),
                      ),
                      IconButton(
                        tooltip: 'Remove',
                        icon:
                            const Icon(Icons.close, color: Colors.red, size: 20),
                        onPressed:
                            (reportUploadProvider.isUploading || isSavingNow)
                                ? null
                                : () {
                                    setState(() {
                                      _existingReportPath = null;
                                    });
                                  },
                      ),
                    ],
                  ),
                )
              else
                InkWell(
                  onTap: (reportUploadProvider.isUploading || isSavingNow)
                      ? null
                      : () => reportUploadProvider.pickDocument(context),
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppColors.appViolet.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: AppColors.appViolet.withOpacity(0.3),
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.cloud_upload_outlined,
                          size: 36,
                          color: AppColors.appViolet,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Select Document',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.appViolet,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Supported: PDF, JPG, PNG, DOC, XLS',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: AppColors.textGrey3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 12.0),
            ],
          ),
        ),
        actions: [
          CustomElevatedButton(
            buttonText: 'Cancel',
            onPressed: isSavingNow
                ? null
                : () {
                    reportUploadProvider.clearFile();
                    customerDetailsProvider.clearRecieptDetails();
                    Navigator.of(context).pop();
                  },
            backgroundColor: AppColors.whiteColor,
            borderColor: AppColors.appViolet,
            textColor: AppColors.appViolet,
          ),
          CustomElevatedButton(
            buttonText: isSavingNow ? 'Saving...' : 'Save',
            isLoading: isSavingNow,
            onPressed: isSavingNow
                ? null
                : () => _handleSave(
                    customerDetailsProvider,
                    reportUploadProvider,
                    settingsProvider,
                  ),
            backgroundColor: AppColors.appViolet,
            borderColor: AppColors.appViolet,
            textColor: AppColors.whiteColor,
          ),
        ],
      ),
    );
  }
}
