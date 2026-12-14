import 'package:vidyanexis/controller/models/Sales_model.dart';
import 'package:vidyanexis/controller/models/priority_model.dart';
import 'package:vidyanexis/presentation/widgets/common/custom_filter_button.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vidyanexis/constants/app_colors.dart';

import 'package:vidyanexis/constants/enums.dart';
import 'package:vidyanexis/controller/audio_file_provider.dart';
import 'package:vidyanexis/controller/customer_details_provider.dart';
import 'package:vidyanexis/controller/drop_down_provider.dart';
import 'package:vidyanexis/controller/leads_provider.dart';
import 'package:vidyanexis/controller/notification_provider.dart';
import 'package:vidyanexis/controller/lead_details_provider.dart';
import 'package:vidyanexis/controller/models/search_leads_model.dart';
import 'package:vidyanexis/controller/settings_provider.dart';
import 'package:vidyanexis/controller/side_bar_provider.dart';
import 'package:vidyanexis/presentation/widgets/home/new_drawer_widget.dart';
import 'package:vidyanexis/presentation/pages/home/bulk_importing_screen.dart';
import 'package:vidyanexis/utils/csv_function.dart';
import 'package:vidyanexis/presentation/widgets/customer/add_follow_up_dialog.dart';
import 'package:vidyanexis/presentation/widgets/home/lead_history_dialog.dart';
import 'package:vidyanexis/presentation/widgets/home/table_cell.dart';
import 'package:vidyanexis/presentation/widgets/inventory/sales_widget.dart';
import 'package:vidyanexis/utils/extensions.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_multi_level_dropdown.dart';
import 'package:vidyanexis/controller/models/task_type_model.dart';
import 'package:vidyanexis/controller/models/add_task_model.dart';
import 'package:vidyanexis/controller/models/search_user_details_model.dart';
import 'package:vidyanexis/presentation/widgets/customer/add_task_mobile.dart';
import 'package:vidyanexis/presentation/widgets/customer/add_task.dart';
import 'package:vidyanexis/presentation/widgets/customer/add_quotation.dart';
import 'package:vidyanexis/presentation/widgets/customer/upload_image.dart';
import 'package:vidyanexis/constants/app_styles.dart';
import 'package:vidyanexis/presentation/widgets/common/common_empty_state.dart';
import 'package:vidyanexis/presentation/widgets/home/auto_complete_textfield_search.dart';

class LeadStatusFilterOption {
  final int id;
  final String name;

  const LeadStatusFilterOption({required this.id, required this.name});
}

class LeadUserFilterOption {
  final int id;
  final String name;

  const LeadUserFilterOption({required this.id, required this.name});
}

class LeadEnquiryForFilterOption {
  final int id;
  final String name;

  const LeadEnquiryForFilterOption({required this.id, required this.name});
}

class LeadEnquirySourceFilterOption {
  final int id;
  final String name;

  const LeadEnquirySourceFilterOption({required this.id, required this.name});
}

class LeadDepartmentFilterOption {
  final int id;
  final String name;

  const LeadDepartmentFilterOption({required this.id, required this.name});
}

class LeadBranchFilterOption {
  final int id;
  final String name;

  const LeadBranchFilterOption({required this.id, required this.name});
}

class LeadPage extends StatefulWidget {
  final bool fromDashBoard;

  const LeadPage({super.key, this.fromDashBoard = false});

  @override
  State<LeadPage> createState() => _LeadsPageState();
}

class _LeadsPageState extends State<LeadPage> {
  ScrollController scrollController = ScrollController();
  TextEditingController searchController = TextEditingController();
  TextEditingController leadIdController = TextEditingController();
  FocusNode searchFocusNodeWeb = FocusNode();
  FocusNode searchFocusNodeMobile = FocusNode();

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
  // final ScrollController _horizontalScrollController = ScrollController();
  // final ScrollController _verticalScrollController = ScrollController();
  final _horizontalScrollController = ScrollController();
  late final ScrollController _fixedVerticalController;
  late final ScrollController _scrollableVerticalController;
  Timer? _debounce;
  bool _isSyncing = false;

  // Dummy data
  final List<String> emails = [
    'john.doe@example.com',
    'jane.smith@company.com',
    'mike.wilson@business.org',
    'sarah.brown@gmail.com',
    'david.lee@outlook.com'
  ];

  final List<String> sources = [
    'Website',
    'Social Media',
    'Email Campaign',
    'Referral',
    'Cold Call'
  ];

  final List<String> scores = [
    '85/100',
    '72/100',
    '91/100',
    '68/100',
    '79/100'
  ];

  final List<String> dates = [
    '15 Jan 2024',
    '12 Jan 2024',
    '18 Jan 2024',
    '10 Jan 2024',
    '20 Jan 2024'
  ];

  final List<String> priorities = ['High', 'Medium', 'Low', 'High', 'Medium'];

  final List<Color> priorityColors = [
    Colors.orange,
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.blue
  ];

