import 'package:vidyanexis/presentation/widgets/common/custom_filter_button.dart';
import 'package:vidyanexis/presentation/widgets/common/common_empty_state.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vidyanexis/controller/audio_file_provider.dart';
import 'package:vidyanexis/controller/models/search_leads_model.dart';
import 'package:vidyanexis/controller/settings_provider.dart';
import 'package:vidyanexis/main.dart';
import 'package:provider/provider.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/constants/app_styles.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vidyanexis/controller/customer_provider.dart';
import 'package:vidyanexis/controller/drop_down_provider.dart';
import 'package:vidyanexis/controller/leads_provider.dart';
import 'package:vidyanexis/controller/side_bar_provider.dart';
import 'package:vidyanexis/controller/notification_provider.dart';
import 'package:vidyanexis/presentation/pages/home/customer_details_page.dart';
import 'package:vidyanexis/utils/csv_function.dart';
import 'package:vidyanexis/presentation/widgets/customer/add_follow_up_dialog.dart';
import 'package:vidyanexis/presentation/widgets/customer/add_quotation.dart';
import 'package:vidyanexis/presentation/widgets/customer/add_task.dart';
import 'package:vidyanexis/presentation/widgets/customer/add_task_mobile.dart';
import 'package:vidyanexis/presentation/widgets/customer/upload_image.dart';
import 'package:vidyanexis/presentation/widgets/home/new_drawer_widget.dart';
import 'package:vidyanexis/presentation/widgets/home/table_cell.dart';
import 'package:vidyanexis/presentation/widgets/home/table_skeleton_loader.dart';
import 'package:vidyanexis/presentation/widgets/home/confirmation_dialog_widget.dart';
import 'package:vidyanexis/controller/lead_details_provider.dart';
import 'package:vidyanexis/controller/customer_details_provider.dart';
import 'package:vidyanexis/controller/models/task_type_model.dart';
import 'package:vidyanexis/controller/models/add_task_model.dart';
import 'package:vidyanexis/controller/models/search_user_details_model.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_multi_level_dropdown.dart';
import 'package:vidyanexis/utils/excel_action_helper.dart';
import 'package:vidyanexis/utils/extensions.dart';
import 'dart:developer';
import 'package:go_router/go_router.dart';
import 'package:vidyanexis/presentation/widgets/home/auto_complete_textfield_search.dart';

class CustomerStatusFilterOption {
  final int id;
  final String name;

  const CustomerStatusFilterOption({required this.id, required this.name});
}

class CustomerUserFilterOption {
  final int id;
  final String name;

  const CustomerUserFilterOption({required this.id, required this.name});
}

class CustomerEnquiryForFilterOption {
  final int id;
  final String name;

  const CustomerEnquiryForFilterOption({required this.id, required this.name});
}

class CustomerEnquirySourceFilterOption {
  final int id;
  final String name;

  const CustomerEnquirySourceFilterOption(
      {required this.id, required this.name});
}

class CustomerDepartmentFilterOption {
  final int id;
  final String name;

  const CustomerDepartmentFilterOption({required this.id, required this.name});
}

class CustomerBranchFilterOption {
  final int id;
  final String name;

  const CustomerBranchFilterOption({required this.id, required this.name});
}

class CustomerPage extends StatefulWidget {
  final bool fromDashBoard;
  const CustomerPage({super.key, this.fromDashBoard = false});
  static _CustomerPageState? _currentState;

  static void callFunction(int customerId) {
    _currentState?.onItemClick(customerId);
  }

  @override
  State<CustomerPage> createState() => _CustomerPageState();
}

class _CustomerPageState extends State<CustomerPage> {
  ScrollController scrollController = ScrollController();
  TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNodeWeb = FocusNode();
  final FocusNode searchFocusNodeMobile = FocusNode();

  final TextEditingController _statusFilterController =
      TextEditingController(text: 'All');
  final FocusNode _statusFilterFocusNode = FocusNode();

  final TextEditingController _assignedStaffFilterController =
      TextEditingController(text: 'All');
  final FocusNode _assignedStaffFilterFocusNode = FocusNode();

  final TextEditingController _enquiryForFilterController =
      TextEditingController(text: 'All');
  final FocusNode _enquiryForFilterFocusNode = FocusNode();

  final TextEditingController _enquirySourceFilterController =
      TextEditingController(text: 'All');
  final FocusNode _enquirySourceFilterFocusNode = FocusNode();

  final TextEditingController _departmentFilterController =
      TextEditingController(text: 'All');
  final FocusNode _departmentFilterFocusNode = FocusNode();

  final TextEditingController _branchFilterController =
      TextEditingController(text: 'All');
  final FocusNode _branchFilterFocusNode = FocusNode();

  final _horizontalScrollController = ScrollController();
  late final ScrollController _fixedVerticalController;
  late final ScrollController _scrollableVerticalController;

  Future<void> _openMaps(String location) async {
    if (location.isEmpty || location == 'null' || location == '-') return;
    String cleanLocation = location.trim();
    if (cleanLocation.startsWith('http://') ||
        cleanLocation.startsWith('https://')) {
      try {
        await launchUrl(Uri.parse(cleanLocation),
            mode: LaunchMode.externalApplication);
        return;
      } catch (e) {
        debugPrint('Error launching existing URL: $e');
        RegExp coordRegex = RegExp(r'q=(-?\d+\.?\d*),(-?\d+\.?\d*)');
        Match? match = coordRegex.firstMatch(cleanLocation);
        if (match != null) {
          String coords = '${match.group(1)},${match.group(2)}';
          String newUrl = 'https://www.google.com/maps/search/$coords';
          await launchUrl(Uri.parse(newUrl),
              mode: LaunchMode.externalApplication);
        }
      }
    } else {
      String newUrl =
          'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(cleanLocation)}';
      await launchUrl(Uri.parse(newUrl), mode: LaunchMode.externalApplication);
    }
  }

  Timer? _debounce;
  bool _isSyncing = false;
  final ValueNotifier<int?> _hoveredRowNotifier = ValueNotifier<int?>(null);
  SidebarProvider get sideProvider =>
      Provider.of<SidebarProvider>(context, listen: false);
  int userId = 0;
  String userName = '';
  String userType = '';

  @override
  void initState() {
    super.initState();
    CustomerPage._currentState = this;
    _fixedVerticalController = ScrollController();
    _scrollableVerticalController = ScrollController();

    _fixedVerticalController.addListener(_syncScrollFromFixed);
    _scrollableVerticalController.addListener(_syncScrollFromScrollable);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final customerProvider =
          Provider.of<CustomerProvider>(context, listen: false);
      final settingsProvider =
          Provider.of<SettingsProvider>(context, listen: false);
      if (!settingsProvider.canViewCustomerMeAndAll) {
        customerProvider.setEntryType('myown', notify: false);
      }

      customerProvider.setSearchCriteria('', '', '',
          clearData: false, notify: false);

      //only for ramco
      if (settingsProvider.ramcoSort == 1) {
        customerProvider.setSortOption(13, context, fetchData: false); // Creation Date (Newest)
      } else {
        customerProvider.setSortOption(0, context, fetchData: false); // existing Default
      }

      // Priority 1: Load customer field config & customer rows first without competing dropdown calls
      customerProvider.getCustomerFieldsApi();
      await customerProvider.getSearchCustomers(context,
          isSilent: false, showModalLoader: false);
      if (!mounted) return;

      // Priority 2: Load user prefs, settings & dropdowns after rows are fetched
      SharedPreferences preferences = await SharedPreferences.getInstance();
      if (!mounted) return;
      userId = int.tryParse(preferences.getString('userId') ?? "0") ?? 0;
      userName = preferences.getString('userName') ?? "";
      userType = preferences.getString('userType') ?? "";

      settingsProvider.searchBranch(context);
      settingsProvider.searchDepartment('', context);
      settingsProvider.getCompanyDetails();

      final provider = Provider.of<DropDownProvider>(context, listen: false);
      provider.getUserDetails(context);
      provider.getFollowUpStatusCustomer(context);
      provider.getEnquirySource(context);
      provider.getEnquiryFor(context);
      provider.getTaskType(context);

      //search
      // searchController.addListener(() {
      //   customerProvider.selectDateFilterOption(null);
      //   customerProvider.removeStatus();
      //   String query = searchController.text;
      //   print(query);
      //   customerProvider.getSearchCustomers(query, '', '', '', context);
      // });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _fixedVerticalController.dispose();
    _scrollableVerticalController.dispose();
    _horizontalScrollController.dispose();
    searchController.dispose();
    scrollController.dispose();
    searchFocusNodeWeb.dispose();
    searchFocusNodeMobile.dispose();
    _statusFilterController.dispose();
    _statusFilterFocusNode.dispose();
    _assignedStaffFilterController.dispose();
    _assignedStaffFilterFocusNode.dispose();
    _enquiryForFilterController.dispose();
    _enquiryForFilterFocusNode.dispose();
    _enquirySourceFilterController.dispose();
    _enquirySourceFilterFocusNode.dispose();
    _departmentFilterController.dispose();
    _departmentFilterFocusNode.dispose();
    _branchFilterController.dispose();
    _branchFilterFocusNode.dispose();
    _hoveredRowNotifier.dispose();
    super.dispose();
  }

  void _syncScrollFromFixed() {
    if (_isSyncing) return;
    _isSyncing = true;
    if (_scrollableVerticalController.hasClients) {
      _scrollableVerticalController.jumpTo(_fixedVerticalController.offset);
    }
    _isSyncing = false;
  }

