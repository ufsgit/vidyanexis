import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/constants/enums.dart';
import 'package:vidyanexis/controller/audio_file_provider.dart';
import 'package:vidyanexis/controller/drop_down_provider.dart';
import 'package:vidyanexis/controller/leads_provider.dart';
import 'package:vidyanexis/controller/models/search_leads_model.dart';
import 'package:vidyanexis/controller/settings_provider.dart';
import 'package:vidyanexis/controller/side_bar_provider.dart';
import 'package:vidyanexis/http/http_requests.dart';
import 'package:vidyanexis/http/http_urls.dart';
import 'package:vidyanexis/http/loader.dart';
import 'package:vidyanexis/controller/dashboard_provider.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_text_widget.dart';
import 'package:vidyanexis/presentation/widgets/home/table_cell.dart';
import 'package:vidyanexis/presentation/widgets/customer/add_follow_up_dialog.dart';
import 'package:vidyanexis/constants/app_styles.dart';
import 'package:vidyanexis/presentation/widgets/home/lead_widget.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_app_bar_mobile.dart';
import 'package:vidyanexis/presentation/widgets/home/lead_history_dialog.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vidyanexis/utils/extensions.dart';

class RenvoltLeadDataPage extends StatefulWidget {
  final String source;
  final String fromDate;
  final String toDate;
  final int user;
  final int statusId;

  const RenvoltLeadDataPage({
    super.key,
    required this.source,
    required this.fromDate,
    required this.toDate,
    required this.user,
    this.statusId = 0,
  });

  @override
  State<RenvoltLeadDataPage> createState() => _RenvoltLeadDataPageState();
}

class _RenvoltLeadDataPageState extends State<RenvoltLeadDataPage> {
  bool _isLoading = true;
  bool _isLoadingMore = false;
  int _currentPage = 1;
  final int _pageSize = 20;
  bool _hasMoreData = true;
  int _totalCount = 0;

  List<SearchLeadModel> _leads = [];
  List<SearchLeadModel> _filteredLeads = [];
  String? _errorMessage;
  final TextEditingController _searchController = TextEditingController();

  final _horizontalScrollController = ScrollController();
  late final ScrollController _fixedVerticalController;
  late final ScrollController _scrollableVerticalController;
  late final ScrollController _mobileScrollController;
  bool _isSyncing = false;
  int? _hoveredRowIndex;
  int? _expandedIndex;

  String userName = "Admin";
  String logo = "";
  PackageInfo? packageInfo;

  late String _fromDate;
  late String _toDate;
  late int _selectedUserId;

  @override
  void initState() {
    super.initState();
    _fromDate = widget.fromDate;
    _toDate = widget.toDate;
    _selectedUserId = widget.user;

    _fixedVerticalController = ScrollController();
    _scrollableVerticalController = ScrollController();
    _mobileScrollController = ScrollController();

    _mobileScrollController.addListener(_mobileScrollListener);

    _searchController.addListener(() {
      _onSearchChanged(_searchController.text);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final dropDownProvider =
          Provider.of<DropDownProvider>(context, listen: false);
      if (dropDownProvider.searchUserDetails.isEmpty) {
        dropDownProvider.getUserDetails(context);
      }
    });

    _fetchLeads();
  }

  int? _selectedDateOptionIndex;

