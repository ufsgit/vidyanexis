import 'dart:convert';
import 'package:vidyanexis/core/bloc/base_cubit.dart';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vidyanexis/constants/app_styles.dart';
import 'package:vidyanexis/controller/models/search_leads_model.dart';
import 'package:vidyanexis/controller/models/customer_field_model.dart';
import 'package:vidyanexis/controller/models/mandatory_status_model.dart';
import 'package:vidyanexis/http/http_requests.dart';
import 'package:vidyanexis/http/http_urls.dart';
import 'package:vidyanexis/http/loader.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CustomerProvider extends BaseControllerCubit {
  List<SearchLeadModel> _customerData = [];
  bool _isFilter = false;
  bool _isLoading = false;
  List<int> _selectedStatusIds = [0];
  int? _selectedStatus = 0;
  DateTime? _fromDate;
  DateTime? _toDate;
  String _formattedFromDate = '';
  String _formattedToDate = '';
  int? _selectedDateFilterIndex;

  DateTime? _amcFromDate;
  DateTime? _amcToDate;
  String _formattedAmcFromDate = '';
  String _formattedAmcToDate = '';
  int? _selectedAmcDateFilterIndex;

  DateTime? _wcFromDate;
  DateTime? _wcToDate;
  String _formattedWcFromDate = '';
  String _formattedWcToDate = '';
  int? _selectedWcDateFilterIndex;

  int? _selectedUser;
  int? _selectedEnquiryFor;
  int? _selectedEnquirySource;
  int? _selectedBranch;
  int? _selectedDepartment;
  List<int> _selectedUserIds = [0];
  List<int> _selectedEnquiryForIds = [0];
  List<int> _selectedEnquirySourceIds = [0];
  List<int> _selectedBranchIds = [0];
  List<int> _selectedDepartmentIds = [0];
  int _customerId = 0;
  int _startLimit = 1;
  int _endLimit = 20;
  final int _limit = 20;
  int _totalCount = 0;
  bool isLoadingMore = false;
  bool hasMoreData = true;
  int currentPage = 1;
  List<MandatoryStatusModel> _statusData = [];
  List<MandatoryStatusModel> get statusData => _statusData;

  int? get selectedUser => _selectedUser;
  int? get selectedEnquiryFor => _selectedEnquiryFor;
  int? get selectedEnquirySource => _selectedEnquirySource;
  int? get selectedBranch => _selectedBranch;
  int? get selectedDepartment => _selectedDepartment;
  List<int> get selectedUserIds => _selectedUserIds;
  List<int> get selectedEnquiryForIds => _selectedEnquiryForIds;
  List<int> get selectedEnquirySourceIds => _selectedEnquirySourceIds;
  List<int> get selectedBranchIds => _selectedBranchIds;
  List<int> get selectedDepartmentIds => _selectedDepartmentIds;

  int get startLimit => _startLimit;
  int get endLimit => _endLimit;
  int get totalCount => _totalCount;
  int get customerId => _customerId;
  String get formattedFromDate => _formattedFromDate;
  bool get isLoading => _isLoading;

  String get formattedToDate => _formattedToDate;
  DateTime? get fromDate => _fromDate;
  DateTime? get toDate => _toDate;
  int? get selectedDateFilterIndex => _selectedDateFilterIndex;

  DateTime? get amcFromDate => _amcFromDate;
  DateTime? get amcToDate => _amcToDate;
  String get formattedAmcFromDate => _formattedAmcFromDate;
  String get formattedAmcToDate => _formattedAmcToDate;
  int? get selectedAmcDateFilterIndex => _selectedAmcDateFilterIndex;

  DateTime? get wcFromDate => _wcFromDate;
  DateTime? get wcToDate => _wcToDate;
  String get formattedWcFromDate => _formattedWcFromDate;
  String get formattedWcToDate => _formattedWcToDate;
  int? get selectedWcDateFilterIndex => _selectedWcDateFilterIndex;

  List<int> get selectedStatusIds => _selectedStatusIds;
  int? get selectedStatus => _selectedStatus;
  bool get isFilter => _isFilter;
  List<SearchLeadModel> get customerData => _customerData;

  List<CustomerField> _customerFields = [];
  List<CustomerField> get customerFields => _customerFields;

  Future<void>? _customerFieldsFuture;

  Future<void> getCustomerFieldsApi({bool forceRefresh = false}) async {
    if (!forceRefresh && _customerFields.isNotEmpty) return;
    if (!forceRefresh && _customerFieldsFuture != null) {
      return _customerFieldsFuture;
    }
    _customerFieldsFuture = _performGetCustomerFieldsApi();
    try {
      await _customerFieldsFuture;
    } finally {
      _customerFieldsFuture = null;
    }
  }

  Future<void> _performGetCustomerFieldsApi() async {
    try {
      final response = await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.getCustomerFields);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null && data is List) {
          _customerFields =
              data.map((e) => CustomerField.fromJson(e)).toList();
        } else if (data != null &&
            data['data'] != null &&
            data['data'] is List) {
          _customerFields = (data['data'] as List)
              .map((e) => CustomerField.fromJson(e))
              .toList();
        } else {
          _customerFields = [];
        }
      } else {
        _customerFields = [];
      }
    } catch (e) {
      print('Exception occurred in getCustomerFieldsApi: $e');
      _customerFields = [];
    }
    notifyListeners();
  }

  String getCustomerFieldName(int fieldId, String defaultName) {
    if (_customerFields.isEmpty) return defaultName;
    try {
      final field = _customerFields.firstWhere(
        (e) => e.customerFieldsId == fieldId,
      );
      return (field.customerFieldsName != null &&
              field.customerFieldsName!.isNotEmpty)
          ? field.customerFieldsName!
          : defaultName;
    } catch (_) {
      return defaultName;
    }
  }

  bool isCustomerFieldVisible(int fieldId) {
    if (_customerFields.isEmpty) return true;
    try {
      final field = _customerFields.firstWhere(
        (e) => e.customerFieldsId == fieldId,
      );
      return field.isVisibility == 1;
    } catch (_) {
      return true;
    }
  }

  double getCustomerFieldSort(int fieldId, double defaultSort) {
    if (_customerFields.isEmpty) return defaultSort;
    try {
      final field = _customerFields.firstWhere(
        (e) => e.customerFieldsId == fieldId,
      );
      return (field.sort ?? defaultSort).toDouble();
    } catch (_) {
      return defaultSort;
    }
  }

  String _search = '';
  String _fromDateS = '';
  String _toDateS = '';
  String _amcFromDateS = '';
  String _amcToDateS = '';
  String _wcFromDateS = '';
  String _wcToDateS = '';
  String _status = '';

  String get search => _search;
  String get fromDateS => _fromDateS;
  String get toDateS => _toDateS;
  String get amcFromDateS => _amcFromDateS;
  String get amcToDateS => _amcToDateS;
  String get wcFromDateS => _wcFromDateS;
  String get wcToDateS => _wcToDateS;
  String get status => _status;

  String _entryType = 'myown';
  String get entryType => _entryType;
  void setEntryType(String value, {bool notify = true}) {
    _entryType = value;
    _startLimit = 1;
    _endLimit = 20;
    currentPage = 1;
    hasMoreData = true;
    if (scrollController.hasClients) {
      scrollController.jumpTo(0);
    }
    if (notify) notifyListeners();
  }

  int? expandedIndex;

  int _selectedSortOption =
      0; // 0: Default, 1: ID, 2: Creation Date, 3: Followup Date
  int get selectedSortOption => _selectedSortOption;

  String _sortOrder = 'DESC'; // ASC or DESC
  String get sortOrder => _sortOrder;

  int _currentSortOptionIndex = 0;
  int get currentSortOptionIndex => _currentSortOptionIndex;

  void setSortOption(int option, BuildContext context, {bool fetchData = true}) {
    _currentSortOptionIndex = option;
    switch (option) {
      case 0:
        _selectedSortOption = 0;
        _sortOrder = 'DESC';
        break;
      case 1:
        _selectedSortOption = 1;
        _sortOrder = 'DESC';
        break;
      case 2:
        _selectedSortOption = 1;
        _sortOrder = 'ASC';
        break;
      case 3:
        _selectedSortOption = 2;
        _sortOrder = 'DESC';
        break;
      case 4:
        _selectedSortOption = 2;
        _sortOrder = 'ASC';
        break;
      case 5:
        _selectedSortOption = 3;
        _sortOrder = 'DESC';
        break;
      case 6:
        _selectedSortOption = 3;
        _sortOrder = 'ASC';
        break;
      case 7:
        _selectedSortOption = 4;
        _sortOrder = 'ASC';
        break;
      case 8:
        _selectedSortOption = 4;
        _sortOrder = 'DESC';
        break;
      case 9:
        _selectedSortOption = 2;
        _sortOrder = 'DESC';
        break;
      case 10:
        _selectedSortOption = 5;
        _sortOrder = 'ASC';
        break;
      case 11:
        _selectedSortOption = 5;
        _sortOrder = 'DESC';
        break;
      case 12:
        _selectedSortOption = 6;
        _sortOrder = 'ASC';
        break;
      case 13:
        _selectedSortOption = 6;
        _sortOrder = 'DESC';
        break;
    }
    currentPage = 1;
    _startLimit = 1;
    _endLimit = 20;
    if (fetchData) {
      _customerData.clear();
      notifyListeners();
      getSearchCustomers(context);
    }
  }

  void toggleSortOrder(BuildContext context) {
    _sortOrder = _sortOrder == 'ASC' ? 'DESC' : 'ASC';
    notifyListeners();
    getSearchCustomers(context);
  }

  ScrollController scrollController = ScrollController();