  void _syncScrollFromScrollable() {
    if (_isSyncing) return;
    _isSyncing = true;
    if (_fixedVerticalController.hasClients) {
      _fixedVerticalController.jumpTo(_scrollableVerticalController.offset);
    }
    _isSyncing = false;
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      final customerProvider =
          Provider.of<CustomerProvider>(context, listen: false);
      customerProvider.setSearchCriteria(
          query, customerProvider.fromDateS, customerProvider.toDateS);
      customerProvider.getSearchCustomers(context, isSilent: true);
    });
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void onItemClick(dynamic customerId) {
    if (AppStyles.isWebScreen(context)) {
      sideProvider.replaceWidgetCustomer(false, customerId.toString());
    } else {
      context.push('${CustomerDetailsScreen.route}$customerId/${'true'}');
    }
  }

  Future<void> loadExistingAudioFiles(List<AudioFileLead> audioFiless) async {
    final audioProvider =
        Provider.of<AudioFileProvider>(context, listen: false);

    // Clear any existing files first
    audioProvider.clearAudios();

    // Filter and load only audio files
    final audioFiles =
        audioFiless.where((file) => file.fileType == 'audio').toList();

    for (var audioFile in audioFiles) {
      try {
        // Create an AudioFile object with the remote URL
        final newAudioFile = AudioFile(
          data: Uint8List(0), // We'll use blobUrl for remote files
          name: audioFile.fileName ?? 'audio_file',
          extension: audioFile.filePath!.split('.').last.toLowerCase(),
          existingPath: audioFile.filePath, // Store the full URL
        );

        // For remote files, we'll use the URL directly for playback
        newAudioFile.blobUrl = audioFile.filePath;

        // Add to provider
        audioProvider.addExistingAudioFile(newAudioFile);

        print('Added existing audio file: ${audioFile.fileName}');
      } catch (e) {
        print('Error loading existing audio file: $e');
        // You might want to show a snackbar or toast here
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading audio: ${audioFile.fileName}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final customerProvider = Provider.of<CustomerProvider>(context);
    final provider = Provider.of<DropDownProvider>(context, listen: false);
    final settingsProvider = Provider.of<SettingsProvider>(context);

    // Calculate dynamic heights for table
    final screenHeight = MediaQuery.of(context).size.height;
    const headerHeight = 60.0;
    const searchBarHeight = 70.0;
    const paginationHeight = 60.0;
    const tableHeaderHeight = 44.0;
    final double rowHeight = AppStyles.isWebScreen(context) ? 52.0 : 52.0;
    return Scaffold(
      key: _scaffoldKey,
      body: SafeArea(
        child: Container(
          color: const Color(0xFFF8FAFC),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              AppStyles.isWebScreen(context)
                  ? Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 10.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              if (widget.fromDashBoard) ...[
                                InkWell(
                                  onTap: () {
                                    Navigator.pop(context);
                                  },
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                          color: const Color(0xFFE2E8F0)),
                                    ),
                                    child: const Icon(
                                      Icons.arrow_back,
                                      size: 18,
                                      color: Color(0xFF475569),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryBlue,
                                    borderRadius: BorderRadius.circular(10),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primaryBlue
                                            .withValues(alpha: 0.2),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.group_outlined,
                                    size: 20,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Customers',
                                  style: GoogleFonts.inter(
                                    fontSize: 20,
                                    color: const Color(0xFF0F172A),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              // Entry Type Filter
                              if (settingsProvider.canViewCustomerMeAndAll)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () {
                                        customerProvider.setEntryType('myown');
                                        customerProvider
                                            .getSearchCustomers(context);
                                      },
                                      child: Container(
                                        padding:
                                            const EdgeInsets.only(bottom: 2),
                                        decoration: BoxDecoration(
                                          border: Border(
                                            bottom: BorderSide(
                                              color:
                                                  customerProvider.entryType !=
                                                          'all'
                                                      ? AppColors.primaryBlue
                                                      : Colors.transparent,
                                              width: 2.0,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          'ME',
                                          style: TextStyle(
                                            color: customerProvider.entryType !=
                                                    'all'
                                                ? AppColors.primaryBlue
                                                : Colors.grey,
                                            fontWeight:
                                                customerProvider.entryType !=
                                                        'all'
                                                    ? FontWeight.w600
                                                    : FontWeight.normal,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () {
                                        customerProvider.setEntryType('all');
                                        customerProvider
                                            .getSearchCustomers(context);
                                      },
                                      child: Container(
                                        padding:
                                            const EdgeInsets.only(bottom: 2),
                                        decoration: BoxDecoration(
                                          border: Border(
                                            bottom: BorderSide(
                                              color:
                                                  customerProvider.entryType ==
                                                          'all'
                                                      ? AppColors.primaryBlue
                                                      : Colors.transparent,
                                              width: 2.0,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          'ALL',
                                          style: TextStyle(
                                            color: customerProvider.entryType ==
                                                    'all'
                                                ? AppColors.primaryBlue
                                                : Colors.grey,
                                            fontWeight:
                                                customerProvider.entryType ==
                                                        'all'
                                                    ? FontWeight.w600
                                                    : FontWeight.normal,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              Container(
                                width: 280,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      color: const Color(0xFFE2E8F0),
                                      width: 1.0),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.02),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: TextField(
                                  controller: searchController,
                                  focusNode: searchFocusNodeWeb,
                                  onChanged: _onSearchChanged,
                                  textAlignVertical: TextAlignVertical.center,
                                  onTap: () {
                                    Future.microtask(() {
                                      if (searchController.text.isNotEmpty &&
                                          searchController
                                                  .selection.baseOffset ==
                                              0 &&
                                          searchController
                                                  .selection.extentOffset ==
                                              searchController.text.length) {
                                        searchController.selection =
                                            TextSelection.collapsed(
                                                offset: searchController
                                                    .text.length);
                                      }
                                    });
                                  },
                                  onSubmitted: (query) {
                                    if (_debounce?.isActive ?? false) {
                                      _debounce!.cancel();
                                    }
                                    customerProvider.setSearchCriteria(
                                      query,
                                      customerProvider.fromDateS,
                                      customerProvider.toDateS,
                                    );
                                    customerProvider.getSearchCustomers(context,
                                        isSilent: true);
                                  },
                                  decoration: InputDecoration(
                                    hintText: 'Search here...',
                                    hintStyle: GoogleFonts.inter(
                                      color: const Color(0xFF94A3B8),
                                      fontSize: 13,
                                    ),
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 10),
                                    suffixIcon: GestureDetector(
                                      onTap: () {
                                        if (_debounce?.isActive ?? false) {
                                          _debounce!.cancel();
                                        }
                                        customerProvider.setSearchCriteria(
                                          searchController.text,
                                          customerProvider.fromDateS,
                                          customerProvider.toDateS,
                                        );
                                        customerProvider.getSearchCustomers(
                                            context,
                                            isSilent: true);
                                      },
                                      child: const Icon(Icons.search,
                                          color: Color(0xFF64748B), size: 18),
                                    ),
                                  ),
                                ),
                              ),
                              PopupMenuButton<int>(
                                tooltip: 'Sort By',
                                onSelected: (int value) {
                                  customerProvider.setSortOption(
                                      value, context);
                                },
                                child: Container(
                                  height: 38,
                                  width: 38,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                        color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: const Icon(
                                    Icons.swap_vert_rounded,
                                    color: Color(0xFF475569),
                                    size: 18,
                                  ),
                                ),
                                itemBuilder: (BuildContext context) => [
                                  const PopupMenuItem(
                                      value: 0, child: Text('Default')),
                                  const PopupMenuItem(
                                      value: 9, child: Text('Latest')),
                                  const PopupMenuItem(
                                      value: 1,
                                      child: Text('ID No (Descending)')),
                                  const PopupMenuItem(
                                      value: 2,
                                      child: Text('ID No (Ascending)')),
                                  const PopupMenuItem(
                                      value: 3,
                                      child: Text('Creation Date (Newest)')),
                                  const PopupMenuItem(
                                      value: 4,
                                      child: Text('Creation Date (Oldest)')),
                                  const PopupMenuItem(
                                      value: 5,
                                      child: Text('Followup Date (Newest)')),
                                  const PopupMenuItem(
                                      value: 6,
                                      child: Text('Followup Date (Oldest)')),
                                  const PopupMenuItem(
                                      value: 7, child: Text('Name (A-Z)')),
                                  const PopupMenuItem(
                                      value: 8, child: Text('Name (Z-A)')),
                                  const PopupMenuItem(
                                      value: 10,
                                      child: Text('Registration Date (ASC)')),
                                  const PopupMenuItem(
                                      value: 11,
                                      child: Text('Registration Date (DESC)')),
                                ],
                              ),
                              CustomFilterButton(
                                onPressed: () {
                                  customerProvider.toggleFilter();
                                },
                                isFilter: customerProvider.isFilter,
                              ),
                              IconButton(
                                icon: const Icon(Icons.refresh,
                                    color: Color(0xFF64748B), size: 20),
                                onPressed: () {
                                  customerProvider.setSearchCriteria(
                                    searchController.text,
                                    customerProvider.fromDateS,
                                    customerProvider.toDateS,
                                  );
                                  customerProvider.getSearchCustomers(context,
                                      isSilent: true);
                                  Provider.of<NotificationProvider>(context,
                                          listen: false)
                                      .fetchOverdueTaskCount(context: context);
                                },
                                tooltip: 'Refresh',
                              ),
                              if (settingsProvider.menuIsSaveMap[167]
                                      .toString() ==
                                  '1')
                                ElevatedButton.icon(
                                  onPressed: () async {
                                    ExcelActionHelper.downloadExcelDirect(
                                      context: context,
                                      fileName: 'Customers.xlsx',
                                      onGenerate: () {
                                        return customerProvider
                                            .getSearchCustomersForExportExcel(
                                                context);
                                      },
                                    );
                                    // if (customerProvider
                                    //     .customerData.isNotEmpty) {
                                    //   exportToExcel(
                                    //     headers: [
                                    //       'Customer Code',
                                    //       'Customer Name',
                                    //       'Mobile No',
                                    //       'Email',
                                    //       'Enquiry For',
                                    //       'Enquiry Source',
                                    //       'Assigned To',
                                    //       'AMC Date',
                                    //       'Next Follow-up Date',
                                    //       'Work Completion Date',
                                    //       'Status',
                                    //       'Total Project Cost',
                                    //     ],
                                    //     data: customerProvider.customerData
                                    //         .map((cust) {
                                    //       return {
                                    //         'Customer Code':
                                    //             cust.getDisplayLeadCode(
                                    //                 settingsProvider
                                    //                     .leadCodeWithEnquiryCode),
                                    //         'Customer Name': cust.customerName,
                                    //         'Mobile No': cust.contactNumber,
                                    //         'Email': cust.email,
                                    //         'Enquiry For': cust.enquiryFor,
                                    //         'Enquiry Source':
                                    //             cust.enquirySourceName,
                                    //         'Assigned To': cust.toUserName,
                                    //         'AMC Date': cust.amcDateDisplay,
                                    //         'Next Follow-up Date':
                                    //             cust.nextFollowUpDate,
                                    //         'Work Completion Date':
                                    //             cust.workCompletionDateDisplay,
                                    //         'Status': cust.statusName,
                                    //         'Total Project Cost':
                                    //             cust.totalProjectCost,
                                    //       };
                                    //     }).toList(),
                                    //     fileName: 'Customers_Export',
                                    //   );
                                    // } else {
                                    //   ScaffoldMessenger.of(context)
                                    //       .showSnackBar(
                                    //     const SnackBar(
                                    //         content: Text('No data to export')),
                                    //   );
                                    // }
                                  },
                                  icon:
                                      const Icon(Icons.file_download, size: 16),
                                  label: Text(
                                    'Export Excel',
                                    style: GoogleFonts.inter(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.whiteColor,
                                    foregroundColor: const Color(0xFF334155),
                                    side: const BorderSide(
                                        color: Color(0xFFE2E8F0)),
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              if (settingsProvider.menuIsSaveMap[167]
                                          .toString() ==
                                      '1' &&
                                  settingsProvider.menuIsSaveMap[191]
                                          .toString() ==
                                      '1')
                                const SizedBox(width: 8),
                              if (settingsProvider.menuIsSaveMap[191]
                                      .toString() ==
                                  '1')
                                ElevatedButton.icon(
                                  onPressed: () {
                                    ExcelActionHelper.downloadExcelDirect(
                                      context: context,
                                      fileName: 'Customers.xlsx',
                                      onGenerate: () {
                                        return customerProvider
                                            .getSearchCustomersForExportExcel(
                                                context);
                                      },
                                    );
                                    // if (customerProvider
                                    //     .customerData.isNotEmpty) {
                                    //   exportToExcel(
                                    //     headers: [
                                    //       'Customer Name',
                                    //       'Place',
                                    //       'Mobile Number',
                                    //       'AMC Date',
                                    //       'Work Completion Date',
                                    //     ],
                                    //     data: customerProvider.customerData
                                    //         .map((cust) {
                                    //       return {
                                    //         'Customer Name': cust.customerName,
                                    //         'Place': cust.displayPlace,
                                    //         'Mobile Number': cust.contactNumber,
                                    //         'AMC Date': cust.amcDateDisplay,
                                    //         'Work Completion Date':
                                    //             cust.workCompletionDateDisplay,
                                    //       };
                                    //     }).toList(),
                                    //     fileName: 'Customers_Selected_Columns_Export',
                                    //   );
                                    // } else {
                                    //   ScaffoldMessenger.of(context)
                                    //       .showSnackBar(
                                    //     const SnackBar(
                                    //         content: Text('No data to export')),
                                    //   );
                                    // }
                                  },
                                  icon:
                                      const Icon(Icons.file_download, size: 16),
                                  label: Text(
                                    'Export Basic',
                                    style: GoogleFonts.inter(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.whiteColor,
                                    foregroundColor: const Color(0xFF334155),
                                    side: const BorderSide(
                                        color: Color(0xFFE2E8F0)),
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    )
                  //mobile design
                  : Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 4.0), // Further reduced vertical
                      child: Wrap(
                        runSpacing: 10,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            width: double.infinity,
                            height: 38,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                              border:
                                  Border.all(color: Colors.black, width: 1.5),
                            ),
                            child: TextField(
                              controller: searchController,
                              focusNode: searchFocusNodeMobile,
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
                                            offset:
                                                searchController.text.length);
                                  }
                                });
                              },
                              onSubmitted: (query) {
                                if (_debounce?.isActive ?? false) {
                                  _debounce!.cancel();
                                }
                                customerProvider.setSearchCriteria(
                                  query,
                                  customerProvider.fromDateS,
                                  customerProvider.toDateS,
                                );
                                customerProvider.getSearchCustomers(context,
                                    isSilent: true);
                              },
                              decoration: InputDecoration(
                                hintText: 'Search here....',
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.only(
                                    left: 16, right: 16, bottom: 11),
                                suffixIcon: GestureDetector(
                                  onTap: () {
                                    if (_debounce?.isActive ?? false) {
                                      _debounce!.cancel();
                                    }
                                    customerProvider.setSearchCriteria(
                                      searchController.text,
                                      customerProvider.fromDateS,
                                      customerProvider.toDateS,
                                    );
                                    customerProvider.getSearchCustomers(context,
                                        isSilent: true);
                                  },
                                  child: const Icon(Icons.search,
                                      color: Colors.black),
                                ),
                              ),
                            ),
                          ),
                          PopupMenuButton<int>(
                            icon: const Icon(Icons.sort,
                                color: Color(0xFF152D70)),
                            tooltip: 'Sort By',
                            onSelected: (int value) {
                              customerProvider.setSortOption(value, context);
                            },
                            itemBuilder: (BuildContext context) => [
                              const PopupMenuItem(
                                  value: 0, child: Text('Default')),
                              const PopupMenuItem(
                                  value: 9, child: Text('Latest')),
                              const PopupMenuItem(
                                  value: 1, child: Text('ID No (Descending)')),
                              const PopupMenuItem(
                                  value: 2, child: Text('ID No (Ascending)')),
                              const PopupMenuItem(
                                  value: 3,
                                  child: Text('Creation Date (Newest)')),
                              const PopupMenuItem(
                                  value: 4,
                                  child: Text('Creation Date (Oldest)')),
                              const PopupMenuItem(
                                  value: 5,
                                  child: Text('Followup Date (Newest)')),
                              const PopupMenuItem(
                                  value: 6,
                                  child: Text('Followup Date (Oldest)')),
                              const PopupMenuItem(
                                  value: 7, child: Text('Name (A-Z)')),
                              const PopupMenuItem(
                                  value: 8, child: Text('Name (Z-A)')),
                              const PopupMenuItem(
                                  value: 10,
                                  child: Text('Registration Date (ASC)')),
                              const PopupMenuItem(
                                  value: 11,
                                  child: Text('Registration Date (DESC)')),
                            ],
                          ),
                          const SizedBox(width: 8),
                          CustomFilterButton(
                            onPressed: () {
                              customerProvider.toggleFilter();
                              print(customerProvider.isFilter);
                            },
                            isFilter: customerProvider.isFilter,
                          ),
                          const SizedBox(width: 16),
                        ],
                      ),
                    ),
              if (customerProvider.isFilter)
                Container(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 4.0),
                  padding: const EdgeInsets.all(12.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _buildStatusFilter(customerProvider, provider),
                      GestureDetector(
                        onTap: () {
                          onClickTopButton(context);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: customerProvider.fromDate != null ||
                                        customerProvider.toDate != null
                                    ? AppColors.primaryBlue
                                    : const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: 14,
                                color: Color(0xFF64748B),
                              ),
                              const SizedBox(width: 6),
                              if (customerProvider.fromDate == null &&
                                  customerProvider.toDate == null)
                                const Text(
                                  'Follow Up Date: All',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF334155),
                                  ),
                                ),
                              if (customerProvider.fromDate != null &&
                                  customerProvider.toDate != null)
                                Text(
                                  'Follow Up Date : ${customerProvider.formattedFromDate} - ${customerProvider.formattedToDate}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF334155),
                                  ),
                                ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.keyboard_arrow_down,
                                color: Color(0xFF64748B),
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          onClickAmcDateButton(context);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: customerProvider.amcFromDate != null ||
                                        customerProvider.amcToDate != null
                                    ? AppColors.primaryBlue
                                    : const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: 14,
                                color: Color(0xFF64748B),
                              ),
                              const SizedBox(width: 6),
                              if (customerProvider.amcFromDate == null &&
                                  customerProvider.amcToDate == null)
                                const Text(
                                  'AMC Date: All',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF334155),
                                  ),
                                ),
                              if (customerProvider.amcFromDate != null &&
                                  customerProvider.amcToDate != null)
                                Text(
                                  'AMC Date : ${customerProvider.formattedAmcFromDate} - ${customerProvider.formattedAmcToDate}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF334155),
                                  ),
                                ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.keyboard_arrow_down,
                                color: Color(0xFF64748B),
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          onClickWcDateButton(context);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: customerProvider.wcFromDate != null ||
                                        customerProvider.wcToDate != null
                                    ? AppColors.primaryBlue
                                    : const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: 14,
                                color: Color(0xFF64748B),
                              ),
                              const SizedBox(width: 6),
                              if (customerProvider.wcFromDate == null &&
                                  customerProvider.wcToDate == null)
                                const Text(
                                  'Work Completion Date: All',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF334155),
                                  ),
                                ),
                              if (customerProvider.wcFromDate != null &&
                                  customerProvider.wcToDate != null)
                                Text(
                                  'Work Completion Date : ${customerProvider.formattedWcFromDate} - ${customerProvider.formattedWcToDate}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF334155),
                                  ),
                                ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.keyboard_arrow_down,
                                color: Color(0xFF64748B),
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (userType == '1') ...[
                        _buildAssignedStaffFilter(customerProvider, provider),
                      ],
                      _buildEnquiryForFilter(customerProvider, provider),
                      _buildEnquirySourceFilter(customerProvider, provider),
                      _buildDepartmentFilter(customerProvider, settingsProvider),
                      if (settingsProvider.isBranchFilterEnabled)
                        _buildBranchFilter(customerProvider, settingsProvider),
                      if (customerProvider.fromDate != null ||
                          customerProvider.toDate != null ||
                          customerProvider.amcFromDate != null ||
                          customerProvider.amcToDate != null ||
                          customerProvider.wcFromDate != null ||
                          customerProvider.wcToDate != null ||
                          (customerProvider.selectedStatus != null &&
                              customerProvider.selectedStatus != 0) ||
                          (customerProvider.selectedUser != null &&
                              customerProvider.selectedUser != 0) ||
                          (customerProvider.selectedEnquiryFor != null &&
                              customerProvider.selectedEnquiryFor != 0) ||
                          (customerProvider.selectedEnquirySource != null &&
                              customerProvider.selectedEnquirySource != 0) ||
                          (customerProvider.selectedDepartment != null &&
                              customerProvider.selectedDepartment != 0) ||
                          (customerProvider.selectedBranch != null &&
                              customerProvider.selectedBranch != 0) ||
                          customerProvider.search.isNotEmpty)
                        ElevatedButton(
                          onPressed: () {
                            customerProvider.clearAllFilters();
                            searchController.clear();
                            _statusFilterController.text = 'All';
                            _assignedStaffFilterController.text = 'All';
                            _enquiryForFilterController.text = 'All';
                            _enquirySourceFilterController.text = 'All';
                            _departmentFilterController.text = 'All';
                            _branchFilterController.text = 'All';
                            customerProvider.getSearchCustomers(context,
                                isSilent: true);
                          },
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                            backgroundColor: const Color(0xFFFCEAEB),
                            foregroundColor: const Color(0xFFE12D4D),
                            elevation: 0,
                            side: const BorderSide(color: Color(0xFFF8B4BC)),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                          ),
                          child: const Text('Reset'),
                        ),
                    ],
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 4.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: AppStyles.isWebScreen(context)
                          ? _buildWebTable(
                              context,
                              customerProvider,
                              settingsProvider,
                              provider,
                              rowHeight,
                              tableHeaderHeight,
                            )
                          : Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: _buildMobileList(
                                context,
                                customerProvider,
                                settingsProvider,
                                provider,
                              ),
                            ),
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildPaginationControls(context),
    );
  }

  Widget _buildWebTable(
    BuildContext context,
    CustomerProvider customerProvider,
    SettingsProvider settingsProvider,
    DropDownProvider provider,
    double rowHeight,
    double tableHeaderHeight,
  ) {
    final bool showCustomerCode = settingsProvider.menuIsViewMap[184] == 1;
    final bool showLeadCode = settingsProvider.showLeadCode == 1;
    final bool showLocation = settingsProvider.menuIsViewMap[142] == 1;
    final bool showRamcoLocation =
        settingsProvider.ramcoLocationPermission == 1;
    final bool showConsumerName = settingsProvider.consumerNameMandatory == 1;

    final bool apiLoaded = customerProvider.customerFields.isNotEmpty;

    // Sort fields by API sort value, show only visible ones
    final sortedFields = List.of(customerProvider.customerFields)
      ..sort((a, b) => (a.sort ?? 99).compareTo(b.sort ?? 99));

    // Helper: is a field ID visible — if API not loaded, always show
    bool visible(int id) =>
        !apiLoaded || customerProvider.isCustomerFieldVisible(id);
    // Helper: get field name — if API not loaded, use fallback
    String fieldName(int id, String fallback) => !apiLoaded
        ? fallback
        : customerProvider.getCustomerFieldName(id, fallback);

    // Fixed section: Sl No + Lead Code (if enabled) + Customer Code + Name + Consumer Name (if enabled) + Mobile
    // (fields 1,2,3 are always in the fixed/frozen left panel)
    final double fixedWidth = 80.0 +
        (showLeadCode ? 150.0 : 0.0) +
        (showCustomerCode ? 150.0 : 0.0) +
        (visible(1) ? 230.0 : 0.0) +
        (showConsumerName ? 150.0 : 0.0) +
        (visible(3) ? 140.0 : 0.0);

    // Scrollable fields: 2 (Place), 4-11 in API sort order (11 = custom fields position)
    // If API not loaded, show all in default order ignoring sort/visibility
    final scrollableFieldIds = !apiLoaded
        ? [2, 4, 5, 6, 7, 8, 9, 11, 10]
        : sortedFields
            .where((f) => f.isVisibility == 1)
            .map((f) => f.customerFieldsId!)
            .toList();

    Widget headerCell(double w, String title,
            {Alignment alignment = Alignment.centerLeft}) =>
        TableWidget(
          width: w,
          padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 12.0),
          alignment: alignment,
          data: Text(
            title.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: Color(0xFF64748B),
            ),
          ),
        );

    Widget textCell(double w, String text) => TableWidget(
          width: w,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 12.0),
          data: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 13,
            ),
          ),
        );

    // Collect unique custom fields from customer data
    final Map<dynamic, CustomerCustomField> uniqueCustomFields = {};
    for (var lead in customerProvider.customerData) {
      for (var cf in lead.customFields) {
        final key =
            cf.customFieldId != 0 ? cf.customFieldId : cf.customFieldName;
        if (key != null &&
            key != '' &&
            key != 0 &&
            !uniqueCustomFields.containsKey(key)) {
          uniqueCustomFields[key] = cf;
        }
      }
    }
    final List<CustomerCustomField> customFieldColumns =
        uniqueCustomFields.values.toList()
          ..sort((a, b) => a.order.compareTo(b.order));

    Widget _buildScrollableHeader() {
      return Row(children: [
        for (final id in scrollableFieldIds) ...[
          if (id == 2) headerCell(180, fieldName(2, 'Place')),
          if (id == 4) headerCell(140, fieldName(4, 'AMC Date')),
          if (id == 5) headerCell(190, fieldName(5, 'Work Completion Date')),
          if (id == 6) headerCell(220, fieldName(6, 'Remarks')),
          if (id == 7) headerCell(160, fieldName(7, 'Follow Up Status')),
          if (id == 8) headerCell(140, fieldName(8, 'Follow Up Date')),
          if (id == 9) headerCell(140, fieldName(9, 'Consumer No')),
          if (id == 10) headerCell(150, fieldName(10, 'Assigned Staff')),
          if (id == 11) ...[
            for (final cf in customFieldColumns)
              headerCell(200, cf.customFieldName),
          ],
          // if (id == 12) headerCell(150, fieldName(12, 'Balance Amount')),
          // if (id == 13) headerCell(150, fieldName(13, 'Quoted Rate')),
        ],
        if (showRamcoLocation) headerCell(120, 'Location'),
        if (showLocation) headerCell(140, 'Location'),
      ]);
    }

    Widget _buildScrollableRow(SearchLeadModel lead) {
      return Row(children: [
        for (final id in scrollableFieldIds) ...[
          if (id == 2) textCell(180, lead.displayPlace),
          if (id == 4) textCell(140, lead.amcDateDisplay),
          if (id == 5) textCell(190, lead.workCompletionDateDisplay),
          if (id == 6) textCell(220, lead.remark),
          if (id == 7)
            TableWidget(
              width: 160,
              alignment: Alignment.centerLeft,
              padding:
                  const EdgeInsets.symmetric(vertical: 4.0, horizontal: 12.0),
              data: lead.statusName.isEmpty
                  ? const SizedBox.shrink()
                  : Tooltip(
                      message: lead.statusName,
                      child: InkWell(
                        onTap: () => settingsProvider.customerStatusBlock == 1
                            ? null
                            : _onStatusClick(context, lead),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: parseColor(lead.colorCode)
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            lead.statusName.toUpperCase(),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: TextStyle(
                              color: parseColor(lead.colorCode),
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          if (id == 8)
            textCell(
                140,
                lead.nextFollowUpDate.isNotEmpty
                    ? lead.nextFollowUpDate.toDayMonthYearFormat()
                    : ''),
          if (id == 9) textCell(140, lead.consumerNo),
          if (id == 10) textCell(150, lead.toUserName),
          if (id == 11) ...[
            for (final cf in customFieldColumns)
              TableWidget(
                width: 200,
                alignment: Alignment.centerLeft,
                padding:
                    const EdgeInsets.symmetric(vertical: 4.0, horizontal: 12.0),
                data: Tooltip(
                  message: lead.customFields
                      .firstWhere(
                        (c) =>
                            (cf.customFieldId != 0 &&
                                c.customFieldId == cf.customFieldId) ||
                            (cf.customFieldId == 0 &&
                                c.customFieldName == cf.customFieldName),
                        orElse: () => CustomerCustomField(),
                      )
                      .datavalue,
                  child: Text(
                    lead.customFields
                        .firstWhere(
                          (c) =>
                              (cf.customFieldId != 0 &&
                                  c.customFieldId == cf.customFieldId) ||
                              (cf.customFieldId == 0 &&
                                  c.customFieldName == cf.customFieldName),
                          orElse: () => CustomerCustomField(),
                        )
                        .datavalue,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.black, fontSize: 13),
                  ),
                ),
              ),
            for (final cf in customFieldColumns) ...[
              () {
                final matchedCf = lead.customFields.firstWhere(
                  (c) =>
                      (cf.customFieldId != 0 &&
                          c.customFieldId == cf.customFieldId) ||
                      (cf.customFieldId == 0 &&
                          c.customFieldName == cf.customFieldName),
                  orElse: () => CustomerCustomField(),
                );
                return TableWidget(
                  width: 200,
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                  padding: const EdgeInsets.symmetric(
                      vertical: 6.0, horizontal: 8.0),
                  data: Tooltip(
                    message: matchedCf.datavalue,
                    child: Text(
                      matchedCf.datavalue,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          color: Colors.black,
                          fontSize: 12),
                    ),
                  ),
                );
              }(),
            ],
          ],
          // if (id == 12) textCell(150, lead.balanceAmount),
          // if (id == 13) textCell(150, lead.totalProjectCost),
        ],
        if (showRamcoLocation)
          textCell(
              120,
              (lead.location?.toString() ?? '').trim().isNotEmpty
                  ? 'Yes'
                  : 'No'),
        if (showLocation) textCell(140, lead.locationName ?? ''),
      ]);
    }

    final double scrollableWidth = scrollableFieldIds.fold(0.0, (sum, id) {
          final w = {
            2: 180.0,
            4: 140.0,
            5: 190.0,
            6: 220.0,
            7: 160.0,
            8: 140.0,
            9: 140.0,
            10: 150.0,
            11: customFieldColumns.length * 200.0
          };
          return sum + (w[id] ?? 0.0);
        }) +
        (showRamcoLocation ? 120.0 : 0.0) +
        (showLocation ? 140.0 : 0.0);

    return Scrollbar(
      controller: _scrollableVerticalController,
      thumbVisibility: true,
      trackVisibility: true,
      interactive: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // Fixed columns section
          SizedBox(
            width: fixedWidth,
            child: Column(
              children: [
                // Fixed Header
                Container(
                  height: tableHeaderHeight,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8FAFC),
                    border: Border(
                      bottom: BorderSide(
                        color: Color(0xFFE2E8F0),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      headerCell(80, 'Sl No.', alignment: Alignment.center),
                      if (showLeadCode) headerCell(150, 'Lead Code'),
                      if (showCustomerCode) headerCell(150, 'Customer Code'),
                      if (visible(1))
                        headerCell(230, fieldName(1, 'Customer Name')),
                      if (showConsumerName)
                        headerCell(
                          150,
                          settingsProvider.getPermissionCaption(
                              "Consumer Name", "Consumer Name"),
                        ),
                      if (visible(3))
                        headerCell(140, fieldName(3, 'Mobile no')),
                    ],
                  ),
                ),
                // Fixed Data Rows
                Expanded(
                  child: customerProvider.isLoading &&
                          customerProvider.customerData.isEmpty
                      ? TableSkeletonLoader(
                          rowHeight: rowHeight,
                          showAvatar: true,
                        )
                      : customerProvider.customerData.isEmpty
                          ? const CommonEmptyState(
                              message: 'No data available')
                          : ScrollConfiguration(
                          behavior: ScrollConfiguration.of(context)
                              .copyWith(scrollbars: false),
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: false,
                            controller: _fixedVerticalController,
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: customerProvider.customerData.length,
                            itemBuilder: (context, index) {
                              if (index >=
                                  customerProvider.customerData.length) {
                                return const SizedBox();
                              }
                              var lead = customerProvider.customerData[index];
                              return MouseRegion(
                                onEnter: (_) {
                                  if (_hoveredRowNotifier.value != index) {
                                    _hoveredRowNotifier.value = index;
                                  }
                                },
                                onExit: (_) {
                                  if (_hoveredRowNotifier.value == index) {
                                    _hoveredRowNotifier.value = null;
                                  }
                                },
                                child: ValueListenableBuilder<int?>(
                                  valueListenable: _hoveredRowNotifier,
                                  builder: (context, hoveredIdx, child) {
                                    return Container(
                                      height: rowHeight,
                                      decoration: BoxDecoration(
                                        color: index == hoveredIdx
                                            ? const Color(0xFFF1F5F9)
                                            : (index.isEven
                                                ? Colors.white
                                                : const Color(0xFFFAFBFD)),
                                        border: const Border(
                                            bottom: BorderSide(
                                                color: Color(0xFFF1F5F9))),
                                      ),
                                      child: child,
                                    );
                                  },
                                  child: Row(
                                    children: [
                                      TableWidget(
                                        width: 80,
                                        alignment: Alignment.center,
                                        fontSize: 13,
                                        color: Colors.black,
                                        fontWeight: FontWeight.normal,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 4.0, horizontal: 12.0),
                                        title: ((index + 1) +
                                                customerProvider.startLimit -
                                                1)
                                            .toString(),
                                      ),
                                      if (showLeadCode)
                                        TableWidget(
                                          width: 150,
                                          fontSize: 13,
                                          color: Colors.black,
                                          fontWeight: FontWeight.normal,
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 4.0, horizontal: 12.0),
                                          title: lead.leadCode,
                                        ), // lead code
                                      if (showCustomerCode)
                                        TableWidget(
                                          width: 150,
                                          fontSize: 13,
                                          color: Colors.black,
                                          fontWeight: FontWeight.normal,
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 4.0, horizontal: 12.0),
                                          title: settingsProvider
                                                      .showCustomerCode ==
                                                  1
                                              ? lead.customerCode
                                              : lead.registrationNo,
                                        ),
                                      if (visible(1))
                                        TableWidget(
                                          width: 230,
                                          alignment: Alignment.centerLeft,
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 4.0, horizontal: 12.0),
                                          data: Row(
                                            children: [
                                              _buildCustomerInitialsAvatar(
                                                  lead.customerName),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: InkWell(
                                                  onTap: () => onItemClick(
                                                      lead.customerId),
                                                  child: Tooltip(
                                                    message: lead.customerName,
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets
                                                              .symmetric(
                                                              vertical: 2.0),
                                                      child: Text(
                                                        lead.customerName,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        maxLines: 1,
                                                        style: const TextStyle(
                                                          color:
                                                              Color(0xFF3730A3),
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          fontSize: 13,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              _HoverMenuAnchor(
                                                builder: (context, controller,
                                                    onHover, child) {
                                                  return InkWell(
                                                    onTap: () {
                                                      if (controller.isOpen) {
                                                        controller.close();
                                                      } else {
                                                        controller.open();
                                                      }
                                                    },
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
                                                    child: Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              3),
                                                      decoration: BoxDecoration(
                                                        color: AppColors
                                                            .primaryBlue
                                                            .withValues(
                                                                alpha: 0.1),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(6),
                                                      ),
                                                      child: const Icon(
                                                        Icons
                                                            .keyboard_arrow_down,
                                                        size: 18,
                                                        color: AppColors
                                                            .primaryBlue,
                                                      ),
                                                    ),
                                                  );
                                                },
                                                menuChildren: [
                                                  if (settingsProvider
                                                      .hasTaskManualCreationPermission)
                                                    (onHover) =>
                                                        MultiLevelHoverMenu(
                                                          isSubMenu: false,
                                                          title: 'Create Task',
                                                          onHoverChange:
                                                              (hovering) {
                                                            onHover(hovering);
                                                          },
                                                          leadingIcon:
                                                              const Icon(
                                                                  Icons
                                                                      .add_task,
                                                                  size: 18,
                                                                  color: Colors
                                                                      .teal),
                                                          children: provider
                                                              .taskType
                                                              .where((taskType) =>
                                                                  taskType
                                                                      .manualCreation ==
                                                                  1)
                                                              .expand<Widget>(
                                                                  (taskType) {
                                                            final users = provider
                                                                .searchUserDetails
                                                                .where((user) {
                                                              if (user.workingStatus !=
                                                                  "1")
                                                                return false;
                                                              final taskDeptList = taskType
                                                                  .departmentIds
                                                                  .toString()
                                                                  .split(',')
                                                                  .map((e) =>
                                                                      e.trim())
                                                                  .where((e) =>
                                                                      e.isNotEmpty)
                                                                  .toList();
                                                              final userDeptList = (user
                                                                          .departmentId ??
                                                                      '')
                                                                  .toString()
                                                                  .split(',')
                                                                  .map((e) =>
                                                                      e.trim())
                                                                  .where((e) =>
                                                                      e.isNotEmpty)
                                                                  .toList();

                                                              List<String>
                                                                  transferDeptList =
                                                                  [];
                                                              if (user.transferDepartments !=
                                                                  null) {
                                                                if (user.transferDepartments
                                                                    is Iterable) {
                                                                  for (var t in user
                                                                      .transferDepartments) {
                                                                    if (t
                                                                        is Map) {
                                                                      final tId = t["Department_Id"]
                                                                              ?.toString() ??
                                                                          t["department_id"]
                                                                              ?.toString();
                                                                      if (tId !=
                                                                          null)
                                                                        transferDeptList
                                                                            .add(tId.trim());
                                                                    } else if (t !=
                                                                        null) {
                                                                      transferDeptList.addAll(t
                                                                          .toString()
                                                                          .split(
                                                                              ',')
                                                                          .map((e) =>
                                                                              e.trim()));
                                                                    }
                                                                  }
                                                                } else {
                                                                  transferDeptList.addAll(user
                                                                      .transferDepartments
                                                                      .toString()
                                                                      .split(
                                                                          ',')
                                                                      .map((e) =>
                                                                          e.trim()));
                                                                }
                                                              }

                                                              return taskDeptList.any((dept) =>
                                                                  userDeptList
                                                                      .contains(
                                                                          dept) ||
                                                                  transferDeptList
                                                                      .contains(
                                                                          dept));
                                                            }).toList();

                                                            if (users.isEmpty)
                                                              return <Widget>[];

                                                            return [
                                                              MultiLevelHoverMenu(
                                                                title: taskType
                                                                    .taskTypeName,
                                                                children: users
                                                                    .map(
                                                                        (user) {
                                                                  return MenuItemButton(
                                                                    onPressed:
                                                                        () {
                                                                      _quickSaveTask(
                                                                          lead,
                                                                          taskType,
                                                                          user);
                                                                    },
                                                                    child: Text(
                                                                        user.userDetailsName),
                                                                  );
                                                                }).toList(),
                                                              )
                                                            ];
                                                          }).toList(),
                                                        ),
                                                  if (settingsProvider
                                                          .menuIsSaveMap[16] ==
                                                      1)
                                                    (onHover) => MenuItemButton(
                                                          onHover: onHover,
                                                          onPressed: () =>
                                                              _handleLeadAction(
                                                                  'quotation',
                                                                  lead),
                                                          child: const Row(
                                                            children: [
                                                              Icon(
                                                                  Icons
                                                                      .request_quote,
                                                                  size: 18,
                                                                  color: Colors
                                                                      .orange),
                                                              SizedBox(
                                                                  width: 8),
                                                              Text('Quotation'),
                                                            ],
                                                          ),
                                                        ),
                                                  if (settingsProvider
                                                          .menuIsViewMap[16] ==
                                                      1)
                                                    (onHover) => MenuItemButton(
                                                          onHover: onHover,
                                                          onPressed: () =>
                                                              _handleLeadAction(
                                                                  'quotation_list_tab',
                                                                  lead),
                                                          child: const Row(
                                                            children: [
                                                              Icon(
                                                                  Icons
                                                                      .list_alt,
                                                                  size: 18,
                                                                  color: Colors
                                                                      .orangeAccent),
                                                              SizedBox(
                                                                  width: 8),
                                                              Text(
                                                                  'Quotation list'),
                                                            ],
                                                          ),
                                                        ),
                                                  if (settingsProvider
                                                          .menuIsSaveMap[19] ==
                                                      1)
                                                    (onHover) => MenuItemButton(
                                                          onHover: onHover,
                                                          onPressed: () =>
                                                              _handleLeadAction(
                                                                  'document',
                                                                  lead),
                                                          child: const Row(
                                                            children: [
                                                              Icon(
                                                                  Icons
                                                                      .description,
                                                                  size: 18,
                                                                  color: Colors
                                                                      .purple),
                                                              SizedBox(
                                                                  width: 8),
                                                              Text('Document'),
                                                            ],
                                                          ),
                                                        ),
                                                  if (settingsProvider
                                                          .menuIsViewMap[19] ==
                                                      1)
                                                    (onHover) => MenuItemButton(
                                                          onHover: onHover,
                                                          onPressed: () =>
                                                              _handleLeadAction(
                                                                  'documents_tab',
                                                                  lead),
                                                          child: const Row(
                                                            children: [
                                                              Icon(Icons.folder,
                                                                  size: 18,
                                                                  color: Colors
                                                                      .blue),
                                                              SizedBox(
                                                                  width: 8),
                                                              Text(
                                                                  'Documents Tab'),
                                                            ],
                                                          ),
                                                        ),
                                                  if (settingsProvider
                                                          .menuIsEditMap[4] ==
                                                      1)
                                                    (onHover) => MenuItemButton(
                                                          onHover: onHover,
                                                          onPressed: () =>
                                                              _handleLeadAction(
                                                                  'edit', lead),
                                                          child: const Row(
                                                            children: [
                                                              Icon(Icons.edit,
                                                                  size: 18,
                                                                  color: Colors
                                                                      .blue),
                                                              SizedBox(
                                                                  width: 8),
                                                              Text(
                                                                  'Edit Customer'),
                                                            ],
                                                          ),
                                                        ),
                                                  if (settingsProvider
                                                          .menuIsDeleteMap[4] ==
                                                      1)
                                                    (onHover) => MenuItemButton(
                                                          onHover: onHover,
                                                          onPressed: () =>
                                                              _handleLeadAction(
                                                                  'delete',
                                                                  lead),
                                                          child: const Row(
                                                            children: [
                                                              Icon(Icons.delete,
                                                                  size: 18,
                                                                  color: Colors
                                                                      .red),
                                                              SizedBox(
                                                                  width: 8),
                                                              Text('Delete'),
                                                            ],
                                                          ),
                                                        ),
                                                  if (settingsProvider
                                                          .menuIsViewMap[226] ==
                                                      1)
                                                    (onHover) => MenuItemButton(
                                                          onHover: onHover,
                                                          onPressed: () {
                                                            showDialog(
                                                              context: context,
                                                              builder:
                                                                  (BuildContext
                                                                      context) {
                                                                return AlertDialog(
                                                                  title: const Text(
                                                                      'Delete All Tasks'),
                                                                  content:
                                                                      const Text(
                                                                    'Are you sure you want to delete all tasks for this lead? This action cannot be undone.',
                                                                  ),
                                                                  actions: [
                                                                    TextButton(
                                                                      onPressed:
                                                                          () =>
                                                                              Navigator.of(context).pop(),
                                                                      child: const Text(
                                                                          'Cancel'),
                                                                    ),
                                                                    TextButton(
                                                                      onPressed:
                                                                          () {
                                                                        final leadsProvider = Provider.of<LeadsProvider>(
                                                                            context,
                                                                            listen:
                                                                                false);
                                                                        leadsProvider
                                                                            .deleteAllTasks(
                                                                          context:
                                                                              context,
                                                                          customerId: lead
                                                                              .customerId
                                                                              .toString(),
                                                                        );
                                                                      },
                                                                      child:
                                                                          const Text(
                                                                        'Delete',
                                                                        style: TextStyle(
                                                                            color:
                                                                                Colors.redAccent),
                                                                      ),
                                                                    ),
                                                                  ],
                                                                );
                                                              },
                                                            );
                                                          },
                                                          child: Row(
                                                            children: [
                                                              Icon(Icons.delete,
                                                                  size: 18,
                                                                  color: Colors
                                                                      .redAccent),
                                                              SizedBox(
                                                                  width: 8),
                                                              Text(
                                                                  'Delete All Tasks'),
                                                            ],
                                                          ),
                                                        ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      if (showConsumerName)
                                        TableWidget(
                                          width: 150,
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 4.0, horizontal: 12.0),
                                          alignment: Alignment.centerLeft,
                                          data: Tooltip(
                                            message: lead.consumerName,
                                            child: Text(
                                              lead.consumerName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: Colors.black,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                        ),
                                      if (visible(3))
                                        TableWidget(
                                          width: 140,
                                          fontSize: 13,
                                          color: Colors.black,
                                          fontWeight: FontWeight.normal,
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 4.0, horizontal: 12.0),
                                          title: lead.contactNumber,
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
          ),
          // Scrollable columns section
          Expanded(
            child: Scrollbar(
              controller: _horizontalScrollController,
              thumbVisibility: true,
              trackVisibility: true,
              interactive: true,
              child: SingleChildScrollView(
                controller: _horizontalScrollController,
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: scrollableWidth,
                  child: Column(
                    children: [
                      // Scrollable Header
                      Container(
                        height: tableHeaderHeight,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF8FAFC),
                          border: Border(
                            bottom: BorderSide(
                              color: Color(0xFFE2E8F0),
                            ),
                          ),
                        ),
                        child: _buildScrollableHeader(),
                      ),
                      // Scrollable Data Rows
                      Expanded(
                        child: customerProvider.isLoading &&
                                customerProvider.customerData.isEmpty
                            ? TableSkeletonLoader(
                                rowHeight: rowHeight,
                                showAvatar: false,
                              )
                            : customerProvider.customerData.isEmpty
                            ? const SizedBox()
                            : ScrollConfiguration(
                                behavior: ScrollConfiguration.of(context)
                                    .copyWith(scrollbars: false),
                                child: ListView.builder(
                                  padding: EdgeInsets.zero,
                                  shrinkWrap: false,
                                  controller: _scrollableVerticalController,
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  itemCount:
                                      customerProvider.customerData.length,
                                  itemBuilder: (context, index) {
                                    if (index >=
                                        customerProvider.customerData.length) {
                                      return const SizedBox();
                                    }
                                    var lead =
                                        customerProvider.customerData[index];
                                    return MouseRegion(
                                      onEnter: (_) {
                                        if (_hoveredRowNotifier.value !=
                                            index) {
                                          _hoveredRowNotifier.value = index;
                                        }
                                      },
                                      onExit: (_) {
                                        if (_hoveredRowNotifier.value ==
                                            index) {
                                          _hoveredRowNotifier.value = null;
                                        }
                                      },
                                      child: ValueListenableBuilder<int?>(
                                        valueListenable: _hoveredRowNotifier,
                                        builder: (context, hoveredIdx, child) {
                                          return Container(
                                            height: rowHeight,
                                            decoration: BoxDecoration(
                                              color: index == hoveredIdx
                                                  ? const Color(0xFFF1F5F9)
                                                  : (index.isEven
                                                      ? Colors.white
                                                      : const Color(
                                                          0xFFFAFBFD)),
                                              border: const Border(
                                                  bottom: BorderSide(
                                                      color:
                                                          Color(0xFFF1F5F9))),
                                            ),
                                            child: child,
                                          );
                                        },
                                        child: _buildScrollableRow(lead),
                                      ),
                                    );
                                  },
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileList(
    BuildContext context,
    CustomerProvider customerProvider,
    SettingsProvider settingsProvider,
    DropDownProvider provider,
  ) {
    final bool showCustomerCode = settingsProvider.menuIsViewMap[184] == 1;
    final bool showRamcoLocation =
        settingsProvider.ramcoLocationPermission == 1;
    final bool showConsumerName = settingsProvider.consumerNameMandatory == 1;

    return customerProvider.customerData.isEmpty
        ? (customerProvider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : const CommonEmptyState(message: 'No data available'))
        : ListView.builder(
            itemCount: customerProvider.customerData.length,
            itemBuilder: (context, index) {
              var lead = customerProvider.customerData[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => onItemClick(lead.customerId),
                            child: Text(
                              lead.customerName,
                              style: const TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                color: Colors.black,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        Text(
                          lead.nextFollowUpDate.toFormattedDate(),
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 12,
                            color: lead.lateFollowUp == '0'
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'To: ${lead.toUserName}',
                      style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 12,
                          color: Colors.grey.shade600),
                    ),
                    if (showCustomerCode &&
                        (settingsProvider.showCustomerCode == 1
                            ? lead.customerCode.isNotEmpty
                            : lead.registrationNo.isNotEmpty))
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          settingsProvider.showCustomerCode == 1
                              ? 'Customer Code: ${lead.customerCode}'
                              : 'Reg No: ${lead.registrationNo}',
                          style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 12,
                              color: Colors.grey.shade700),
                        ),
                      ),
                    if (showConsumerName && lead.consumerName.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          '${settingsProvider.getPermissionCaption("Consumer Name", "Consumer Name")}: ${lead.consumerName}',
                          style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 12,
                              color: Colors.grey.shade700),
                        ),
                      ),
                    if (showRamcoLocation)
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          'Location: ${(((lead.locationName != null && lead.locationName!.trim().isNotEmpty && lead.locationName != 'null')) || (lead.location != null && lead.location != 'null' && lead.location!.trim().isNotEmpty) || (lead.mapLink != null && lead.mapLink != 'null' && lead.mapLink!.trim().isNotEmpty) || (lead.latitude != null && lead.latitude != 'null' && lead.latitude!.trim().isNotEmpty && lead.longitude != null && lead.longitude != 'null' && lead.longitude!.trim().isNotEmpty)) ? 'Yes' : 'No'}',
                          style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 12,
                              color: Colors.grey.shade700),
                        ),
                      ),
                    const SizedBox(height: 8),
                    if (lead.remark.isNotEmpty)
                      Text(
                        lead.remark,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 12,
                            color: Colors.black87),
                      ),
                    if (lead.customFields.isNotEmpty) ...[
                      ...lead.customFields
                          .where((cf) => cf.datavalue.trim().isNotEmpty)
                          .map((cf) => Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${cf.customFieldName}: ',
                                      style: TextStyle(
                                        fontFamily: 'PlusJakartaSans',
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        cf.datavalue,
                                        style: TextStyle(
                                          fontFamily: 'PlusJakartaSans',
                                          fontSize: 12,
                                          color: Colors.grey.shade800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        InkWell(
                          onTap: () => _onStatusClick(context, lead),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color:
                                  parseColor(lead.colorCode).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                              border:
                                  Border.all(color: parseColor(lead.colorCode)),
                            ),
                            child: Text(
                              lead.statusName,
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                color: parseColor(lead.colorCode),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
  }

  Widget _buildPaginationControls(BuildContext context) {
    final customerProvider = Provider.of<CustomerProvider>(context);

    // Calculate the range for the current page
    int startItem = customerProvider.startLimit; // Now it starts from 1
    int endItem = (customerProvider.endLimit < customerProvider.totalCount)
        ? customerProvider.endLimit
        : customerProvider.totalCount; // Ensure it doesn't exceed total count

    return SizedBox(
      height: 50,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: customerProvider.startLimit > 1
                ? () {
                    customerProvider.fetchPreviousPage(context);
                  }
                : null,
          ),
          Text(
            'Showing $startItem / $endItem of ${customerProvider.totalCount}',
            style: const TextStyle(color: Colors.black, fontSize: 16),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward),
            onPressed: customerProvider.endLimit < customerProvider.totalCount
                ? () {
                    customerProvider.fetchNextPage(context);
                  }
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerInitialsAvatar(String name) {
    final trimmed = name.trim();
    String initials = '?';
    if (trimmed.isNotEmpty) {
      final parts =
          trimmed.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
      if (parts.length >= 2) {
        initials = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      } else {
        initials = (trimmed.length >= 2 ? trimmed.substring(0, 2) : trimmed[0])
            .toUpperCase();
      }
    }

    const avatarColors = [
      (Color(0xFFE6EEFB), Color(0xFF1D6FE8)),
      (Color(0xFFE8E6F7), Color(0xFF5B4CE6)),
      (Color(0xFFF1E4F4), Color(0xFFB832C7)),
      (Color(0xFFFAE3E6), Color(0xFFE12D4D)),
      (Color(0xFFE2F2E6), Color(0xFF16A34A)),
      (Color(0xFFF7EADF), Color(0xFFEA8C00)),
    ];
    final palette = avatarColors[trimmed.hashCode.abs() % avatarColors.length];

    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: palette.$1,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        initials,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: palette.$2,
        ),
      ),
    );
  }

  void onClickTopButton(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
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
                            fontFamily: 'PlusJakartaSans',
                            color: Colors.black,
                            fontSize: 18,
                            fontWeight: FontWeight.w700),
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
                            fontFamily: 'PlusJakartaSans',
                            color: customerProvider.selectedDateFilterIndex ==
                                    index
                                ? Colors.white
                                : Colors.black,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Pick a date',
                      style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            readOnly: true,
                            onTap: () =>
                                customerProvider.selectDate(context, true),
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
                          customerProvider.setSearchCriteria(
                            customerProvider.search,
                            customerProvider.formattedFromDate,
                            customerProvider.formattedToDate,
                          );
                          customerProvider.getSearchCustomers(context,
                              isSilent: true);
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
                          customerProvider.setSearchCriteria(
                            customerProvider.search,
                            '',
                            '',
                          );
                          customerProvider.getSearchCustomers(context,
                              isSilent: true);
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

  void onClickAmcDateButton(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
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
                            fontFamily: 'PlusJakartaSans',
                            color: Colors.black,
                            fontSize: 18,
                            fontWeight: FontWeight.w700),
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
                              customerProvider.selectedAmcDateFilterIndex ==
                                      index
                                  ? AppColors.primaryBlue
                                  : Colors.white,
                          labelStyle: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            color:
                                customerProvider.selectedAmcDateFilterIndex ==
                                        index
                                    ? Colors.white
                                    : Colors.black,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Pick a date',
                      style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            readOnly: true,
                            onTap: () =>
                                customerProvider.selectAmcDate(context, true),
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
                          customerProvider.setLimit();
                          customerProvider.getSearchCustomers(context,
                              isSilent: true);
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
                          customerProvider.setLimit();
                          customerProvider.getSearchCustomers(context,
                              isSilent: true);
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

  void onClickWcDateButton(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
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
                            fontFamily: 'PlusJakartaSans',
                            color: Colors.black,
                            fontSize: 18,
                            fontWeight: FontWeight.w700),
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
                              customerProvider.selectedWcDateFilterIndex ==
                                      index
                                  ? AppColors.primaryBlue
                                  : Colors.white,
                          labelStyle: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            color: customerProvider.selectedWcDateFilterIndex ==
                                    index
                                ? Colors.white
                                : Colors.black,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Pick a date',
                      style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            readOnly: true,
                            onTap: () =>
                                customerProvider.selectWcDate(context, true),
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
                          customerProvider.setLimit();
                          customerProvider.getSearchCustomers(context,
                              isSilent: true);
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
                          customerProvider.setLimit();
                          customerProvider.getSearchCustomers(context,
                              isSilent: true);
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

  void _handleLeadAction(String value, SearchLeadModel lead) async {
    final leadsProvider = Provider.of<LeadsProvider>(context, listen: false);
    final customerProvider =
        Provider.of<CustomerProvider>(context, listen: false);
    if (value == 'edit') {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        },
      );

      final leadDetailsProvider =
          Provider.of<LeadDetailsProvider>(context, listen: false);
      await leadDetailsProvider.fetchLeadDetails(
          lead.customerId.toString(), context);

      leadsProvider.setCutomerId(int.tryParse(lead.customerId.toString()) ?? 0);
      final dropDownProvider =
          Provider.of<DropDownProvider>(context, listen: false);

      if (leadDetailsProvider.leadDetails != null &&
          leadDetailsProvider.leadDetails!.isNotEmpty) {
        final leadDetails = leadDetailsProvider.leadDetails![0];
        leadsProvider.enquirySourceController.text =
            leadDetails.enquirySourceName.toString();
        dropDownProvider.selectedEnquirySourceId = leadDetails.enquirySourceId;
        // await leadsProvider.getLeadDropdowns(context);
      }
      Navigator.pop(context); // Close loading dialog

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const NewLeadDrawerWidget(
            isEdit: true,
          );
        },
      );
    } else if (value == 'quotation') {
      final customerDetailsProvider =
          Provider.of<CustomerDetailsProvider>(context, listen: false);
      final hasPending =
          await customerDetailsProvider.checkAndWarnPendingApprovalQuotation(
              lead.customerId.toString(), context);
      if (hasPending) return;
      if (!context.mounted) return;
      showDialog(
        barrierDismissible: false,
        context: context,
        builder: (_) => QuotationCreationWidget(
          isEdit: false,
          customerId: lead.customerId.toString(),
          quotationId: '0',
        ),
      );
    } else if (value == 'quotation_list_tab') {
      CustomerDetailsProvider customerDetailsProvider =
          Provider.of<CustomerDetailsProvider>(context, listen: false);
      customerDetailsProvider.setCustomerId(lead.customerId);
      customerDetailsProvider.setInitialTabName("Quotations");
      final sideProvider = Provider.of<SidebarProvider>(context, listen: false);
      sideProvider.name = 'Customers /';

      context.push('/customerDetails/${lead.customerId}/false');
    } else if (value == 'document') {
      showDialog(
        barrierDismissible: false,
        context: context,
        builder: (_) => ImageUploadAlert(
          customerId: lead.customerId.toString(),
        ),
      );
    } else if (value == 'documents_tab') {
      CustomerDetailsProvider customerDetailsProvider =
          Provider.of<CustomerDetailsProvider>(context, listen: false);
      customerDetailsProvider.setCustomerId(lead.customerId);
      customerDetailsProvider.setInitialTabName("Documents");
      final sideProvider = Provider.of<SidebarProvider>(context, listen: false);
      sideProvider.name = 'Customers /';

      context.push('/customerDetails/${lead.customerId}/false');
    } else if (value == 'task') {
      final customerDetailsProvider =
          Provider.of<CustomerDetailsProvider>(context, listen: false);
      customerDetailsProvider.customerId = lead.customerId.toString();
      customerDetailsProvider.clearTaskDetails();
      if (AppStyles.isWebScreen(context)) {
        showDialog(
          barrierDismissible: false,
          context: context,
          builder: (_) => TaskCreationWidget(isEdit: false, taskId: '0'),
        );
      } else {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) =>
                    AddTaskMobile(isEdit: false, taskId: '0')));
      }
    } else if (value == 'delete') {
      showConfirmationDialog(
        context: context,
        title: 'Delete Customer',
        content: 'Are you sure you want to delete this customer?',
        onCancel: () => Navigator.of(context).pop(),
        onConfirm: () async {
          Navigator.of(context).pop(); // Close confirmation dialog first
          await leadsProvider.deleteLead(context, lead.customerId.toString());
          if (context.mounted) {
            customerProvider.getSearchCustomersNoContext();
          }
        },
      );
    }
  }

  Future<void> _quickSaveTask(SearchLeadModel lead, TaskTypeModel taskType,
      SearchUserDetails user) async {
    final customerDetailsProvider =
        Provider.of<CustomerDetailsProvider>(context, listen: false);
    customerDetailsProvider.customerId = lead.customerId.toString();
    customerDetailsProvider.clearTaskDetails();

    // Set task type
    customerDetailsProvider.updateTaskType(
        taskType.taskTypeId, taskType.taskTypeName);

    // Set default AMC status if any
    final defaultStatusId = taskType.defaultStatusId;
    customerDetailsProvider.updateAMCStatus(
        defaultStatusId != 0 ? defaultStatusId : 1, '');

    // Set user
    final userInTask = UserInTaskModel(
        userDetailsId: user.userDetailsId,
        userDetailsName: user.userDetailsName);
    customerDetailsProvider.addAssignedWorker(userInTask);

    // Perform save task
    await customerDetailsProvider.saveTask(
      '0',
      '0',
      taskType.taskTypeId.toString(),
      '', // description
      DateFormat('dd MMM yyyy').format(
          DateTime.now().add(Duration(days: taskType.duration))), // date
      DateFormat('HH:mm').format(DateTime.now()), // time
      user.userDetailsId.toString(), // assignedWorker
      context,
      false, // isEdit
      [], // audioFiles
      dismissDialog: false,
    );

    // Refresh customer list
    if (mounted) {
      final customerProvider =
          Provider.of<CustomerProvider>(context, listen: false);
      customerProvider.getSearchCustomers(context, isSilent: true);
    }
  }

  void _openTaskDialog(
      SearchLeadModel lead, TaskTypeModel taskType, SearchUserDetails user) {
    final customerDetailsProvider =
        Provider.of<CustomerDetailsProvider>(context, listen: false);
    customerDetailsProvider.customerId = lead.customerId.toString();
    customerDetailsProvider.clearTaskDetails();

    // Pre-populate data
    customerDetailsProvider.updateTaskType(
        taskType.taskTypeId, taskType.taskTypeName);
    final userInTask = UserInTaskModel(
        userDetailsId: user.userDetailsId,
        userDetailsName: user.userDetailsName);
    customerDetailsProvider.addAssignedWorker(userInTask);

    // Open Dialog
    if (AppStyles.isWebScreen(context)) {
      showDialog(
        barrierDismissible: false,
        context: context,
        builder: (context) => Dialog(
          backgroundColor: Colors.transparent,
          child: TaskCreationWidget(isEdit: false, taskId: '0'),
        ),
      );
    } else {
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => AddTaskMobile(isEdit: false, taskId: '0')));
    }
  }

  void _onStatusClick(BuildContext context, SearchLeadModel lead) {
    try {
      final dropDownProvider =
          Provider.of<DropDownProvider>(context, listen: false);
      final settingsProvider =
          Provider.of<SettingsProvider>(context, listen: false);
      final leadsProvider = Provider.of<LeadsProvider>(context, listen: false);

      dropDownProvider.selectedStatusId =
          int.tryParse(lead.statusId.toString()) ?? 0;
      leadsProvider.statusController.text = lead.statusName;

      dropDownProvider.selectedUserId =
          int.tryParse(lead.toUserId.toString()) ?? 0;
      leadsProvider.searchUserController.text = lead.toUserName;

      leadsProvider.setCutomerId(lead.customerId);
      leadsProvider.branchController.text = lead.branchName;
      settingsProvider.selectedBranchId = lead.branchId;
      settingsProvider.selectedDepartmentId =
          int.tryParse(lead.departmentId.toString()) ?? 0;
      leadsProvider.departmentController.text = lead.departmentName;

      leadsProvider.nextFollowUpDateController.text =
          lead.nextFollowUpDate.isNotEmpty
              ? lead.nextFollowUpDate.toDayMonthYearFormat()
              : '';
      leadsProvider.messageController.clear();

      dropDownProvider.filterStaffByBranchAndDepartment(
        branchId: lead.branchId,
        departmentId: int.tryParse(lead.departmentId.toString()) ?? 0,
      );
    } catch (e) {
      log('Error in _onStatusClick: $e');
    }

    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) => AddFollowupDialog(
        customerName: lead.customerName,
        statusId: lead.statusId.toString(),
        amount: lead.amount,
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

  Widget _buildStatusFilter(
      CustomerProvider customerProvider, DropDownProvider dropDownProvider) {
    final filteredStatuses = dropDownProvider.followUpData
        .where((e) =>
            (e.viewInId == 2 || e.isRegistered == 1) && e.statusId != null)
        .toList();
    final sourceStatuses = filteredStatuses.isNotEmpty
        ? filteredStatuses
        : dropDownProvider.followUpData
            .where((e) => e.statusId != null)
            .toList();

    final statusOptions = [
      const CustomerStatusFilterOption(id: 0, name: 'All'),
      ...sourceStatuses.map(
        (status) => CustomerStatusFilterOption(
          id: status.statusId!,
          name: status.statusName ?? '',
        ),
      ),
    ];

    final currentStatusId = customerProvider.selectedStatus ?? 0;
    String currentStatusName = 'All';
    if (currentStatusId != 0) {
      for (final s in sourceStatuses) {
        if (s.statusId == currentStatusId) {
          currentStatusName = s.statusName ?? '';
          break;
        }
      }
    }

    if (!_statusFilterFocusNode.hasFocus &&
        _statusFilterController.text != currentStatusName) {
      _statusFilterController.text = currentStatusName;
    }

    final bool isFilterActive = customerProvider.selectedStatus != null &&
        customerProvider.selectedStatus != 0;

    return SizedBox(
      width: 230,
      child: CustomAutocompleteSearch<CustomerStatusFilterOption>(
        items: statusOptions,
        displayStringFunction: (item) => item.name,
        defaultText: currentStatusName,
        controller: _statusFilterController,
        focusNode: _statusFilterFocusNode,
        labelText: 'Status',
        suffixIcon:
            const Icon(Icons.search, size: 20, color: AppColors.textGrey2),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        borderColor: isFilterActive ? AppColors.primaryBlue : Colors.grey[300]!,
        focusedBorderColor: AppColors.primaryBlue,
        showOptionsOnTap: true,
        maxHeight: 300,
        customOptionsBuilder: (TextEditingValue textEditingValue) {
          final query = textEditingValue.text.toLowerCase().trim();
          if (query.isEmpty || query == 'all') {
            return statusOptions;
          }
          final matches = statusOptions
              .where((item) => item.name.toLowerCase().contains(query));
          if (matches.isEmpty) {
            return statusOptions;
          }
          return matches;
        },
        onSelected: (CustomerStatusFilterOption selected) {
          _statusFilterController.text = selected.name;
          customerProvider.setStatus(selected.id);
          customerProvider.setSearchCriteria(
            searchController.text,
            customerProvider.formattedFromDate,
            customerProvider.formattedToDate,
          );
          customerProvider.getSearchCustomers(context, isSilent: true);
        },
        onChanged: (value) {
          final query = value.toLowerCase().trim();
          if (query.isEmpty) {
            if (customerProvider.selectedStatus != null &&
                customerProvider.selectedStatus != 0) {
              customerProvider.setStatus(0);
              customerProvider.setSearchCriteria(
                searchController.text,
                customerProvider.formattedFromDate,
                customerProvider.formattedToDate,
              );
              customerProvider.getSearchCustomers(context, isSilent: true);
            }
          }
        },
        onSubmitted: (value) {
          final query = value.toLowerCase().trim();
          if (query.isEmpty || query == 'all') {
            customerProvider.setStatus(0);
            customerProvider.setSearchCriteria(
              searchController.text,
              customerProvider.formattedFromDate,
              customerProvider.formattedToDate,
            );
            customerProvider.getSearchCustomers(context, isSilent: true);
          } else {
            final match = statusOptions.firstWhere(
              (item) => item.name.toLowerCase().trim() == query,
              orElse: () => const CustomerStatusFilterOption(id: -1, name: ''),
            );
            if (match.id != -1) {
              _statusFilterController.text = match.name;
              customerProvider.setStatus(match.id);
              customerProvider.setSearchCriteria(
                searchController.text,
                customerProvider.formattedFromDate,
                customerProvider.formattedToDate,
              );
              customerProvider.getSearchCustomers(context, isSilent: true);
            }
          }
        },
      ),
    );
  }

  Widget _buildAssignedStaffFilter(
      CustomerProvider customerProvider, DropDownProvider dropDownProvider) {
    bool isAdmin = userType == '1';
    if (!isAdmin) {
      return const SizedBox();
    }

    final staffOptions = [
      const CustomerUserFilterOption(id: 0, name: 'All'),
      ...dropDownProvider.searchUserDetails.map(
        (user) => CustomerUserFilterOption(
          id: user.userDetailsId,
          name: user.userDetailsName,
        ),
      ),
    ];

    final currentUserId = customerProvider.selectedUser ?? 0;
    String currentUserName = 'All';
    if (currentUserId != 0) {
      for (final u in dropDownProvider.searchUserDetails) {
        if (u.userDetailsId == currentUserId) {
          currentUserName = u.userDetailsName;
          break;
        }
      }
    }

    if (!_assignedStaffFilterFocusNode.hasFocus &&
        _assignedStaffFilterController.text != currentUserName) {
      _assignedStaffFilterController.text = currentUserName;
    }

    final bool isFilterActive = customerProvider.selectedUser != null &&
        customerProvider.selectedUser != 0;

    return SizedBox(
      width: 230,
      child: CustomAutocompleteSearch<CustomerUserFilterOption>(
        items: staffOptions,
        displayStringFunction: (item) => item.name,
        defaultText: currentUserName,
        controller: _assignedStaffFilterController,
        focusNode: _assignedStaffFilterFocusNode,
        labelText: 'Assigned Staff',
        suffixIcon:
            const Icon(Icons.search, size: 20, color: AppColors.textGrey2),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        borderColor: isFilterActive ? AppColors.primaryBlue : Colors.grey[300]!,
        focusedBorderColor: AppColors.primaryBlue,
        showOptionsOnTap: true,
        maxHeight: 300,
        customOptionsBuilder: (TextEditingValue textEditingValue) {
          final query = textEditingValue.text.toLowerCase().trim();
          if (query.isEmpty || query == 'all') {
            return staffOptions;
          }
          final matches = staffOptions
              .where((item) => item.name.toLowerCase().contains(query));
          if (matches.isEmpty) {
            return staffOptions;
          }
          return matches;
        },
        onSelected: (CustomerUserFilterOption selected) {
          _assignedStaffFilterController.text = selected.name;
          customerProvider.setUserFilterStatus(selected.id);
          customerProvider.getSearchCustomers(context, isSilent: true);
        },
        onChanged: (value) {
          final query = value.toLowerCase().trim();
          if (query.isEmpty) {
            if (customerProvider.selectedUser != null &&
                customerProvider.selectedUser != 0) {
              customerProvider.setUserFilterStatus(0);
              customerProvider.getSearchCustomers(context, isSilent: true);
            }
          }
        },
        onSubmitted: (value) {
          final query = value.toLowerCase().trim();
          if (query.isEmpty || query == 'all') {
            customerProvider.setUserFilterStatus(0);
            customerProvider.getSearchCustomers(context, isSilent: true);
          } else {
            final match = staffOptions.firstWhere(
              (item) => item.name.toLowerCase().trim() == query,
              orElse: () => const CustomerUserFilterOption(id: -1, name: ''),
            );
            if (match.id != -1) {
              _assignedStaffFilterController.text = match.name;
              customerProvider.setUserFilterStatus(match.id);
              customerProvider.getSearchCustomers(context, isSilent: true);
            }
          }
        },
      ),
    );
  }

  Widget _buildEnquiryForFilter(
      CustomerProvider customerProvider, DropDownProvider dropDownProvider) {
    final enquiryForOptions = [
      const CustomerEnquiryForFilterOption(id: 0, name: 'All'),
      ...dropDownProvider.enquiryForList.map(
        (e) => CustomerEnquiryForFilterOption(
          id: e.enquiryForId,
          name: e.enquiryForName,
        ),
      ),
    ];

    final currentEnquiryForId = customerProvider.selectedEnquiryFor ?? 0;
    String currentEnquiryForName = 'All';
    if (currentEnquiryForId != 0) {
      for (final e in dropDownProvider.enquiryForList) {
        if (e.enquiryForId == currentEnquiryForId) {
          currentEnquiryForName = e.enquiryForName;
          break;
        }
      }
    }

    if (!_enquiryForFilterFocusNode.hasFocus &&
        _enquiryForFilterController.text != currentEnquiryForName) {
      _enquiryForFilterController.text = currentEnquiryForName;
    }

    final bool isFilterActive = customerProvider.selectedEnquiryFor != null &&
        customerProvider.selectedEnquiryFor != 0;

    return SizedBox(
      width: 230,
      child: CustomAutocompleteSearch<CustomerEnquiryForFilterOption>(
        items: enquiryForOptions,
        displayStringFunction: (item) => item.name,
        defaultText: currentEnquiryForName,
        controller: _enquiryForFilterController,
        focusNode: _enquiryForFilterFocusNode,
        labelText: 'Enquiry For',
        suffixIcon:
            const Icon(Icons.search, size: 20, color: AppColors.textGrey2),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        borderColor: isFilterActive ? AppColors.primaryBlue : Colors.grey[300]!,
        focusedBorderColor: AppColors.primaryBlue,
        showOptionsOnTap: true,
        maxHeight: 300,
        customOptionsBuilder: (TextEditingValue textEditingValue) {
          final query = textEditingValue.text.toLowerCase().trim();
          if (query.isEmpty || query == 'all') {
            return enquiryForOptions;
          }
          final matches = enquiryForOptions
              .where((item) => item.name.toLowerCase().contains(query));
          if (matches.isEmpty) {
            return enquiryForOptions;
          }
          return matches;
        },
        onSelected: (CustomerEnquiryForFilterOption selected) {
          _enquiryForFilterController.text = selected.name;
          customerProvider.setEnquiryForFilter(selected.id);
          customerProvider.getSearchCustomers(context, isSilent: true);
        },
        onChanged: (value) {
          final query = value.toLowerCase().trim();
          if (query.isEmpty) {
            if (customerProvider.selectedEnquiryFor != null &&
                customerProvider.selectedEnquiryFor != 0) {
              customerProvider.setEnquiryForFilter(0);
              customerProvider.getSearchCustomers(context, isSilent: true);
            }
          }
        },
        onSubmitted: (value) {
          final query = value.toLowerCase().trim();
          if (query.isEmpty || query == 'all') {
            customerProvider.setEnquiryForFilter(0);
            customerProvider.getSearchCustomers(context, isSilent: true);
          } else {
            final match = enquiryForOptions.firstWhere(
              (item) => item.name.toLowerCase().trim() == query,
              orElse: () =>
                  const CustomerEnquiryForFilterOption(id: -1, name: ''),
            );
            if (match.id != -1) {
              _enquiryForFilterController.text = match.name;
              customerProvider.setEnquiryForFilter(match.id);
              customerProvider.getSearchCustomers(context, isSilent: true);
            }
          }
        },
      ),
    );
  }

  Widget _buildEnquirySourceFilter(
      CustomerProvider customerProvider, DropDownProvider dropDownProvider) {
    final enquirySourceOptions = [
      const CustomerEnquirySourceFilterOption(id: 0, name: 'All'),
      ...dropDownProvider.enquiryData.map(
        (e) => CustomerEnquirySourceFilterOption(
          id: e.enquirySourceId,
          name: e.enquirySourceName,
        ),
      ),
    ];

    final currentEnquirySourceId = customerProvider.selectedEnquirySource ?? 0;
    String currentEnquirySourceName = 'All';
    if (currentEnquirySourceId != 0) {
      for (final e in dropDownProvider.enquiryData) {
        if (e.enquirySourceId == currentEnquirySourceId) {
          currentEnquirySourceName = e.enquirySourceName;
          break;
        }
      }
    }

    if (!_enquirySourceFilterFocusNode.hasFocus &&
        _enquirySourceFilterController.text != currentEnquirySourceName) {
      _enquirySourceFilterController.text = currentEnquirySourceName;
    }

    final bool isFilterActive =
        customerProvider.selectedEnquirySource != null &&
            customerProvider.selectedEnquirySource != 0;

    return SizedBox(
      width: 230,
      child: CustomAutocompleteSearch<CustomerEnquirySourceFilterOption>(
        items: enquirySourceOptions,
        displayStringFunction: (item) => item.name,
        defaultText: currentEnquirySourceName,
        controller: _enquirySourceFilterController,
        focusNode: _enquirySourceFilterFocusNode,
        labelText: 'Enquiry Source',
        suffixIcon:
            const Icon(Icons.search, size: 20, color: AppColors.textGrey2),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        borderColor: isFilterActive ? AppColors.primaryBlue : Colors.grey[300]!,
        focusedBorderColor: AppColors.primaryBlue,
        showOptionsOnTap: true,
        maxHeight: 300,
        customOptionsBuilder: (TextEditingValue textEditingValue) {
          final query = textEditingValue.text.toLowerCase().trim();
          if (query.isEmpty || query == 'all') {
            return enquirySourceOptions;
          }
          final matches = enquirySourceOptions
              .where((item) => item.name.toLowerCase().contains(query));
          if (matches.isEmpty) {
            return enquirySourceOptions;
          }
          return matches;
        },
        onSelected: (CustomerEnquirySourceFilterOption selected) {
          _enquirySourceFilterController.text = selected.name;
          customerProvider.setEnquirySourceFilter(selected.id);
          customerProvider.getSearchCustomers(context, isSilent: true);
        },
        onChanged: (value) {
          final query = value.toLowerCase().trim();
          if (query.isEmpty) {
            if (customerProvider.selectedEnquirySource != null &&
                customerProvider.selectedEnquirySource != 0) {
              customerProvider.setEnquirySourceFilter(0);
              customerProvider.getSearchCustomers(context, isSilent: true);
            }
          }
        },
        onSubmitted: (value) {
          final query = value.toLowerCase().trim();
          if (query.isEmpty || query == 'all') {
            customerProvider.setEnquirySourceFilter(0);
            customerProvider.getSearchCustomers(context, isSilent: true);
          } else {
            final match = enquirySourceOptions.firstWhere(
              (item) => item.name.toLowerCase().trim() == query,
              orElse: () =>
                  const CustomerEnquirySourceFilterOption(id: -1, name: ''),
            );
            if (match.id != -1) {
              _enquirySourceFilterController.text = match.name;
              customerProvider.setEnquirySourceFilter(match.id);
              customerProvider.getSearchCustomers(context, isSilent: true);
            }
          }
        },
      ),
    );
  }

  Widget _buildDepartmentFilter(
      CustomerProvider customerProvider, SettingsProvider settingsProvider) {
    final departmentOptions = [
      const CustomerDepartmentFilterOption(id: 0, name: 'All'),
      ...settingsProvider.departmentModel.map(
        (dept) => CustomerDepartmentFilterOption(
          id: dept.departmentId,
          name: dept.departmentName,
        ),
      ),
    ];

    final currentDeptId = customerProvider.selectedDepartment ?? 0;
    String currentDeptName = 'All';
    if (currentDeptId != 0) {
      for (final d in settingsProvider.departmentModel) {
        if (d.departmentId == currentDeptId) {
          currentDeptName = d.departmentName;
          break;
        }
      }
    }

    if (!_departmentFilterFocusNode.hasFocus &&
        _departmentFilterController.text != currentDeptName) {
      _departmentFilterController.text = currentDeptName;
    }

    final bool isFilterActive = customerProvider.selectedDepartment != null &&
        customerProvider.selectedDepartment != 0;

    return SizedBox(
      width: 230,
      child: CustomAutocompleteSearch<CustomerDepartmentFilterOption>(
        items: departmentOptions,
        displayStringFunction: (item) => item.name,
        defaultText: currentDeptName,
        controller: _departmentFilterController,
        focusNode: _departmentFilterFocusNode,
        labelText: 'Department',
        suffixIcon:
            const Icon(Icons.search, size: 20, color: AppColors.textGrey2),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        borderColor: isFilterActive ? AppColors.primaryBlue : Colors.grey[300]!,
        focusedBorderColor: AppColors.primaryBlue,
        showOptionsOnTap: true,
        maxHeight: 300,
        customOptionsBuilder: (TextEditingValue textEditingValue) {
          final query = textEditingValue.text.toLowerCase().trim();
          if (query.isEmpty || query == 'all') {
            return departmentOptions;
          }
          final matches = departmentOptions
              .where((item) => item.name.toLowerCase().contains(query));
          if (matches.isEmpty) {
            return departmentOptions;
          }
          return matches;
        },
        onSelected: (CustomerDepartmentFilterOption selected) {
          _departmentFilterController.text = selected.name;
          customerProvider.setDepartmentFilter(selected.id);
          customerProvider.getSearchCustomers(context, isSilent: true);
        },
        onChanged: (value) {
          final query = value.toLowerCase().trim();
          if (query.isEmpty) {
            if (customerProvider.selectedDepartment != null &&
                customerProvider.selectedDepartment != 0) {
              customerProvider.setDepartmentFilter(0);
              customerProvider.getSearchCustomers(context, isSilent: true);
            }
          }
        },
        onSubmitted: (value) {
          final query = value.toLowerCase().trim();
          if (query.isEmpty || query == 'all') {
            customerProvider.setDepartmentFilter(0);
            customerProvider.getSearchCustomers(context, isSilent: true);
          } else {
            final match = departmentOptions.firstWhere(
              (item) => item.name.toLowerCase().trim() == query,
              orElse: () =>
                  const CustomerDepartmentFilterOption(id: -1, name: ''),
            );
            if (match.id != -1) {
              _departmentFilterController.text = match.name;
              customerProvider.setDepartmentFilter(match.id);
              customerProvider.getSearchCustomers(context, isSilent: true);
            }
          }
        },
      ),
    );
  }

  Widget _buildBranchFilter(
      CustomerProvider customerProvider, SettingsProvider settingsProvider) {
    final branchOptions = [
      const CustomerBranchFilterOption(id: 0, name: 'All'),
      ...settingsProvider.branchModel
          .where((branch) => branch.branchId != null)
          .map(
            (branch) => CustomerBranchFilterOption(
              id: branch.branchId!,
              name: branch.branchName ?? '',
            ),
          ),
    ];

    final currentBranchId = customerProvider.selectedBranch ?? 0;
    String currentBranchName = 'All';
    if (currentBranchId != 0) {
      for (final b in settingsProvider.branchModel) {
        if (b.branchId == currentBranchId) {
          currentBranchName = b.branchName ?? '';
          break;
        }
      }
    }

    if (!_branchFilterFocusNode.hasFocus &&
        _branchFilterController.text != currentBranchName) {
      _branchFilterController.text = currentBranchName;
    }

    final bool isFilterActive = customerProvider.selectedBranch != null &&
        customerProvider.selectedBranch != 0;

    return SizedBox(
      width: 230,
      child: CustomAutocompleteSearch<CustomerBranchFilterOption>(
        items: branchOptions,
        displayStringFunction: (item) => item.name,
        defaultText: currentBranchName,
        controller: _branchFilterController,
        focusNode: _branchFilterFocusNode,
        labelText: 'Branch',
        suffixIcon:
            const Icon(Icons.search, size: 20, color: AppColors.textGrey2),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        borderColor: isFilterActive ? AppColors.primaryBlue : Colors.grey[300]!,
        focusedBorderColor: AppColors.primaryBlue,
        showOptionsOnTap: true,
        maxHeight: 300,
        customOptionsBuilder: (TextEditingValue textEditingValue) {
          final query = textEditingValue.text.toLowerCase().trim();
          if (query.isEmpty || query == 'all') {
            return branchOptions;
          }
          final matches = branchOptions
              .where((item) => item.name.toLowerCase().contains(query));
          if (matches.isEmpty) {
            return branchOptions;
          }
          return matches;
        },
        onSelected: (CustomerBranchFilterOption selected) {
          _branchFilterController.text = selected.name;
          customerProvider.setBranchFilter(selected.id);
          customerProvider.getSearchCustomers(context, isSilent: true);
        },
        onChanged: (value) {
          final query = value.toLowerCase().trim();
          if (query.isEmpty) {
            if (customerProvider.selectedBranch != null &&
                customerProvider.selectedBranch != 0) {
              customerProvider.setBranchFilter(0);
              customerProvider.getSearchCustomers(context, isSilent: true);
            }
          }
        },
        onSubmitted: (value) {
          final query = value.toLowerCase().trim();
          if (query.isEmpty || query == 'all') {
            customerProvider.setBranchFilter(0);
            customerProvider.getSearchCustomers(context, isSilent: true);
          } else {
            final match = branchOptions.firstWhere(
              (item) => item.name.toLowerCase().trim() == query,
              orElse: () =>
                  const CustomerBranchFilterOption(id: -1, name: ''),
            );
            if (match.id != -1) {
              _branchFilterController.text = match.name;
              customerProvider.setBranchFilter(match.id);
              customerProvider.getSearchCustomers(context, isSilent: true);
            }
          }
        },
      ),
    );
  }

  Color parseColor(String colorCode) {
    try {
      final hexValue = colorCode.replaceAll("Color(", "").replaceAll(")", "");
      return Color(
          int.parse(hexValue)); // Convert the hex string to a Color object
    } catch (e) {
      return const Color(0xff34c759); // Default green color
    }
  }
}

class _HoverMenuAnchor extends StatefulWidget {
  final Widget Function(
      BuildContext, MenuController, void Function(bool), Widget?) builder;
  final List<Widget Function(void Function(bool))> menuChildren;

  const _HoverMenuAnchor({
    required this.builder,
    required this.menuChildren,
  });

  @override
  State<_HoverMenuAnchor> createState() => _HoverMenuAnchorState();
}

class _HoverMenuAnchorState extends State<_HoverMenuAnchor> {
  final MenuController _controller = MenuController();
  Timer? _hoverTimer;

  void _updateHover(bool isIn) {
    _hoverTimer?.cancel();
    if (isIn) {
      // Small 150ms delay before opening to ensure it's intention
      _hoverTimer = Timer(const Duration(milliseconds: 150), () {
        if (mounted && !_controller.isOpen) {
          _controller.open();
        }
      });
    } else {
      // 200ms grace period to move pointer between menu levels
      _hoverTimer = Timer(const Duration(milliseconds: 200), () {
        if (mounted && _controller.isOpen) {
          _controller.close();
        }
      });
    }
  }

  @override
  void dispose() {
    _hoverTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _updateHover(true),
      onExit: (_) => _updateHover(false),
      child: MenuAnchor(
        controller: _controller,
        // Adjust vertically to overlap slightly for smoother transition
        alignmentOffset: const Offset(0, -5),
        builder: (context, controller, child) =>
            widget.builder(context, controller, _updateHover, child),
        menuChildren: widget.menuChildren.map((builder) {
          final child = builder(_updateHover);
          // Check if the child is our MultiLevelHoverMenu to pass the recursive callback
          if (child is MultiLevelHoverMenu) {
            return MultiLevelHoverMenu(
              title: child.title,
              leadingIcon: child.leadingIcon,
              onTap: child.onTap,
              isSubMenu: child.isSubMenu,
              hoverColor: child.hoverColor,
              onHoverChange: (hovering) {
                _updateHover(hovering);
              },
              children: child.children,
            );
          }
          return MouseRegion(
            onEnter: (_) => _updateHover(true),
            onExit: (_) => _updateHover(false),
            child: child,
          );
        }).toList(),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Multi-select Status dialog
// ---------------------------------------------------------------------------
class _StatusMultiSelectDialog extends StatefulWidget {
  final List allStatuses; // List<MandatoryStatusModel>
  final List<int> selectedIds;
  final void Function(List<int>) onApply;

  const _StatusMultiSelectDialog({
    required this.allStatuses,
    required this.selectedIds,
    required this.onApply,
  });

  @override
  State<_StatusMultiSelectDialog> createState() =>
      _StatusMultiSelectDialogState();
}

class _StatusMultiSelectDialogState extends State<_StatusMultiSelectDialog> {
  late List<int> _tempSelected;

  @override
  void initState() {
    super.initState();
    // Clone so we don't mutate the original list
    _tempSelected = List<int>.from(widget.selectedIds);
    // Remove the placeholder 0 so the UI starts clean
    _tempSelected.remove(0);
  }

  void _toggle(int id) {
    setState(() {
      if (_tempSelected.contains(id)) {
        _tempSelected.remove(id);
      } else {
        _tempSelected.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.6,
          maxWidth: 360,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Select Status',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Scrollable list
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: widget.allStatuses.length,
                itemBuilder: (ctx, index) {
                  final status = widget.allStatuses[index];
                  final int id = status.statusId as int;
                  final String name = (status.statusName ?? '') as String;
                  final bool isChecked = _tempSelected.contains(id);
                  return CheckboxListTile(
                    dense: true,
                    title: Text(name,
                        style: const TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            color: Colors.black,
                            fontSize: 14)),
                    value: isChecked,
                    activeColor: const Color(0xFF152D70),
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: (_) => _toggle(id),
                  );
                },
              ),
            ),
            const Divider(height: 1),
            // Action buttons
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() => _tempSelected.clear());
                        widget.onApply([0]);
                        Navigator.pop(context);
                      },
                      child: const Text('Clear'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4)),
                        backgroundColor: const Color(0xFF152D70),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        widget.onApply(
                          _tempSelected.isEmpty
                              ? [0]
                              : List<int>.from(_tempSelected),
                        );
                        Navigator.pop(context);
                      },
                      child: const Text('Apply'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomerTableColumn {
  final double order;
  final Widget header;
  final Widget Function(SearchLeadModel lead) cellBuilder;
  final double width;

  _CustomerTableColumn({
    required this.order,
    required this.header,
    required this.cellBuilder,
    required this.width,
  });
}