  final Map<int, Map<String, bool>> _checkedCustomers = {};

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollableVerticalController.dispose();
    searchFocusNodeWeb.dispose();
    searchFocusNodeMobile.dispose();
    searchController.dispose();
    leadIdController.dispose();
    scrollController.dispose();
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
    super.dispose();
  }

  // bool isEdit = false;

  int userId = 0;
  String userName = '';
  String userType = '';

  @override
  void initState() {
    super.initState();
    _fixedVerticalController = ScrollController();
    _scrollableVerticalController = ScrollController();

    // Setup scroll synchronization
    _fixedVerticalController.addListener(_syncScrollFromFixed);
    _scrollableVerticalController.addListener(_syncScrollFromScrollable);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final leadProvider = Provider.of<LeadsProvider>(context, listen: false);
      final provider = Provider.of<DropDownProvider>(context, listen: false);
      final settingsProvider =
          Provider.of<SettingsProvider>(context, listen: false);
      if (!settingsProvider.canViewLeadMeAndAll) {
        leadProvider.setEntryType('myown', notify: false);
      }
      leadProvider.setSearchCriteria('', '', '',
          clearData: false, notify: false);
      // Priority 1: Load lead rows first without modal blocking or competing dropdown calls
      await leadProvider.getSearchLeads(context, showModalLoader: false);
      if (!mounted) return;

      // Priority 2: Load user prefs & background dropdowns
      SharedPreferences preferences = await SharedPreferences.getInstance();
      if (!mounted) return;
      userId = int.tryParse(preferences.getString('userId') ?? "0") ?? 0;
      userName = preferences.getString('userName') ?? "";
      userType = preferences.getString('userType') ?? "";
      provider.getUserDetails(context);
      provider.getTaskType(context);

      if (mounted) {
        setState(() {});
      }
    });
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      final leadProvider = Provider.of<LeadsProvider>(context, listen: false);
      leadProvider.setSearchCriteria(
          query, leadProvider.fromDateS, leadProvider.toDateS,
          leadId: leadIdController.text);
      leadProvider.getSearchLeads(context);
    });
  }

  String getDaysCount(String date) {
    if (date.isNotEmpty) {
      DateTime dateTime = DateTime.parse(date);

      // Remove time part from both dates
      DateTime today = DateTime.now();
      today = DateTime(today.year, today.month, today.day);
      DateTime target = DateTime(dateTime.year, dateTime.month, dateTime.day);

      Duration difference = today.difference(target);
      return difference.inDays.toString() == "0"
          ? "Today"
          : "(${difference.inDays.toString()} days ago)";
    }
    return "";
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

  Widget _buildSearchField({
    required LeadsProvider leadProvider,
    required bool isMobile,
    required FocusNode focusNode,
  }) {
    return RawAutocomplete<SearchLeadModel>(
      focusNode: focusNode,
      textEditingController: searchController,
      optionsBuilder: (TextEditingValue textEditingValue) async {
        // return leadProvider.fetchSuggestions(textEditingValue.text);
        return []; // told to comment the suggestion
      },
      displayStringForOption: (SearchLeadModel option) => option.customerName,
      onSelected: (SearchLeadModel selection) {
        if (_debounce?.isActive ?? false) _debounce!.cancel();
        searchController.text = selection.customerName;
        leadProvider.setSearchCriteria(selection.customerName,
            leadProvider.fromDateS, leadProvider.toDateS,
            leadId: selection.customerId.toString());
        leadProvider.getSearchLeads(context);
      },
      fieldViewBuilder: (BuildContext context,
          TextEditingController textEditingController,
          FocusNode fieldFocusNode,
          VoidCallback onFieldSubmitted) {
        return ValueListenableBuilder<TextEditingValue>(
          valueListenable: textEditingController,
          builder: (context, value, child) {
            return TextField(
              controller: textEditingController,
              focusNode: fieldFocusNode,
              textAlignVertical: TextAlignVertical.center,
              onTap: () {
                Future.microtask(() {
                  if (textEditingController.text.isNotEmpty &&
                      textEditingController.selection.baseOffset == 0 &&
                      textEditingController.selection.extentOffset ==
                          textEditingController.text.length) {
                    textEditingController.selection = TextSelection.collapsed(
                        offset: textEditingController.text.length);
                  }
                });
              },
              onSubmitted: (query) {
                onFieldSubmitted();
                if (_debounce?.isActive ?? false) _debounce!.cancel();
                leadProvider.setSearchCriteria(
                    query, leadProvider.fromDateS, leadProvider.toDateS,
                    leadId: leadIdController.text);
                leadProvider.getSearchLeads(context);
              },
              decoration: InputDecoration(
                hintText: 'Search here...',
                hintStyle: GoogleFonts.plusJakartaSans(
                  color: isMobile ? Colors.grey : const Color(0xFF94A3B8),
                  fontSize: 13,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                    horizontal: 16, vertical: isMobile ? 8 : 10),
                suffixIcon: textEditingController.text.isNotEmpty
                    ? GestureDetector(
                        onTap: () {
                          textEditingController.clear();
                          leadProvider.setSearchCriteria(
                              '', leadProvider.fromDateS, leadProvider.toDateS,
                              leadId: '');
                          leadProvider.getSearchLeads(context);
                        },
                        child: Icon(Icons.close,
                            color: isMobile
                                ? Colors.black
                                : const Color(0xFF64748B),
                            size: 18),
                      )
                    : GestureDetector(
                        onTap: () {
                          if (_debounce?.isActive ?? false) _debounce!.cancel();
                          leadProvider.setSearchCriteria(
                              textEditingController.text,
                              leadProvider.fromDateS,
                              leadProvider.toDateS,
                              leadId: leadIdController.text);
                          leadProvider.getSearchLeads(context);
                        },
                        child: Icon(Icons.search,
                            color: isMobile
                                ? Colors.black
                                : const Color(0xFF64748B),
                            size: 18),
                      ),
              ),
            );
          },
        );
      },
      optionsViewBuilder: (BuildContext context,
          AutocompleteOnSelected<SearchLeadModel> onSelected,
          Iterable<SearchLeadModel> options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 4.0,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: isMobile ? MediaQuery.of(context).size.width / 4 : 280,
              constraints: const BoxConstraints(maxHeight: 250),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: options.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        'No matching leads found.',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.black,
                          fontSize: 13,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: options.length,
                      itemBuilder: (BuildContext context, int index) {
                        final SearchLeadModel option = options.elementAt(index);

                        // Highlight matching text logic
                        final query = searchController.text.toLowerCase();
                        final name = option.customerName;
                        final nameLower = name.toLowerCase();

                        List<TextSpan> nameSpans = [];
                        if (query.isNotEmpty && nameLower.contains(query)) {
                          final startIndex = nameLower.indexOf(query);
                          final endIndex = startIndex + query.length;

                          if (startIndex > 0) {
                            nameSpans.add(
                                TextSpan(text: name.substring(0, startIndex)));
                          }
                          nameSpans.add(TextSpan(
                              text: name.substring(startIndex, endIndex),
                              style: const TextStyle(fontFamily: 'PlusJakartaSans', 
                                  backgroundColor: Color(0xFFE2E8F0),
                                  color: AppColors.primaryBlue)));
                          if (endIndex < name.length) {
                            nameSpans
                                .add(TextSpan(text: name.substring(endIndex)));
                          }
                        } else {
                          nameSpans.add(TextSpan(text: name));
                        }

                        return InkWell(
                          onTap: () {
                            onSelected(option);
                          },
                          child: Container(
                            decoration: const BoxDecoration(
                              border: Border(
                                  bottom: BorderSide(color: Color(0xFFF1F5F9))),
                            ),
                            padding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                RichText(
                                  text: TextSpan(
                                    children: nameSpans,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'ID: ${option.customerId} | Contact: ${option.contactNumber}',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.black,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        );
      },
    );
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  @override
  Widget build(BuildContext context) {
    final leadProvider = Provider.of<LeadsProvider>(context);
    final provider = Provider.of<DropDownProvider>(context, listen: false);
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final sideProvider = Provider.of<SidebarProvider>(context, listen: false);

    double scrollableTableWidth = 1905;
    if (settingsProvider.menuIsViewMap[142] == 1) scrollableTableWidth += 150.0;
    if (settingsProvider.consumerContactNoMandatory == 1) scrollableTableWidth += 150.0;
    if (settingsProvider.ramcoLocationPermission == 1) scrollableTableWidth += 150.0;
    if (settingsProvider.consumerNoInLeadPage == 1) scrollableTableWidth += 150.0;
    if (settingsProvider.sunexpertHideLead == 1) {
      scrollableTableWidth -= 920.0; // sum of all hidden columns
    }

    // Calculate dynamic heights for table
    final double screenHeight = MediaQuery.of(context).size.height;
    final double headerHeight = 60.0;
    // Adjust search section height based on filter visibility
    final double searchSectionHeight = leadProvider.isFilter ? 130.0 : 70.0;
    const paginationHeight = 60.0;
    const tableHeaderHeight = 40.0;
    const double paddingSafety = 10.0;

    final double availableHeight = screenHeight -
        headerHeight -
        searchSectionHeight -
        paginationHeight -
        tableHeaderHeight -
        paddingSafety;

    // Calculate exact row height for 20 rows
    final double rowHeight = AppStyles.isWebScreen(context) ? 36.0 : 48.0;

    return Scaffold(
      key: _scaffoldKey,
      body: Container(
        color: Colors.grey[50],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: AppStyles.isWebScreen(context)
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            if (widget.fromDashBoard) ...[
                              InkWell(
                                onTap: () {
                                  Navigator.pop(context);
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondaryBlue
                                        .withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Icon(
                                    Icons.arrow_back,
                                    size: 20,
                                    color: AppColors.textGrey4,
                                  ),
                                ),
                              ),
                              const SizedBox(
                                width: 20,
                              ),
                              Text(
                                'Leads',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 22,
                                  color: const Color(0xFF1E293B),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Spacer()
                            ]
                          ],
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            // Entry Type Filter
                            if (settingsProvider.canViewLeadMeAndAll)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      leadProvider.setEntryType('myown');
                                      leadProvider.getSearchLeads(context);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.only(bottom: 2),
                                      decoration: BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                            color: leadProvider.entryType != 'all'
                                                ? AppColors.primaryBlue
                                                : Colors.transparent,
                                            width: 2.0,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        'ME',
                                        style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                          color: leadProvider.entryType != 'all'
                                              ? AppColors.primaryBlue
                                              : Colors.grey,
                                          fontWeight:
                                              leadProvider.entryType != 'all'
                                                  ? FontWeight.w600
                                                  : FontWeight.normal,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  GestureDetector(
                                    onTap: () {
                                      leadProvider.setEntryType('all');
                                      leadProvider.getSearchLeads(context);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.only(bottom: 2),
                                      decoration: BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                            color: leadProvider.entryType == 'all'
                                                ? AppColors.primaryBlue
                                                : Colors.transparent,
                                            width: 2.0,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        'ALL',
                                        style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                          color: leadProvider.entryType == 'all'
                                              ? AppColors.primaryBlue
                                              : Colors.grey,
                                          fontWeight:
                                              leadProvider.entryType == 'all'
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
                              child: _buildSearchField(
                                leadProvider: leadProvider,
                                isMobile: false,
                                focusNode: searchFocusNodeWeb,
                              ),
                            ),
                            PopupMenuButton<int>(
                              icon: const Icon(Icons.sort,
                                  color: Color(0xFF64748B)),
                              tooltip: 'Sort By',
                              onSelected: (int value) {
                                leadProvider.setSortOption(value, context);
                              },
                              itemBuilder: (BuildContext context) => [
                                const PopupMenuItem(value: 0, child: Text('Default')),
                                const PopupMenuItem(value: 9, child: Text('Latest')),
                                const PopupMenuItem(value: 1, child: Text('ID No (Descending)')),
                                const PopupMenuItem(value: 2, child: Text('ID No (Ascending)')),
                                const PopupMenuItem(value: 3, child: Text('Creation Date (Newest)')),
                                const PopupMenuItem(value: 4, child: Text('Creation Date (Oldest)')),
                                const PopupMenuItem(value: 5, child: Text('Followup Date (Newest)')),
                                const PopupMenuItem(value: 6, child: Text('Followup Date (Oldest)')),
                                const PopupMenuItem(value: 7, child: Text('Name (A-Z)')),
                                const PopupMenuItem(value: 8, child: Text('Name (Z-A)')),
                              ],
                            ),
                            CustomFilterButton(
                              onPressed: () {
                                leadProvider.toggleFilter();
                                if (leadProvider.isFilter) {
                                  provider.getEnquirySource(context);
                                  settingsProvider.searchBranch(context);
                                  settingsProvider.searchDepartment('', context);
                                  settingsProvider.searchsourceCategoryData('', context);
                                  provider.getDistricts(context);
                                  provider.getStatesDropdown(context);
                                  provider.getEnquiryFor(context);
                                  provider.getUserDetails(context);
                                  provider.getTaskType(context);
                                  provider.getFollowUpStatus(context, "1");
                                  settingsProvider.getPriorities(context);
                                }
                              },
                              isFilter: leadProvider.isFilter,
                            ),
                            IconButton(
                              icon: const Icon(Icons.refresh, color: Color(0xFF64748B), size: 20),
                              onPressed: () {
                                leadProvider.setSearchCriteria(
                                  searchController.text,
                                  leadProvider.fromDateS,
                                  leadProvider.toDateS,
                                  leadId: leadIdController.text,
                                );
                                leadProvider.getSearchLeads(context);
                                Provider.of<NotificationProvider>(context, listen: false)
                                    .fetchOverdueTaskCount(context: context);
                              },
                              tooltip: 'Refresh',
                            ),
                            if (settingsProvider.menuIsSaveMap[3] == 1)
                              ElevatedButton.icon(
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    barrierDismissible: false,
                                    builder: (BuildContext context) {
                                      return const NewLeadDrawerWidget(
                                        isEdit: false,
                                      );
                                    },
                                  );
                                },
                                icon: const Icon(Icons.add, size: 16),
                                label: Text(
                                  'New Lead',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryBlue,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                            if (settingsProvider.menuIsSaveMap[167].toString() == '1')
                              const SizedBox(width: 8),
                            if (settingsProvider.menuIsSaveMap[167].toString() == '1')
                              ElevatedButton.icon(
                                onPressed: () {
                                  if (leadProvider.leadData.isNotEmpty) {
                                    exportToExcel(
                                      headers: [
                                        'Lead Code',
                                        'Customer Name',
                                        'Mobile No',
                                        'Email',
                                        'Enquiry For',
                                        'Enquiry Source',
                                        'Assigned To',
                                        'Next Follow-up Date',
                                        'Status',
                                      ],
                                      data: leadProvider.leadData.map((lead) {
                                        return {
                                          'Lead Code': lead.getDisplayLeadCode(settingsProvider.leadCodeWithEnquiryCode),
                                          'Customer Name': lead.customerName,
                                          'Mobile No': lead.contactNumber,
                                          'Email': lead.email,
                                          'Enquiry For': lead.enquiryFor,
                                          'Enquiry Source': lead.enquirySourceName,
                                          'Assigned To': lead.toUserName,
                                          'Next Follow-up Date': lead.nextFollowUpDate,
                                          'Status': lead.statusName,
                                        };
                                      }).toList(),
                                      fileName: 'Leads_Export',
                                    );
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('No data to export')),
                                    );
                                  }
                                },
                                icon: const Icon(Icons.file_download, size: 16),
                                label: Text(
                                  'Export Excel',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.whiteColor,
                                  foregroundColor: AppColors.secondaryBlue,
                                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        if (widget.fromDashBoard)
                          InkWell(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.secondaryBlue.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Icon(
                                Icons.arrow_back,
                                size: 20,
                                color: AppColors.textGrey4,
                              ),
                            ),
                          ),
                        if (widget.fromDashBoard)
                          const SizedBox(
                            width: 8,
                          ),
                        Flexible(child: Container()),
                        Container(
                          width: MediaQuery.of(context).size.width / 4,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: Colors.black, width: 1.5),
                          ),
                          child: _buildSearchField(
                            leadProvider: leadProvider,
                            isMobile: true,
                            focusNode: searchFocusNodeMobile,
                          ),
                        ),
                        const SizedBox(width: 16),
                        PopupMenuButton<int>(
                          icon:
                              const Icon(Icons.sort, color: Color(0xFF152D70)),
                          tooltip: 'Sort By',
                          onSelected: (int value) {
                            leadProvider.setSortOption(value, context);
                          },
                          itemBuilder: (BuildContext context) => [
                            const PopupMenuItem(value: 0, child: Text('Default')),
                            const PopupMenuItem(value: 9, child: Text('Latest')),
                            const PopupMenuItem(value: 1, child: Text('ID No (Descending)')),
                            const PopupMenuItem(value: 2, child: Text('ID No (Ascending)')),
                            const PopupMenuItem(value: 3, child: Text('Creation Date (Newest)')),
                            const PopupMenuItem(value: 4, child: Text('Creation Date (Oldest)')),
                            const PopupMenuItem(value: 5, child: Text('Followup Date (Newest)')),
                            const PopupMenuItem(value: 6, child: Text('Followup Date (Oldest)')),
                            const PopupMenuItem(value: 7, child: Text('Name (A-Z)')),
                            const PopupMenuItem(value: 8, child: Text('Name (Z-A)')),
                          ],
                        ),
                        const SizedBox(width: 8),
                        CustomFilterButton(
                          onPressed: () {
                            leadProvider.toggleFilter();
                            if (leadProvider.isFilter) {
                              provider.getEnquirySource(context);
                              settingsProvider.searchBranch(context);
                              settingsProvider.searchDepartment('', context);
                              settingsProvider.searchsourceCategoryData('', context);
                              provider.getDistricts(context);
                              provider.getStatesDropdown(context);
                              provider.getEnquiryFor(context);
                              provider.getUserDetails(context);
                              provider.getTaskType(context);
                              provider.getFollowUpStatus(context, "1");
                              settingsProvider.getPriorities(context);
                            }
                          },
                          isFilter: leadProvider.isFilter,
                        ),
                        const SizedBox(width: 16),
                        if (settingsProvider.menuIsSaveMap[3] == 1)
                          ElevatedButton.icon(
                            onPressed: ()  {                       
                              showDialog(
                                context: context,
                                barrierDismissible: false,
                                builder: (BuildContext context) {
                                  return const NewLeadDrawerWidget(
                                    isEdit: false,
                                  );
                                },
                              );
                            },
                            icon: const Icon(Icons.add),
                            label: const Text('New Lead'),
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4)),
                              backgroundColor: AppColors.primaryBlue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                            ),
                          ),
                        const SizedBox(width: 16),
                      ],
                    ),
            ),
            if (leadProvider.isFilter)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16.0),
                padding: const EdgeInsets.all(10.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _buildStatusFilter(leadProvider, provider),
                    _buildLeadIdFilter(leadProvider),
                    GestureDetector(
                      onTap: () {
                        onClickTopButton(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                              color: leadProvider.fromDate != null ||
                                      leadProvider.toDate != null
                                  ? AppColors.primaryBlue
                                  : Colors.grey[300]!),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (leadProvider.fromDate == null &&
                                leadProvider.toDate == null)
                              const Text('Follow-Up Date: All'),
                            if (leadProvider.fromDate != null &&
                                leadProvider.toDate != null)
                              Text(
                                  'Date : ${leadProvider.formattedFromDate} - ${leadProvider.formattedToDate}'),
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
                    if (userType == '1') ...[
                      _buildAssignedStaffFilter(leadProvider, provider),
                    ],
                    _buildEnquiryForFilter(leadProvider, provider),
                    _buildEnquirySourceFilter(leadProvider, provider),
                    _buildDepartmentFilter(leadProvider, settingsProvider),
                    if (settingsProvider.isBranchFilterEnabled)
                      _buildBranchFilter(leadProvider, settingsProvider),
                    _buildPriorityFilter(leadProvider),
                    if (leadProvider.fromDate != null ||
                        leadProvider.toDate != null ||
                        (leadProvider.selectedStatus != null &&
                            leadProvider.selectedStatus != 0) ||
                        (leadProvider.selectedUser != null &&
                            leadProvider.selectedUser != 0) ||
                        (leadProvider.selectedEnquiryFor != null &&
                            leadProvider.selectedEnquiryFor != 0) ||
                        (leadProvider.selectedEnquirySource != null &&
                            leadProvider.selectedEnquirySource != 0) ||
                        (leadProvider.selectedDepartment != null &&
                            leadProvider.selectedDepartment != 0) ||
                        (leadProvider.selectedBranch != null &&
                            leadProvider.selectedBranch != 0) ||
                        (leadProvider.selectedPriority != null &&
                            leadProvider.selectedPriority != 0) ||
                        leadProvider.search.isNotEmpty)
                      ElevatedButton(
                        onPressed: () {
                          leadProvider.clearAllFilters();
                          searchController.clear();
                          leadIdController.clear();
                          _statusFilterController.text = 'All';
                          _assignedStaffFilterController.text = 'All';
                          _enquiryForFilterController.text = 'All';
                          _enquirySourceFilterController.text = 'All';
                          _departmentFilterController.text = 'All';
                          _branchFilterController.text = 'All';
                          leadProvider.getSearchLeads(context);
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
              ),
            Expanded(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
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
                    child: Scrollbar(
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
                            width:
                                (settingsProvider.showLeadCode == 1 ? 860.0 : 700.0) +
                                    (settingsProvider.consumerNameMandatory == 1 ? 150.0 : 0.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                // Fixed Header
                                Container(
                                  height: tableHeaderHeight,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primaryBlue,
                                    borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(8),
                                        bottomLeft: Radius.circular(8)),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      TableWidget(
                                        width: 60,
                                        padding: EdgeInsets.symmetric(
                                            vertical: 4.0, horizontal: 12.0),
                                        alignment: Alignment.center,
                                        data: Text(
                                          'SL',
                                          style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                            fontSize: 13,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      TableWidget(
                                        width: 80,
                                        padding: EdgeInsets.symmetric(
                                            vertical: 4.0, horizontal: 12.0),
                                        alignment: Alignment.center,
                                        data: Text(
                                          'ID',
                                          style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                            fontSize: 13,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      if (settingsProvider.showLeadCode == 1)
                                        TableWidget(
                                          width: 160,
                                        padding: EdgeInsets.symmetric(
                                            vertical: 4.0, horizontal: 12.0),
                                        alignment: Alignment.centerLeft,
                                        data: Text(
                                          'Lead code',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      TableWidget(
                                        width: 230,
                                        padding: EdgeInsets.symmetric(
                                            vertical: 4.0, horizontal: 8.0),
                                        alignment: Alignment.centerLeft,
                                        data: Text(
                                          'Name',
                                          style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                            fontSize: 13,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      if (settingsProvider
                                              .consumerNameMandatory ==
                                          1)
                                        TableWidget(
                                          width: 150,
                                          padding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 4.0,
                                                  horizontal: 12.0),
                                          alignment: Alignment.centerLeft,
                                          data: Text(
                                            settingsProvider
                                                .getPermissionCaption(
                                                    "Consumer Name",
                                                    "Consumer Name"),
                                            style: const TextStyle(
                                              fontFamily: 'PlusJakartaSans',
                                              fontSize: 13,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      TableWidget(
                                        width: 180,
                                        padding: EdgeInsets.symmetric(
                                            vertical: 4.0, horizontal: 8.0),
                                        alignment: Alignment.centerLeft,
                                        data: Text(
                                          settingsProvider.ramcoPlace == 1 ? 'Place' : 'Address',
                                          style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                            fontSize: 13,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      TableWidget(
                                        width: 150,
                                        padding: EdgeInsets.symmetric(
                                            vertical: 4.0, horizontal: 12.0),
                                        alignment: Alignment.centerLeft,
                                        data: Text(
                                          'Contact',
                                          style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                            fontSize: 13,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Fixed Data Rows

                                Expanded(
                                  child: leadProvider.leadData.isEmpty
                                      ? (leadProvider.isLoading
                                          ? const Center(
                                              child:
                                                  CircularProgressIndicator())
                                          : const CommonEmptyState(
                                              message: 'No data available'))
                                      : ScrollConfiguration(
                                          behavior:
                                              ScrollConfiguration.of(context)
                                                  .copyWith(scrollbars: false),
                                          child: ListView.builder(
                                            padding: EdgeInsets.zero,
                                            shrinkWrap: false,
                                            controller:
                                                _fixedVerticalController,
                                            physics:
                                                const AlwaysScrollableScrollPhysics(),
                                            itemCount:
                                                leadProvider.leadData.length,
                                            itemBuilder: (context, index) {
                                              if (index >=
                                                  leadProvider
                                                      .leadData.length) {
                                                return const SizedBox();
                                              }
                                              var lead =
                                                  leadProvider.leadData[index];
                                              return Container(
                                                  height: rowHeight,
                                                  decoration: BoxDecoration(
                                                    color: index % 2 == 0 ? const Color(0xFFE8EDF2) : const Color(0xFFF5F5F5),
                                                    border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
                                                  ),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      TableWidget(
                                                        width: 60,
                                                        alignment:
                                                            Alignment.center,
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                vertical: 4.0,
                                                                horizontal:
                                                                    12.0),
                                                        data: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Text(
                                                                ((index + 1) +
                                                                        leadProvider
                                                                            .startLimit -
                                                                        1)
                                                                    .toString(),
                                                                style:
                                                                    const TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black, 
                                                                  fontSize: 13,
                                                                )),
                                                            if (lead.leadTypeId ==
                                                                UserStatusType
                                                                    .hotLead
                                                                    .value)
                                                              const Padding(
                                                                padding: EdgeInsets
                                                                    .only(
                                                                        left:
                                                                            4.0),
                                                                child: Text("⭐",
                                                                    style: TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black, 
                                                                        fontSize:
                                                                            10)),
                                                              )
                                                          ],
                                                        ),
                                                      ),
                                                      TableWidget(
                                                        width: 80,
                                                        alignment:
                                                            Alignment.center,
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                vertical: 4.0,
                                                                horizontal:
                                                                    12.0),
                                                        data: Text(
                                                          lead.customerId
                                                              .toString(),
                                                          style:
                                                              const TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black, 
                                                                  fontSize: 13),
                                                        ),
                                                      ),
                                                      if (settingsProvider.showLeadCode == 1)
                                                        TableWidget(
                                                          width: 160,
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                vertical: 4.0,
                                                                horizontal:
                                                                    12.0),
                                                        data: Text(
                                                          lead.getDisplayLeadCode(settingsProvider.leadCodeWithEnquiryCode),
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style:
                                                              const TextStyle(
                                                                  fontSize: 13),
                                                        ),
                                                      ),
                                                      TableWidget(
                                                        width: 230,
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                vertical: 4.0,
                                                                horizontal:
                                                                    12.0),
                                                        data: Row(
                                                          children: [
                                                            Expanded(
                                                              child: InkWell(
                                                                onTap:
                                                                    () {
                                                                  CustomerDetailsProvider
                                                                      customerDetailsProvider =
                                                                      Provider.of<CustomerDetailsProvider>(
                                                                          context,
                                                                          listen:
                                                                              false);
                                                                  customerDetailsProvider
                                                                      .setCustomerId(
                                                                          lead.customerId);
                                                                  sideProvider
                                                                          .name =
                                                                      'Lead /';

                                                                  context.push(
                                                                      '/customerDetails/${lead.customerId}/false');
                                                                },
                                                                child: Tooltip(
                                                                  message: lead
                                                                      .customerName,
                                                                  child: Padding(
                                                                    padding: const EdgeInsets.symmetric(vertical: 2.0),
                                                                    child: Text(
                                                                      (lead.customerName.isNotEmpty ??
                                                                              false)
                                                                          ? '${lead.customerName[0].toUpperCase()}${lead.customerName.substring(1)}'
                                                                          : lead.customerName ??
                                                                              '',
                                                                      overflow:
                                                                          TextOverflow
                                                                              .ellipsis,
                                                                      maxLines: 1,
                                                                      style:
                                                                          const TextStyle(fontFamily: 'PlusJakartaSans', 
                                                                        color: Colors.blue,
                                                                        fontWeight:
                                                                            FontWeight
                                                                                .w600,
                                                                        fontSize:
                                                                            13,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                            _HoverMenuAnchor(
                                                              builder: (context,
                                                                  controller,
                                                                  onHoverNotify,
                                                                  child) {
                                                                return InkWell(
                                                                  onTap:
                                                                      () {
                                                                    if (controller
                                                                        .isOpen) {
                                                                      controller
                                                                          .close();
                                                                    } else {
                                                                      controller
                                                                          .open();
                                                                    }
                                                                  },
                                                                  child: const Padding(
                                                                    padding: EdgeInsets.symmetric(horizontal: 4.0),
                                                                    child: Icon(
                                                                        Icons
                                                                            .keyboard_arrow_down,
                                                                        size: 20,
                                                                        color: Colors
                                                                            .grey),
                                                                  ),
                                                                );
                                                              },
                                                              menuChildren: [
                                                                // Multi-level Create Task menu
                                                                if (settingsProvider
                                                                    .hasTaskManualCreationPermission)
                                                                  (onHover) =>
                                                                      MultiLevelHoverMenu(
                                                                        isSubMenu:
                                                                            false,
                                                                        title:
                                                                            'Create Task',
                                                                        onHoverChange:
                                                                            (hovering) {
                                                                          // This is the logic for _HoverMenuAnchor that we will expose
                                                                          onHover(
                                                                              hovering);
                                                                        },
                                                                        leadingIcon: const Icon(
                                                                            Icons
                                                                                .add_task,
                                                                            size:
                                                                                18,
                                                                            color:
                                                                                Colors.teal),
                                                                        children: provider
                                                                            .taskType
                                                                            .where((taskType) =>
                                                                                taskType.manualCreation == 1)
                                                                        .expand<Widget>((taskType) {
                                                                          final users = provider
                                                                              .searchUserDetails
                                                                              .where((user) {
                                                                            if (user.workingStatus != "1") return false;
                                                                            final taskDeptList = taskType.departmentIds.toString().split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
                                                                            final userDeptList = (user.departmentId ?? '').toString().split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
                                                                            
                                                                            List<String> transferDeptList = [];
                                                                            if (user.transferDepartments != null) {
                                                                              if (user.transferDepartments is Iterable) {
                                                                                for (var t in user.transferDepartments) {
                                                                                  if (t is Map) {
                                                                                    final tId = t["Department_Id"]?.toString() ?? t["department_id"]?.toString();
                                                                                    if (tId != null) transferDeptList.add(tId.trim());
                                                                                  } else if (t != null) {
                                                                                    transferDeptList.addAll(t.toString().split(',').map((e) => e.trim()));
                                                                                  }
                                                                                }
                                                                              } else {
                                                                                transferDeptList.addAll(user.transferDepartments.toString().split(',').map((e) => e.trim()));
                                                                              }
                                                                            }
                                                                            
                                                                            return taskDeptList.any((dept) => userDeptList.contains(dept) || transferDeptList.contains(dept));
                                                                          }).toList();

                                                                          if (users.isEmpty) return <Widget>[];

                                                                          return [MultiLevelHoverMenu(
                                                                            title: taskType.taskTypeName,
                                                                            children: users.map((user) {
                                                                              return MenuItemButton(
                                                                                onPressed: () {
                                                                                  _quickSaveTask(lead, taskType, user);
                                                                                },
                                                                                child: Text(user.userDetailsName),
                                                                              );
                                                                            }).toList(),
                                                                          )];
                                                                        }).toList(),
                                                                      ),
                                                                if (settingsProvider
                                                                            .menuIsViewMap[
                                                                        94] ==
                                                                    1)
                                                                  (onHover) =>
                                                                      MenuItemButton(
                                                                        onHover:
                                                                            onHover,
                                                                        onPressed: () => _handleLeadAction(
                                                                            'convert',
                                                                            lead),
                                                                        child:
                                                                            Row(
                                                                          children: [
                                                                            Icon(Icons.sync,
                                                                                size: 18,
                                                                                color: Colors.green),
                                                                            SizedBox(width: 8),
                                                                            Text('Convert'),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                if (settingsProvider
                                                                            .menuIsSaveMap[
                                                                        16] ==
                                                                    1)
                                                                  (onHover) =>
                                                                      MenuItemButton(
                                                                        onHover:
                                                                            onHover,
                                                                        onPressed: () => _handleLeadAction(
                                                                            'quotation',
                                                                            lead),
                                                                        child:
                                                                            Row(
                                                                          children: [
                                                                            Icon(Icons.request_quote,
                                                                                size: 18,
                                                                                color: Colors.orange),
                                                                            SizedBox(width: 8),
                                                                            Text('Quotation'),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                if (settingsProvider
                                                                            .menuIsViewMap[
                                                                        16] ==
                                                                    1)
                                                                  (onHover) =>
                                                                      MenuItemButton(
                                                                        onHover:
                                                                            onHover,
                                                                        onPressed: () => _handleLeadAction(
                                                                            'quotation_list_tab',
                                                                            lead),
                                                                        child:
                                                                            Row(
                                                                          children: [
                                                                            Icon(Icons.list_alt,
                                                                                size: 18,
                                                                                color: Colors.orangeAccent),
                                                                            SizedBox(width: 8),
                                                                            Text('Quotation list'),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                if (settingsProvider
                                                                            .menuIsSaveMap[
                                                                        19] ==
                                                                    1)
                                                                  (onHover) =>
                                                                      MenuItemButton(
                                                                        onHover:
                                                                            onHover,
                                                                        onPressed: () => _handleLeadAction(
                                                                            'document',
                                                                            lead),
                                                                        child:
                                                                            Row(
                                                                          children: [
                                                                            Icon(Icons.description,
                                                                                size: 18,
                                                                                color: Colors.purple),
                                                                            SizedBox(width: 8),
                                                                            Text('Document'),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                if (settingsProvider
                                                                            .menuIsViewMap[
                                                                        19] ==
                                                                    1)
                                                                  (onHover) =>
                                                                      MenuItemButton(
                                                                        onHover:
                                                                            onHover,
                                                                        onPressed: () => _handleLeadAction(
                                                                            'documents_tab',
                                                                            lead),
                                                                        child:
                                                                            Row(
                                                                          children: [
                                                                            Icon(Icons.folder,
                                                                                size: 18,
                                                                                color: Colors.blue),
                                                                            SizedBox(width: 8),
                                                                            Text('Documents List'),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                if (settingsProvider
                                                                            .menuIsEditMap[
                                                                        3] ==
                                                                    1)
                                                                  (onHover) =>
                                                                      MenuItemButton(
                                                                        onHover:
                                                                            onHover,
                                                                        onPressed: () => _handleLeadAction(
                                                                            'edit',
                                                                            lead),
                                                                        child:
                                                                            Row(
                                                                          children: [
                                                                            Icon(Icons.edit,
                                                                                size: 18,
                                                                                color: Colors.blue),
                                                                            SizedBox(width: 8),
                                                                            Text('Edit Lead'),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                if (settingsProvider
                                                                            .menuIsViewMap[
                                                                        226] ==
                                                                    1)
                                                                  (onHover) =>
                                                                      MenuItemButton(
                                                                        onHover:
                                                                            onHover,
                                                                        onPressed:
                                                                            () {
                                                                          showDialog(
                                                                            context:
                                                                                context,
                                                                            builder:
                                                                                (BuildContext context) {
                                                                              return AlertDialog(
                                                                                title: const Text('Delete All Tasks'),
                                                                                content: const Text(
                                                                                  'Are you sure you want to delete all tasks for this lead? This action cannot be undone.',
                                                                                ),
                                                                                actions: [
                                                                                  TextButton(
                                                                                    onPressed: () => Navigator.of(context).pop(),
                                                                                    child: const Text('Cancel'),
                                                                                  ),
                                                                                  TextButton(
                                                                                    onPressed: () {
                                                                                      leadProvider.deleteAllTasks(
                                                                                        context: context,
                                                                                        customerId: lead.customerId.toString(),
                                                                                      );
                                                                                    },
                                                                                    child: const Text(
                                                                                      'Delete',
                                                                                      style: TextStyle(color: Colors.redAccent),
                                                                                    ),
                                                                                  ),
                                                                                ],
                                                                              );
                                                                            },
                                                                          );
                                                                        },
                                                                        child:
                                                                            Row(
                                                                          children: [
                                                                            Icon(Icons.delete,
                                                                                size: 18,
                                                                                color: Colors.redAccent),
                                                                            SizedBox(width: 8),
                                                                            Text('Delete All Tasks'),
                                                                          ],
                                                                        ),
                                                                      ),
                                                              ],
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      if (settingsProvider
                                                              .consumerNameMandatory ==
                                                          1)
                                                        TableWidget(
                                                          width: 150,
                                                          alignment: Alignment
                                                              .centerLeft,
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  vertical: 4.0,
                                                                  horizontal:
                                                                      12.0),
                                                          data: Tooltip(
                                                            message: lead
                                                                .consumerName,
                                                            child: Text(
                                                              lead.consumerName,
                                                              maxLines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style:
                                                                  const TextStyle(
                                                                fontFamily:
                                                                    'PlusJakartaSans',
                                                                color: Colors
                                                                    .black,
                                                                fontSize: 12,
                                                             ),
                                                           ),
                                                         ),
                                                       ),
                                                      TableWidget(
                                                        width: 180,
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                vertical: 4.0,
                                                                horizontal:
                                                                    8.0),
                                                        data: Tooltip(
                                                          message: settingsProvider.ramcoPlace == 1 ? lead.displayPlace : lead.displayAddress,
                                                          child: Text(
                                                            settingsProvider.ramcoPlace == 1 ? lead.displayPlace : lead.displayAddress,
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style:
                                                                const TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black, 
                                                              fontSize: 13,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      TableWidget(
                                                        width: 150,
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                vertical: 4.0,
                                                                horizontal:
                                                                    10.0),
                                                        data: Text(
                                                          lead.contactNumber,
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style:
                                                              const TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black, 
                                                            fontSize: 13,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                            },
                                          ),
                                        ),
                                ),
                              ],
                            ),
                          ),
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
                                  width: scrollableTableWidth,
                                  child: Column(
                                    children: [
                                      // Header row
                                      Container(
                                        height: tableHeaderHeight,
                                        decoration: const BoxDecoration(
                                          color: AppColors.primaryBlue,
                                          borderRadius: BorderRadius.only(
                                              topRight: Radius.circular(8),
                                              bottomRight: Radius.circular(8)),
                                        ),
                                        child: Row(
                                          children: [
                                            if (settingsProvider
                                                    .sunexpertHideLead !=
                                                1)
                                            TableWidget(
                                              width: 150,
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 4.0,
                                                  horizontal: 12.0),
                                              alignment: Alignment.centerLeft,
                                              data: Text(
                                                'Enquiry for',
                                                style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                                  fontSize: 13,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            TableWidget(
                                              width: 175,
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 4.0,
                                                  horizontal: 12.0),
                                              alignment: Alignment.centerLeft,
                                              data: Text(
                                                'Status',
                                                style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                                  fontSize: 13,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            if (settingsProvider.consumerNoInLeadPage == 1)
                                            TableWidget(
                                              width: 150,
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 4.0,
                                                  horizontal: 12.0),
                                              alignment: Alignment.centerLeft,
                                              data: Text(
                                                'Consumer No.',
                                                style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                                  fontSize: 13,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            TableWidget(
                                              width: 250,
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 4.0,
                                                  horizontal: 12.0),
                                              alignment: Alignment.centerLeft,
                                              data: Text(
                                                'Remark',
                                                style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                                  fontSize: 13,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            if (settingsProvider
                                                    .sunexpertHideLead !=
                                                1)
                                            TableWidget(
                                              width: 150,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 4.0,
                                                      horizontal: 12.0),
                                              alignment: Alignment.centerLeft,
                                              data: const Text(
                                                'Priority',
                                                style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                                  fontSize: 13,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            if (settingsProvider
                                                    .sunexpertHideLead !=
                                                1)
                                            TableWidget(
                                              width: 120,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 4.0,
                                                      horizontal: 12.0),
                                              alignment: Alignment.centerLeft,
                                              data: const Text(
                                                'History',
                                                style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                                  fontSize: 13,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            TableWidget(
                                              width: 150,
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 4.0,
                                                  horizontal: 12.0),
                                              alignment: Alignment.centerLeft,
                                              data: Text(
                                                'Department',
                                                style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                                  fontSize: 13,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            TableWidget(
                                              width: 150,
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 4.0,
                                                  horizontal: 12.0),
                                              alignment: Alignment.centerLeft,
                                              data: Text(
                                                'Assigned Staff',
                                                style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                                  fontSize: 13,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            TableWidget(
                                              width: 150,
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 4.0,
                                                  horizontal: 12.0),
                                              alignment: Alignment.centerLeft,
                                              data: Text(
                                                'Follow-Up Date',
                                                style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                                  fontSize: 13,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            TableWidget(
                                              width: 110,
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 4.0,
                                                  horizontal: 12.0),
                                              alignment: Alignment.centerLeft,
                                              data: Text(
                                                'Created Date',
                                                style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                                  fontSize: 13,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            if (settingsProvider
                                                    .sunexpertHideLead !=
                                                1)
                                            TableWidget(
                                              width: 110,
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 4.0,
                                                  horizontal: 12.0),
                                              alignment: Alignment.centerLeft,
                                              data: Text(
                                                'Duration',
                                                style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                                  fontSize: 13,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            if (settingsProvider
                                                    .sunexpertHideLead !=
                                                1)
                                            TableWidget(
                                              width: 120,
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 4.0,
                                                  horizontal: 12.0),
                                              alignment: Alignment.centerLeft,
                                              data: Text(
                                                'Branch',
                                                style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                                  fontSize: 13,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            if (settingsProvider
                                                    .sunexpertHideLead !=
                                                1)
                                            TableWidget(
                                              width: 120,
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 0.0,
                                                  horizontal: 12.0),
                                              alignment: Alignment.centerLeft,
                                              data: Text(
                                                'Reference Name',
                                                style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                                  fontSize: 13,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            if (settingsProvider
                                                    .sunexpertHideLead !=
                                                1)
                                            TableWidget(
                                              width: 150,
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 4.0,
                                                  horizontal: 12.0),
                                              alignment: Alignment.centerLeft,
                                              data: Text(
                                                'Enquiry Source',
                                                style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                                  fontSize: 13,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            if (settingsProvider
                                                    .ramcoLocationPermission ==
                                                1)
                                              TableWidget(
                                                width: 150,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 4.0,
                                                        horizontal: 12.0),
                                                alignment: Alignment.centerLeft,
                                                data: const Text(
                                                  'Location',
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ), // for ramco
                                            if (settingsProvider
                                                    .menuIsViewMap[142] ==
                                                1)
                                              TableWidget(
                                                width: 150,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 4.0,
                                                        horizontal: 12.0),
                                                alignment: Alignment.centerLeft,
                                                data: const Text(
                                                  'Location',
                                                  style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                                    fontSize: 13,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),

                                            if (settingsProvider
                                                    .consumerContactNoMandatory ==
                                                1)
                                              TableWidget(
                                                width: 150,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 0.0,
                                                        horizontal: 12.0),
                                                alignment: Alignment.centerLeft,
                                                data: Text(
                                                  settingsProvider
                                                      .getPermissionCaption(
                                                          7,
                                                          "Contact No"),
                                                  style: const TextStyle(fontFamily: 'PlusJakartaSans', 
                                                    fontSize: 13,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      // Data rows
                                      Expanded(
                                        child: ScrollConfiguration(
                                          behavior:
                                              ScrollConfiguration.of(context)
                                                  .copyWith(scrollbars: false),
                                          child: ListView.builder(
                                            padding: EdgeInsets.zero,
                                            shrinkWrap: false,
                                            controller:
                                                _scrollableVerticalController,
                                            physics:
                                                const AlwaysScrollableScrollPhysics(),
                                            itemCount:
                                                leadProvider.leadData.length,
                                            itemBuilder: (context, index) {
                                              if (index >=
                                                  leadProvider
                                                      .leadData.length) {
                                                return const SizedBox();
                                              }
                                              final dropDownProvider =
                                                  Provider.of<DropDownProvider>(
                                                      context,
                                                      listen: false);
                                              var lead =
                                                  leadProvider.leadData[index];
                                              return Container(
                                                  height: rowHeight,
                                                                decoration: BoxDecoration(
                                                                    color: index % 2 == 0 ? const Color(0xFFE8EDF2) : const Color(0xFFF5F5F5),
                                                                    border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
                                                                ),
                                                  child: Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      if (settingsProvider
                                                              .sunexpertHideLead !=
                                                          1)
                                                      TableWidget(
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                vertical: 4.0,
                                                                horizontal:
                                                                    12.0),
                                                        width: 150,
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        data: Row(
                                                          children: [
                                                            Expanded(
                                                              child: Text(
                                                                dropDownProvider
                                                                    .getEnquiryForNameById(
                                                                        lead.enquiryForId,
                                                                        lead.enquiryFor),
                                                                maxLines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                style:
                                                                    const TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black, 
                                                                  fontSize: 13,
                                                                ),
                                                              ),
                                                            ),
                                                            if (lead.enquiryForId ==
                                                                    25 &&
                                                                settingsProvider
                                                                        .leadInSales ==
                                                                    1) ...[
                                                              const SizedBox(
                                                                  width: 4),
                                                              MouseRegion(
                                                                cursor:
                                                                    SystemMouseCursors
                                                                        .click,
                                                                child:
                                                                    GestureDetector(
                                                                  onTap: () {
                                                                    String
                                                                        formattedDate =
                                                                        DateFormat('dd MMM yyyy')
                                                                            .format(DateTime.now());

                                                                    Navigator
                                                                        .push(
                                                                      context,
                                                                      MaterialPageRoute(
                                                                        builder:
                                                                            (_) =>
                                                                                SalesWidget(
                                                                          isEdit:
                                                                              true,
                                                                          editId:
                                                                              '0',
                                                                          data:
                                                                              SalesModel(
                                                                            customerId:
                                                                                lead.customerId,
                                                                            customerName:
                                                                                lead.customerName,
                                                                            salesMasterId:
                                                                                0,
                                                                            invoiceNo:
                                                                                '',
                                                                            entryDate:
                                                                                '',
                                                                            salesDate:
                                                                                formattedDate,
                                                                            totalAmount:
                                                                                '',
                                                                            totalDiscount:
                                                                                '',
                                                                            taxableAmount:
                                                                                '',
                                                                            totalCgst:
                                                                                '',
                                                                            totalSgst:
                                                                                '',
                                                                            totalIgst:
                                                                                '',
                                                                            netTotal:
                                                                                '',
                                                                            description:
                                                                                '',
                                                                            address:
                                                                                lead.address,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    );
                                                                  },
                                                                  child:
                                                                      Container(
                                                                    padding: const EdgeInsets
                                                                        .symmetric(
                                                                        horizontal:
                                                                            6,
                                                                        vertical:
                                                                            3),
                                                                    decoration:
                                                                        BoxDecoration(
                                                                      gradient:
                                                                          const LinearGradient(
                                                                        colors: [
                                                                          Color(
                                                                              0xFF2563EB),
                                                                          Color(
                                                                              0xFF1D4ED8),
                                                                        ],
                                                                        begin: Alignment
                                                                            .topLeft,
                                                                        end: Alignment
                                                                            .bottomRight,
                                                                      ),
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              4),
                                                                      boxShadow: [
                                                                        BoxShadow(
                                                                          color:
                                                                              const Color(0xFF2563EB).withOpacity(0.3),
                                                                          blurRadius:
                                                                              2,
                                                                          offset: const Offset(
                                                                              0,
                                                                              1),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .min,
                                                                      children: const [
                                                                        Icon(
                                                                          Icons
                                                                              .trending_up_rounded,
                                                                          color:
                                                                              Colors.white,
                                                                          size:
                                                                              11,
                                                                        ),
                                                                        SizedBox(
                                                                            width:
                                                                                3),
                                                                        Text(
                                                                          'Sales',
                                                                          style:
                                                                              TextStyle(fontFamily: 'PlusJakartaSans', 
                                                                            color:
                                                                                Colors.white,
                                                                            fontSize:
                                                                                10,
                                                                            fontWeight:
                                                                                FontWeight.w600,
                                                                            letterSpacing:
                                                                                0.2,
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ],
                                                        ),
                                                      ),
                                                      TableWidget(
                                                        width: 175,
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                vertical: 4.0,
                                                                horizontal:
                                                                    12.0),
                                                        data: Tooltip(
                                                          message:
                                                              lead.statusName,
                                                          child: TextButton(
                                                            onPressed: () {
                                                              _onStatusClick(
                                                                  context,
                                                                  lead);
                                                            },
                                                            style: TextButton
                                                                .styleFrom(
                                                              backgroundColor:
                                                                  AppColors.parseColor(lead
                                                                          .colorCode)
                                                                      .withOpacity(
                                                                          0.2),
                                                              shape: RoundedRectangleBorder(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              5)),
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                      horizontal:
                                                                          10,
                                                                      vertical:
                                                                          6),
                                                              fixedSize:
                                                                  const Size
                                                                      .fromHeight(
                                                                      32),
                                                              tapTargetSize:
                                                                  MaterialTapTargetSize
                                                                      .shrinkWrap,
                                                            ),
                                                            child: Text(
                                                              lead.statusName,
                                                              maxLines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                                                fontSize: 13,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                                color: AppColors
                                                                    .parseColor(
                                                                        lead.colorCode),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      if (settingsProvider.consumerNoInLeadPage == 1)
                                                      TableWidget(
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                vertical: 4.0,
                                                                horizontal:
                                                                    12.0),
                                                        width: 150,
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        data: Text(
                                                          lead.consumerNo ??
                                                              '',
                                                          maxLines: 1,
                                                          overflow:
                                                              TextOverflow
                                                                  .ellipsis,
                                                          style:
                                                              const TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black, 
                                                                  fontSize:
                                                                      13),
                                                        ),
                                                      ),
                                                      TableWidget(
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                vertical: 4.0,
                                                                horizontal:
                                                                    12.0),
                                                        width: 250,
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        data: Tooltip(
                                                          message: lead.remark,
                                                          child: Text(
                                                            lead.remark,
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style:
                                                                const TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black, 
                                                                    fontSize:
                                                                        13),
                                                          ),
                                                        ),
                                                      ),
                                                      if (settingsProvider
                                                              .sunexpertHideLead !=
                                                          1)
                                                      TableWidget(
                                                        width: 150,
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                vertical: 4.0,
                                                                horizontal:
                                                                    12.0),
                                                        data: PopupMenuButton<
                                                            PriorityModel>(
                                                          tooltip:
                                                              lead.priorityName,
                                                          constraints:
                                                              const BoxConstraints(
                                                                  maxHeight:
                                                                      300),
                                                          offset: const Offset(
                                                              0, 40),
                                                          shape: RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          8)),
                                                          onSelected:
                                                              (PriorityModel
                                                                  selected) async {
                                                            await leadProvider
                                                                .updateLeadPriority(
                                                              context: context,
                                                              leadId: lead
                                                                  .customerId,
                                                              priorityId: selected
                                                                  .priorityId,
                                                            );
                                                          },
                                                          itemBuilder:
                                                              (context) {
                                                            return settingsProvider
                                                                .priorities
                                                                .map(
                                                                    (priority) {
                                                              return PopupMenuItem<
                                                                  PriorityModel>(
                                                                value: priority,
                                                                child: Row(
                                                                  children: [
                                                                    Container(
                                                                      width: 12,
                                                                      height:
                                                                          12,
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        color: AppColors.parseColor(priority.colorCode)
                                                                            .withOpacity(0.8),
                                                                        shape: BoxShape
                                                                            .circle,
                                                                      ),
                                                                    ),
                                                                    const SizedBox(
                                                                        width:
                                                                            10),
                                                                    Text(
                                                                      priority
                                                                          .priorityName,
                                                                      style:
                                                                          TextStyle(fontFamily: 'PlusJakartaSans', 
                                                                        color: AppColors.parseColor(
                                                                            priority.colorCode),
                                                                        fontWeight:
                                                                            FontWeight.w500,
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              );
                                                            }).toList();
                                                          },
                                                          child: Container(
                                                            height: 32,
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                                    horizontal:
                                                                        10,
                                                                    vertical:
                                                                        6),
                                                            decoration:
                                                                BoxDecoration(
                                                              color: AppColors
                                                                      .parseColor(lead
                                                                          .priorityColor)
                                                                  .withOpacity(
                                                                      0.2),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          5),
                                                            ),
                                                            child: Row(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .min,
                                                              children: [
                                                                Flexible(
                                                                  child: Text(
                                                                    lead.priorityName,
                                                                    maxLines: 1,
                                                                    overflow:
                                                                        TextOverflow
                                                                            .ellipsis,
                                                                    style:
                                                                        TextStyle(fontFamily: 'PlusJakartaSans', 
                                                                      fontSize:
                                                                          13,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w500,
                                                                      color: AppColors
                                                                          .parseColor(
                                                                              lead.priorityColor),
                                                                    ),
                                                                  ),
                                                                ),
                                                                const SizedBox(
                                                                    width: 4),
                                                                Icon(
                                                                  Icons
                                                                      .arrow_drop_down,
                                                                  size: 18,
                                                                  color: AppColors
                                                                      .parseColor(
                                                                          lead.priorityColor),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      if (settingsProvider
                                                              .sunexpertHideLead !=
                                                          1)
                                                      TableWidget(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                vertical: 4.0,
                                                                horizontal:
                                                                    12.0),
                                                        width: 120,
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        data: TextButton.icon(
                                                          onPressed: () {
                                                            LeadHistoryDialog
                                                                .show(
                                                              context,
                                                              customerId: lead
                                                                  .customerId
                                                                  .toString(),
                                                              customerName: lead
                                                                  .customerName,
                                                            );
                                                          },
                                                          icon: const Icon(
                                                            Icons
                                                                .history_rounded,
                                                            size: 15,
                                                            color: AppColors
                                                                .primaryBlue,
                                                          ),
                                                          label: const Text(
                                                            'History',
                                                            style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                                              fontSize: 13,
                                                              color: AppColors
                                                                  .primaryBlue,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                            ),
                                                          ),
                                                          style: TextButton
                                                              .styleFrom(
                                                            shape: RoundedRectangleBorder(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            4)),
                                                            padding:
                                                                EdgeInsets.zero,
                                                            alignment: Alignment
                                                                .centerLeft,
                                                          ),
                                                        ),
                                                      ),
                                                      TableWidget(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                vertical: 4.0,
                                                                horizontal:
                                                                    12.0),
                                                        width: 150,
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        data: Text(
                                                          lead.departmentName,
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style:
                                                              const TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black, 
                                                            fontSize: 13,
                                                          ),
                                                        ),
                                                      ),
                                                      TableWidget(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                vertical: 4.0,
                                                                horizontal:
                                                                    12.0),
                                                        width: 150,
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        data: Text(
                                                          lead.toUserName,
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style:
                                                              const TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black, 
                                                                  fontSize: 13),
                                                        ),
                                                      ),
                                                      TableWidget(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                vertical: 4.0,
                                                                horizontal:
                                                                    12.0),
                                                        width: 150,
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        data: Text(
                                                          lead.nextFollowUpDate
                                                              .toDayMonthYearFormat(),
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style:
                                                              const TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black, 
                                                                  fontSize: 13),
                                                        ),
                                                      ),
                                                      TableWidget(
                                                        width: 110,
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                vertical: 4.0,
                                                                horizontal:
                                                                    12.0),
                                                        data: Text(
                                                          _formatDateSafely(
                                                              lead.entryDate),
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          maxLines: 1,
                                                          style:
                                                              const TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black, 
                                                            fontSize: 12,
                                                          ),
                                                        ),
                                                      ),
                                                      if (settingsProvider
                                                              .sunexpertHideLead !=
                                                          1)
                                                      TableWidget(
                                                        width: 110,
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                vertical: 4.0,
                                                                horizontal:
                                                                    12.0),
                                                        data: Text(
                                                          lead.leadDuration,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          maxLines: 1,
                                                          style:
                                                              const TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black, 
                                                            fontSize: 12,
                                                          ),
                                                        ),
                                                      ),
                                                      if (settingsProvider
                                                              .sunexpertHideLead !=
                                                          1)
                                                      TableWidget(
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                vertical: 4.0,
                                                                horizontal:
                                                                    12.0),
                                                        width: 120,
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        data: Text(
                                                          lead.branchName,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          maxLines: 1,
                                                          style:
                                                              const TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black, 
                                                            fontSize: 13,
                                                          ),
                                                        ),
                                                      ),
                                                      if (settingsProvider
                                                              .sunexpertHideLead !=
                                                          1)
                                                      TableWidget(
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                vertical: 4.0,
                                                                horizontal:
                                                                    12.0),
                                                        width: 120,
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        data: Tooltip(
                                                          message: lead.referenceName,
                                                          child: Text(
                                                            lead.referenceName,
                                                            overflow: TextOverflow
                                                                .ellipsis,
                                                            maxLines: 1,
                                                            style:
                                                                const TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black, 
                                                              fontSize: 13,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      if (settingsProvider
                                                              .sunexpertHideLead !=
                                                          1)
                                                      TableWidget(
                                                        width: 150,
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                vertical: 4.0,
                                                                horizontal:
                                                                    12.0),
                                                        data: Text(
                                                          lead.enquirySourceName,
                                                          // '${dropDownProvider.getEnquirySourceNameById(lead.enquirySourceId, lead.enquirySourceName)}${lead.referenceName.isNotEmpty ? ' - ${lead.referenceName}' : ''}',
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style:
                                                              const TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black, 
                                                                  fontSize: 12),
                                                        ),
                                                      ),
                                                      if (settingsProvider
                                                              .ramcoLocationPermission ==
                                                          1)
                                                        TableWidget(
                                                          width: 150,
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.normal,
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  vertical: 4.0,
                                                                  horizontal:
                                                                      8.0),
                                                          // location is maplink
                                                          title: ((lead.location
                                                                          ?.toString() ??
                                                                      '')
                                                                  .trim()
                                                                  .isNotEmpty)
                                                              ? 'Yes'
                                                              : 'No',
                                                        ), // for ramco only
                                                      if (settingsProvider
                                                                  .menuIsViewMap[
                                                              142] ==
                                                          1)
                                                        TableWidget(
                                                          width: 150,
                                                          alignment: Alignment
                                                              .centerLeft,
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  vertical: 4.0,
                                                                  horizontal:
                                                                      12.0),
                                                          data: Text(
                                                            lead.locationName ??
                                                                '',
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style:
                                                                const TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black, 
                                                                    fontSize:
                                                                        12),
                                                          ),
                                                        ),
                                                      if (settingsProvider
                                                              .consumerContactNoMandatory ==
                                                          1)
                                                        TableWidget(
                                                          width: 150,
                                                          alignment: Alignment
                                                              .centerLeft,
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  vertical: 4.0,
                                                                  horizontal:
                                                                      12.0),
                                                          data: Text(
                                                            lead.contactNo,
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style:
                                                                const TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black, 
                                                                    fontSize:
                                                                        12),
                                                          ),
                                                        ),
                                                    ],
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
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildPaginationControls(context),
    );
  }

  void _onStatusClick(BuildContext context, SearchLeadModel lead) {
    final dropDownProvider =
        Provider.of<DropDownProvider>(context, listen: false);
    final settingsProvider =
        Provider.of<SettingsProvider>(context, listen: false);
    final leadsProvider = Provider.of<LeadsProvider>(context, listen: false);
    final audioProvider =
        Provider.of<AudioFileProvider>(context, listen: false);

    dropDownProvider.selectedStatusId = int.tryParse(lead.statusId.toString());
    leadsProvider.statusController.text = lead.statusName;

    dropDownProvider.selectedUserId = int.tryParse(lead.toUserId.toString());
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
    leadsProvider.messageController.text = lead.remark;

    dropDownProvider.filterStaffByBranchAndDepartment(
      branchId: lead.branchId,
      departmentId: int.tryParse(lead.departmentId.toString()) ?? 0,
    );

    audioProvider.clearAudios();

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

  void onClickTopButton(BuildContext context) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (contextx) => Consumer<LeadsProvider>(
        builder: (contextx, leadProvider, child) {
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
                        style: TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black, 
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
                            leadProvider.setDateFilter(title);
                            leadProvider.selectDateFilterOption(index);
                          },
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          label: Text(title),
                          backgroundColor:
                              leadProvider.selectedDateFilterIndex == index
                                  ? AppColors.primaryBlue
                                  : Colors.white,
                          labelStyle: TextStyle(fontFamily: 'PlusJakartaSans', 
                            color: leadProvider.selectedDateFilterIndex == index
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
                          TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black, fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            readOnly: true,
                            onTap: () => leadProvider.selectDate(context, true),
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              hintText: leadProvider.fromDate != null
                                  ? '${leadProvider.fromDate!.toLocal()}'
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
                                leadProvider.selectDate(context, false),
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              hintText: leadProvider.toDate != null
                                  ? '${leadProvider.toDate!.toLocal()}'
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

                          leadProvider.formatDate();

                          print(leadProvider.formattedFromDate);
                          print(leadProvider.formattedToDate);
                          String status =
                              leadProvider.selectedStatus.toString();
                          String fromDate = leadProvider.formattedFromDate;
                          String toDate = leadProvider.formattedToDate;
                          String enquiryFor =
                              leadProvider.selectedEnquiryFor.toString();
                          print(
                              'Selected Status: $status, Selected From Date: $fromDate,Selected To Date: $toDate,Selected Enquiry For : $enquiryFor');
                          leadProvider.setSearchCriteria(
                              searchController.text, fromDate, toDate);
                          leadProvider.getSearchLeads(context);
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
                          leadProvider.selectDateFilterOption(null);
                          String status =
                              leadProvider.selectedStatus.toString();
                          String fromDate = '';
                          String toDate = '';
                          String enquiryFor =
                              leadProvider.selectedEnquiryFor.toString();
                          print(
                              'Selected Status: $status, Selected From Date: $fromDate,Selected To Date: $toDate,Selected Enquiry For : $enquiryFor');
                          leadProvider.setSearchCriteria(
                              searchController.text, fromDate, toDate);
                          leadProvider.getSearchLeads(context);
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

// Simple text cell

// Score cell with colored background
  Widget _ScoreCell(String value, {required double width}) {
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            value,
            style: const TextStyle(fontFamily: 'PlusJakartaSans', 
              fontSize: 12,
              color: Colors.green,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

// Priority cell with color indicator
  Widget _PriorityCell(String value, Color color, {required double width}) {
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            value,
            style: TextStyle(fontFamily: 'PlusJakartaSans', 
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaginationControls(BuildContext context) {
    final leadProvider = Provider.of<LeadsProvider>(context);

    // Calculate the range for the current page
    int startItem = leadProvider.startLimit; // Now it starts from 1
    int endItem = (leadProvider.endLimit < leadProvider.totalCount)
        ? leadProvider.endLimit
        : leadProvider.totalCount; // Ensure it doesn't exceed total count

    return SizedBox(
      height: 50,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: leadProvider.startLimit > 1
                ? () {
                    leadProvider.fetchPreviousPage(context);
                  }
                : null,
          ),
          Text(
            'Showing $startItem / $endItem of ${leadProvider.totalCount}',
            style: const TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black, fontSize: 16),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward),
            onPressed: leadProvider.endLimit < leadProvider.totalCount
                ? () {
                    leadProvider.fetchNextPage(context);
                  }
                : null,
          ),
        ],
      ),
    );
  }

  // Filters (no date): User, Client, Project Type, Expense Type

  Widget _buildLeadIdFilter(LeadsProvider leadProvider) {
    return Container(
      width: 100,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: (leadIdController.text.isNotEmpty)
              ? AppColors.primaryBlue
              : Colors.grey[300]!,
        ),
      ),
      child: TextField(
        controller: leadIdController,
        textAlignVertical: TextAlignVertical.center,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        // onChanged: (v) => _onSearchChanged(searchController.text),
        onSubmitted: (v) {
          if (_debounce?.isActive ?? false) _debounce!.cancel();
          leadProvider.setSearchCriteria(searchController.text,
              leadProvider.fromDateS, leadProvider.toDateS,
              leadId: v);
          leadProvider.getSearchLeads(context);
        },
        decoration: const InputDecoration(
          hintText: 'Lead ID',
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(vertical: 8),
        ),
        style: const TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black, fontSize: 14),
      ),
    );
  }

  Widget _buildAssignedStaffFilter(
      LeadsProvider leadsProvider, DropDownProvider dropDownProvider) {
    bool isAdmin = userType == '1';
    if (!isAdmin) {
      return const SizedBox();
    }

    final staffOptions = [
      const LeadUserFilterOption(id: 0, name: 'All'),
      ...dropDownProvider.searchUserDetails.map(
        (user) => LeadUserFilterOption(
          id: user.userDetailsId,
          name: user.userDetailsName,
        ),
      ),
    ];

    final currentUserId = leadsProvider.selectedUser ?? 0;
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

    final bool isFilterActive =
        leadsProvider.selectedUser != null &&
        leadsProvider.selectedUser != 0;

    return SizedBox(
      width: 230,
      child: CustomAutocompleteSearch<LeadUserFilterOption>(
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
        borderColor:
            isFilterActive ? AppColors.primaryBlue : Colors.grey[300]!,
        focusedBorderColor: AppColors.primaryBlue,
        showOptionsOnTap: true,
        maxHeight: 300,
        customOptionsBuilder: (TextEditingValue textEditingValue) {
          final query = textEditingValue.text.toLowerCase().trim();
          if (query.isEmpty || query == 'all') {
            return staffOptions;
          }
          final matches = staffOptions.where(
              (item) => item.name.toLowerCase().contains(query));
          if (matches.isEmpty) {
            return staffOptions;
          }
          return matches;
        },
        onSelected: (LeadUserFilterOption selected) {
          _assignedStaffFilterController.text = selected.name;
          leadsProvider.setUserFilterStatus(selected.id);
          leadsProvider.setSearchCriteria(
            searchController.text,
            leadsProvider.formattedFromDate,
            leadsProvider.formattedToDate,
            leadId: leadIdController.text,
          );
          leadsProvider.getSearchLeads(context);
        },
        onChanged: (value) {
          final query = value.toLowerCase().trim();
          if (query.isEmpty) {
            if (leadsProvider.selectedUser != null &&
                leadsProvider.selectedUser != 0) {
              leadsProvider.setUserFilterStatus(0);
              leadsProvider.setSearchCriteria(
                searchController.text,
                leadsProvider.formattedFromDate,
                leadsProvider.formattedToDate,
                leadId: leadIdController.text,
              );
              leadsProvider.getSearchLeads(context);
            }
          }
        },
        onSubmitted: (value) {
          final query = value.toLowerCase().trim();
          if (query.isEmpty || query == 'all') {
            leadsProvider.setUserFilterStatus(0);
            leadsProvider.setSearchCriteria(
              searchController.text,
              leadsProvider.formattedFromDate,
              leadsProvider.formattedToDate,
              leadId: leadIdController.text,
            );
            leadsProvider.getSearchLeads(context);
          } else {
            final match = staffOptions.firstWhere(
              (item) => item.name.toLowerCase().trim() == query,
              orElse: () => const LeadUserFilterOption(id: -1, name: ''),
            );
            if (match.id != -1) {
              _assignedStaffFilterController.text = match.name;
              leadsProvider.setUserFilterStatus(match.id);
              leadsProvider.setSearchCriteria(
                searchController.text,
                leadsProvider.formattedFromDate,
                leadsProvider.formattedToDate,
                leadId: leadIdController.text,
              );
              leadsProvider.getSearchLeads(context);
            }
          }
        },
      ),
    );
  }

  Widget _buildEnquiryForFilter(
      LeadsProvider leadsProvider, DropDownProvider dropDownProvider) {
    final enquiryForOptions = [
      const LeadEnquiryForFilterOption(id: 0, name: 'All'),
      ...dropDownProvider.enquiryForList.map(
        (e) => LeadEnquiryForFilterOption(
          id: e.enquiryForId,
          name: e.enquiryForName,
        ),
      ),
    ];

    final currentEnquiryForId = leadsProvider.selectedEnquiryFor ?? 0;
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

    final bool isFilterActive =
        leadsProvider.selectedEnquiryFor != null &&
        leadsProvider.selectedEnquiryFor != 0;

    return SizedBox(
      width: 230,
      child: CustomAutocompleteSearch<LeadEnquiryForFilterOption>(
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
        borderColor:
            isFilterActive ? AppColors.primaryBlue : Colors.grey[300]!,
        focusedBorderColor: AppColors.primaryBlue,
        showOptionsOnTap: true,
        maxHeight: 300,
        customOptionsBuilder: (TextEditingValue textEditingValue) {
          final query = textEditingValue.text.toLowerCase().trim();
          if (query.isEmpty || query == 'all') {
            return enquiryForOptions;
          }
          final matches = enquiryForOptions.where(
              (item) => item.name.toLowerCase().contains(query));
          if (matches.isEmpty) {
            return enquiryForOptions;
          }
          return matches;
        },
        onSelected: (LeadEnquiryForFilterOption selected) {
          _enquiryForFilterController.text = selected.name;
          leadsProvider.setEnquiryForFilter(selected.id);
          leadsProvider.setSearchCriteria(
            searchController.text,
            leadsProvider.formattedFromDate,
            leadsProvider.formattedToDate,
            leadId: leadIdController.text,
          );
          leadsProvider.getSearchLeads(context);
        },
        onChanged: (value) {
          final query = value.toLowerCase().trim();
          if (query.isEmpty) {
            if (leadsProvider.selectedEnquiryFor != null &&
                leadsProvider.selectedEnquiryFor != 0) {
              leadsProvider.setEnquiryForFilter(0);
              leadsProvider.setSearchCriteria(
                searchController.text,
                leadsProvider.formattedFromDate,
                leadsProvider.formattedToDate,
                leadId: leadIdController.text,
              );
              leadsProvider.getSearchLeads(context);
            }
          }
        },
        onSubmitted: (value) {
          final query = value.toLowerCase().trim();
          if (query.isEmpty || query == 'all') {
            leadsProvider.setEnquiryForFilter(0);
            leadsProvider.setSearchCriteria(
              searchController.text,
              leadsProvider.formattedFromDate,
              leadsProvider.formattedToDate,
              leadId: leadIdController.text,
            );
            leadsProvider.getSearchLeads(context);
          } else {
            final match = enquiryForOptions.firstWhere(
              (item) => item.name.toLowerCase().trim() == query,
              orElse: () => const LeadEnquiryForFilterOption(id: -1, name: ''),
            );
            if (match.id != -1) {
              _enquiryForFilterController.text = match.name;
              leadsProvider.setEnquiryForFilter(match.id);
              leadsProvider.setSearchCriteria(
                searchController.text,
                leadsProvider.formattedFromDate,
                leadsProvider.formattedToDate,
                leadId: leadIdController.text,
              );
              leadsProvider.getSearchLeads(context);
            }
          }
        },
      ),
    );
  }

  Widget _buildEnquirySourceFilter(
      LeadsProvider leadsProvider, DropDownProvider dropDownProvider) {
    final enquirySourceOptions = [
      const LeadEnquirySourceFilterOption(id: 0, name: 'All'),
      ...dropDownProvider.enquiryData.map(
        (e) => LeadEnquirySourceFilterOption(
          id: e.enquirySourceId,
          name: e.enquirySourceName,
        ),
      ),
    ];

    final currentEnquirySourceId = leadsProvider.selectedEnquirySource ?? 0;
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
        leadsProvider.selectedEnquirySource != null &&
        leadsProvider.selectedEnquirySource != 0;

    return SizedBox(
      width: 230,
      child: CustomAutocompleteSearch<LeadEnquirySourceFilterOption>(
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
        borderColor:
            isFilterActive ? AppColors.primaryBlue : Colors.grey[300]!,
        focusedBorderColor: AppColors.primaryBlue,
        showOptionsOnTap: true,
        maxHeight: 300,
        customOptionsBuilder: (TextEditingValue textEditingValue) {
          final query = textEditingValue.text.toLowerCase().trim();
          if (query.isEmpty || query == 'all') {
            return enquirySourceOptions;
          }
          final matches = enquirySourceOptions.where(
              (item) => item.name.toLowerCase().contains(query));
          if (matches.isEmpty) {
            return enquirySourceOptions;
          }
          return matches;
        },
        onSelected: (LeadEnquirySourceFilterOption selected) {
          _enquirySourceFilterController.text = selected.name;
          leadsProvider.setEnquirySourceFilter(selected.id);
          leadsProvider.setSearchCriteria(
            searchController.text,
            leadsProvider.formattedFromDate,
            leadsProvider.formattedToDate,
            leadId: leadIdController.text,
          );
          leadsProvider.getSearchLeads(context);
        },
        onChanged: (value) {
          final query = value.toLowerCase().trim();
          if (query.isEmpty) {
            if (leadsProvider.selectedEnquirySource != null &&
                leadsProvider.selectedEnquirySource != 0) {
              leadsProvider.setEnquirySourceFilter(0);
              leadsProvider.setSearchCriteria(
                searchController.text,
                leadsProvider.formattedFromDate,
                leadsProvider.formattedToDate,
                leadId: leadIdController.text,
              );
              leadsProvider.getSearchLeads(context);
            }
          }
        },
        onSubmitted: (value) {
          final query = value.toLowerCase().trim();
          if (query.isEmpty || query == 'all') {
            leadsProvider.setEnquirySourceFilter(0);
            leadsProvider.setSearchCriteria(
              searchController.text,
              leadsProvider.formattedFromDate,
              leadsProvider.formattedToDate,
              leadId: leadIdController.text,
            );
            leadsProvider.getSearchLeads(context);
          } else {
            final match = enquirySourceOptions.firstWhere(
              (item) => item.name.toLowerCase().trim() == query,
              orElse: () => const LeadEnquirySourceFilterOption(id: -1, name: ''),
            );
            if (match.id != -1) {
              _enquirySourceFilterController.text = match.name;
              leadsProvider.setEnquirySourceFilter(match.id);
              leadsProvider.setSearchCriteria(
                searchController.text,
                leadsProvider.formattedFromDate,
                leadsProvider.formattedToDate,
                leadId: leadIdController.text,
              );
              leadsProvider.getSearchLeads(context);
            }
          }
        },
      ),
    );
  }

  Widget _buildPriorityFilter(LeadsProvider leadProvider) {
    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, child) {
        final List<DropdownMenuItem<int>> items = [
              const DropdownMenuItem<int>(
                value: 0,
                child: Text(
                  'All',
                  style: TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black, fontSize: 14),
                ),
              ),
            ] +
            settingsProvider.priorities
                .map((priority) => DropdownMenuItem<int>(
                      value: priority.priorityId,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 150),
                        child: Text(
                          priority.priorityName ?? '',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontFamily: 'PlusJakartaSans', 
                            fontSize: 14,
                            color: AppColors.parseColor(priority.colorCode),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ))
                .toList();

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: (leadProvider.selectedPriority != null &&
                      leadProvider.selectedPriority != 0)
                  ? AppColors.primaryBlue
                  : Colors.grey[300]!,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: leadProvider.selectedPriority ?? 0,
              hint: const Text('Priority: All',
                  style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 14, color: Colors.black87)),
              items: items,
              selectedItemBuilder: (BuildContext context) {
                return items.map<Widget>((DropdownMenuItem<int> item) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Priority: ',
                          style:
                              TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 14, color: Colors.black87)),
                      item.child,
                    ],
                  );
                }).toList();
              },
              onChanged: (int? newValue) {
                if (newValue != null) {
                  leadProvider.setPriorityFilter(newValue);
                }
                String fromDate = leadProvider.formattedFromDate;
                String toDate = leadProvider.formattedToDate;
                leadProvider.setSearchCriteria(
                    searchController.text, fromDate, toDate);
                leadProvider.getSearchLeads(context);
              },
              isDense: true,
              iconSize: 18,
            ),
          ),
        );
      },
    );
  }

  Widget _buildDepartmentFilter(
      LeadsProvider leadsProvider, SettingsProvider settingsProvider) {
    final departmentOptions = [
      const LeadDepartmentFilterOption(id: 0, name: 'All'),
      ...settingsProvider.departmentModel.map(
        (dept) => LeadDepartmentFilterOption(
          id: dept.departmentId,
          name: dept.departmentName,
        ),
      ),
    ];

    final currentDeptId = leadsProvider.selectedDepartment ?? 0;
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

    final bool isFilterActive = leadsProvider.selectedDepartment != null &&
        leadsProvider.selectedDepartment != 0;

    return SizedBox(
      width: 230,
      child: CustomAutocompleteSearch<LeadDepartmentFilterOption>(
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
        onSelected: (LeadDepartmentFilterOption selected) {
          _departmentFilterController.text = selected.name;
          leadsProvider.setDepartmentFilter(selected.id);
          leadsProvider.setSearchCriteria(
            searchController.text,
            leadsProvider.formattedFromDate,
            leadsProvider.formattedToDate,
            leadId: leadIdController.text,
          );
          leadsProvider.getSearchLeads(context);
        },
        onChanged: (value) {
          final query = value.toLowerCase().trim();
          if (query.isEmpty) {
            if (leadsProvider.selectedDepartment != null &&
                leadsProvider.selectedDepartment != 0) {
              leadsProvider.setDepartmentFilter(0);
              leadsProvider.setSearchCriteria(
                searchController.text,
                leadsProvider.formattedFromDate,
                leadsProvider.formattedToDate,
                leadId: leadIdController.text,
              );
              leadsProvider.getSearchLeads(context);
            }
          }
        },
        onSubmitted: (value) {
          final query = value.toLowerCase().trim();
          if (query.isEmpty || query == 'all') {
            leadsProvider.setDepartmentFilter(0);
            leadsProvider.setSearchCriteria(
              searchController.text,
              leadsProvider.formattedFromDate,
              leadsProvider.formattedToDate,
              leadId: leadIdController.text,
            );
            leadsProvider.getSearchLeads(context);
          } else {
            final match = departmentOptions.firstWhere(
              (item) => item.name.toLowerCase().trim() == query,
              orElse: () => const LeadDepartmentFilterOption(id: -1, name: ''),
            );
            if (match.id != -1) {
              _departmentFilterController.text = match.name;
              leadsProvider.setDepartmentFilter(match.id);
              leadsProvider.setSearchCriteria(
                searchController.text,
                leadsProvider.formattedFromDate,
                leadsProvider.formattedToDate,
                leadId: leadIdController.text,
              );
              leadsProvider.getSearchLeads(context);
            }
          }
        },
      ),
    );
  }

  Widget _buildBranchFilter(
      LeadsProvider leadsProvider, SettingsProvider settingsProvider) {
    final branchOptions = [
      const LeadBranchFilterOption(id: 0, name: 'All'),
      ...settingsProvider.branchModel
          .where((branch) => branch.branchId != null)
          .map(
            (branch) => LeadBranchFilterOption(
              id: branch.branchId!,
              name: branch.branchName ?? '',
            ),
          ),
    ];

    final currentBranchId = leadsProvider.selectedBranch ?? 0;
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

    final bool isFilterActive = leadsProvider.selectedBranch != null &&
        leadsProvider.selectedBranch != 0;

    return SizedBox(
      width: 230,
      child: CustomAutocompleteSearch<LeadBranchFilterOption>(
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
        onSelected: (LeadBranchFilterOption selected) {
          _branchFilterController.text = selected.name;
          leadsProvider.setBranchFilter(selected.id);
          leadsProvider.setSearchCriteria(
            searchController.text,
            leadsProvider.formattedFromDate,
            leadsProvider.formattedToDate,
            leadId: leadIdController.text,
          );
          leadsProvider.getSearchLeads(context);
        },
        onChanged: (value) {
          final query = value.toLowerCase().trim();
          if (query.isEmpty) {
            if (leadsProvider.selectedBranch != null &&
                leadsProvider.selectedBranch != 0) {
              leadsProvider.setBranchFilter(0);
              leadsProvider.setSearchCriteria(
                searchController.text,
                leadsProvider.formattedFromDate,
                leadsProvider.formattedToDate,
                leadId: leadIdController.text,
              );
              leadsProvider.getSearchLeads(context);
            }
          }
        },
        onSubmitted: (value) {
          final query = value.toLowerCase().trim();
          if (query.isEmpty || query == 'all') {
            leadsProvider.setBranchFilter(0);
            leadsProvider.setSearchCriteria(
              searchController.text,
              leadsProvider.formattedFromDate,
              leadsProvider.formattedToDate,
              leadId: leadIdController.text,
            );
            leadsProvider.getSearchLeads(context);
          } else {
            final match = branchOptions.firstWhere(
              (item) => item.name.toLowerCase().trim() == query,
              orElse: () => const LeadBranchFilterOption(id: -1, name: ''),
            );
            if (match.id != -1) {
              _branchFilterController.text = match.name;
              leadsProvider.setBranchFilter(match.id);
              leadsProvider.setSearchCriteria(
                searchController.text,
                leadsProvider.formattedFromDate,
                leadsProvider.formattedToDate,
                leadId: leadIdController.text,
              );
              leadsProvider.getSearchLeads(context);
            }
          }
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

  Color parseColor(String colorCode) {
    try {
      final hexValue = colorCode.replaceAll("Color(", "").replaceAll(")", "");
      return Color(
          int.parse(hexValue)); // Convert the hex string to a Color object
    } catch (e) {
      return const Color(0xff34c759); // Default green color
    }
  }

  String _formatDateSafely(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return ''; // Return an empty string if parsing fails
    }
  }

  void _handleLeadAction(String value, SearchLeadModel lead) async {
    final leadProvider = Provider.of<LeadsProvider>(context, listen: false);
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
      if (!mounted) return;

      final leadsProvider = Provider.of<LeadsProvider>(context, listen: false);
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
        if (!mounted) return;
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
    } else if (value == 'convert') {
      leadProvider.convertLead(context, lead.customerId.toString());
    } else if (value == 'quotation') {
      final customerDetailsProvider =
          Provider.of<CustomerDetailsProvider>(context, listen: false);
      final hasPending = await customerDetailsProvider
          .checkAndWarnPendingApprovalQuotation(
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
      sideProvider.name = 'Lead /';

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
      sideProvider.name = 'Lead /';

      context.push('/customerDetails/${lead.customerId}/false');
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

    // Refresh lead list
    if (mounted) {
      final leadsProvider = Provider.of<LeadsProvider>(context, listen: false);
      leadsProvider.getSearchLeads(context);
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

  Widget _buildStatusFilter(
      LeadsProvider leadsProvider, DropDownProvider dropDownProvider) {
    final statusOptions = [
      const LeadStatusFilterOption(id: 0, name: 'All'),
      ...dropDownProvider.leadStatuses
          .where((status) => status.statusId != null)
          .map(
            (status) => LeadStatusFilterOption(
              id: status.statusId!,
              name: status.statusName ?? '',
            ),
          ),
    ];

    final currentStatusId = leadsProvider.selectedStatus ?? 0;
    String currentStatusName = 'All';
    if (currentStatusId != 0) {
      for (final s in dropDownProvider.leadStatuses) {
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

    final bool isFilterActive =
        leadsProvider.selectedStatus != null &&
        leadsProvider.selectedStatus != 0;

    return SizedBox(
      width: 230,
      child: CustomAutocompleteSearch<LeadStatusFilterOption>(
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
        borderColor:
            isFilterActive ? AppColors.primaryBlue : Colors.grey[300]!,
        focusedBorderColor: AppColors.primaryBlue,
        showOptionsOnTap: true,
        maxHeight: 300,
        customOptionsBuilder: (TextEditingValue textEditingValue) {
          final query = textEditingValue.text.toLowerCase().trim();
          if (query.isEmpty || query == 'all') {
            return statusOptions;
          }
          final matches = statusOptions.where(
              (item) => item.name.toLowerCase().contains(query));
          if (matches.isEmpty) {
            return statusOptions;
          }
          return matches;
        },
        onSelected: (LeadStatusFilterOption selected) {
          _statusFilterController.text = selected.name;
          leadsProvider.setStatus(selected.id);
          leadsProvider.setSearchCriteria(
            searchController.text,
            leadsProvider.formattedFromDate,
            leadsProvider.formattedToDate,
            leadId: leadIdController.text,
          );
          leadsProvider.getSearchLeads(context);
        },
        onChanged: (value) {
          final query = value.toLowerCase().trim();
          if (query.isEmpty) {
            if (leadsProvider.selectedStatus != null &&
                leadsProvider.selectedStatus != 0) {
              leadsProvider.setStatus(0);
              leadsProvider.setSearchCriteria(
                searchController.text,
                leadsProvider.formattedFromDate,
                leadsProvider.formattedToDate,
                leadId: leadIdController.text,
              );
              leadsProvider.getSearchLeads(context);
            }
          }
        },
        onSubmitted: (value) {
          final query = value.toLowerCase().trim();
          if (query.isEmpty || query == 'all') {
            leadsProvider.setStatus(0);
            leadsProvider.setSearchCriteria(
              searchController.text,
              leadsProvider.formattedFromDate,
              leadsProvider.formattedToDate,
              leadId: leadIdController.text,
            );
            leadsProvider.getSearchLeads(context);
          } else {
            final match = statusOptions.firstWhere(
              (item) => item.name.toLowerCase().trim() == query,
              orElse: () => const LeadStatusFilterOption(id: -1, name: ''),
            );
            if (match.id != -1) {
              _statusFilterController.text = match.name;
              leadsProvider.setStatus(match.id);
              leadsProvider.setSearchCriteria(
                searchController.text,
                leadsProvider.formattedFromDate,
                leadsProvider.formattedToDate,
                leadId: leadIdController.text,
              );
              leadsProvider.getSearchLeads(context);
            }
          }
        },
      ),
    );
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
                      style: TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black, 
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
                itemBuilder: (ctx, idx) {
                  final status = widget.allStatuses[idx];
                  final id = status.statusId;
                  final name = status.statusName ?? '';
                  final isSelected = _tempSelected.contains(id);

                  return InkWell(
                    onTap: () => _toggle(id),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          Icon(
                            isSelected
                                ? Icons.check_box
                                : Icons.check_box_outline_blank,
                            color: isSelected
                                ? AppColors.primaryBlue
                                : Colors.grey,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              name,
                              style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                fontSize: 14,
                                color: isSelected
                                    ? Colors.black
                                    : Colors.grey[700],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const Divider(height: 1),
            // Actions
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel',
                        style: TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.black)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      widget.onApply(_tempSelected);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4)),
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(80, 40),
                    ),
                    child: const Text('Apply'),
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
