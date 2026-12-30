import 'package:vidyanexis/presentation/widgets/common/custom_filter_button.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vidyanexis/controller/quotation_report_provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/constants/app_styles.dart';
import 'package:vidyanexis/controller/drop_down_provider.dart';
import 'package:vidyanexis/presentation/pages/home/customer_details_page.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_button_widget.dart';
import 'package:vidyanexis/presentation/widgets/home/table_cell.dart';
import 'package:vidyanexis/utils/csv_function.dart';
import 'package:vidyanexis/presentation/widgets/common/common_empty_state.dart';

class QuotationReport extends StatefulWidget {
  final bool fromDashBoard;

  const QuotationReport({super.key, this.fromDashBoard = false});

  @override
  State<QuotationReport> createState() => _QuotationReport();
}

class _QuotationReport extends State<QuotationReport> {
  ScrollController scrollController = ScrollController();
  TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNodeWeb = FocusNode();
  final FocusNode searchFocusNodeMobile = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final reportsProvider =
          context.read<QuotationReportProvider>();
      reportsProvider.setDateFilter('Today');
      reportsProvider.selectDateFilterOption(1); // 1 is 'Today' index
      reportsProvider.getQuotationReports(context);
      final provider = context.read<DropDownProvider>();
      provider.getAMCStatus(context);
      provider.getUserDetails(context);
      provider.getTaskType(context);
      provider.getFollowUpStatus(context, "1");
    });
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DropDownProvider>();
    final reportsProvider = context.watch<QuotationReportProvider>();
    return Scaffold(
      key: _scaffoldKey,
      appBar: !AppStyles.isWebScreen(context)
          ? AppBar(
              surfaceTintColor: AppColors.scaffoldColor,
              backgroundColor: AppColors.whiteColor,
              title: const Text(
                'Quotation Report',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : null,
      body: Container(
        color: Colors.grey[50],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            AppStyles.isWebScreen(context)
                ? Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        // Header
                        if (!widget.fromDashBoard)
                          Padding(
                            padding: const EdgeInsets.only(right: 12.0),
                            child: Builder(
                              builder: (context) => IconButton(
                                onPressed: () {
                                  ScaffoldState? parent;
                                  context.visitAncestorElements((element) {
                                    if (element is StatefulElement &&
                                        element.state is ScaffoldState) {
                                      ScaffoldState scaffold =
                                          element.state as ScaffoldState;
                                      if (scaffold.hasDrawer) {
                                        parent = scaffold;
                                        return false;
                                      }
                                    }
                                    return true;
                                  });
                                  parent?.openDrawer();
                                },
                                icon: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondaryBlue
                                        .withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Icon(
                                    Icons.sort,
                                    size: 20,
                                    color: AppColors.textBlue800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (widget.fromDashBoard)
                          InkWell(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Icon(
                              Icons.arrow_back,
                              size: 24,
                              color: Color(0xFF152D70),
                            ),
                          ),
                        if (widget.fromDashBoard)
                          const SizedBox(
                            width: 8,
                          ),
                        const Text(
                          'Quotation Report',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Flexible(child: Container()),
                        Container(
                          width: 280,
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                                color: const Color(0xFFCBD5E1), width: 1.0),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: searchController,
                            focusNode: searchFocusNodeWeb,
                            textAlignVertical: TextAlignVertical.center,
                            onTap: () {
                              Future.microtask(() {
                                if (searchController.text.isNotEmpty &&
                                    searchController.selection.baseOffset ==
                                        0 &&
                                    searchController.selection.extentOffset ==
                                        searchController.text.length) {
                                  searchController.selection =
                                      TextSelection.collapsed(
                                          offset: searchController.text.length);
                                }
                              });
                            },
                            onSubmitted: (query) {
                              reportsProvider.setQuotationSearch(
                                query,
                                reportsProvider.fromDateS,
                                reportsProvider.toDateS,
                                reportsProvider.Status,
                              );
                              reportsProvider.getQuotationReports(context);
                            },
                            decoration: InputDecoration(
                              hintText: 'Search here....',
                              hintStyle: GoogleFonts.plusJakartaSans(
                                color: const Color(0xFF94A3B8),
                                fontSize: 13,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 10),
                              suffixIcon: GestureDetector(
                                onTap: () {
                                  reportsProvider.setQuotationSearch(
                                    searchController.text,
                                    reportsProvider.fromDateS,
                                    reportsProvider.toDateS,
                                    reportsProvider.Status,
                                  );
                                  reportsProvider.getQuotationReports(context);
                                },
                                child: const Icon(Icons.search,
                                    color: Color(0xFF64748B), size: 18),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        CustomFilterButton(
                          onPressed: () {
                            reportsProvider.toggleFilter();
                            print(reportsProvider.isFilter);
                          },
                          isFilter: reportsProvider.isFilter,
                        ),
                        const SizedBox(width: 16),
                        CustomElevatedButton(
                          onPressed: () {
                            exportToExcel(
                              headers: [
                                'Customer Name',
                                'Created By',
                                'Product Name',
                                'Phone No',
                                'Date',
                                'Status'
                              ],
                              data:
                                  reportsProvider.quotationReports.map((task) {
                                return {
                                  'Customer Name': task.customerName ?? '',
                                  'Created By': task.createdByName ?? '',
                                  'Product Name': task.productName ?? '',
                                  'Phone No': task.phoneNumber.toString(),
                                  'Date': task.entryDate!.isNotEmpty
                                      ? DateFormat('dd MMM yyyy').format(
                                          DateTime.parse(
                                              task.entryDate.toString() ?? ''))
                                      : '',
                                  'Status': task.quotationStatusName ?? '',
                                };
                              }).toList(),
                              fileName: 'Quotation_Report',
                            );
                          },
                          buttonText: 'Export to Excel',
                          textColor: AppColors.whiteColor,
                          borderColor: AppColors.primaryBlue,
                          backgroundColor: AppColors.primaryBlue,
                          radius: 4,
                        )
                      ],
                    ),
                  )
                // mobile
                : Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12.0, vertical: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        Column(
                          children: [
                            Container(
                              width: 280,
                              height: 38,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                    color: const Color(0xFFCBD5E1), width: 1.0),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.02),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: TextField(
                                controller: searchController,
                                focusNode: searchFocusNodeWeb,
                                textAlignVertical: TextAlignVertical.center,
                                onTap: () {
                                  Future.microtask(() {
                                    if (searchController.text.isNotEmpty &&
                                        searchController.selection.baseOffset ==
                                            0 &&
                                        searchController
                                                .selection.extentOffset ==
                                            searchController.text.length) {
                                      searchController.selection =
                                          TextSelection.collapsed(
                                              offset:
                                                  searchController.text.length);
                                    }
                                  });
                                },
                                onSubmitted: (query) {
                                  reportsProvider.setQuotationSearch(
                                    query,
                                    reportsProvider.fromDateS,
                                    reportsProvider.toDateS,
                                    reportsProvider.Status,
                                  );
                                  reportsProvider.getQuotationReports(context);
                                },
                                decoration: InputDecoration(
                                  hintText: 'Search here....',
                                  hintStyle: GoogleFonts.plusJakartaSans(
                                    color: const Color(0xFF94A3B8),
                                    fontSize: 13,
                                  ),
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 10),
                                  suffixIcon: GestureDetector(
                                    onTap: () {
                                      reportsProvider.setQuotationSearch(
                                        searchController.text,
                                        reportsProvider.fromDateS,
                                        reportsProvider.toDateS,
                                        reportsProvider.Status,
                                      );
                                      reportsProvider
                                          .getQuotationReports(context);
                                    },
                                    child: const Icon(Icons.search,
                                        color: Color(0xFF64748B), size: 18),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                CustomFilterButton(
                                  onPressed: () {
                                    reportsProvider.toggleFilter();
                                  },
                                  isFilter: reportsProvider.isFilter,
                                ),
                                const SizedBox(width: 10),
                                CustomElevatedButton(
                                  onPressed: () {
                                    exportToExcel(
                                      headers: [
                                        'Customer Name',
                                        'Email',
                                        'Product Name',
                                        'Total',
                                        'Date',
                                        'Status'
                                      ],
                                      data: reportsProvider.quotationReports
                                          .map((task) {
                                        return {
                                          'Customer Name': task.customerName,
                                          'Email': task.customerName,
                                          'Product Name': task.productName,
                                          'Total': task.netTotal,
                                          'Date': task.entryDate!.isNotEmpty
                                              ? DateFormat('dd MMM yyyy')
                                                  .format(DateTime.parse(
                                                      task.entryDate!))
                                              : '',
                                          'Status': task.quotationStatusName,
                                        };
                                      }).toList(),
                                      fileName: 'Quotation_Report',
                                    );
                                  },
                                  buttonText: 'Export to Excel',
                                  textColor: AppColors.whiteColor,
                                  borderColor: AppColors.primaryBlue,
                                  backgroundColor: AppColors.primaryBlue,
                                  radius: 4,
                                )
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
            if (reportsProvider.isFilter)
              AppStyles.isWebScreen(context)
                  ? Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16.0),
                      padding: const EdgeInsets.all(10.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                            color: const Color(0xFFCBD5E1), width: 1.0),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 250,
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                  color: reportsProvider.selectedStatus !=
                                              null &&
                                          reportsProvider.selectedStatus != 0
                                      ? AppColors.primaryBlue
                                      : Colors.grey[300]!),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Status: ', style: TextStyle(fontSize: 13, color: Colors.black54)),
                                Expanded(child: DropdownButton<int>(
                                  isExpanded: true,
                                  value: reportsProvider.selectedStatus,
                                  hint: const Text('All'),
                                  items: [
                                        const DropdownMenuItem<int>(
                                          value:
                                              0, // Use 0 or null to represent "All"
                                          child: Text(
                                            'All',
                                            style: TextStyle(fontSize: 14),
                                          ),
                                        ),
                                      ] +
                                      const [
                                        DropdownMenuItem<int>(
                                          value: 1,
                                          child: Text('Pending'),
                                        ),
                                        DropdownMenuItem<int>(
                                          value: 3,
                                          child: Text('Rejected'),
                                        ),
                                        DropdownMenuItem<int>(
                                          value: 2,
                                          child: Text('Approved'),
                                        ),
                                      ],
                                  onChanged: (int? newValue) {
                                    if (newValue != null) {
                                      reportsProvider.setStatus(
                                          newValue); // Update the status in the provider
                                    }
                                    String status = reportsProvider
                                        .selectedStatus
                                        .toString();
                                    String assignedTo =
                                        reportsProvider.selectedUser.toString();
                                    String fromDate =
                                        reportsProvider.formattedFromDate;
                                    String toDate =
                                        reportsProvider.formattedToDate;
                                    String taskType = reportsProvider
                                        .selectedTaskType
                                        .toString();
                                    print(
                                        'Selected Status: $status, Selected From Date: $fromDate,Selected To Date: $toDate');
                                    reportsProvider.setQuotationSearch(
                                      reportsProvider.Search,
                                      fromDate,
                                      toDate,
                                      status,
                                    );
                                    reportsProvider
                                        .getQuotationReports(context);
                                  },
                                  underline: Container(),
                                  isDense: true,
                                  iconSize: 18,
                                ),)
                              ],
                            ),
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          GestureDetector(
                            onTap: () {
                              onClickTopButton(context);
                            },
                            child: Container(
                              width: 250,
                              height: 40,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                    color: reportsProvider.fromDate != null ||
                                            reportsProvider.toDate != null
                                        ? AppColors.primaryBlue
                                        : Colors.grey[300]!),
                              ),
                                                            child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  if (reportsProvider.fromDate == null &&
                                      reportsProvider.toDate == null)
                                    const Expanded(
                                      child: Text('Date: All',
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(fontSize: 13, color: Colors.black87)),
                                    ),
                                  if (reportsProvider.fromDate != null &&
                                      reportsProvider.toDate != null)
                                    Expanded(
                                      child: Text(
                                          'Date : ${reportsProvider.formattedFromDate} - ${reportsProvider.formattedToDate}',
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 13, color: Colors.black87)),
                                    ),
                                  const Icon(
                                    Icons.arrow_drop_down_outlined,
                                    color: Colors.black45,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(
                            width: 10,
                          ),
                          Container(
                            width: 250,
                            height: 40,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                  color: reportsProvider.selectedCreatedBy !=
                                              null &&
                                          reportsProvider.selectedCreatedBy != 0
                                      ? AppColors.primaryBlue
                                      : Colors.grey[300]!),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Created By: ',
                                    style: TextStyle(
                                        fontSize: 13, color: Colors.black54)),
                                Expanded(
                                  child: DropdownButton<int>(
                                    isExpanded: true,
                                    value: reportsProvider.selectedCreatedBy,
                                    hint: const Text('All'),
                                    items: [
                                          const DropdownMenuItem<int>(
                                            value: 0,
                                            child: Text(
                                              'All',
                                              style: TextStyle(fontSize: 14),
                                            ),
                                          ),
                                        ] +
                                        provider.searchUserDetails
                                            .map((user) =>
                                                DropdownMenuItem<int>(
                                                  value: user.userDetailsId,
                                                  child: Text(
                                                    user.userDetailsName ?? '',
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                        fontSize: 14),
                                                  ),
                                                ))
                                            .toList(),
                                    onChanged: (int? newValue) {
                                      if (newValue != null) {
                                        reportsProvider.setCreatedBy(newValue);
                                      }
                                      String status = reportsProvider
                                          .selectedStatus
                                          .toString();
                                      String fromDate =
                                          reportsProvider.formattedFromDate;
                                      String toDate =
                                          reportsProvider.formattedToDate;
                                      reportsProvider.setQuotationSearch(
                                        reportsProvider.Search,
                                        fromDate,
                                        toDate,
                                        status,
                                      );
                                      reportsProvider
                                          .getQuotationReports(context);
                                    },
                                    underline: Container(),
                                    isDense: true,
                                    iconSize: 18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          // ElevatedButton(
                          //   onPressed: () {
                          //     // Apply the selected filters (You can use values from the provider)
                          //     String status =
                          //         reportsProvider.selectedStatus.toString();
                          //     String fromDate =
                          //         reportsProvider.formattedFromDate;
                          //     String toDate = reportsProvider.formattedToDate;
                          //     print(
                          //         'Selected Status: $status, Selected From Date: $fromDate,Selected To Date: $toDate');
                          //     reportsProvider.setSearchCriteria(
                          //       reportsProvider.search,
                          //       fromDate,
                          //       toDate,
                          //       status,
                          //     );
                          //     reportsProvider.getSearchCustomers(context);
                          //   },
                          //   style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                          //     backgroundColor: Colors.white,
                          //     foregroundColor: AppColors.primaryBlue,
                          //     side: BorderSide(color: AppColors.primaryBlue),
                          //     padding: const EdgeInsets.symmetric(
                          //       horizontal: 16,
                          //       vertical: 12,
                          //     ),
                          //   ),
                          //   child: const Text('Apply'),
                          // ),
                          // const SizedBox(
                          //   width: 10,
                          // ),
                          if (reportsProvider.fromDate != null ||
                              reportsProvider.toDate != null ||
                              (reportsProvider.selectedStatus != null &&
                                  reportsProvider.selectedStatus != 0) ||
                              (reportsProvider.selectedUser != null &&
                                  reportsProvider.selectedUser != 0) ||
                              (reportsProvider.selectedCreatedBy != null &&
                                  reportsProvider.selectedCreatedBy != 0) ||
                              (reportsProvider.selectedTaskType != null &&
                                  reportsProvider.selectedTaskType != 0) ||
                              reportsProvider.Search.isNotEmpty)
                            ElevatedButton(
                              onPressed: () {
                                reportsProvider.selectDateFilterOption(null);
                                reportsProvider.removeStatus();
                                searchController.clear();
                                reportsProvider.setQuotationSearch(
                                  '',
                                  '',
                                  '',
                                  '',
                                );
                                reportsProvider.getQuotationReports(context);
                              },
                              style: ElevatedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4)),
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.textRed,
                                side: BorderSide(color: AppColors.textRed),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                              ),
                              child: const Text('Reset'),
                            ),
                        ],
                      ),
                    )
                  // mobile
                  : Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16.0),
                      padding: const EdgeInsets.all(10.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                            color: const Color(0xFFCBD5E1), width: 1.0),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Wrap(
                        runSpacing: 10,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                  color: reportsProvider.selectedStatus !=
                                              null &&
                                          reportsProvider.selectedStatus != 0
                                      ? AppColors.primaryBlue
                                      : Colors.grey[300]!),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('Status: '),
                                DropdownButton<int>(
                                  value: reportsProvider.selectedStatus,
                                  hint: const Text('All'),
                                  items: [
                                        const DropdownMenuItem<int>(
                                          value:
                                              0, // Use 0 or null to represent "All"
                                          child: Text(
                                            'All',
                                            style: TextStyle(fontSize: 14),
                                          ),
                                        ),
                                      ] +
                                      const [
                                        DropdownMenuItem<int>(
                                          value: 1,
                                          child: Text('Pending'),
                                        ),
                                        DropdownMenuItem<int>(
                                          value: 3,
                                          child: Text('Rejected'),
                                        ),
                                        DropdownMenuItem<int>(
                                          value: 2,
                                          child: Text('Approved'),
                                        ),
                                      ],
                                  onChanged: (int? newValue) {
                                    if (newValue != null) {
                                      reportsProvider.setStatus(
                                          newValue); // Update the status in the provider
                                    }
                                    String status = reportsProvider
                                        .selectedStatus
                                        .toString();
                                    String assignedTo =
                                        reportsProvider.selectedUser.toString();
                                    String fromDate =
                                        reportsProvider.formattedFromDate;
                                    String toDate =
                                        reportsProvider.formattedToDate;
                                    String taskType = reportsProvider
                                        .selectedTaskType
                                        .toString();
                                    print(
                                        'Selected Status: $status, Selected From Date: $fromDate,Selected To Date: $toDate');
                                    reportsProvider.setQuotationSearch(
                                      reportsProvider.Search,
                                      fromDate,
                                      toDate,
                                      status,
                                    );
                                    reportsProvider
                                        .getQuotationReports(context);
                                  },
                                  underline: Container(),
                                  isDense: true,
                                  iconSize: 18,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          GestureDetector(
                            onTap: () {
                              onClickTopButton(context);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                    color: reportsProvider.fromDate != null ||
                                            reportsProvider.toDate != null
                                        ? AppColors.primaryBlue
                                        : Colors.grey[300]!),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (reportsProvider.fromDate == null &&
                                      reportsProvider.toDate == null)
                                    const Text('Date: All'),
                                  if (reportsProvider.fromDate != null &&
                                      reportsProvider.toDate != null)
                                    Text(
                                        'Date : ${reportsProvider.formattedFromDate} - ${reportsProvider.formattedToDate}'),
                                  const SizedBox(
                                    width: 10,
                                  ),
                                  const Icon(
                                    Icons.arrow_drop_down_outlined,
                                    color: Colors.black45,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                  color: reportsProvider.selectedCreatedBy !=
                                              null &&
                                          reportsProvider.selectedCreatedBy != 0
                                      ? AppColors.primaryBlue
                                      : Colors.grey[300]!),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('Created By: '),
                                DropdownButton<int>(
                                  value: reportsProvider.selectedCreatedBy,
                                  hint: const Text('All'),
                                  items: [
                                        const DropdownMenuItem<int>(
                                          value: 0,
                                          child: Text(
                                            'All',
                                            style: TextStyle(fontSize: 14),
                                          ),
                                        ),
                                      ] +
                                      provider.searchUserDetails
                                          .map((user) => DropdownMenuItem<int>(
                                                value: user.userDetailsId,
                                                child: ConstrainedBox(
                                                  constraints:
                                                      const BoxConstraints(
                                                          maxWidth: 150),
                                                  child: Text(
                                                    user.userDetailsName ?? '',
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                        fontSize: 14),
                                                  ),
                                                ),
                                              ))
                                          .toList(),
                                  onChanged: (int? newValue) {
                                    if (newValue != null) {
                                      reportsProvider.setCreatedBy(newValue);
                                    }
                                    String status = reportsProvider
                                        .selectedStatus
                                        .toString();
                                    String fromDate =
                                        reportsProvider.formattedFromDate;
                                    String toDate =
                                        reportsProvider.formattedToDate;
                                    reportsProvider.setQuotationSearch(
                                      reportsProvider.Search,
                                      fromDate,
                                      toDate,
                                      status,
                                    );
                                    reportsProvider
                                        .getQuotationReports(context);
                                  },
                                  underline: Container(),
                                  isDense: true,
                                  iconSize: 18,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          if (reportsProvider.fromDate != null ||
                              reportsProvider.toDate != null ||
                              (reportsProvider.selectedStatus != null &&
                                  reportsProvider.selectedStatus != 0) ||
                              (reportsProvider.selectedUser != null &&
                                  reportsProvider.selectedUser != 0) ||
                              (reportsProvider.selectedCreatedBy != null &&
                                  reportsProvider.selectedCreatedBy != 0) ||
                              (reportsProvider.selectedTaskType != null &&
                                  reportsProvider.selectedTaskType != 0) ||
                              reportsProvider.Search.isNotEmpty)
                            ElevatedButton(
                              onPressed: () {
                                reportsProvider.selectDateFilterOption(null);
                                reportsProvider.removeStatus();
                                searchController.clear();
                                reportsProvider.setQuotationSearch(
                                  '',
                                  '',
                                  '',
                                  '',
                                );
                                reportsProvider.getQuotationReports(context);
                              },
                              style: ElevatedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4)),
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.textRed,
                                side: BorderSide(color: AppColors.textRed),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 0,
                                ),
                              ),
                              child: const Text('Reset'),
                            ),
                        ],
                      ),
                    ),
            AppStyles.isWebScreen(context)
                ? Expanded(
                    child: reportsProvider.hasFetched
                        ? reportsProvider.quotationReports.isEmpty
                            ? const CommonEmptyState(
                                message:
                                    'No reports found for the selected range')
                            : Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                        color: const Color(0xFFCBD5E1),
                                        width: 1.0),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.02),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      children: [
                                        // Header Row (Table Column Titles)
                                        Container(
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFEFF2F5),
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          child: const Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              SizedBox(
                                                width: 80,
                                                child: Padding(
                                                  padding: EdgeInsets.symmetric(
                                                      vertical: 12.0,
                                                      horizontal: 25.0),
                                                  child: Text('No.',
                                                      style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Color(
                                                              0xFF607185))),
                                                ),
                                              ),
                                              TableWidget(
                                                  flex: 2,
                                                  title: 'Customer Name',
                                                  color: Color(0xFF607185)),
                                              TableWidget(
                                                  flex: 1,
                                                  title: 'Created By',
                                                  color: Color(0xFF607185)),
                                              TableWidget(
                                                  flex: 1,
                                                  title: 'Product Name',
                                                  color: Color(0xFF607185)),
                                              TableWidget(
                                                  flex: 1,
                                                  title: 'Phone No',
                                                  color: Color(0xFF607185)),
                                              TableWidget(
                                                  flex: 1,
                                                  title: 'Date',
                                                  color: Color(0xFF607185)),
                                              TableWidget(
                                                  flex: 1,
                                                  title: 'Status',
                                                  color: Color(0xFF607185)),
                                            ],
                                          ),
                                        ),
                                        // Data Rows
                                        Expanded(
                                          child: ListView.builder(
                                            shrinkWrap:
                                                true, // To avoid scrolling issues when inside a parent widget
                                            physics:
                                                const AlwaysScrollableScrollPhysics(),
                                            itemCount: reportsProvider
                                                .quotationReports
                                                .length, // Number of tasks
                                            itemBuilder: (context, index) {
                                              var task = reportsProvider
                                                  .quotationReports[index];
                                              return GestureDetector(
                                                onTap: () {
                                                  // context.go(
                                                  //     '${CustomerDetailsScreen.route}${task.customerId.toString()}');
                                                },
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    color: index % 2 == 0
                                                        ? Colors.white
                                                        : const Color(
                                                            0xFFF6F7F9),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                  // Alternate row colors
                                                  child: Row(
                                                    // mainAxisAlignment: MainAxisAlignment.start,
                                                    children: [
                                                      // Padding(
                                                      //   padding: const EdgeInsets.symmetric(
                                                      //       vertical: 12.0, horizontal: 25.0),
                                                      //   child: Text(task.customerId.toString(),
                                                      //       style: const TextStyle(
                                                      //         fontWeight: FontWeight.bold,
                                                      //       )),
                                                      // ),
                                                      SizedBox(
                                                        width: 80,
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  vertical:
                                                                      12.0,
                                                                  horizontal:
                                                                      25.0),
                                                          child: Text(
                                                              (index + 1)
                                                                  .toString(),
                                                              style:
                                                                  const TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              )),
                                                        ),
                                                      ),
                                                      // TableWidget(title: task.orderNo),
                                                      TableWidget(
                                                        flex: 2,
                                                        data: InkWell(
                                                          onTap: () {
                                                            context.push(
                                                                '${CustomerDetailsScreen.route}${task.customerId.toString()}/${'true'}');
                                                          },
                                                          child: Container(
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                                    horizontal:
                                                                        8,
                                                                    vertical:
                                                                        4),
                                                            decoration:
                                                                BoxDecoration(
                                                              color: const Color(
                                                                  0xFFE9EDF1),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          50),
                                                            ),
                                                            child: MediaQuery.of(
                                                                            context)
                                                                        .size
                                                                        .width >
                                                                    1700
                                                                ? Row(
                                                                    mainAxisSize:
                                                                        MainAxisSize
                                                                            .min, // Ensures the Row takes only as much space as needed
                                                                    children: [
                                                                      // Front image (before text)
                                                                      Icon(
                                                                        Icons
                                                                            .account_circle,
                                                                        size:
                                                                            15,
                                                                        color: Color(
                                                                            0xFF152D70),
                                                                      ),
                                                                      const SizedBox(
                                                                          width:
                                                                              8), // Space between the image and text
                                                                      Text(
                                                                        task.customerName!.length >
                                                                                20
                                                                            ? '${task.customerName!.substring(0, 20)}...'
                                                                            : task.customerName!,
                                                                        overflow:
                                                                            TextOverflow.ellipsis,
                                                                        maxLines:
                                                                            1,
                                                                        style:
                                                                            const TextStyle(
                                                                          color:
                                                                              Colors.black,
                                                                          fontWeight:
                                                                              FontWeight.bold,
                                                                          fontSize:
                                                                              14,
                                                                        ),
                                                                      ),
                                                                      const SizedBox(
                                                                          width:
                                                                              8), // Space between the text and back image
                                                                      // Back image (after text)
                                                                      Icon(
                                                                        Icons
                                                                            .arrow_forward_ios,
                                                                        size:
                                                                            12,
                                                                        color: Color(
                                                                            0xFF152D70),
                                                                      ),
                                                                    ],
                                                                  )
                                                                : Text(
                                                                    task.customerName ??
                                                                        '',
                                                                    overflow:
                                                                        TextOverflow
                                                                            .ellipsis,
                                                                    maxLines: 1,
                                                                    style:
                                                                        const TextStyle(
                                                                      color: Colors
                                                                          .black,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                      fontSize:
                                                                          14,
                                                                    ),
                                                                  ),
                                                          ),
                                                        ),
                                                      ),

                                                      TableWidget(
                                                          flex: 1,
                                                          title:
                                                              task.createdByName ??
                                                                  ''),
                                                      TableWidget(
                                                          flex: 1,
                                                          title:
                                                              task.productName ??
                                                                  ''),
                                                      TableWidget(
                                                          flex: 1,
                                                          title:
                                                              task.phoneNumber ??
                                                                  ''),
                                                      TableWidget(
                                                          flex: 1,
                                                          title: (task
                                                                  .entryDate!
                                                                  .isNotEmpty)
                                                              ? DateFormat(
                                                                      'dd MMM yyyy')
                                                                  .format(DateTime
                                                                      .parse(task
                                                                              .entryDate ??
                                                                          ''))
                                                              : ''),
                                                      TableWidget(
                                                          flex: 1,
                                                          title:
                                                              task.quotationStatusName ??
                                                                  ''),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )
                        : Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.calendar_month_outlined,
                                    size: 80, color: Colors.grey[300]),
                                const SizedBox(height: 16),
                                Text(
                                  'Select a date range to view reports',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 16,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                ElevatedButton.icon(
                                  onPressed: () => onClickTopButton(context),
                                  icon: const Icon(Icons.date_range),
                                  label: const Text('Choose Date'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryBlue,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 24, vertical: 12),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  )
                // mobile
                : Expanded(
                    child: reportsProvider.hasFetched
                        ? reportsProvider.quotationReports.isEmpty
                            ? const CommonEmptyState(
                                message:
                                    'No reports found for the selected range')
                            : Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                        color: const Color(0xFFCBD5E1),
                                        width: 1.0),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.02),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      children: [
                                        Expanded(
                                          child: ListView.builder(
                                            shrinkWrap:
                                                true, // To avoid scrolling issues when inside a parent widget
                                            physics:
                                                const AlwaysScrollableScrollPhysics(),
                                            itemCount: reportsProvider
                                                .quotationReports
                                                .length, // Number of tasks
                                            itemBuilder: (context, index) {
                                              var task = reportsProvider
                                                  .quotationReports[index];
                                              return GestureDetector(
                                                onTap: () {},
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    color: index % 2 == 0
                                                        ? Colors.white
                                                        : const Color(
                                                            0xFFF6F7F9),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                  child: Wrap(
                                                    children: [
                                                      Row(
                                                        children: [
                                                          TableWidget(
                                                            flex: 1,
                                                            // width: 150,
                                                            data: InkWell(
                                                              onTap: () {
                                                                context.push(
                                                                    '${CustomerDetailsScreen.route}${task.customerId.toString()}/${'true'}');
                                                              },
                                                              child: Container(
                                                                padding: const EdgeInsets
                                                                    .symmetric(
                                                                    horizontal:
                                                                        8,
                                                                    vertical:
                                                                        4),
                                                                decoration:
                                                                    BoxDecoration(
                                                                  color: const Color(
                                                                      0xFFE9EDF1),
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              50),
                                                                ),
                                                                child: Padding(
                                                                  padding: const EdgeInsets
                                                                      .symmetric(
                                                                      horizontal:
                                                                          8,
                                                                      vertical:
                                                                          0),
                                                                  child: Text(
                                                                    task.customerName ??
                                                                        '',
                                                                    // overflow: TextOverflow
                                                                    //     .ellipsis,
                                                                    // maxLines: 1,
                                                                    style:
                                                                        const TextStyle(
                                                                      color: Colors
                                                                          .black,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                      fontSize:
                                                                          14,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      TableWidget(
                                                          width: 150,
                                                          title:
                                                              task.customerName ??
                                                                  ''),
                                                      TableWidget(
                                                          width: 150,
                                                          title:
                                                              task.productName ??
                                                                  ''),
                                                      Row(
                                                        children: [
                                                          TableWidget(
                                                              flex: 1,
                                                              // width: 150,
                                                              title:
                                                                  task.phoneNumber ??
                                                                      ''),
                                                        ],
                                                      ),
                                                      TableWidget(
                                                          width: 150,
                                                          title: (task
                                                                  .entryDate!
                                                                  .isNotEmpty)
                                                              ? DateFormat(
                                                                      'dd MMM yyyy')
                                                                  .format(DateTime
                                                                      .parse(task
                                                                          .entryDate!))
                                                              : ''),
                                                      TableWidget(
                                                          width: 150,
                                                          title:
                                                              task.quotationStatusName ??
                                                                  ''),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )
                        : Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.calendar_month_outlined,
                                    size: 80, color: Colors.grey[300]),
                                const SizedBox(height: 16),
                                Text(
                                  'Select a date range to view reports',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 16,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                ElevatedButton.icon(
                                  onPressed: () => onClickTopButton(context),
                                  icon: const Icon(Icons.date_range),
                                  label: const Text('Choose Date'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryBlue,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 24, vertical: 12),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  )
          ],
        ),
      ),
    );
  }

  void onClickTopButton(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (contextx) => BlocBuilder<QuotationReportProvider, int>(
        builder: (contextx, _) {
final reportsProvider = contextx.read<QuotationReportProvider>();
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            contentPadding: const EdgeInsets.all(10),
            content: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Center(
                      child: Text(
                        'Choose Date',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 15),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: List<Widget>.generate(dateButtonTitles.length,
                          (index) {
                        String title = dateButtonTitles[index];
                        return ActionChip(
                          onPressed: () {
                            reportsProvider.setDateFilter(title);
                            reportsProvider.selectDateFilterOption(index);
                          },
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          label: Text(title),
                          backgroundColor:
                              reportsProvider.selectedDateFilterIndex == index
                                  ? AppColors.primaryBlue
                                  : Colors.white,
                          labelStyle: TextStyle(
                            color:
                                reportsProvider.selectedDateFilterIndex == index
                                    ? Colors.white
                                    : Colors.black,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Pick a date',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            readOnly: true,
                            onTap: () =>
                                reportsProvider.selectDate(context, true),
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              hintText: reportsProvider.fromDate != null
                                  ? '${reportsProvider.fromDate!.toLocal()}'
                                      .split(' ')[0]
                                  : 'From',
                              suffixIcon: const Icon(Icons.calendar_month),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            readOnly: true,
                            onTap: () =>
                                reportsProvider.selectDate(context, false),
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              hintText: reportsProvider.toDate != null
                                  ? '${reportsProvider.toDate!.toLocal()}'
                                      .split(' ')[0]
                                  : 'To',
                              suffixIcon: const Icon(Icons.calendar_month),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context);

                          reportsProvider.formatDate();

                          print(reportsProvider.formattedFromDate);
                          print(reportsProvider.formattedToDate);

                          String status =
                              reportsProvider.selectedStatus.toString();
                          String assignedTo =
                              reportsProvider.selectedUser.toString();
                          String fromDate = reportsProvider.formattedFromDate;
                          String toDate = reportsProvider.formattedToDate;
                          String taskType =
                              reportsProvider.selectedTaskType.toString();
                          print(
                              'Selected Status: $status, Selected From Date: $fromDate,Selected To Date: $toDate');
                          reportsProvider.setQuotationSearch(
                            reportsProvider.Search,
                            fromDate,
                            toDate,
                            status,
                          );
                          reportsProvider.getQuotationReports(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        child: const Text(
                          'Apply',
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          reportsProvider.selectDateFilterOption(null);
                          String status =
                              reportsProvider.selectedStatus.toString();
                          String assignedTo =
                              reportsProvider.selectedUser.toString();
                          String fromDate = '';
                          String toDate = '';
                          String taskType =
                              reportsProvider.selectedTaskType.toString();
                          print(
                              'Selected Status: $status, Selected From Date: $fromDate,Selected To Date: $toDate');
                          reportsProvider.setQuotationSearch(
                            reportsProvider.Search,
                            fromDate,
                            toDate,
                            status,
                          );
                          reportsProvider.getQuotationReports(context);
                        },
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4)),
                          backgroundColor: AppColors.textRed.withOpacity(0.1),
                          foregroundColor: AppColors.textRed,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        child: const Text(
                          'Clear',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  List<String> dateButtonTitles = [
    'Yesterday',
    'Today',
    'Tomorrow',
    'This Week',
    'This Month',
  ];
}
