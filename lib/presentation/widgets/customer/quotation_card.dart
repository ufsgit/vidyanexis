import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/controller/customer_details_provider.dart';
import 'package:vidyanexis/controller/drop_down_provider.dart';
import 'package:vidyanexis/controller/models/quotaion_list_model.dart';
import 'package:vidyanexis/controller/models/search_user_details_model.dart';
import 'package:vidyanexis/controller/settings_provider.dart';
import 'package:vidyanexis/controller/side_bar_provider.dart';
import 'package:vidyanexis/http/loader.dart';
import 'package:vidyanexis/presentation/pages/home/edit_quotation_screen.dart';
import 'package:vidyanexis/presentation/widgets/customer/pdf/print_commercial.dart';
import 'package:vidyanexis/presentation/widgets/customer/pdf/print_residential.dart';

import 'package:vidyanexis/presentation/widgets/home/confirmation_dialog_widget.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_outlined_icon_button_widget.dart';
import 'package:vidyanexis/utils/pdf_action_helper.dart';
import 'package:vidyanexis/http/http_urls.dart';
import 'package:vidyanexis/utils/file_downloader.dart';

class QuotationCard extends StatelessWidget {
  final String category;
  final String taskId;
  final String title;
  final String advancePercentage;
  final String deliveryPercentage;
  final String completionPercentage;

  final String statusId;
  final String createdBy;
  final String posted;
  final String status;
  final String servicename;
  final String customerId;
  final String warranty;
  final String terms;
  final String subsidy;
  final List<QuotationDetail> quotation_details;
  final List<BillOfMaterial> bill_of_materials;
  final List<ProductionChartModel> productionChartModel;
  final QuatationListModel? quotation;

  const QuotationCard(
      {super.key,
      required this.category,
      required this.taskId,
      required this.title,
      required this.statusId,
      required this.createdBy,
      required this.posted,
      required this.status,
      required this.servicename,
      required this.customerId,
      required this.warranty,
      required this.terms,
      required this.subsidy,
      required this.quotation_details,
      required this.bill_of_materials,
      required this.advancePercentage,
      required this.deliveryPercentage,
      required this.completionPercentage,
      required this.productionChartModel,
      this.quotation});