//api for dropdowns

//.......................................................................

//........................................................................
  void toggleExpansion(int index) {
    if (expandedIndex == index) {
      expandedIndex = null;
    } else {
      expandedIndex = index;
    }
    notifyListeners();
  }

  void scrollListener(BuildContext context) {
    if (scrollController.hasClients &&
        scrollController.position.pixels >=
            scrollController.position.maxScrollExtent - 200) {
      if (!isLoadingMore && hasMoreData) {
        loadMoreCustomers(context);
      }
    }
  }

  Future<void> loadMoreCustomers(BuildContext context) async {
    if (isLoadingMore || !hasMoreData || _endLimit >= _totalCount) {
      if (_endLimit >= _totalCount) {
        hasMoreData = false;
        notifyListeners();
      }
      return;
    }

    isLoadingMore = true;
    _status = _selectedStatusIds.join(',');
    notifyListeners();

    try {
      _startLimit += 20;
      _endLimit += 20;

      if (_status.isEmpty || _status == 'null') {
        _status = '0';
      }

      String isDate =
          (_fromDateS.isNotEmpty || _toDateS.isNotEmpty) ? "1" : "0";
      String isAmcDate =
          (_amcFromDateS.isNotEmpty || _amcToDateS.isNotEmpty) ? "1" : "0";
      String isWcDate =
          (_wcFromDateS.isNotEmpty || _wcToDateS.isNotEmpty) ? "1" : "0";

      String toUserId = _selectedUserIds.join(',');
      String enquiryForId = _selectedEnquiryForIds.join(',');
      String enquirySourceId = _selectedEnquirySourceIds.join(',');
      String branchIds = _selectedBranchIds.join(',');
      String departmentIds = _selectedDepartmentIds.join(',');

      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userIdPref = preferences.getString('userId') ?? "0";
      int loginUserId = int.parse(userIdPref);

      int apiSortOption = _selectedSortOption == 4 ? 0 : _selectedSortOption;

      final response = await HttpRequest.httpGetRequest(
          endPoint:
              '${HttpUrls.searchCustomer}?Customer_Name_=$_search&Is_Date_=$isDate&Fromdate_=$_fromDateS&Todate_=$_toDateS&Is_AMC_Date_=$isAmcDate&AMC_Fromdate_=$_amcFromDateS&AMC_Todate_=$_amcToDateS&Is_Work_Completion_Date_=$isWcDate&Work_Completion_Fromdate_=$_wcFromDateS&Work_Completion_Todate_=$_wcToDateS&To_User_Id_=$toUserId&Login_User_Id_=$loginUserId&Status_Id_=$_status&Page_Index1_=$_startLimit&Page_Index2_=$_endLimit&Enquiry_For_Id_=$enquiryForId&Enquiry_Source_Id_=$enquirySourceId&Branch_Id_=$branchIds&Department_Id_=$departmentIds&User_Details_Id_=$loginUserId&Lead_Id_=0&Order_By_=$apiSortOption&Order_Type_=$_sortOrder&Entry_Type_=$_entryType');

      if (response.statusCode == 200) {
        var data = response.data;
        if (data != null && data is List) {
          List<SearchLeadModel> allItems = data.map((item) {
            final jsonMap = item is Map<String, dynamic>
                ? item
                : (item is Map
                    ? Map<String, dynamic>.from(item)
                    : <String, dynamic>{});
            final customer = SearchLeadModel.fromJson(jsonMap);
            return customer;
          }).toList();

          // Extract real data and metadata
          List<SearchLeadModel> newItems =
              allItems.where((item) => item.tp == 1).toList();

          if (newItems.isEmpty) {
            hasMoreData = false;
          } else {
            _customerData.addAll(newItems);
            if (_customerFields.isEmpty || isCustomerFieldVisible(4)) {
              fetchAmcDatesForCustomers(newItems);
            }
            if (_customerFields.isEmpty || isCustomerFieldVisible(5)) {
              fetchWorkCompletionDatesForCustomers(newItems);
            }

            if (_selectedSortOption == 4) {
              if (_sortOrder == 'ASC') {
                _customerData.sort((a, b) => a.customerName
                    .toLowerCase()
                    .compareTo(b.customerName.toLowerCase()));
              } else {
                _customerData.sort((a, b) => b.customerName
                    .toLowerCase()
                    .compareTo(a.customerName.toLowerCase()));
              }
            } else if (_selectedSortOption == 2 && _sortOrder == 'DESC') {
              _customerData.sort((a, b) {
                final dateA = a.parsedCreationDate;
                final dateB = b.parsedCreationDate;
                if (dateA == null && dateB == null) return 0;
                if (dateA == null) return 1;
                if (dateB == null) return -1;
                return dateB.compareTo(dateA);
              });
            } else if (_selectedSortOption == 5) {
              _customerData.sort((a, b) {
                final dateA = a.parsedRegistrationDate;
                final dateB = b.parsedRegistrationDate;
                if (dateA == null && dateB == null) return 0;
                if (dateA == null) return 1;
                if (dateB == null) return -1;
                return _sortOrder == 'ASC'
                    ? dateA.compareTo(dateB)
                    : dateB.compareTo(dateA);
              });
            }

            // Find metadata safely
            int metadataIndex = allItems.indexWhere((item) => item.tp == 2);
            if (metadataIndex != -1) {
              _totalCount = allItems[metadataIndex].customerId;
            }

            if (_customerData.length >= _totalCount) {
              hasMoreData = false;
            }
          }
        }
      }
    } catch (e) {
      log('Error loading more customers: $e');
    } finally {
      isLoadingMore = false;
      notifyListeners();
    }
  }

  void setSearchCriteria(String search, String fromDate, String toDate,
      {String? amcFromDate,
      String? amcToDate,
      String? wcFromDate,
      String? wcToDate,
      bool clearData = true,
      bool notify = true}) {
    if (clearData) _customerData.clear();
    _search = search;
    _fromDateS = fromDate;
    _toDateS = toDate;
    if (amcFromDate != null) _amcFromDateS = amcFromDate;
    if (amcToDate != null) _amcToDateS = amcToDate;
    if (wcFromDate != null) _wcFromDateS = wcFromDate;
    if (wcToDate != null) _wcToDateS = wcToDate;
    _status = _selectedStatusIds.join(',');
    _startLimit = 1;
    _endLimit = 20;
    currentPage = 1;
    hasMoreData = true;
    if (notify) notifyListeners(); // Notify listeners so that UI can rebuild
  }

  void toggleFilter() {
    _isFilter = !_isFilter;
    selectDateFilterOption(null);
    selectAmcDateFilterOption(null);
    selectWcDateFilterOption(null);
    _selectedStatusIds = [0];
    _selectedStatus = 0;
    _selectedUser = null;
    _selectedEnquiryFor = null;
    _selectedEnquirySource = null;
    _selectedBranch = null;
    _selectedDepartment = null;
    _selectedUserIds = [0];
    _selectedEnquiryForIds = [0];
    _selectedEnquirySourceIds = [0];
    _selectedBranchIds = [0];
    _selectedDepartmentIds = [0];
    notifyListeners();
  }

  void setFilter(bool filter, {bool notify = true}) {
    _isFilter = filter;
    if (notify) notifyListeners(); // Notify listeners about the change
  }

  void clearAllFilters() {
    _selectedStatus = null;
    _selectedUser = null;
    _selectedEnquiryFor = null;
    _selectedEnquirySource = null;
    _selectedBranch = null;
    _selectedDepartment = null;
    _selectedStatusIds = [0];
    _selectedUserIds = [0];
    _selectedEnquiryForIds = [0];
    _selectedEnquirySourceIds = [0];
    _selectedBranchIds = [0];
    _selectedDepartmentIds = [0];
    _fromDate = null;
    _toDate = null;
    _formattedFromDate = '';
    _formattedToDate = '';
    _fromDateS = '';
    _toDateS = '';
    _selectedDateFilterIndex = null;
    _amcFromDate = null;
    _amcToDate = null;
    _formattedAmcFromDate = '';
    _formattedAmcToDate = '';
    _amcFromDateS = '';
    _amcToDateS = '';
    _selectedAmcDateFilterIndex = null;
    _wcFromDate = null;
    _wcToDate = null;
    _formattedWcFromDate = '';
    _formattedWcToDate = '';
    _wcFromDateS = '';
    _wcToDateS = '';
    _selectedWcDateFilterIndex = null;
    _search = '';
    _status = '0';
    _entryType = 'myown';
    _isFilter = false;
    notifyListeners();
  }

  void resetExpansion({bool notify = true}) {
    expandedIndex = null;
    if (notify) notifyListeners();
  }

  void toggleStatus(int value) {
    if (value == 0) {
      _selectedStatusIds = [0];
    } else {
      _selectedStatusIds.remove(0);
      if (_selectedStatusIds.contains(value)) {
        _selectedStatusIds.remove(value);
      } else {
        _selectedStatusIds.add(value);
      }
      if (_selectedStatusIds.isEmpty) {
        _selectedStatusIds = [0];
      }
    }
    _selectedStatus =
        _selectedStatusIds.isNotEmpty ? _selectedStatusIds.first : null;
    notifyListeners();
  }

  void setStatus(int? value) {
    _selectedStatus = value;
    _selectedStatusIds = [value ?? 0];
    _isFilter = true;
    notifyListeners();
  }

  void setUserFilterStatus(int? value) {
    _selectedUser = value;
    _selectedUserIds = [value ?? 0];
    _isFilter = true;
    notifyListeners();
  }

  void setEnquiryForFilter(int? value) {
    _selectedEnquiryFor = value;
    _selectedEnquiryForIds = [value ?? 0];
    _isFilter = true;
    notifyListeners();
  }

  void setEnquirySourceFilter(int? value) {
    _selectedEnquirySource = value;
    _selectedEnquirySourceIds = [value ?? 0];
    _isFilter = true;
    notifyListeners();
  }

  void setBranchFilter(int? value) {
    _selectedBranch = value;
    _selectedBranchIds = [value ?? 0];
    _isFilter = true;
    notifyListeners();
  }

  void setDepartmentFilter(int? value) {
    _selectedDepartment = value;
    _selectedDepartmentIds = [value ?? 0];
    _isFilter = true;
    notifyListeners();
  }

  void toggleBranchFilter(int value) {
    if (value == 0) {
      _selectedBranchIds = [0];
    } else {
      if (_selectedBranchIds.contains(value) &&
          _selectedBranchIds.length == 1) {
        _selectedBranchIds = [0];
      } else {
        _selectedBranchIds = [value];
      }
    }
    _selectedBranch =
        _selectedBranchIds.isNotEmpty ? _selectedBranchIds.first : null;
    notifyListeners();
  }

  void toggleDepartmentFilter(int value) {
    if (value == 0) {
      _selectedDepartmentIds = [0];
    } else {
      if (_selectedDepartmentIds.contains(value) &&
          _selectedDepartmentIds.length == 1) {
        _selectedDepartmentIds = [0];
      } else {
        _selectedDepartmentIds = [value];
      }
    }
    _selectedDepartment =
        _selectedDepartmentIds.isNotEmpty ? _selectedDepartmentIds.first : null;
    notifyListeners();
  }

  void setLimit() {
    _startLimit = 1;
    _endLimit = 20;
    notifyListeners(); // Notify listeners about the change
  }

  Future<void> fetchNextPage(BuildContext context) async {
    if (_endLimit < _totalCount) {
      if (AppStyles.isWebScreen(context)) {
        _startLimit += _limit;
        _endLimit += _limit;
        await getSearchCustomers(context, isSilent: true);
      } else {
        loadMoreCustomers(context);
      }
    }
    notifyListeners();
  }

  // Fetch previous page data
  Future<void> fetchPreviousPage(BuildContext context) async {
    if (_startLimit > 1) {
      _startLimit -= _limit;
      _endLimit -= _limit;
      await getSearchCustomers(context, isSilent: true);
    }
    notifyListeners();
  }

  void selectDateFilterOption(int? index) {
    if (index == null) {
      // If the index is null, we are clearing the filter
      _selectedDateFilterIndex = null; // Reset to the default "no filter" state
      _fromDate = null;
      _toDate = null;
      _formattedFromDate = '';
      _formattedToDate = '';
      _fromDateS = '';
      _toDateS = '';
    } else {
      _selectedDateFilterIndex = index; // Set the new selected filter index
      formatDate();
    }
    notifyListeners();
  }

  void setDateFilter(String title) {
    final now = DateTime.now();

    switch (title) {
      case 'Yesterday':
        _fromDate = now.subtract(const Duration(days: 1));
        _toDate = now.subtract(const Duration(days: 1));
        break;
      case 'Today':
        _fromDate = now;
        _toDate = now;
        break;
      case 'Tomorrow':
        _fromDate = now.add(const Duration(days: 1));
        _toDate = now.add(const Duration(days: 1));
        break;
      case 'This Week':
        _fromDate = now.subtract(Duration(days: now.weekday - 1));
        _toDate = now.add(Duration(days: 7 - now.weekday));
        break;
      case 'This Month':
        _fromDate = DateTime(now.year, now.month, 1);
        _toDate = DateTime(now.year, now.month + 1, 0);
        break;
      default:
        _fromDate = null;
        _toDate = null;
        break;
    }

    notifyListeners(); // Notify listeners to rebuild the UI
  }

  void setFromDate(DateTime date) {
    _fromDate = date;
    _selectedDateFilterIndex = -1;
    formatDate();
    notifyListeners();
  }

  void setToDate(DateTime date) {
    _toDate = date;
    _selectedDateFilterIndex = -1;
    formatDate();
    notifyListeners();
  }

  Future<void> selectDate(BuildContext context, bool isFromDate) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: isFromDate
          ? (_fromDate ?? DateTime.now())
          : (_toDate ?? DateTime.now()),
      firstDate: DateTime(2000), // Minimum date
      lastDate: DateTime(2101), // Maximum date
    );

    if (pickedDate != null) {
      if (isFromDate) {
        setFromDate(pickedDate); // Set the 'from' date in provider
      } else {
        setToDate(pickedDate); // Set the 'to' date in provider
      }
    }
    notifyListeners();
  }

  // --- AMC Date Filter Methods ---
  void selectAmcDateFilterOption(int? index) {
    if (index == null) {
      _selectedAmcDateFilterIndex = null;
      _amcFromDate = null;
      _amcToDate = null;
      _formattedAmcFromDate = '';
      _formattedAmcToDate = '';
      _amcFromDateS = '';
      _amcToDateS = '';
    } else {
      _selectedAmcDateFilterIndex = index;
      formatAmcDate();
    }
    notifyListeners();
  }

  void setAmcDateFilter(String title) {
    final now = DateTime.now();

    switch (title) {
      case 'Yesterday':
        _amcFromDate = now.subtract(const Duration(days: 1));
        _amcToDate = now.subtract(const Duration(days: 1));
        break;
      case 'Today':
        _amcFromDate = now;
        _amcToDate = now;
        break;
      case 'Tomorrow':
        _amcFromDate = now.add(const Duration(days: 1));
        _amcToDate = now.add(const Duration(days: 1));
        break;
      case 'This Week':
        _amcFromDate = now.subtract(Duration(days: now.weekday - 1));
        _amcToDate = now.add(Duration(days: 7 - now.weekday));
        break;
      case 'This Month':
        _amcFromDate = DateTime(now.year, now.month, 1);
        _amcToDate = DateTime(now.year, now.month + 1, 0);
        break;
      default:
        _amcFromDate = null;
        _amcToDate = null;
        break;
    }

    notifyListeners();
  }

  void setAmcFromDate(DateTime date) {
    _amcFromDate = date;
    _selectedAmcDateFilterIndex = -1;
    formatAmcDate();
    notifyListeners();
  }

  void setAmcToDate(DateTime date) {
    _amcToDate = date;
    _selectedAmcDateFilterIndex = -1;
    formatAmcDate();
    notifyListeners();
  }

  void formatAmcDate() {
    if (_amcFromDate != null) {
      _formattedAmcFromDate = DateFormat('yyyy-MM-dd').format(_amcFromDate!);
    } else {
      _formattedAmcFromDate = '';
    }

    if (_amcToDate != null) {
      _formattedAmcToDate = DateFormat('yyyy-MM-dd').format(_amcToDate!);
    } else {
      _formattedAmcToDate = '';
    }
    _amcFromDateS = _formattedAmcFromDate;
    _amcToDateS = _formattedAmcToDate;
  }

  Future<void> selectAmcDate(BuildContext context, bool isFromDate) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: isFromDate
          ? (_amcFromDate ?? DateTime.now())
          : (_amcToDate ?? DateTime.now()),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (pickedDate != null) {
      if (isFromDate) {
        setAmcFromDate(pickedDate);
      } else {
        setAmcToDate(pickedDate);
      }
    }
    notifyListeners();
  }

  // --- Work Completion Date Filter Methods ---
  void selectWcDateFilterOption(int? index) {
    if (index == null) {
      _selectedWcDateFilterIndex = null;
      _wcFromDate = null;
      _wcToDate = null;
      _formattedWcFromDate = '';
      _formattedWcToDate = '';
      _wcFromDateS = '';
      _wcToDateS = '';
    } else {
      _selectedWcDateFilterIndex = index;
      formatWcDate();
    }
    notifyListeners();
  }

  void setWcDateFilter(String title) {
    final now = DateTime.now();

    switch (title) {
      case 'Yesterday':
        _wcFromDate = now.subtract(const Duration(days: 1));
        _wcToDate = now.subtract(const Duration(days: 1));
        break;
      case 'Today':
        _wcFromDate = now;
        _wcToDate = now;
        break;
      case 'Tomorrow':
        _wcFromDate = now.add(const Duration(days: 1));
        _wcToDate = now.add(const Duration(days: 1));
        break;
      case 'This Week':
        _wcFromDate = now.subtract(Duration(days: now.weekday - 1));
        _wcToDate = now.add(Duration(days: 7 - now.weekday));
        break;
      case 'This Month':
        _wcFromDate = DateTime(now.year, now.month, 1);
        _wcToDate = DateTime(now.year, now.month + 1, 0);
        break;
      default:
        _wcFromDate = null;
        _wcToDate = null;
        break;
    }

    notifyListeners();
  }

  void setWcFromDate(DateTime date) {
    _wcFromDate = date;
    _selectedWcDateFilterIndex = -1;
    formatWcDate();
    notifyListeners();
  }

  void setWcToDate(DateTime date) {
    _wcToDate = date;
    _selectedWcDateFilterIndex = -1;
    formatWcDate();
    notifyListeners();
  }

  void formatWcDate() {
    if (_wcFromDate != null) {
      _formattedWcFromDate = DateFormat('yyyy-MM-dd').format(_wcFromDate!);
    } else {
      _formattedWcFromDate = '';
    }

    if (_wcToDate != null) {
      _formattedWcToDate = DateFormat('yyyy-MM-dd').format(_wcToDate!);
    } else {
      _formattedWcToDate = '';
    }
    _wcFromDateS = _formattedWcFromDate;
    _wcToDateS = _formattedWcToDate;
  }

  Future<void> selectWcDate(BuildContext context, bool isFromDate) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: isFromDate
          ? (_wcFromDate ?? DateTime.now())
          : (_wcToDate ?? DateTime.now()),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (pickedDate != null) {
      if (isFromDate) {
        setWcFromDate(pickedDate);
      } else {
        setWcToDate(pickedDate);
      }
    }
    notifyListeners();
  }

  int _searchCustomersRequestId = 0;
  Future<void>? _statusDataFuture;

  Future<void> getSearchCustomers(BuildContext context,
      {bool isSilent = false, bool showModalLoader = true}) async {
    final int requestId = ++_searchCustomersRequestId;
    final bool shouldShowModal = showModalLoader && !isSilent;
    try {
      if (!isSilent) {
        _isLoading = true;
        notifyListeners();
      }
      _status = _selectedStatusIds.join(',');

      // Fetch statuses if missing, don't block (deduplicated)
      if (_statusData.isEmpty && _statusDataFuture == null) {
        _statusDataFuture = HttpRequest.httpGetRequest(
                endPoint:
                    '${HttpUrls.searchStatus}?status_Name=&Page_Index=1&PageSize=1000&ViewIn_Id=2')
            .then((response) {
          if (response.statusCode == 200 && response.data is List) {
            _statusData = response.data
                .map((item) => MandatoryStatusModel.fromJson(item))
                .toList();
            notifyListeners();
          }
        }).catchError((e) => log("Error fetching statuses: $e")).whenComplete(() {
          _statusDataFuture = null;
        });
      }

      if (_status.isEmpty || _status == 'null') {
        _status = '0';
      }

      String isDate =
          (_fromDateS.isNotEmpty || _toDateS.isNotEmpty) ? "1" : "0";
      String isAmcDate =
          (_amcFromDateS.isNotEmpty || _amcToDateS.isNotEmpty) ? "1" : "0";
      String isWcDate =
          (_wcFromDateS.isNotEmpty || _wcToDateS.isNotEmpty) ? "1" : "0";

      String toUserId = _selectedUserIds.join(',');
      String enquiryForId = _selectedEnquiryForIds.join(',');
      String enquirySourceId = _selectedEnquirySourceIds.join(',');
      String branchIds = _selectedBranchIds.join(',');
      String departmentIds = _selectedDepartmentIds.join(',');

      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userIdPref = preferences.getString('userId') ?? "0";
      int loginUserId = int.parse(userIdPref);

      if (shouldShowModal) {
        Loader.showLoader(context);
      }

      int apiSortOption = _selectedSortOption == 4 ? 0 : _selectedSortOption;

      // Ensure customer field visibility is known before deciding on N+1 queries
      final fieldsFuture =
          _customerFields.isEmpty ? getCustomerFieldsApi() : null;

      final response = await HttpRequest.httpGetRequest(
          endPoint:
              '${HttpUrls.searchCustomer}?Customer_Name_=$_search&Phone_Number_=$_search&Consumer_Number_=$_search&Is_Date_=$isDate&Fromdate_=$_fromDateS&Todate_=$_toDateS&Is_AMC_Date_=$isAmcDate&AMC_Fromdate_=$_amcFromDateS&AMC_Todate_=$_amcToDateS&Is_Work_Completion_Date_=$isWcDate&Work_Completion_Fromdate_=$_wcFromDateS&Work_Completion_Todate_=$_wcToDateS&To_User_Id_=$toUserId&Login_User_Id_=$loginUserId&Status_Id_=$_status&Page_Index1_=$_startLimit&Page_Index2_=$_endLimit&Enquiry_For_Id_=$enquiryForId&Enquiry_Source_Id_=$enquirySourceId&Branch_Id_=$branchIds&Department_Id_=$departmentIds&User_Details_Id_=$loginUserId&Lead_Id_=0&Order_By_=$apiSortOption&Order_Type_=$_sortOrder&Entry_Type_=$_entryType');

      if (requestId != _searchCustomersRequestId) return;

      if (response.statusCode == 200) {
        var data = response.data;
        if (data != null && data is List) {
          List<SearchLeadModel> allItems = data.map((item) {
            final jsonMap = item is Map<String, dynamic>
                ? item
                : (item is Map
                    ? Map<String, dynamic>.from(item)
                    : <String, dynamic>{});
            final customer = SearchLeadModel.fromJson(jsonMap);
            return customer;
          }).toList();
          _customerData = allItems.where((item) => item.tp == 1).toList();

          if (_selectedSortOption == 4) {
            if (_sortOrder == 'ASC') {
              _customerData.sort((a, b) => a.customerName
                  .toLowerCase()
                  .compareTo(b.customerName.toLowerCase()));
            } else {
              _customerData.sort((a, b) => b.customerName
                  .toLowerCase()
                  .compareTo(a.customerName.toLowerCase()));
            }
          }

          int metadataIndex = allItems.indexWhere((item) => item.tp == 2);
          if (metadataIndex != -1) {
            _totalCount = allItems[metadataIndex].customerId;
          }

          hasMoreData = _customerData.length < _totalCount;

          if (fieldsFuture != null) {
            await fieldsFuture;
            if (requestId != _searchCustomersRequestId) return;
          }

          if (_customerFields.isEmpty || isCustomerFieldVisible(4)) {
            fetchAmcDatesForCustomers(_customerData, requestId: requestId);
          }
          if (_customerFields.isEmpty || isCustomerFieldVisible(5)) {
            fetchWorkCompletionDatesForCustomers(_customerData,
                requestId: requestId);
          }
        } else {
          log('API Error: Data is not a list or is null');
        }
      } else {
        log('API Error: Status code ${response.statusCode}');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      log('Exception in getSearchCustomers: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    } finally {
      if (requestId == _searchCustomersRequestId) {
        _isLoading = false;
        notifyListeners();
      }
      if (shouldShowModal) {
        Loader.stopLoader(context);
      }
    }
  }


  Future<Uint8List?> getSearchCustomersForExportExcel(
      BuildContext context) async {
    try {
      _status = _selectedStatusIds.join(',');
      if (_status.isEmpty || _status == 'null') {
        _status = '0';
      }

      final isDate = (_fromDateS.isNotEmpty || _toDateS.isNotEmpty) ? "1" : "0";
      final isAmcDate =
          (_amcFromDateS.isNotEmpty || _amcToDateS.isNotEmpty) ? "1" : "0";
      final isWcDate =
          (_wcFromDateS.isNotEmpty || _wcToDateS.isNotEmpty) ? "1" : "0";

      final toUserId = _selectedUserIds.join(',');
      final enquiryForId = _selectedEnquiryForIds.join(',');
      final enquirySourceId = _selectedEnquirySourceIds.join(',');
      final branchIds = _selectedBranchIds.join(',');
      final departmentIds = _selectedDepartmentIds.join(',');

      final preferences = await SharedPreferences.getInstance();
      final loginUserId = int.parse(preferences.getString('userId') ?? "0");

      final apiSortOption = _selectedSortOption == 4 ? 0 : _selectedSortOption;

      final response = await HttpRequest.httpGetRequest(
        endPoint: '${HttpUrls.exportCustomer}'
            '?Customer_Name_=$_search'
            '&Phone_Number_=$_search'
            '&Consumer_Number_=$_search'
            '&Is_Date_=$isDate'
            '&Fromdate_=$_fromDateS'
            '&Todate_=$_toDateS'
            '&Is_AMC_Date_=$isAmcDate'
            '&AMC_Fromdate_=$_amcFromDateS'
            '&AMC_Todate_=$_amcToDateS'
            '&Is_Work_Completion_Date_=$isWcDate'
            '&Work_Completion_Fromdate_=$_wcFromDateS'
            '&Work_Completion_Todate_=$_wcToDateS'
            '&To_User_Id_=$toUserId'
            '&Login_User_Id_=$loginUserId'
            '&Status_Id_=$_status'
            '&Enquiry_For_Id_=$enquiryForId'
            '&Enquiry_Source_Id_=$enquirySourceId'
            '&Branch_Id_=$branchIds'
            '&Department_Id_=$departmentIds'
            '&User_Details_Id_=$loginUserId'
            '&Lead_Id_=0'
            '&Order_By_=$apiSortOption'
            '&Order_Type_=$_sortOrder'
            '&Entry_Type_=$_entryType',
        returnBytes: true, // â† THIS IS THE KEY
      );

      if (response.statusCode == 200 && response.data != null) {
        if (response.data is Uint8List) {
          return response.data as Uint8List;
        }
        if (response.data is List<int>) {
          return Uint8List.fromList(response.data);
        }
        if (response.data is List) {
          return Uint8List.fromList(List<int>.from(response.data));
        }
      }

      return null;
    } catch (e) {
      log('Exception in getSearchCustomersForExportExcel: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred while exporting')),
        );
      }
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  //no context only for back in customer detail
  Future<void> getSearchCustomersNoContext() async {
    _startLimit = 1;
    _endLimit = 20;

    try {
      _isLoading = true;
      if (_status.isEmpty || _status == 'null') {
        _status = '0';
      }

      String isDate =
          (_fromDateS.isNotEmpty || _toDateS.isNotEmpty) ? "1" : "0";
      String isAmcDate =
          (_amcFromDateS.isNotEmpty || _amcToDateS.isNotEmpty) ? "1" : "0";
      String isWcDate =
          (_wcFromDateS.isNotEmpty || _wcToDateS.isNotEmpty) ? "1" : "0";

      String toUserId = _selectedUserIds.join(',');
      String enquiryForId = _selectedEnquiryForIds.join(',');
      String enquirySourceId = _selectedEnquirySourceIds.join(',');
      String branchIds = _selectedBranchIds.join(',');
      String departmentIds = _selectedDepartmentIds.join(',');

      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userIdPref = preferences.getString('userId') ?? "0";
      int loginUserId = int.parse(userIdPref);

      int apiSortOption = _selectedSortOption == 4 ? 0 : _selectedSortOption;

      final response = await HttpRequest.httpGetRequest(
          endPoint:
              '${HttpUrls.searchCustomer}?Customer_Name_=$_search&Phone_Number_=$_search&Consumer_Number_=$_search&Is_Date_=$isDate&Fromdate_=$_fromDateS&Todate_=$_toDateS&Is_AMC_Date_=$isAmcDate&AMC_Fromdate_=$_amcFromDateS&AMC_Todate_=$_amcToDateS&Is_Work_Completion_Date_=$isWcDate&Work_Completion_Fromdate_=$_wcFromDateS&Work_Completion_Todate_=$_wcToDateS&To_User_Id_=$toUserId&Login_User_Id_=$loginUserId&Status_Id_=$_status&Page_Index1_=$_startLimit&Page_Index2_=$_endLimit&Enquiry_For_Id_=$enquiryForId&Enquiry_Source_Id_=$enquirySourceId&Branch_Id_=$branchIds&Department_Id_=$departmentIds&User_Details_Id_=$loginUserId&Lead_Id_=0&Order_By_=$apiSortOption&Order_Type_=$_sortOrder&Entry_Type_=$_entryType');

      if (response.statusCode == 200) {
        var data = response.data;
        if (data != null && data is List) {
          List<SearchLeadModel> allItems = data.map((item) {
            final jsonMap = item is Map<String, dynamic>
                ? item
                : (item is Map
                    ? Map<String, dynamic>.from(item)
                    : <String, dynamic>{});
            final customer = SearchLeadModel.fromJson(jsonMap);
            return customer;
          }).toList();

          _customerData = allItems.where((item) => item.tp == 1).toList();

          int metadataIndex = allItems.indexWhere((item) => item.tp == 2);
          if (metadataIndex != -1) {
            _totalCount = allItems[metadataIndex].customerId;
          }

          hasMoreData = _customerData.length < _totalCount;
          if (_customerFields.isEmpty || isCustomerFieldVisible(4)) {
            fetchAmcDatesForCustomers(_customerData);
          }
        }
      }
    } catch (e) {
      log('Exception in getSearchCustomersNoContext: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void formatDate() {
    if (fromDate != null) {
      _formattedFromDate = DateFormat('yyyy-MM-dd').format(fromDate!);
    } else {
      _formattedFromDate = '';
    }

    if (toDate != null) {
      _formattedToDate = DateFormat('yyyy-MM-dd').format(toDate!);
    } else {
      _formattedToDate = '';
    }
    _fromDateS = _formattedFromDate;
    _toDateS = _formattedToDate;
  }

  void removeStatus() {
    _selectedStatusIds = [0];
    _selectedStatus = 0;
    _selectedUser = null;
    _selectedEnquiryFor = null;
    _selectedEnquirySource = null;
    _selectedBranch = null;
    _selectedDepartment = null;
    _selectedUserIds = [0];
    _selectedEnquiryForIds = [0];
    _selectedEnquirySourceIds = [0];
    _selectedBranchIds = [0];
    _selectedDepartmentIds = [0];
    notifyListeners();
  }

  void setCutomerId(int customerId) {
    _customerId = customerId;
    print(_customerId);
  }

  void removeCustomerFromList(String id) {
    _customerData
        .removeWhere((customer) => customer.customerId.toString() == id);
    notifyListeners();
  }

  final Map<int, String> _customerAmcDateCache = {};

  Future<void> fetchAmcDatesForCustomers(
      List<SearchLeadModel> customers, {int? requestId}) async {
    final uncachedCustomerIds = customers
        .where((c) =>
            (c.amcDate.isEmpty || c.amcDate == '-') &&
            c.customerId > 0 &&
            !_customerAmcDateCache.containsKey(c.customerId))
        .map((c) => c.customerId)
        .toSet()
        .toList();

    if (uncachedCustomerIds.isEmpty) {
      _applyCachedAmcDates();
      return;
    }

    const batchSize = 6;
    for (int i = 0; i < uncachedCustomerIds.length; i += batchSize) {
      if (requestId != null && requestId != _searchCustomersRequestId) {
        return;
      }
      final end = (i + batchSize < uncachedCustomerIds.length)
          ? i + batchSize
          : uncachedCustomerIds.length;
      final batch = uncachedCustomerIds.sublist(i, end);
      await Future.wait(batch.map((cid) async {
        try {
          final response = await HttpRequest.httpGetRequest(
            endPoint: '${HttpUrls.getAmc}?Customer_Id=$cid&AMC_Status_Id=0',
          );
          if (response.statusCode == 200 &&
              response.data != null &&
              response.data is List) {
            final list = response.data as List;
            if (list.isNotEmpty) {
              String latestToDate = '';
              DateTime? latestDt;
              for (var amcItem in list) {
                if (amcItem is Map) {
                  final toDateStr = (amcItem['To_Date'] ??
                              amcItem['to_date'] ??
                              amcItem['AMC_To_Date'] ??
                              amcItem['Date'])
                          ?.toString() ??
                      '';
                  if (toDateStr.isNotEmpty) {
                    final dt = DateTime.tryParse(toDateStr);
                    if (dt != null) {
                      if (latestDt == null || dt.isAfter(latestDt)) {
                        latestDt = dt;
                        latestToDate = toDateStr;
                      }
                    } else if (latestToDate.isEmpty) {
                      latestToDate = toDateStr;
                    }
                  }
                }
              }
              _customerAmcDateCache[cid] =
                  latestToDate.isNotEmpty ? latestToDate : '-';
            } else {
              _customerAmcDateCache[cid] = '-';
            }
          } else {
            _customerAmcDateCache[cid] = '-';
          }
        } catch (e) {
          _customerAmcDateCache[cid] = '-';
        }
      }));
    }

    _applyCachedAmcDates();
  }

  void _applyCachedAmcDates() {
    bool hasUpdates = false;
    for (int i = 0; i < _customerData.length; i++) {
      final cust = _customerData[i];
      if ((cust.amcDate.isEmpty || cust.amcDate == '-') &&
          _customerAmcDateCache.containsKey(cust.customerId)) {
        final cachedDate = _customerAmcDateCache[cust.customerId]!;
        if (cachedDate.isNotEmpty && cachedDate != '-') {
          _customerData[i] = cust.copyWith(amcDate: cachedDate);
          hasUpdates = true;
        }
      }
    }
    if (hasUpdates) {
      notifyListeners();
    }
  }

  final Map<int, String> _customerWcDateCache = {};

  Future<void> fetchWorkCompletionDatesForCustomers(
      List<SearchLeadModel> customers, {int? requestId}) async {
    final uncachedCustomerIds = customers
        .where((c) =>
            (c.workCompletionDate.isEmpty || c.workCompletionDate == '-') &&
            c.customerId > 0 &&
            !_customerWcDateCache.containsKey(c.customerId))
        .toList();

    if (uncachedCustomerIds.isEmpty) {
      _applyCachedWcDates();
      return;
    }

    const batchSize = 6;
    for (int i = 0; i < uncachedCustomerIds.length; i += batchSize) {
      if (requestId != null && requestId != _searchCustomersRequestId) {
        return;
      }
      final end = (i + batchSize < uncachedCustomerIds.length)
          ? i + batchSize
          : uncachedCustomerIds.length;
      final batch = uncachedCustomerIds.sublist(i, end);
      await Future.wait(batch.map((c) async {
        try {
          final response = await HttpRequest.httpGetRequest(
            endPoint:
                '${HttpUrls.getCustomFieldByEnquiryForId}?enquiry_for_id=${c.enquiryForId}&lead_id=${c.customerId}',
          );
          if (response.statusCode == 200 &&
              response.data != null &&
              response.data is List) {
            final list = response.data as List;
            String wcDate = '';
            for (var field in list) {
              if (field is Map) {
                final fieldName =
                    field['custom_field_name']?.toString().toLowerCase() ?? '';
                if (fieldName.contains('work completion date') ||
                    fieldName.contains('completion date')) {
                  wcDate = field['datavalue']?.toString() ?? '';
                  break;
                }
              }
            }
            _customerWcDateCache[c.customerId] = wcDate.isNotEmpty ? wcDate : '-';
          } else {
            _customerWcDateCache[c.customerId] = '-';
          }
        } catch (e) {
          _customerWcDateCache[c.customerId] = '-';
        }
      }));
    }

    _applyCachedWcDates();
  }

  void _applyCachedWcDates() {
    bool hasUpdates = false;
    for (int i = 0; i < _customerData.length; i++) {
      final cust = _customerData[i];
      if ((cust.workCompletionDate.isEmpty || cust.workCompletionDate == '-') &&
          _customerWcDateCache.containsKey(cust.customerId)) {
        final cachedDate = _customerWcDateCache[cust.customerId]!;
        if (cachedDate.isNotEmpty && cachedDate != '-') {
          _customerData[i] = cust.copyWith(workCompletionDate: cachedDate);
          hasUpdates = true;
        }
      }
    }
    if (hasUpdates) {
      notifyListeners();
    }
  }

  Future<void> deleteCustomer(BuildContext context, String custId) async {
    try {
      final response = await HttpRequest.httpDeleteRequest(
          endPoint: '${HttpUrls.deleteCustomer}/$custId');

      if (response != null && response.statusCode == 200) {
        log('Customer deleted successfully');
        removeCustomerFromList(custId);
        await getSearchCustomers(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete customer')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }
  void setDashboardStatus(int statusId) {
    _selectedStatus = statusId;
    _selectedStatusIds = [statusId];
    _status = statusId.toString();

    _startLimit = 1;
    _endLimit = 20;
    currentPage = 1;
    hasMoreData = true;

    _customerData.clear();

    debugPrint('Customer Dashboard Status: $_status');

    notifyListeners();
  }
}
