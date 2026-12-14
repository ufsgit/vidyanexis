import 'dart:developer';

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:vidyanexis/controller/customer_provider.dart';
import 'package:vidyanexis/controller/lead_check_in_provider.dart';
import 'package:vidyanexis/controller/drop_down_provider.dart';
import 'package:vidyanexis/controller/settings_provider.dart';
import 'package:vidyanexis/controller/side_bar_provider.dart';

import 'package:vidyanexis/presentation/widgets/home/custom_app_bar_mobile.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_text_widget.dart';
import 'package:vidyanexis/presentation/widgets/home/lead_widget.dart';
import 'package:vidyanexis/presentation/widgets/home/loading_circle.dart';
import 'package:vidyanexis/presentation/widgets/home/side_drawer_mobile.dart';
import 'package:vidyanexis/presentation/widgets/home/filter_chip_widget.dart';
import 'package:vidyanexis/utils/extensions.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/presentation/pages/home/bulk_importing_screen.dart';
import 'package:vidyanexis/utils/csv_function.dart';
import 'package:vidyanexis/presentation/widgets/home/me_all_toggle_switch.dart';

class CustomerPagePhone extends StatefulWidget {
  const CustomerPagePhone({super.key});

  @override
  State<CustomerPagePhone> createState() => _CustomerPagePhoneState();
}