  @override
  Widget build(BuildContext context) {
    final customerDetailsProvider =
        context.watch<CustomerDetailsProvider>();
    final settingsprovider = context.watch<SettingsProvider>();
    final sideprovider = context.watch<SidebarProvider>();
    Color statusColor = statusId == "1"
        ? Colors.orange
        : statusId == "2"
            ? Colors.green
            : Colors.red;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      margin: const EdgeInsets.only(bottom: 16.0),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (BuildContext context) {
                return EditQuotationScreen(
                    quotationId: taskId, customerId: customerId);
              },
            ),
          );
        },
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row: Status and Print Icons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Quotation No : ${quotation?.quotationNo ?? ""}",
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.normal,
                      color: AppColors.textGrey3,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox.shrink(),
                  if (quotation != null && quotation!.adminApproval == 1)
                    Row(
                      children: [
                        // Actions Group
                        if (settingsprovider.menuIsViewMap[32] == 1) ...[
                          if (!kIsWeb) ...[
                            IconButton(
                              tooltip: 'Share Quotation 1',
                              icon: Icon(Icons.share,
                                  size: 22, color: AppColors.primaryBlue),
                              onPressed: () async {
                                PdfActionHelper.showShareOptions(
                                  context: context,
                                  title: 'Quotation',
                                  pdfUrl:
                                      '${HttpUrls.getQuotationMasterPdf}?quotation_master_id=${quotation!.quotationMasterId}',
                                  onGenerate: () async {
                                    final bytes = await customerDetailsProvider
                                        .getQuotationMasterPdfBytes(quotation!
                                            .quotationMasterId
                                            .toString());
                                    return bytes ?? Uint8List(0);
                                  },
                                );
                              },
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                            const SizedBox(width: 8),
                          ],
                          IconButton(
                            tooltip: 'Download PDF',
                            icon: const Icon(Icons.download,
                                size: 22,
                                color: Color(0xFF10B981)), // Green for download
                            onPressed: () async {
                              await Loader.showLoader(context);
                              Uint8List? bytes;
                              try {
                                bytes = await customerDetailsProvider
                                    .getQuotationMasterPdfBytes(quotation!
                                        .quotationMasterId
                                        .toString());
                              } catch (e) {
                                debugPrint('Error downloading PDF: $e');
                              } finally {
                                if (context.mounted) {
                                  Loader.stopLoader(context);
                                }
                              }

                              if (!context.mounted) return;
                              if (bytes != null && bytes.isNotEmpty) {
                                final fileName =
                                    'Quotation_${quotation!.quotationNo}.pdf';
                                if (kIsWeb) {
                                  await FileDownloader.saveFile(
                                      bytes, fileName);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content:
                                            Text('Downloaded successfully'),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                  }
                                } else if (Platform.isAndroid) {
                                  try {
                                    await FileDownloader.saveFile(
                                        bytes, fileName);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                              'Downloaded to Downloads folder'),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    await Printing.sharePdf(
                                        bytes: bytes, filename: fileName);
                                  }
                                } else {
                                  await Printing.sharePdf(
                                      bytes: bytes, filename: fileName);
                                }
                              } else {
                                final err =
                                    customerDetailsProvider.lastQuotationPdfError;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      err != null
                                          ? 'Failed to download quotation PDF: $err'
                                          : 'Failed to download quotation PDF. Please try again.',
                                    ),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            },
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          IconButton(
                            tooltip: 'Print Quotation 1',
                            icon: Icon(Icons.print,
                                size: 22, color: AppColors.primaryBlue),
                            // onPressed: () async {
                            //   Loader.showLoader(context);
                            //   try {
                            //     await customerDetailsProvider
                            //         .getQuotationMasterPdf(
                            //             quotation!.quotationMasterId.toString(),
                            //             quotation!.quotationNo,
                            //             context);
                            //   } finally {
                            //     Loader.stopLoader(context);
                            //   }
                            // },
                            onPressed: () async {
                              await Loader.showLoader(context);
                              Uint8List? bytes;
                              try {
                                bytes = await customerDetailsProvider
                                    .getQuotationMasterPdfBytes(quotation!
                                        .quotationMasterId
                                        .toString());
                              } finally {
                                if (context.mounted) {
                                  Loader.stopLoader(context);
                                }
                              }
                              if (!context.mounted) return;
                              if (bytes != null && bytes.isNotEmpty) {
                                await Printing.layoutPdf(
                                  onLayout: (format) async => bytes!,
                                  name:
                                      'Quotation_${quotation!.quotationMasterId}',
                                );
                              } else {
                                final err =
                                    customerDetailsProvider.lastQuotationPdfError;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      err != null
                                          ? 'Failed to load quotation PDF: $err'
                                          : 'Failed to load quotation PDF for printing.',
                                    ),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            },
                          ),
                        ],
                        //New Print
                        if (settingsprovider.menuIsViewMap[267] == 1) ...[
                          IconButton(
                            tooltip: 'Print PDF',
                            icon: Icon(Icons.print_outlined,
                                size: 22, color: AppColors.btnRed),
                            onPressed: () async {
                              int masterId = quotation!.quotationMasterId;
                              final prefs =
                                  await SharedPreferences.getInstance();
                              final String companyCode =
                                  prefs.getString('company_code') ?? '';
                              final url = Uri.parse(
                                'https://pdfgenerator.ufstech.net.in/$companyCode.html?id=$masterId',
                              );

                              if (await canLaunchUrl(url)) {
                                await launchUrl(
                                  url,
                                  mode: LaunchMode
                                      .externalApplication, // opens in browser
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('Could not open PDF')),
                                );
                              }
                            },
                          ),
                        ],
                        if (settingsprovider.menuIsViewMap[55] == 1) ...[
                          if (!kIsWeb)
                            IconButton(
                              tooltip: 'Share Secondary PDF',
                              icon: Icon(Icons.share_outlined,
                                  size: 22, color: AppColors.primaryBlue),
                              onPressed: () async {
                                PdfActionHelper.showShareOptions(
                                  context: context,
                                  title: quotation?.quotationTypeId == 2
                                      ? 'Commercial PDF'
                                      : 'Residential PDF',
                                  onGenerate: () async {
                                    await Loader.showLoader(context);
                                    await customerDetailsProvider
                                        .getQuatationListByMasterId(
                                            quotation!.quotationMasterId
                                                .toString(),
                                            context);
                                    await customerDetailsProvider
                                        .fetchLeadDetails(customerId, context);
                                    await settingsprovider.getCompanyDetails();
                                    Loader.stopLoader(context);

                                    if (settingsprovider
                                            .companyDetails.isNotEmpty &&
                                        (customerDetailsProvider
                                                .leadDetails?.isNotEmpty ??
                                            false) &&
                                        customerDetailsProvider
                                            .quotationListByMaster.isNotEmpty) {
                                      if (quotation?.quotationTypeId == 2) {
                                        return await generateCommercialPDFBytes(
                                              context: context,
                                              companyDetails: settingsprovider
                                                  .companyDetails[0],
                                              customerDetails:
                                                  customerDetailsProvider
                                                      .leadDetails![0],
                                              quotationData:
                                                  customerDetailsProvider
                                                      .quotationListByMaster[0],
                                            ) ??
                                            Uint8List(0);
                                      } else {
                                        return await generateResidentialPDFBytes(
                                              context: context,
                                              companyDetails: settingsprovider
                                                  .companyDetails[0],
                                              customerDetails:
                                                  customerDetailsProvider
                                                      .leadDetails![0],
                                              quotationData:
                                                  customerDetailsProvider
                                                      .quotationListByMaster[0],
                                            ) ??
                                            Uint8List(0);
                                      }
                                    }
                                    return Uint8List(0);
                                  },
                                );
                              },
                            ),
                          IconButton(
                            tooltip: quotation?.quotationTypeId == 2
                                ? 'Download Commercial PDF'
                                : 'Download Residential PDF',
                            icon: const Icon(Icons.download_outlined,
                                size: 22, color: Color(0xFF10B981)),
                            onPressed: () async {
                              await Loader.showLoader(context);
                              try {
                                await customerDetailsProvider
                                    .getQuatationListByMasterId(
                                        quotation!.quotationMasterId.toString(),
                                        context);
                                await customerDetailsProvider.fetchLeadDetails(
                                    customerId, context);
                                await settingsprovider.getCompanyDetails();

                                if (settingsprovider
                                        .companyDetails.isNotEmpty &&
                                    (customerDetailsProvider
                                            .leadDetails?.isNotEmpty ??
                                        false) &&
                                    customerDetailsProvider
                                        .quotationListByMaster.isNotEmpty) {
                                  Uint8List? bytes;
                                  if (quotation?.quotationTypeId == 2) {
                                    bytes = await generateCommercialPDFBytes(
                                      context: context,
                                      companyDetails:
                                          settingsprovider.companyDetails[0],
                                      customerDetails: customerDetailsProvider
                                          .leadDetails![0],
                                      quotationData: customerDetailsProvider
                                          .quotationListByMaster[0],
                                    );
                                  } else {
                                    bytes = await generateResidentialPDFBytes(
                                      context: context,
                                      companyDetails:
                                          settingsprovider.companyDetails[0],
                                      customerDetails: customerDetailsProvider
                                          .leadDetails![0],
                                      quotationData: customerDetailsProvider
                                          .quotationListByMaster[0],
                                    );
                                  }

                                  if (bytes != null && bytes.isNotEmpty) {
                                    final fileName = quotation
                                                ?.quotationTypeId ==
                                            2
                                        ? 'Commercial_${quotation!.quotationMasterId}.pdf'
                                        : 'Residential_${quotation!.quotationMasterId}.pdf';

                                    if (kIsWeb) {
                                      await FileDownloader.saveFile(
                                          bytes, fileName);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content:
                                              Text('Downloaded successfully'),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                    } else if (Platform.isAndroid) {
                                      try {
                                        await FileDownloader.saveFile(
                                            bytes, fileName);
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                                'Downloaded to Downloads folder'),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                      } catch (e) {
                                        await Printing.sharePdf(
                                            bytes: bytes, filename: fileName);
                                      }
                                    } else {
                                      await Printing.sharePdf(
                                          bytes: bytes, filename: fileName);
                                    }
                                  }
                                }
                              } catch (e) {
                                debugPrint('Error downloading PDF: $e');
                              } finally {
                                Loader.stopLoader(context);
                              }
                            },
                          ),
                          IconButton(
                            tooltip: quotation?.quotationTypeId == 2
                                ? 'Print Commercial'
                                : 'Print Residential',
                            icon: Icon(Icons.print_outlined,
                                size: 22, color: AppColors.primaryBlue),
                            onPressed: () async {
                              await Loader.showLoader(context);
                              try {
                                await customerDetailsProvider
                                    .getQuatationListByMasterId(
                                        quotation!.quotationMasterId.toString(),
                                        context);
                                await customerDetailsProvider.fetchLeadDetails(
                                    customerId, context);
                                await settingsprovider.getCompanyDetails();
                              } finally {
                                if (context.mounted) {
                                  Loader.stopLoader(context);
                                }
                              }

                              if (!context.mounted) return;
                              if (settingsprovider.companyDetails.isNotEmpty &&
                                  (customerDetailsProvider
                                          .leadDetails?.isNotEmpty ??
                                      false) &&
                                  customerDetailsProvider
                                      .quotationListByMaster.isNotEmpty) {
                                if (quotation?.quotationTypeId == 2) {
                                  printCommercialPDFs(
                                      context: context,
                                      companyDetails:
                                          settingsprovider.companyDetails[0],
                                      customerDetails: customerDetailsProvider
                                          .leadDetails![0],
                                      quotationData: customerDetailsProvider
                                          .quotationListByMaster[0]);
                                } else {
                                  printResidentialPDFs(
                                      context: context,
                                      companyDetails:
                                          settingsprovider.companyDetails[0],
                                      customerDetails: customerDetailsProvider
                                          .leadDetails![0],
                                      quotationData: customerDetailsProvider
                                          .quotationListByMaster[0]);
                                }
                              }
                            },
                          ),
                        ],
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 12.0),
              // Title
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textBlack,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 8),
              // Amount
              Row(
                children: [
                  const Text(
                    'Net Cost:',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    NumberFormat.currency(
                            locale: 'en_IN', symbol: '₹ ', decimalDigits: 2)
                        .format(
                            double.tryParse(quotation?.netTotal ?? '0') ?? 0.0),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ],
              ),
              const SizedBox(height: 16.0),
              // Action Buttons
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  if (settingsprovider.menuIsEditMap[16] == 1)
                   if (sideprovider.name == 'Lead /' ||
                        settingsprovider.menuIsViewMap[215] == 1)
                    CustomOutlinedSvgButton(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      onPressed: () async {
                        await customerDetailsProvider
                            .getQuatationListByMasterId(taskId, context);
                        final quotaion =
                            customerDetailsProvider.quotationListByMaster.first;

                        // ---- Population Logic ----
                        customerDetailsProvider.customerId = customerId;
                        customerDetailsProvider.qproductnameController.text =
                            title;
                        customerDetailsProvider.advanceController.text =
                            advancePercentage;
                        customerDetailsProvider.deliveryController.text =
                            deliveryPercentage;
                        customerDetailsProvider.workCompletionController.text =
                            completionPercentage;
                        customerDetailsProvider.qsubsidyAmountController.text =
                            subsidy;
                        customerDetailsProvider.qwarrentyController.text =
                            warranty;
                        customerDetailsProvider
                            .qtermsConditionsController.text = terms;
                        customerDetailsProvider.quotationDescriptionController
                            .text = quotaion.description;
                        customerDetailsProvider.quotationDescription2Controller
                            .text = quotaion.description2;
                        customerDetailsProvider.quotationDescription3Controller
                            .text = quotaion.description3;
                        customerDetailsProvider.rejectionReasonController.text =
                            quotaion.rejectionReason;

                        // ---- STATUS ----
                        customerDetailsProvider.selectedQuotationStatus =
                            quotaion.quotationStatusId;
                        customerDetailsProvider.selectedQuotationStatusName =
                            quotaion.quotationStatusName;

                        // ---- FEES ----
                        customerDetailsProvider.registrationFeeController.text =
                            quotaion.ksebRegistrationFee.toString();
                        customerDetailsProvider.feasibilityFeeController.text =
                            quotaion.ksebFeasibilityFee.toString();
                        customerDetailsProvider.systemPriceController.text =
                            quotaion.ksebSystemPrice.toString();
                        customerDetailsProvider.additionalStructureController
                            .text = quotaion.additionalStructure.toString();

                        // ---- TOTALS ----
                        customerDetailsProvider.subtotalController.text =
                            quotaion.totalAmount.toString();
                        customerDetailsProvider.totalController.text =
                            quotaion.netTotal.toString();

                        // ---- ITEMS ----
                        customerDetailsProvider
                            .updateItemsFromQuotationDetailsNew(
                          quotaion.quotationDetails,
                          quotaion.billOfMaterials,
                          quotaion.productionChart,
                          quotaion.structureMaterials,
                        );

                        // ---- GST ----
                        final taxable =
                            double.tryParse(quotaion.taxableAmount) ?? 0;
                        final gst = double.tryParse(quotaion.gstAmount) ?? 0;
                        final gstPer = double.tryParse(quotaion.gstPer) ?? 0;

                        customerDetailsProvider.gstTaxableAmountController
                            .text = taxable.toStringAsFixed(2);
                        customerDetailsProvider.cgstTaxableAmountController
                            .text = (taxable / 2).toStringAsFixed(2);
                        customerDetailsProvider.sgstTaxableAmountController
                            .text = (taxable / 2).toStringAsFixed(2);

                        customerDetailsProvider.totalGstAmountController.text =
                            gst.toStringAsFixed(2);
                        customerDetailsProvider.totalCgstAmountController.text =
                            (gst / 2).toStringAsFixed(2);
                        customerDetailsProvider.totalSgstAmountController.text =
                            (gst / 2).toStringAsFixed(2);

                        customerDetailsProvider.totalGstPerController.text =
                            gstPer.toStringAsFixed(2);
                        customerDetailsProvider.totalCgstPerController.text =
                            (gstPer / 2).toStringAsFixed(2);
                        customerDetailsProvider.totalSgstPerController.text =
                            (gstPer / 2).toStringAsFixed(2);

                        // ---- QUOTATION TYPE ----
                        customerDetailsProvider.quotationTypeController.text =
                            quotaion.quotationTypeName;
                        customerDetailsProvider.selectedQuotationType =
                            quotaion.quotationTypeId;

                        // ---- CABLE DETAILS ----
                        customerDetailsProvider.cableStructureController.text =
                            quotaion.cableStructure;
                        customerDetailsProvider.cableTypeController.text =
                            quotaion.cableType;
                        customerDetailsProvider.cableShortCircuitTempController
                            .text = quotaion.cableShortCircuitTemp;
                        customerDetailsProvider.cableStandardController.text =
                            quotaion.cableStandard;
                        customerDetailsProvider.cableConductorClassController
                            .text = quotaion.cableConductorClass;
                        customerDetailsProvider.cableMaterialController.text =
                            quotaion.cableMaterial;
                        customerDetailsProvider.cableProtectionController.text =
                            quotaion.cableProtection;
                        customerDetailsProvider.cableWarrantyController.text =
                            quotaion.cableWarranty;
                        customerDetailsProvider.cableTensileStrengthController
                            .text = quotaion.cableTensileStrength;

                        // ---- OTHER DETAILS ----
                        customerDetailsProvider.plantCapacityController.text =
                            quotaion.plantCapacity;
                        customerDetailsProvider.moduleTechnologiesController
                            .text = quotaion.moduleTechnologies;
                        customerDetailsProvider
                            .mountingStructureTechnologiesController
                            .text = quotaion.mountingStructureTechnologies;
                        customerDetailsProvider.projectSchemeController.text =
                            quotaion.projectScheme;
                        customerDetailsProvider.powerEvacuationController.text =
                            quotaion.powerEvacuation;
                        customerDetailsProvider.areaApproximateController.text =
                            quotaion.areaApproximate;
                        customerDetailsProvider
                            .solarPlantOutputConnectionController
                            .text = quotaion.solarPlantOutputConnection;
                        customerDetailsProvider.schemeController.text =
                            quotaion.scheme;
                        customerDetailsProvider.qvalidityController.text =
                            quotaion.validity;
                        customerDetailsProvider.qtendorNumberController.text =
                            quotaion.tendorNumber;
                        customerDetailsProvider.paymentTermsController.text =
                            quotaion.paymentTermsName;
                        customerDetailsProvider.incoTermsController.text =
                            quotaion.incoTerms;
                        customerDetailsProvider.shippingChargesController.text =
                            quotaion.shippingCharges;
                        customerDetailsProvider.totalAdCESSController.text =
                            quotaion.otherTax;
                        customerDetailsProvider.totalCgstAmountController.text =
                            quotaion.totalCgstAmount;
                        customerDetailsProvider.totalSgstAmountController.text =
                            quotaion.totalSgstAmount;

                        customerDetailsProvider.selectedBranchId =
                            quotaion.branchId;

                        customerDetailsProvider.commercialItems =
                            quotaion.commercialItems;

                        customerDetailsProvider.scopeOfWorkItems =
                            quotaion.scopeOfWorkItems;

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (BuildContext context) {
                              return EditQuotationScreen(
                                  quotationId: taskId, customerId: customerId);
                            },
                          ),
                        );
                      },
                      svgPath: 'assets/images/Edit.svg',
                      label: 'Edit',
                      breakpoint: 300,
                      foregroundColor: AppColors.primaryBlue,
                      backgroundColor: Colors.white,
                      borderSide: BorderSide(color: AppColors.primaryBlue),
                    ),
                  if (settingsprovider.menuIsDeleteMap[16] == 1)
                    CustomOutlinedSvgButton(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      onPressed: () {
                        final rootNavigator =
                            Navigator.of(context, rootNavigator: true);
                        showConfirmationDialog(
                          context: context,
                          title: 'Delete Quotation',
                          content:
                              'Are you sure you want to delete this quotation?',
                          isLoading: customerDetailsProvider.isDeleteLoading,
                          onCancel: () {
                            if (rootNavigator.canPop()) {
                              rootNavigator.pop();
                            }
                          },
                          onConfirm: () async {
                            await customerDetailsProvider.deleteQuotation(
                                taskId, customerId, context);
                            if (rootNavigator.canPop()) {
                              rootNavigator.pop();
                            }
                          },
                        );
                      },
                      svgPath: 'assets/images/Delete.svg',
                      label: 'Delete',
                      breakpoint: 300,
                      foregroundColor: Colors.red,
                      backgroundColor: Colors.red.withOpacity(0.05),
                      borderSide: const BorderSide(color: Colors.red),
                    ),
                  CustomOutlinedSvgButton(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    onPressed: () async {
                      if (customerDetailsProvider
                          .hasPendingApprovalQuotation()) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Approval pending quotations are there , please clear that'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }
                      await customerDetailsProvider.getQuatationListByMasterId(
                          taskId, context);
                      final quotaion =
                          customerDetailsProvider.quotationListByMaster.first;

                      // ---- Population Logic ----
                      customerDetailsProvider.customerId = customerId;
                      customerDetailsProvider.qproductnameController.text =
                          title;
                      customerDetailsProvider.advanceController.text =
                          advancePercentage;
                      customerDetailsProvider.deliveryController.text =
                          deliveryPercentage;
                      customerDetailsProvider.workCompletionController.text =
                          completionPercentage;
                      customerDetailsProvider.qsubsidyAmountController.text =
                          subsidy;
                      customerDetailsProvider.qwarrentyController.text =
                          warranty;
                      customerDetailsProvider.qtermsConditionsController.text =
                          terms;
                      customerDetailsProvider.quotationDescriptionController
                          .text = quotaion.description;
                      customerDetailsProvider.quotationDescription2Controller
                          .text = quotaion.description2;
                      customerDetailsProvider.quotationDescription3Controller
                          .text = quotaion.description3;

                      // ---- STATUS ----
                      customerDetailsProvider.selectedQuotationStatus =
                          quotaion.quotationStatusId;
                      customerDetailsProvider.selectedQuotationStatusName =
                          quotaion.quotationStatusName;

                      // ---- FEES ----
                      customerDetailsProvider.registrationFeeController.text =
                          quotaion.ksebRegistrationFee.toString();
                      customerDetailsProvider.feasibilityFeeController.text =
                          quotaion.ksebFeasibilityFee.toString();
                      customerDetailsProvider.systemPriceController.text =
                          quotaion.ksebSystemPrice.toString();
                      customerDetailsProvider.additionalStructureController
                          .text = quotaion.additionalStructure.toString();

                      // ---- TOTALS ----
                      customerDetailsProvider.subtotalController.text =
                          quotaion.totalAmount.toString();
                      customerDetailsProvider.totalController.text =
                          quotaion.netTotal.toString();

                      // ---- ITEMS ----
                      customerDetailsProvider
                          .updateItemsFromQuotationDetailsNew(
                        quotaion.quotationDetails,
                        quotaion.billOfMaterials,
                        quotaion.productionChart,
                        quotaion.structureMaterials,
                      );

                      // ---- GST ----
                      final taxable =
                          double.tryParse(quotaion.taxableAmount) ?? 0;
                      final gst = double.tryParse(quotaion.gstAmount) ?? 0;
                      final gstPer = double.tryParse(quotaion.gstPer) ?? 0;

                      customerDetailsProvider.gstTaxableAmountController.text =
                          taxable.toStringAsFixed(2);
                      customerDetailsProvider.cgstTaxableAmountController.text =
                          (taxable / 2).toStringAsFixed(2);
                      customerDetailsProvider.sgstTaxableAmountController.text =
                          (taxable / 2).toStringAsFixed(2);

                      customerDetailsProvider.totalGstAmountController.text =
                          gst.toStringAsFixed(2);
                      customerDetailsProvider.totalCgstAmountController.text =
                          (gst / 2).toStringAsFixed(2);
                      customerDetailsProvider.totalSgstAmountController.text =
                          (gst / 2).toStringAsFixed(2);

                      customerDetailsProvider.totalGstPerController.text =
                          gstPer.toStringAsFixed(2);
                      customerDetailsProvider.totalCgstPerController.text =
                          (gstPer / 2).toStringAsFixed(2);
                      customerDetailsProvider.totalSgstPerController.text =
                          (gstPer / 2).toStringAsFixed(2);

                      // ---- QUOTATION TYPE ----
                      customerDetailsProvider.quotationTypeController.text =
                          quotaion.quotationTypeName;
                      customerDetailsProvider.selectedQuotationType =
                          quotaion.quotationTypeId;

                      // ---- CABLE DETAILS ----
                      customerDetailsProvider.cableStructureController.text =
                          quotaion.cableStructure;
                      customerDetailsProvider.cableTypeController.text =
                          quotaion.cableType;
                      customerDetailsProvider.cableShortCircuitTempController
                          .text = quotaion.cableShortCircuitTemp;
                      customerDetailsProvider.cableStandardController.text =
                          quotaion.cableStandard;
                      customerDetailsProvider.cableConductorClassController
                          .text = quotaion.cableConductorClass;
                      customerDetailsProvider.cableMaterialController.text =
                          quotaion.cableMaterial;
                      customerDetailsProvider.cableProtectionController.text =
                          quotaion.cableProtection;
                      customerDetailsProvider.cableWarrantyController.text =
                          quotaion.cableWarranty;
                      customerDetailsProvider.cableTensileStrengthController
                          .text = quotaion.cableTensileStrength;

                      // ---- OTHER DETAILS ----
                      customerDetailsProvider.plantCapacityController.text =
                          quotaion.plantCapacity;
                      customerDetailsProvider.moduleTechnologiesController
                          .text = quotaion.moduleTechnologies;
                      customerDetailsProvider
                          .mountingStructureTechnologiesController
                          .text = quotaion.mountingStructureTechnologies;
                      customerDetailsProvider.projectSchemeController.text =
                          quotaion.projectScheme;
                      customerDetailsProvider.powerEvacuationController.text =
                          quotaion.powerEvacuation;
                      customerDetailsProvider.areaApproximateController.text =
                          quotaion.areaApproximate;
                      customerDetailsProvider
                          .solarPlantOutputConnectionController
                          .text = quotaion.solarPlantOutputConnection;
                      customerDetailsProvider.schemeController.text =
                          quotaion.scheme;
                      customerDetailsProvider.qvalidityController.text =
                          quotaion.validity;
                      customerDetailsProvider.qtendorNumberController.text =
                          quotaion.tendorNumber;
                      customerDetailsProvider.paymentTermsController.text =
                          quotaion.paymentTermsName;
                      customerDetailsProvider.incoTermsController.text =
                          quotaion.incoTerms;
                      customerDetailsProvider.shippingChargesController.text =
                          quotaion.shippingCharges;
                      customerDetailsProvider.totalAdCESSController.text =
                          quotaion.otherTax;
                      customerDetailsProvider.totalCgstAmountController.text =
                          quotaion.totalCgstAmount;
                      customerDetailsProvider.totalSgstAmountController.text =
                          quotaion.totalSgstAmount;

                      customerDetailsProvider.selectedBranchId =
                          quotaion.branchId;

                      customerDetailsProvider.commercialItems =
                          quotaion.commercialItems;

                      customerDetailsProvider.scopeOfWorkItems =
                          quotaion.scopeOfWorkItems;

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (BuildContext context) {
                            return EditQuotationScreen(
                                quotationId: taskId,
                                customerId: customerId,
                                isDuplicate: true);
                          },
                        ),
                      );
                    },
                    svgPath: 'assets/images/Reports.svg',
                    label: 'Duplicate',
                    breakpoint: 300,
                    foregroundColor: AppColors.darkGreen,
                    backgroundColor: Colors.white,
                    borderSide: BorderSide(color: AppColors.darkGreen),
                  ),
                  if (settingsprovider.menuIsViewMap[193] == 1)
                    CustomOutlinedSvgButton(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      onPressed: quotation?.isConverted == 1
                          ? null
                          : () async {
                              await customerDetailsProvider
                                  .checkQuotationConvert(
                                taskId,
                                context,
                                customerId,
                              );
                            },
                      svgPath: 'assets/images/flow.svg',
                      label:
                          quotation?.isConverted == 1 ? 'Converted' : 'Convert',
                      breakpoint: 300,
                      foregroundColor: quotation?.isConverted == 1
                          ? Colors.grey
                          : Colors.teal,
                      backgroundColor: Colors.white,
                      borderSide: BorderSide(
                          color: quotation?.isConverted == 1
                              ? Colors.grey
                              : Colors.teal),
                    ),
                ],
              ),
              if (quotation != null) ...[
                const SizedBox(height: 16),
                if (quotation!.adminApproval == 1)
                  Builder(
                    builder: (context) {
                      String approverName = "admin";
                      if (quotation!.approvedByName?.isNotEmpty == true) {
                        approverName = quotation!.approvedByName!;
                      }
                      return Row(
                        children: [
                          const Icon(Icons.check,
                              color: Colors.green, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Approved by $approverName',
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      );
                    },
                  )
                else if (quotation!.adminApproval == 2 ||
                    quotation!.isRejected == 1 ||
                    (quotation!.rejectionReason != null &&
                        quotation!.rejectionReason!.trim().isNotEmpty))
                  Builder(
                    builder: (context) {
                      String rejecterName = "admin";
                      if (quotation!.rejectedByName?.isNotEmpty == true) {
                        rejecterName = quotation!.rejectedByName!;
                      } else if (quotation!.rejectedBy != null &&
                          quotation!.rejectedBy!.trim().isNotEmpty) {
                        try {
                          final dropDownProvider =
                              context.read<DropDownProvider>();
                          final staff =
                              dropDownProvider.searchUserDetails.firstWhere(
                            (s) =>
                                s.userDetailsId.toString() ==
                                quotation!.rejectedBy.toString(),
                            orElse: () => SearchUserDetails(
                                userDetailsId: 0, userDetailsName: ''),
                          );
                          if (staff.userDetailsName.isNotEmpty) {
                            rejecterName = staff.userDetailsName;
                          }
                        } catch (_) {}
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.cancel_outlined,
                                  color: Colors.red, size: 20),
                              const SizedBox(width: 6),
                              Text(
                                'Rejected by $rejecterName',
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          if (quotation!.rejectionReason != null &&
                              quotation!.rejectionReason!
                                  .trim()
                                  .isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              '${quotation!.rejectionReason}',
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  )
                else
                  Row(
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Approval',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            'Pending',
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      if (settingsprovider.menuIsViewMap[189] == 1) ...[
                        const SizedBox(width: 16),
                        ElevatedButton(
                          onPressed: () async {
                            final success = await customerDetailsProvider
                                .updateQuotationApprovalStatus(
                                    taskId, 1, context, customerId);
                            if (success && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content:
                                        Text('Status updated to Approved')),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text('Approve'),
                        ),
                      ],
                      if (settingsprovider.menuIsViewMap[192] == 1) ...[
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            _showRejectionDialog(context, taskId, customerId,
                                customerDetailsProvider);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text('Reject'),
                        ),
                      ],
                    ],
                  ),
              ],
              const Divider(height: 32),
              // Footer
              Row(
                children: [
                  Text(
                    posted != 'null' && posted.isNotEmpty
                        ? DateFormat('MMM dd, yyyy')
                            .format(DateTime.parse(posted))
                        : '',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '• By: $createdBy',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.navigate_next_outlined,
                    color: Colors.grey,
                    size: 20,
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRejectionDialog(
    BuildContext context,
    String taskId,
    String customerId,
    CustomerDetailsProvider customerDetailsProvider,
  ) {
    final TextEditingController reasonController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          title: Row(
            children: [
              const Icon(Icons.cancel_outlined, color: Colors.red, size: 22),
              const SizedBox(width: 8),
              Text(
                'Reject Quotation',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Please enter the reason for rejection:',
                  style: TextStyle(fontSize: 13, color: Colors.black87),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: reasonController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Enter rejection reason...',
                    hintStyle:
                        const TextStyle(fontSize: 13, color: Colors.grey),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(color: Colors.red),
                    ),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Rejection reason is required';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState?.validate() ?? false) {
                  final reason = reasonController.text.trim();
                  Navigator.pop(dialogContext);
                  final success = await customerDetailsProvider
                      .updateQuotationRejectionStatus(
                          taskId, reason, context, customerId);
                  if (success && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Quotation rejected successfully'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              child: const Text('Reject'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _generateAndPrintPDF(BuildContext context) async {
    try {
      // Option 1: Load a static PDF from assets
      final ByteData assetData =
          await rootBundle.load('assets/images/cygnus.pdf');
      final Uint8List pdfBytes = assetData.buffer.asUint8List();

      await Printing.layoutPdf(
        onLayout: (_) async => pdfBytes,
        name: 'Customer Report',
        format: PdfPageFormat.a4,
      );
    } catch (e) {
      // Show error dialog
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Error'),
          content: Text('Failed to generate or print PDF: $e'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('OK'),
            ),
          ],
        ),
      );
    }
  }
}