  Future<void> _pickDateRange() async {
    final List<String> dateButtonTitles = [
      'Yesterday',
      'Today',
      'Tomorrow',
      'This Week',
      'This Month',
    ];

    DateTime? tempFrom =
        _fromDate.isNotEmpty ? DateTime.tryParse(_fromDate) : null;
    DateTime? tempTo = _toDate.isNotEmpty ? DateTime.tryParse(_toDate) : null;
    int? tempOptionIndex = _selectedDateOptionIndex;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            void applyPreset(String title, int index) {
              final now = DateTime.now();
              final today = DateTime(now.year, now.month, now.day);
              DateTime start;
              DateTime end;
              switch (title) {
                case 'Yesterday':
                  start = today.subtract(const Duration(days: 1));
                  end = start;
                  break;
                case 'Today':
                  start = today;
                  end = today;
                  break;
                case 'Tomorrow':
                  start = today.add(const Duration(days: 1));
                  end = start;
                  break;
                case 'This Week':
                  start = today.subtract(Duration(days: today.weekday - 1));
                  end = start.add(const Duration(days: 6));
                  break;
                case 'This Month':
                  start = DateTime(today.year, today.month, 1);
                  end = DateTime(today.year, today.month + 1, 0);
                  break;
                default:
                  start = today;
                  end = today;
              }
              setDialogState(() {
                tempOptionIndex = index;
                tempFrom = start;
                tempTo = end;
              });
            }

            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: const EdgeInsets.all(10),
              content: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: SizedBox(
                    width: 340,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Center(
                          child: Text(
                            'Choose Date',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: List<Widget>.generate(
                            dateButtonTitles.length,
                            (index) {
                              final title = dateButtonTitles[index];
                              final isSelected = tempOptionIndex == index;
                              return ActionChip(
                                onPressed: () => applyPreset(title, index),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                label: Text(title),
                                backgroundColor: isSelected
                                    ? const Color(0xFF0052FF)
                                    : Colors.white,
                                labelStyle: TextStyle(
                                  color:
                                      isSelected ? Colors.white : Colors.black,
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 15),
                        const Text(
                          'Pick a date',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 15),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                readOnly: true,
                                onTap: () async {
                                  final pickedDate = await showDatePicker(
                                    context: context,
                                    initialDate: tempFrom ?? DateTime.now(),
                                    firstDate: DateTime(2000),
                                    lastDate: DateTime(2101),
                                  );
                                  if (pickedDate != null) {
                                    setDialogState(() {
                                      tempOptionIndex = null;
                                      tempFrom = pickedDate;
                                    });
                                  }
                                },
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  hintText: tempFrom != null
                                      ? DateFormat('yyyy-MM-dd')
                                          .format(tempFrom!)
                                      : 'From',
                                  suffixIcon: const Icon(Icons.calendar_month),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                readOnly: true,
                                onTap: () async {
                                  final pickedDate = await showDatePicker(
                                    context: context,
                                    initialDate: tempTo ?? DateTime.now(),
                                    firstDate: DateTime(2000),
                                    lastDate: DateTime(2101),
                                  );
                                  if (pickedDate != null) {
                                    setDialogState(() {
                                      tempOptionIndex = null;
                                      tempTo = pickedDate;
                                    });
                                  }
                                },
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  hintText: tempTo != null
                                      ? DateFormat('yyyy-MM-dd').format(tempTo!)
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
                              Navigator.pop(dialogContext);
                              setState(() {
                                _selectedDateOptionIndex = tempOptionIndex;
                                _fromDate = tempFrom != null
                                    ? DateFormat('yyyy-MM-dd').format(tempFrom!)
                                    : '';
                                _toDate = tempTo != null
                                    ? DateFormat('yyyy-MM-dd').format(tempTo!)
                                    : (tempFrom != null ? _fromDate : '');
                                _currentPage = 1;
                              });
                              _fetchLeads();
                            },
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              backgroundColor: AppColors.primaryBlue,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                            child: const Text('Apply'),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 40,
                          child: TextButton(
                            onPressed: () {
                              Navigator.pop(dialogContext);
                              _clearDateFilter();
                            },
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              backgroundColor: const Color(0xFFFCE8E6),
                              foregroundColor: const Color(0xFFD93025),
                              elevation: 0,
                            ),
                            child: const Text('Clear'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _clearDateFilter() {
    setState(() {
      _selectedDateOptionIndex = null;
      _fromDate = '';
      _toDate = '';
      _currentPage = 1;
    });
    _fetchLeads();
  }

  String _formatShortDate(String ymd) {
    final dt = DateTime.tryParse(ymd);
    if (dt == null) return ymd;
    return DateFormat('dd MMM').format(dt);
  }

  Widget _buildDateFilterButton({bool compact = false}) {
    final hasDate = _fromDate.isNotEmpty && _toDate.isNotEmpty;
    final label = hasDate
        ? '${_formatShortDate(_fromDate)} - ${_formatShortDate(_toDate)}'
        : 'All Dates';

    return InkWell(
      onTap: _pickDateRange,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 38,
        padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 12),
        decoration: BoxDecoration(
          color: hasDate ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: hasDate ? const Color(0xFF93C5FD) : const Color(0xFFCBD5E1),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 15,
              color:
                  hasDate ? AppColors.primaryBlue : const Color(0xFF64748B),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: hasDate
                    ? const Color(0xFF1D4ED8)
                    : const Color(0xFF334155),
              ),
            ),
            if (hasDate) ...[
              const SizedBox(width: 6),
              InkWell(
                onTap: _clearDateFilter,
                child: const Icon(
                  Icons.close_rounded,
                  size: 15,
                  color: Color(0xFF1D4ED8),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildUserFilterDropdown(DropDownProvider dropDownProvider,
      {double width = 185}) {
    final users = dropDownProvider.searchUserDetails;
    final validSelected = _selectedUserId == 0 ||
            users.any((u) => u.userDetailsId == _selectedUserId)
        ? _selectedUserId
        : 0;

    return Container(
      width: width,
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: validSelected != 0
            ? const Color(0xFFEFF6FF)
            : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: validSelected != 0
              ? const Color(0xFF93C5FD)
              : const Color(0xFFCBD5E1),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: validSelected,
          isExpanded: true,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: validSelected != 0
                ? const Color(0xFF1D4ED8)
                : const Color(0xFF64748B),
          ),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: validSelected != 0
                ? const Color(0xFF1D4ED8)
                : const Color(0xFF334155),
          ),
          items: [
            const DropdownMenuItem<int>(
              value: 0,
              child: Text('All Users', overflow: TextOverflow.ellipsis),
            ),
            ...users.map(
              (u) => DropdownMenuItem<int>(
                value: u.userDetailsId,
                child: Text(
                  u.userDetailsName,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
          onChanged: (val) {
            if (val == null || val == _selectedUserId) return;
            setState(() {
              _selectedUserId = val;
              _currentPage = 1;
            });
            _fetchLeads();
          },
        ),
      ),
    );
  }

  void _mobileScrollListener() {
    if (_mobileScrollController.hasClients) {
      if (_mobileScrollController.position.pixels >=
              _mobileScrollController.position.maxScrollExtent - 200 &&
          !_isLoadingMore &&
          _hasMoreData) {
        _fetchLeads(isPagination: true);
      }
    }
  }

  void _onSearchChanged(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredLeads = List.from(_leads);
        _expandedIndex = null;
      });
    } else {
      setState(() {
        _expandedIndex = null;
        _filteredLeads = _leads.where((lead) {
          final lowercaseQuery = query.toLowerCase();
          return lead.customerName.toLowerCase().contains(lowercaseQuery) ||
              lead.contactNumber.toLowerCase().contains(lowercaseQuery) ||
              lead.enquiryFor.toLowerCase().contains(lowercaseQuery) ||
              lead.branchName.toLowerCase().contains(lowercaseQuery) ||
              lead.statusName.toLowerCase().contains(lowercaseQuery) ||
              lead.toUserName.toLowerCase().contains(lowercaseQuery) ||
              lead.customerId.toString().contains(lowercaseQuery);
        }).toList();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _horizontalScrollController.dispose();
    _fixedVerticalController.dispose();
    _scrollableVerticalController.dispose();
    _mobileScrollController.dispose();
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

  String _formatDateSafely(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return '';
    }
  }

  Future<void> _selectRegistrationDate(
      BuildContext context, SearchLeadModel lead) async {
    DateTime initialDate =
        DateTime.tryParse(lead.registeredDate) ?? DateTime.now();

    // Safety check for initialDate range: it must be between 1900 and 2100.
    if (initialDate.year < 1900 || initialDate.year > 2100) {
      initialDate = DateTime.now();
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null && mounted) {
      final formattedDate = DateFormat('yyyy-MM-dd').format(picked);

      try {
        Loader.showLoader(context, message: "Saving Date...");

        final response = await HttpRequest.httpPostRequest(
          endPoint: HttpUrls.saveRegistrationDate,
          bodyData: {
            'Customer_Id': lead.customerId,
            'Registration_Date': formattedDate,
          },
        );

        if (mounted) {
          Loader.stopLoader(context);
        }

        if (response?.statusCode == 200) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Registration Date updated successfully')),
            );
            _fetchLeads();
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(
                      'Failed to update: ${response?.statusMessage ?? "Unknown error"}')),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          Loader.stopLoader(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }

  Future<void> _onStatusClick(
      BuildContext context, SearchLeadModel lead) async {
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

    await showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) => AddFollowupDialog(
        customerName: lead.customerName,
        statusId: lead.statusId.toString(),
        amount: lead.amount,
      ),
    );
    await _fetchLeads();
  }

  Future<void> _fetchLeads({bool isPagination = false}) async {
    final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
    if (!isPagination) {
      setState(() {
        _isLoading = true;
        // _currentPage = 1;
        _hasMoreData = true;
        _leads.clear();
        _filteredLeads.clear();
      });
    } else {
      if (_isLoadingMore) return;
      setState(() {
        _isLoadingMore = true;
      });
      _currentPage++;
    }

    int startLimit = ((_currentPage - 1) * _pageSize) + 1;
    int endLimit = _currentPage * _pageSize;

    try {
      final queryParams = {
        "lead_Name": "",
        "Is_Date": _fromDate.isNotEmpty ? "1" : "0",
        "Fromdate": _fromDate,
        "Todate": _toDate,
        "To_User_Id": _selectedUserId.toString(),
        "Status_Id": widget.statusId.toString(),
        "Page_Index1": startLimit.toString(),
        "Page_Index2": endLimit.toString(),
        "Enquiry_For_Id": "0",
        "Enquiry_Source_Id": "0",
        "Source": widget.source,
      };
      final queryString = queryParams.entries
          .map((e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
          .join('&');

      final response = await HttpRequest.httpGetRequest(
        endPoint: '${HttpUrls.searchLeadDashboardRenvolt}?$queryString',
      );

      if (response.statusCode == 200) {
        final data = response.data;
        List<SearchLeadModel> newLeads = [];

        if (data is Map) {
          final List<dynamic> leadsData = data['Data'] ?? [];
          newLeads = leadsData.map((e) => SearchLeadModel.fromJson(e)).toList();
          _totalCount =
              int.tryParse(data['Total_Count']?.toString() ?? '0') ?? 0;
        } else if (data is List) {
          final List<SearchLeadModel> allItems =
              data.map((e) => SearchLeadModel.fromJson(e)).toList();

          // Separate real leads (tp == 1) from metadata (tp == 2)
          newLeads = allItems.where((item) => item.tp == 1).toList();

          // Find total count from metadata record (tp == 2) or fallback to list size
          int tpCount = 0;
          for (var item in allItems) {
            if (item.tp == 2) {
              tpCount = item.customerId;
              break;
            }
          }

          if (tpCount > 0) {
            _totalCount = tpCount;
          } else {
            // Fallback to DashboardProvider count matching this source
            final dashBoardProvider =
                Provider.of<DashboardProvider>(context, listen: false);
            String normalizedSource = widget.source
                .toLowerCase()
                .replaceAll('_', '')
                .replaceAll('s', '');

            int providerCount = 0;
            dashBoardProvider.leadCountMap.forEach((key, value) {
              String normalizedKey =
                  key.toLowerCase().replaceAll('_', '').replaceAll('s', '');
              // Handle special case for transferred/transffered
              if (normalizedKey.contains('transf') &&
                  normalizedSource.contains('transf')) {
                providerCount = value;
              } else if (normalizedKey == normalizedSource) {
                providerCount = value;
              }
            });

            if (providerCount > 0) {
              _totalCount = providerCount;
            } else if (newLeads.isNotEmpty) {
              // Use the largest RowNo seen or customerId as a last resort
              int maxRow = 0;
              for (var l in newLeads) {
                if (l.rowNo > maxRow) maxRow = l.rowNo;
              }
              _totalCount = maxRow > 0 ? maxRow : newLeads.last.customerId;
            }
          }

          // Consistency check: totalCount shouldn't be less than what we just received
          if (newLeads.length > _totalCount) {
            _totalCount = newLeads.length;
          }
        }

        if (newLeads.isNotEmpty || _totalCount >= 0) {
          // Extra safety check for empty lead rows that might still be in newLeads
          newLeads
              .removeWhere((lead) => lead.customerName.isEmpty && lead.tp != 1);

          if (newLeads.isEmpty && _totalCount > 0) {
            // If we have total count but No leads in this page, maybe it's the end
            if (isPagination) _hasMoreData = false;
          } else if (newLeads.isEmpty && _totalCount == 0) {
            _hasMoreData = false;
          } else {
            if (!isPagination) {
              _leads = newLeads;
            } else {
              if (!AppStyles.isWebScreen(context)) {
                _leads.addAll(newLeads);
              } else {
                _leads = newLeads;
              }
            }

            // Update hasMoreData for mobile/lazy loading
            if (_leads.length >= _totalCount) {
              _hasMoreData = false;
            }
          }

          setState(() {
            _filteredLeads = List.from(_leads);
            if (_searchController.text.isNotEmpty) {
              _onSearchChanged(_searchController.text);
            }
            _isLoading = false;
            _isLoadingMore = false;
            _errorMessage = null;
          });
        } else {
          setState(() {
            _errorMessage = 'Invalid data format from server';
            _isLoading = false;
            _isLoadingMore = false;
          });
        }
      } else {
        setState(() {
          _errorMessage = 'Failed to load leads: ${response.statusCode}';
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  Future<void> _fetchNextPage() async {
    if (_currentPage * _pageSize >= _totalCount && _totalCount > 0) return;
    await _fetchLeads(isPagination: true);
  }

  Future<void> _fetchPreviousPage() async {
    if (_currentPage <= 1) return;
    setState(() {
      _currentPage = _currentPage - 2;
    });
    await _fetchLeads(isPagination: true);
  }

  Widget _buildPaginationControls() {
    int startItem = 0;
    int endItem = 0;

    if (_filteredLeads.isNotEmpty) {
      if (_filteredLeads.first.rowNo > 0) {
        startItem = _filteredLeads.first.rowNo;
        endItem = _filteredLeads.last.rowNo;
      } else {
        startItem = ((_currentPage - 1) * _pageSize) + 1;
        endItem = startItem + _filteredLeads.length - 1;
      }
    }

    final canPrev = (_currentPage > 1) && !_isLoadingMore;
    final canNext = (endItem < _totalCount) && !_isLoadingMore;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          InkWell(
            onTap: canPrev ? _fetchPreviousPage : null,
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: canPrev ? const Color(0xFFF8FAFC) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: canPrev
                      ? const Color(0xFFCBD5E1)
                      : Colors.grey.shade200,
                ),
              ),
              child: Icon(
                Icons.chevron_left_rounded,
                size: 18,
                color: canPrev
                    ? const Color(0xFF1E293B)
                    : const Color(0xFF94A3B8),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Text(
            'Showing $startItem - $endItem of $_totalCount',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF475569),
            ),
          ),
          const SizedBox(width: 14),
          InkWell(
            onTap: canNext ? _fetchNextPage : null,
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: canNext ? const Color(0xFFF8FAFC) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: canNext
                      ? const Color(0xFFCBD5E1)
                      : Colors.grey.shade200,
                ),
              ),
              child: Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: canNext
                    ? const Color(0xFF1E293B)
                    : const Color(0xFF94A3B8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.source
        .replaceAll('_', ' ')
        .split(' ')
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() + w.substring(1) : w)
        .join(' ');

    final sideProvider = Provider.of<SidebarProvider>(context);
    final leadsProvider = Provider.of<LeadsProvider>(context, listen: false);
    final isMobile = !AppStyles.isWebScreen(context);
    final double tableHeaderHeight = 50.0;
    final double rowHeight = 35.0;

    return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: isMobile
            ? CustomAppBar(
                title: title,
                showFilterIcon: false,
                onSearchTap: () {
                  sideProvider.startSearch();
                },
                onClearTap: () {
                  sideProvider.stopSearch();
                  _searchController.clear();
                },
                onSearch: (_) {},
                searchController: _searchController,
                leadingWidget: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  color: const Color(0xFF152D70),
                  onPressed: () {
                    if (sideProvider.reportPage != null) {
                      sideProvider.setReportPage(null);
                    } else {
                      context.pop();
                    }
                  },
                ),
              )
            : null,
        body: Column(
          children: [
            if (!isMobile)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withValues(alpha: 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => context.pop(),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          size: 18,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 19,
                        color: const Color(0xFF0F172A),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: const Color(0xFFBFDBFE), width: 1),
                      ),
                      child: Text(
                        '$_totalCount',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          color: const Color(0xFF1D4ED8),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Spacer(),
                    _buildDateFilterButton(),
                    const SizedBox(width: 10),
                    Consumer<DropDownProvider>(
                      builder: (context, dropDownProvider, _) =>
                          _buildUserFilterDropdown(dropDownProvider),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 240,
                      height: 38,
                      child: TextField(
                        controller: _searchController,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF1E293B),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search customer, phone...',
                          hintStyle: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            color: const Color(0xFF94A3B8),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          prefixIcon: const Icon(Icons.search_rounded,
                              size: 18, color: Color(0xFF64748B)),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close_rounded,
                                      size: 16, color: Color(0xFF64748B)),
                                  onPressed: () {
                                    _searchController.clear();
                                  },
                                )
                              : null,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide:
                                const BorderSide(color: Color(0xFFCBD5E1)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                                color: AppColors.primaryBlue, width: 1.5),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    InkWell(
                      onTap: () => _fetchLeads(),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        height: 38,
                        width: 38,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: const Icon(
                          Icons.refresh_rounded,
                          size: 18,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (isMobile)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildDateFilterButton(compact: true),
                          const SizedBox(width: 8),
                          Consumer<DropDownProvider>(
                            builder: (context, dropDownProvider, _) =>
                                _buildUserFilterDropdown(dropDownProvider,
                                    width: 165),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        CustomText(
                          'Total Leads: $_totalCount',
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textGrey3,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage != null
                      ? Center(child: Text(_errorMessage!))
                      : _filteredLeads.isEmpty
                          ? const Center(child: Text("No leads found"))
                          : isMobile
                              ? RefreshIndicator(
                                  onRefresh: () => _fetchLeads(),
                                  child: ListView.builder(
                                    controller: _mobileScrollController,
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    itemCount: _filteredLeads.length +
                                        (_isLoadingMore ? 1 : 0),
                                    itemBuilder: (context, index) {
                                      if (index == _filteredLeads.length) {
                                        return const Padding(
                                          padding: EdgeInsets.all(16),
                                          child: Center(
                                            child: CircularProgressIndicator(),
                                          ),
                                        );
                                      }
                                      final lead = _filteredLeads[index];
                                      return Column(
                                        children: [
                                          Divider(
                                            height: 2,
                                            color: AppColors.grey,
                                          ),
                                          LeadCard(
                                            isLead: true,
                                            lead: lead,
                                            isExpanded: _expandedIndex == index,
                                            onTap: () {
                                              setState(() {
                                                if (_expandedIndex == index) {
                                                  _expandedIndex = null;
                                                } else {
                                                  _expandedIndex = index;
                                                }
                                              });
                                            },
                                            onSaved: () {
                                              _fetchLeads();
                                            },
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                )
                              : _buildModernWebTable(context, leadsProvider, sideProvider),
            ),
            if (!isMobile) ...[
              const SizedBox(height: 10),
              _buildPaginationControls(),
              const SizedBox(height: 10),
            ],
          ],
        ));
  }

  Widget _buildHeaderCell(String label,
      {double? width, int? flex, Alignment alignment = Alignment.centerLeft}) {
    final child = Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      alignment: alignment,
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF475569),
          letterSpacing: 0.2,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
    return flex != null ? Expanded(flex: flex, child: child) : child;
  }

  Widget _buildBodyCell(Widget content,
      {double? width, int? flex, Alignment alignment = Alignment.centerLeft}) {
    final child = Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      alignment: alignment,
      child: content,
    );
    return flex != null ? Expanded(flex: flex, child: child) : child;
  }

  Widget _buildModernWebTable(
    BuildContext context,
    LeadsProvider leadsProvider,
    SidebarProvider sideProvider,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Modern Slate Header
            Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                border: Border(
                  bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
                ),
              ),
              child: Row(
                children: [
                  _buildHeaderCell('SL', width: 70, alignment: Alignment.center),
                  _buildHeaderCell('ID', width: 85, alignment: Alignment.center),
                  _buildHeaderCell('Name', flex: 3),
                  _buildHeaderCell('Contact', flex: 2),
                  _buildHeaderCell('Address', flex: 3),
                  _buildHeaderCell('Status', flex: 2),
                ],
              ),
            ),
            // Table Rows
            Expanded(
              child: Scrollbar(
                controller: _scrollableVerticalController,
                thumbVisibility: true,
                child: ListView.separated(
                  controller: _scrollableVerticalController,
                  itemCount: _filteredLeads.length,
                  separatorBuilder: (_, __) => const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFF1F5F9),
                  ),
                  itemBuilder: (context, index) {
                    final lead = _filteredLeads[index];
                    final isHovered = _hoveredRowIndex == index;
                    final statusColor = AppColors.parseColor(lead.colorCode);
                    final displayName = lead.customerName.isNotEmpty
                        ? '${lead.customerName[0].toUpperCase()}${lead.customerName.substring(1)}'
                        : '-';

                    return MouseRegion(
                      onEnter: (_) => setState(() => _hoveredRowIndex = index),
                      onExit: (_) => setState(() => _hoveredRowIndex = null),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        color: isHovered ? const Color(0xFFF8FAFC) : Colors.white,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            _buildBodyCell(
                              Text(
                                lead.rowNo > 0 ? '${lead.rowNo}' : '${index + 1}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                              width: 70,
                              alignment: Alignment.center,
                            ),
                            _buildBodyCell(
                              Text(
                                lead.customerId.toString(),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF334155),
                                ),
                              ),
                              width: 85,
                              alignment: Alignment.center,
                            ),
                            _buildBodyCell(
                              Tooltip(
                                message: lead.customerName,
                                child: InkWell(
                                  onTap: () {
                                    sideProvider.name = 'Lead /';
                                    context.push('/customerDetails/${lead.customerId}/false');
                                  },
                                  borderRadius: BorderRadius.circular(6),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEFF6FF),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      displayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF1D4ED8),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              flex: 3,
                            ),
                            _buildBodyCell(
                              Text(
                                lead.contactNumber.isNotEmpty
                                    ? lead.contactNumber
                                    : '-',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF334155),
                                ),
                              ),
                              flex: 2,
                            ),
                            _buildBodyCell(
                              Tooltip(
                                message: lead.address,
                                child: Text(
                                  lead.address.isNotEmpty ? lead.address : '-',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    color: const Color(0xFF475569),
                                  ),
                                ),
                              ),
                              flex: 3,
                            ),
                            _buildBodyCell(
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: statusColor.withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Text(
                                  lead.statusName.isNotEmpty
                                      ? lead.statusName
                                      : '-',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: statusColor,
                                  ),
                                ),
                              ),
                              flex: 2,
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
    );
  }
}