class _CustomerPagePhoneState extends State<CustomerPagePhone> {
  TextEditingController searchController = TextEditingController();
  Timer? _debounce;

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      final customerProvider =
          Provider.of<CustomerProvider>(context, listen: false);
      customerProvider.setSearchCriteria(
        query,
        customerProvider.fromDateS,
        customerProvider.toDateS,
      );
      customerProvider.getSearchCustomers(context);
    });
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  CustomerProvider? _customerProvider;

  Future<void> _refreshData() async {
    final searchProvider = Provider.of<SidebarProvider>(context, listen: false);
    final settingsProvider =
        Provider.of<SettingsProvider>(context, listen: false);
    final customerProvider =
        Provider.of<CustomerProvider>(context, listen: false);
    final provider = Provider.of<DropDownProvider>(context, listen: false);
    customerProvider.setFilter(false);
    settingsProvider.searchBranch(context);
    settingsProvider.searchDepartment('', context);

    searchProvider.stopSearch();
    // Load all statuses by default (no ViewIn_Id) so the dropdown shows everything.
    // provider.getFollowUpStatus(context, '2');
    provider.getUserDetails(context);
    await provider.getFollowUpStatusCustomer(context);

    // Reset search criteria
    customerProvider.setSearchCriteria(
      '',
      '',
      '',
    );
    await customerProvider.getSearchCustomers(context);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final searchProvider =
          Provider.of<SidebarProvider>(context, listen: false);
      searchProvider.stopSearch();
      _customerProvider = Provider.of<CustomerProvider>(context, listen: false);
      final settingsProvider =
          Provider.of<SettingsProvider>(context, listen: false);
      final customerProvider = _customerProvider!;
      if (!settingsProvider.canViewCustomerMeAndAll) {
        customerProvider.setEntryType('myown', notify: false);
      }
      customerProvider.setSearchCriteria(
        '',
        '',
        '',
        clearData: false,
        notify: false,
      );
      customerProvider.resetExpansion(notify: false);
      customerProvider.setFilter(false, notify: false);
      //only for ramco
      if (settingsProvider.ramcoSort == 1) {
        customerProvider.setSortOption(13, context, fetchData: false); // Creation Date (Newest)
      } else {
        customerProvider.setSortOption(0, context, fetchData: false); // existing Default
      }

      // Priority 1: Load customer fields & rows first without competing dropdown calls
      customerProvider.getCustomerFieldsApi();
      await customerProvider.getSearchCustomers(context,
          showModalLoader: false);
      if (!mounted) return;

      // Priority 2: Load dropdowns after rows are fetched
      final provider = Provider.of<DropDownProvider>(context, listen: false);
      provider.getFollowUpStatusCustomer(context);
      provider.getUserDetails(context);
      settingsProvider.searchBranch(context);
      settingsProvider.searchDepartment('', context);

      customerProvider.scrollController.addListener(() {
        customerProvider.scrollListener(context);
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _customerProvider?.scrollController.removeListener(() {
      _customerProvider?.scrollListener(context);
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final customerProvider = Provider.of<CustomerProvider>(context);
    final provider = Provider.of<DropDownProvider>(context);
    final searchProvider =
        Provider.of<SidebarProvider>(context, listen: false);
    final settingsProvider = Provider.of<SettingsProvider>(context);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldColor,
      appBar: CustomAppBar(
        onSearchTap: () {
          customerProvider.toggleFilter();

          searchProvider.startSearch();
        },
        onFilterTap: () {
          log('sdf');
          customerProvider.toggleFilter();
        },
        onClearTap: () {
          searchController.clear();
          customerProvider.toggleFilter();
          searchProvider.stopSearch();
          customerProvider.setSearchCriteria(
            '',
            '',
            '',
          );
          customerProvider.getSearchCustomers(context);
        },
        title: 'Customers',
        showLogo: false,
        showUserName: false,
        showFilterIcon: false,
        showSort: true,
        showOrder: true,
        showExcel: settingsProvider.menuIsSaveMap[167].toString() == '1',
        onExcelTap: () {
          if (customerProvider.customerData.isNotEmpty) {
            exportToExcel(
              headers: [
                'Customer Code',
                'Customer Name',
                'Mobile No',
                'Email',
                'Enquiry For',
                'Enquiry Source',
                'Assigned To',
                'AMC Date',
                'Next Follow-up Date',
                'Work Completion Date',
                'Status',
                'Total Project Cost',
              ],
              data: customerProvider.customerData.map((cust) {
                return {
                  'Customer Code': cust.getDisplayLeadCode(
                      settingsProvider.leadCodeWithEnquiryCode),
                  'Customer Name': cust.customerName,
                  'Mobile No': cust.contactNumber,
                  'Email': cust.email,
                  'Enquiry For': cust.enquiryFor,
                  'Enquiry Source': cust.enquirySourceName,
                  'Assigned To': cust.toUserName,
                  'AMC Date': cust.amcDateDisplay,
                  'Next Follow-up Date': cust.nextFollowUpDate,
                  'Work Completion Date': cust.workCompletionDateDisplay,
                  'Status': cust.statusName,
                  'Total Project Cost': cust.totalProjectCost,
                };
              }).toList(),
              fileName: 'Customers_Export',
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No data to export')),
            );
          }
        },
        sortOrder: customerProvider.sortOrder,
        onOrderTap: () => customerProvider.toggleSortOrder(context),
        onSortTap: (value) {
          customerProvider.setSortOption(value, context);
        },
        onSearch: (String query) {
          customerProvider.setSearchCriteria(
            query,
            customerProvider.fromDateS,
            customerProvider.toDateS,
          );
          customerProvider.getSearchCustomers(context);
        },
        showRefresh: true,
        onRefreshTap: () {
          _refreshData();
        },
        // onChanged: _onSearchChanged,
        searchController: searchController,
        customActionWidget: settingsProvider.canViewCustomerMeAndAll
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: MeAllToggleSwitch(
                  value: customerProvider.entryType,
                  onChanged: (String newValue) {
                    customerProvider.setEntryType(newValue);
                    customerProvider.getSearchCustomers(context);
                  },
                ),
              )
            : const SizedBox.shrink(),
      ),
      drawer: const SidebarDrawer(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 32),
        child: customerProvider.isFilter
            ? SizedBox(
                height: 40,
                child: FloatingActionButton.extended(
                  heroTag: 'apply_customer_filter_fab',
                  onPressed: () {
                    customerProvider.setSearchCriteria(
                      searchController.text,
                      customerProvider.fromDateS,
                      customerProvider.toDateS,
                      amcFromDate: customerProvider.amcFromDateS,
                      amcToDate: customerProvider.amcToDateS,
                      wcFromDate: customerProvider.wcFromDateS,
                      wcToDate: customerProvider.wcToDateS,
                    );
                    searchProvider.stopSearch();
                    customerProvider.getSearchCustomers(context);
                    customerProvider.setFilter(false);
                  },
                  backgroundColor: AppColors.darkGreen,
                  label: const CustomText(
                    'APPLY',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  icon: const Icon(Icons.check, color: Colors.white, size: 18),
                ),
              )
            : null,
      ),
      body: customerProvider.isLoading
          ? const Center(
              child: LoadingCircle(),
            )
          : Column(
              children: [
                if (customerProvider.isFilter)
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            'Status',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textBlack,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8.0,
                            runSpacing: 8.0,
                            children: [
                              FilterChipWidget(
                                label: 'All',
                                isSelected: customerProvider.selectedStatusIds
                                    .contains(0),
                                onTap: () {
                                  customerProvider.toggleStatus(0);
                                },
                              ),
                              ...provider.followUpData
                                  .where((e) => e.viewInId == 2 || e.isRegistered == 1)
                                  .map((status) {
                                return FilterChipWidget(
                                  label: status.statusName ?? 'Unknown',
                                  isSelected: customerProvider.selectedStatusIds
                                      .contains(status.statusId),
                                  onTap: () {
                                    customerProvider
                                        .toggleStatus(status.statusId ?? 0);
                                  },
                                );
                              }),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8.0,
                            runSpacing: 8.0,
                            alignment: WrapAlignment.start,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  onClickTopButton(context);
                                },
                                child: Container(
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: AppColors.scaffoldColor,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: customerProvider.fromDate != null ||
                                              customerProvider.toDate != null
                                          ? AppColors.primaryBlue
                                          : Colors.transparent,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(
                                          child: ConstrainedBox(
                                            constraints: const BoxConstraints(
                                                maxWidth: 200),
                                            child: CustomText(
                                              customerProvider.fromDate ==
                                                          null &&
                                                      customerProvider.toDate ==
                                                          null
                                                  ? 'Follow Up Date'
                                                  : 'Follow Up : ${customerProvider.formattedFromDate.toString().toDayMonthYearFormat()} - ${customerProvider.formattedToDate.toString().toDayMonthYearFormat()}',
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.textBlack,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Icon(
                                          Icons.keyboard_arrow_down,
                                          color: AppColors.textGrey3,
                                          size: 18,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              if (settingsProvider.amcDatePermission == 1)
                                GestureDetector(
                                  onTap: () {
                                    onClickAmcTopButton(context);
                                  },
                                  child: Container(
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: AppColors.scaffoldColor,
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(
                                        color: customerProvider.amcFromDate != null ||
                                                customerProvider.amcToDate != null
                                            ? AppColors.primaryBlue
                                            : Colors.transparent,
                                      ),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Flexible(
                                            child: ConstrainedBox(
                                              constraints: const BoxConstraints(
                                                  maxWidth: 200),
                                              child: CustomText(
                                                customerProvider.amcFromDate ==
                                                            null &&
                                                        customerProvider.amcToDate ==
                                                            null
                                                    ? 'AMC Date'
                                                    : 'AMC : ${customerProvider.formattedAmcFromDate.toString().toDayMonthYearFormat()} - ${customerProvider.formattedAmcToDate.toString().toDayMonthYearFormat()}',
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500,
                                                color: AppColors.textBlack,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Icon(
                                            Icons.keyboard_arrow_down,
                                            color: AppColors.textGrey3,
                                            size: 18,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              GestureDetector(
                                onTap: () {
                                  onClickWcTopButton(context);
                                },
                                child: Container(
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: AppColors.scaffoldColor,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: customerProvider.wcFromDate != null ||
                                              customerProvider.wcToDate != null
                                          ? AppColors.primaryBlue
                                          : Colors.transparent,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(
                                          child: ConstrainedBox(
                                            constraints: const BoxConstraints(
                                                maxWidth: 200),
                                            child: CustomText(
                                              customerProvider.wcFromDate ==
                                                          null &&
                                                      customerProvider.wcToDate ==
                                                          null
                                                  ? 'Work Completion Date'
                                                  : 'Work Completion : ${customerProvider.formattedWcFromDate.toString().toDayMonthYearFormat()} - ${customerProvider.formattedWcToDate.toString().toDayMonthYearFormat()}',
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.textBlack,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Icon(
                                          Icons.keyboard_arrow_down,
                                          color: AppColors.textGrey3,
                                          size: 18,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          CustomText(
                            'Department',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textBlack,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8.0,
                            runSpacing: 8.0,
                            children: [
                              FilterChipWidget(
                                label: 'All',
                                isSelected: customerProvider
                                    .selectedDepartmentIds
                                    .contains(0),
                                onTap: () {
                                  customerProvider.toggleDepartmentFilter(0);
                                },
                              ),
                              ...settingsProvider.departmentModel.map((dept) {
                                return FilterChipWidget(
                                  label: dept.departmentName,
                                  isSelected: customerProvider
                                      .selectedDepartmentIds
                                      .contains(dept.departmentId),
                                  onTap: () {
                                    customerProvider.toggleDepartmentFilter(
                                        dept.departmentId);
                                  },
                                );
                              }),
                            ],
                          ),
                          if (settingsProvider.isBranchFilterEnabled) ...[
                            const SizedBox(height: 16),
                            CustomText(
                              'Branch',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textBlack,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8.0,
                              runSpacing: 8.0,
                              children: [
                                FilterChipWidget(
                                  label: 'All',
                                  isSelected: customerProvider
                                      .selectedBranchIds
                                      .contains(0),
                                  onTap: () {
                                    customerProvider.toggleBranchFilter(0);
                                  },
                                ),
                                ...settingsProvider.branchModel
                                    .where((b) => b.branchId != null)
                                    .map((branch) {
                                  return FilterChipWidget(
                                    label: branch.branchName ?? '',
                                    isSelected: customerProvider
                                        .selectedBranchIds
                                        .contains(branch.branchId),
                                    onTap: () {
                                      customerProvider.toggleBranchFilter(
                                          branch.branchId ?? 0);
                                    },
                                  );
                                }),
                              ],
                            ),
                          ],
                          const SizedBox(height: 24),
                          if (customerProvider.fromDate != null ||
                              customerProvider.toDate != null ||
                              customerProvider.amcFromDate != null ||
                              customerProvider.amcToDate != null ||
                              customerProvider.wcFromDate != null ||
                              customerProvider.wcToDate != null ||
                              !customerProvider.selectedStatusIds
                                  .every((id) => id == 0) ||
                              !customerProvider.selectedDepartmentIds
                                  .every((id) => id == 0) ||
                              !customerProvider.selectedBranchIds
                                  .every((id) => id == 0) ||
                              customerProvider.search.isNotEmpty)
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: () {
                                  customerProvider.clearAllFilters();
                                  searchController.clear();
                                  customerProvider.getSearchCustomers(context);
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.textRed,
                                  side: BorderSide(color: AppColors.textRed),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                child: const Text('Reset All Filters'),
                              ),
                            ),
                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
                  ),
                if (!customerProvider.isFilter)
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _refreshData,
                      child: CustomScrollView(
                        controller: customerProvider.scrollController,
                        slivers: [
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  CustomText(
                                    'Total Customers: ${customerProvider.totalCount}',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textGrey3,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                if (index ==
                                    customerProvider.customerData.length) {
                                  return (customerProvider.isLoadingMore ||
                                          (customerProvider.isLoading &&
                                              customerProvider
                                                  .customerData.isEmpty))
                                      ? const Padding(
                                          padding: EdgeInsets.all(16),
                                          child: Center(
                                            child: CircularProgressIndicator(),
                                          ),
                                        )
                                      : const SizedBox.shrink();
                                }
                                var customer =
                                    customerProvider.customerData[index];
                                return Column(
                                  key: ValueKey(customer.customerId),
                                  children: [
                                    Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: AppColors.grey,
                                    ),
                                    LeadCard(
                                      isLead: false,
                                      lead: customer,
                                      isExpanded:
                                          customerProvider.expandedIndex ==
                                              index,
                                      onTap: () {
                                        customerProvider.toggleExpansion(index);
                                        if (customerProvider.expandedIndex ==
                                            index) {
                                          customerProvider.setCutomerId(
                                              customer.customerId);
                                        }
                                      },
                                      onSaved: () {
                                        customerProvider
                                            .getSearchCustomers(context);
                                      },
                                    ),
                                  ],
                                );
                              },
                              childCount: customerProvider.customerData.length +
                                  (customerProvider.hasMoreData ? 1 : 0),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  void onClickTopButton(BuildContext context) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (contextx) => Consumer<CustomerProvider>(
        builder: (contextx, customerProvider, child) {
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
                        'Choose Follow Up Date',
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
                            customerProvider.setDateFilter(title);
                            customerProvider.selectDateFilterOption(index);
                          },
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          label: Text(title),
                          backgroundColor:
                              customerProvider.selectedDateFilterIndex == index
                                  ? AppColors.primaryBlue
                                  : Colors.white,
                          labelStyle: TextStyle(
                            color: customerProvider.selectedDateFilterIndex == index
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
                            onTap: () => customerProvider.selectDate(context, true),
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              hintText: customerProvider.fromDate != null
                                  ? '${customerProvider.fromDate!.toLocal()}'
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
                                customerProvider.selectDate(context, false),
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              hintText: customerProvider.toDate != null
                                  ? '${customerProvider.toDate!.toLocal()}'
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
                          customerProvider.formatDate();
                        },
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4)),
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        child: const Text(
                          'Apply',
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          customerProvider.selectDateFilterOption(null);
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

  void onClickAmcTopButton(BuildContext context) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (contextx) => Consumer<CustomerProvider>(
        builder: (contextx, customerProvider, child) {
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
                        'Choose AMC Date',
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
                            customerProvider.setAmcDateFilter(title);
                            customerProvider.selectAmcDateFilterOption(index);
                          },
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          label: Text(title),
                          backgroundColor:
                              customerProvider.selectedAmcDateFilterIndex == index
                                  ? AppColors.primaryBlue
                                  : Colors.white,
                          labelStyle: TextStyle(
                            color: customerProvider.selectedAmcDateFilterIndex == index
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
                            onTap: () => customerProvider.selectAmcDate(context, true),
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              hintText: customerProvider.amcFromDate != null
                                  ? '${customerProvider.amcFromDate!.toLocal()}'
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
                                customerProvider.selectAmcDate(context, false),
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              hintText: customerProvider.amcToDate != null
                                  ? '${customerProvider.amcToDate!.toLocal()}'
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
                          customerProvider.formatAmcDate();
                        },
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4)),
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        child: const Text(
                          'Apply',
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          customerProvider.selectAmcDateFilterOption(null);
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

  void onClickWcTopButton(BuildContext context) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (contextx) => Consumer<CustomerProvider>(
        builder: (contextx, customerProvider, child) {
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
                        'Choose Work Completion Date',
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
                            customerProvider.setWcDateFilter(title);
                            customerProvider.selectWcDateFilterOption(index);
                          },
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          label: Text(title),
                          backgroundColor:
                              customerProvider.selectedWcDateFilterIndex == index
                                  ? AppColors.primaryBlue
                                  : Colors.white,
                          labelStyle: TextStyle(
                            color: customerProvider.selectedWcDateFilterIndex == index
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
                            onTap: () => customerProvider.selectWcDate(context, true),
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              hintText: customerProvider.wcFromDate != null
                                  ? '${customerProvider.wcFromDate!.toLocal()}'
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
                                customerProvider.selectWcDate(context, false),
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              hintText: customerProvider.wcToDate != null
                                  ? '${customerProvider.wcToDate!.toLocal()}'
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
                          customerProvider.formatWcDate();
                        },
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4)),
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        child: const Text(
                          'Apply',
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          customerProvider.selectWcDateFilterOption(null);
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

