import 'package:flutter/material.dart';
import 'package:vidyanexis/core/bloc/base_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vidyanexis/controller/models/amc_status_model.dart';
import 'package:vidyanexis/controller/models/category_model.dart';
import 'package:vidyanexis/controller/models/district_model.dart';
import 'package:vidyanexis/controller/models/document_type_model.dart';
import 'package:vidyanexis/controller/models/landmark_model.dart';
import 'package:vidyanexis/controller/models/state_model.dart';
import 'package:vidyanexis/controller/models/duration_model.dart';
import 'package:vidyanexis/controller/models/enquiry_for_model.dart';
import 'package:vidyanexis/controller/models/enquiry_source_model.dart';
import 'package:vidyanexis/controller/models/user_enquiry_for_model.dart';
import 'package:vidyanexis/controller/models/user_enquiry_source_model.dart';
import 'package:vidyanexis/controller/models/follow_up_status_model.dart';
import 'package:vidyanexis/controller/models/interval_model.dart';
import 'package:vidyanexis/controller/models/location_model.dart';
import 'package:vidyanexis/controller/models/search_lead_status_model.dart';
import 'package:vidyanexis/controller/models/search_user_details_model.dart';
import 'package:vidyanexis/controller/models/task_type_model.dart';
import 'package:vidyanexis/controller/models/task_type_status_model.dart';
import 'package:vidyanexis/controller/models/user_task_type_model.dart';
import 'package:vidyanexis/controller/models/sub_status_model.dart';
import 'package:vidyanexis/http/http_requests.dart';

import '../http/http_urls.dart';

class DropDownProvider extends BaseControllerCubit {
  List<Enquirysourcemodel> _enquiryData = [];
  List<EnquiryForModel> _enquiryForList = [];
  List<FollowUpStatusModel> _followUpStatusList = [];

  List<SearchUserDetails> _searchUserDetails = [];
  List<SearchLeadStatusModel> _followUpstatus = [];
  List<SearchLeadStatusModel> _leadStatuses = [];
  List<SearchLeadStatusModel> _taskStatuses = [];
  List<TaskTypeModel> _taskType = [];
  List<AMCStatusModel> _amcStatus = [];
  List<DocumentTypeModel> _documentType = [];
  List<LocationModel> _locationList = [];

  List<Enquirysourcemodel> get enquiryData => _enquiryData;
  List<EnquiryForModel> get enquiryForList => _enquiryForList;
  List<FollowUpStatusModel> get followUpStatusList => _followUpStatusList;

  List<SearchUserDetails> get searchUserDetails => _searchUserDetails;
  List<SearchUserDetails> get staffData => _searchUserDetails;
  List<SearchLeadStatusModel> get followUpData => _followUpstatus;
  List<SearchLeadStatusModel> get leadStatuses => _leadStatuses;
  List<SearchLeadStatusModel> get taskStatuses => _taskStatuses;
  List<TaskTypeModel> get taskType => _taskType;
  List<DocumentTypeModel> get documentType => _documentType;
  List<AMCStatusModel> get amcStatus => _amcStatus;
  List<LocationModel> get locationList => _locationList;
  void setLocations(List<LocationModel> locations) {
    _locationList = locations;
    notifyListeners();
  }
  void setFollowUpStatuses(List<SearchLeadStatusModel> statuses) {
    _followUpstatus = statuses;
    notifyListeners();
  }

  void setLeadStatuses(List<SearchLeadStatusModel> statuses) {
    _leadStatuses = statuses;
    notifyListeners();
  }

  String getEnquiryForNameById(int id, String fallback) {
    if (id <= 0) return fallback;
    try {
      final item = _enquiryForList.firstWhere(
        (element) => element.enquiryForId == id,
      );
      return item.enquiryForName.isNotEmpty ? item.enquiryForName : fallback;
    } catch (_) {
      return fallback;
    }
  }

  String getEnquirySourceNameById(int id, String fallback) {
    if (id <= 0) return fallback;
    try {
      final item = _enquiryData.firstWhere(
        (element) => element.enquirySourceId == id,
      );
      return item.enquirySourceName.isNotEmpty
          ? item.enquirySourceName
          : fallback;
    } catch (_) {
      return fallback;
    }
  }

  // List<Enquirysourcemodel> filteredEnquiryData = []; // New filtered list
  List<EnquiryForModel> filteredEnquiryForData = []; // New filtered list

  // // Optimized Task Filtering logic (Requirement 1, 2, 5)
  // List<TaskTypeModel> getFilteredTaskTypes() {
  //   return _taskType.where((taskType) {
  //     // 1. Check if the task type itself is enabled
  //     if (!taskType.isEnabled) return false;

  //     // 2. Check if there are active users for this task type's department
  //     // Requirement 2: Remove parent if all children (users) are disabled/missing
  //     final hasActiveUsers = _searchUserDetails.any((user) =>
  //         user.workingStatus == "1" &&
  //         user.departmentId.toString() == taskType.departmentIds.toString());

  //     return hasActiveUsers;
  //   }).toList();
  // }

  // // Get filtered users for a task type (Requirement 2)
  // List<SearchUserDetails> getActiveUsersForTask(TaskTypeModel taskType) {
  //   return _searchUserDetails
  //       .where((user) =>
  //           user.workingStatus == "1" &&
  //           user.departmentId.toString() == taskType.departmentIds.toString())
  //       .toList();
  // }

  int? selectedSourceId;
  int? selectedEnquirySourceId;
  bool showValidation = false;
  List<SearchUserDetails> filteredStaffData = []; // Filtered staff data
  List<DistrictModel> _districtList = [];
  List<DistrictModel> get districtList => _districtList;
  int? _selectedDistrictId;
  int? get selectedDistrictId => _selectedDistrictId;
  String _selectedDistrictName = '';
  String get selectedDistrictName => _selectedDistrictName;

  List<StateModel> _stateList = [];
  List<StateModel> get stateList => _stateList;
  int? _selectedStateId;
  int? get selectedStateId => _selectedStateId;
  String _selectedStateName = '';
  String get selectedStateName => _selectedStateName;

  List<LandmarkModel> _landmarkList = [];
  List<LandmarkModel> get landmarkList => _landmarkList;
  int? _selectedLandmarkId;
  int? get selectedLandmarkId => _selectedLandmarkId;
  String _selectedLandmarkName = '';
  String get selectedLandmarkName => _selectedLandmarkName;

  int? _amcPeriodIntervalId;
  int? get amcPeriodIntervalId => _amcPeriodIntervalId;
  int? _amcTotalDurationId;
  int? get amcTotalDurationlId => _amcTotalDurationId;
  List<DurationModel> _amcDuration = [];
  List<DurationModel> get amcDuration => _amcDuration;
  List<IntervalModel> _amcInterval = [];
  List<IntervalModel> get amcInterval => _amcInterval;
  List<CategoryModel> _categoryPeriodicService = [];
  List<CategoryModel> get categoryPeriodicService => _categoryPeriodicService;

  int? _currentBranchId;
  int? _currentDepartmentId;

  int? _selectedLocationId;
  int? get selectedLocationId => _selectedLocationId;
  set selectedLocationId(int? value) {
    _selectedLocationId = value;
    notifyListeners();
  }

  // Method to set source category ID and filter enquiry sources
  void setSourceCategoryId(int? categoryId) {
    selectedSourceId = categoryId;
    notifyListeners();
  }

  // Method to set selected enquiry source ID
  void setSelectedEnquirySourceId(int? enquirySourceId) {
    selectedEnquirySourceId = enquirySourceId;
    notifyListeners();
  }

  void updateDistrict(int? value, String districtName) {
    _selectedDistrictId = value;
    _selectedDistrictName = districtName;
    notifyListeners();
  }

  void updateState(int? value, String stateName) {
    _selectedStateId = value;
    _selectedStateName = stateName;
    notifyListeners();
  }

  void updateLandmark(int? value, String landmarkName) {
    _selectedLandmarkId = value;
    _selectedLandmarkName = landmarkName;
    notifyListeners();
  }

  // Method to filter enquiry sources based on selected source category
  // void filterEnquirySourcesByCategory(int sourceCategoryId) {
  //   filteredEnquiryData = enquiryData
  //       .where((enquiry) => enquiry.sourceCategoryId == sourceCategoryId)
  //       .toList();
  //   notifyListeners();
  // }

  void filterEnquiryForByCategory(int sourceCategoryId) {
    // Display all records without filtering by sourceCategoryId
    filteredEnquiryForData = enquiryForList;
    print(
        'DEBUG: filterEnquiryForByCategory called. Total records bound to dropdown: ${filteredEnquiryForData.length}');
    notifyListeners();
  }

  void filterStaffByBranchAndDepartment({
    dynamic branchId,
    required dynamic departmentId,
  }) {
    _currentBranchId = branchId;
    _currentDepartmentId = departmentId;

    if (departmentId == null ||
        departmentId.toString().trim().isEmpty ||
        departmentId.toString().trim() == "0") {
      filteredStaffData = [];
    } else {
      final targetDeptStr = departmentId.toString().trim();
      final targetDeptList = targetDeptStr
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      filteredStaffData = searchUserDetails.where((staff) {
        if (staff.workingStatus != "1") return false;

        final staffDeptStr = (staff.departmentId ?? '').toString().trim();

        final staffDeptList = (staffDeptStr.isEmpty || staffDeptStr == "0")
            ? <String>[]
            : staffDeptStr
                .split(',')
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .toList();

        List<String> transferDeptList = [];
        if (staff.transferDepartments != null) {
          if (staff.transferDepartments is Iterable) {
            for (var t in staff.transferDepartments) {
              if (t is Map) {
                final tId = t["Department_Id"]?.toString() ?? t["department_id"]?.toString();
                if (tId != null) transferDeptList.add(tId.trim());
              } else if (t != null) {
                transferDeptList.addAll(t.toString().split(',').map((e) => e.trim()));
              }
            }
          } else {
            transferDeptList.addAll(staff.transferDepartments.toString().split(',').map((e) => e.trim()));
          }
        }

        final matchesDept = targetDeptList.any((dept) =>
            staffDeptList.contains(dept) || transferDeptList.contains(dept));
        if (!matchesDept) return false;

        // Filter by branch when a branch is selected (same as new drawer)
        if (branchId != null &&
            branchId.toString().trim().isNotEmpty &&
            branchId.toString().trim() != "0") {
          final targetBranch = branchId.toString().trim();
          final staffBranchStr = (staff.branchId ?? '').toString().trim();
          final staffBranchList =
              (staffBranchStr.isEmpty || staffBranchStr == "0")
                  ? <String>[]
                  : staffBranchStr
                      .split(',')
                      .map((e) => e.trim())
                      .where((e) => e.isNotEmpty)
                      .toList();
          if (!staffBranchList.contains(targetBranch)) return false;
        }

        return true;
      }).toList();
    }
    // Print the full list with all fields as maps for clarity
    print(
        "filteredStaffData: ${filteredStaffData.map((staff) => staff.toJson()).toList()}");
    notifyListeners();
  }

  Future<void> fetchStaffByDepartment({
    BuildContext? context,
    required dynamic departmentId,
    dynamic branchId,
  }) async {
    _currentBranchId = branchId;
    _currentDepartmentId = departmentId;

    if (departmentId == null ||
        departmentId.toString().trim().isEmpty ||
        departmentId.toString().trim() == "0") {
      filteredStaffData = [];
      notifyListeners();
      return;
    }

    try {
      String endPoint =
          '${HttpUrls.searchUserDetails}?user_details_Name=&Department_Id=$departmentId';


      final response = await HttpRequest.httpGetRequest(endPoint: endPoint);

      if (response.statusCode == 200 && response.data != null) {
        List<dynamic> userList = [];
        final data = response.data;
        if (data is List) {
          userList = data;
        } else if (data is Map && data['data'] != null) {
          if (data['data'] is List &&
              (data['data'] as List).isNotEmpty &&
              data['data'][0] is List) {
            userList = data['data'][0];
          } else if (data['data'] is List) {
            userList = data['data'];
          }
        }

        final fetchedStaff = userList
            .map((item) => SearchUserDetails.fromJson(item))
            .where((staff) =>
                staff.workingStatus == "1" ||
                staff.workingStatus == null ||
                staff.workingStatus == "")
            .toList();

        for (var staff in fetchedStaff) {
          if (!_searchUserDetails
              .any((u) => u.userDetailsId == staff.userDetailsId)) {
            _searchUserDetails.add(staff);
          }
        }
      }
    } catch (e) {
      print('Exception in fetchStaffByDepartment: $e');
    }

    // Always filter staff by branch and department to ensure only matching users are in filteredStaffData
    filterStaffByBranchAndDepartment(
      branchId: branchId,
      departmentId: departmentId,
    );
  }

  void filterStaff(String query) {
    if (_currentDepartmentId == null ||
        _currentDepartmentId.toString().trim().isEmpty ||
        _currentDepartmentId.toString().trim() == "0") {
      filteredStaffData = [];
      notifyListeners();
      return;
    }

    final lowerQuery = query.trim().toLowerCase();
    final targetDeptStr = _currentDepartmentId.toString().trim();
    final targetDeptList = targetDeptStr
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    filteredStaffData = searchUserDetails.where((staff) {
      if (staff.workingStatus != "1") {
        return false;
      }

      final staffDeptStr = (staff.departmentId ?? '').toString().trim();
      final staffDeptList = staffDeptStr
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      bool matchesDept =
          targetDeptList.any((dept) => staffDeptList.contains(dept));
      if (!matchesDept) {
        return false;
      }

      if (lowerQuery.isEmpty) {
        return true; // show all
      }

      return (staff.userDetailsName ?? '').toLowerCase().contains(lowerQuery);
    }).toList();

    notifyListeners();
  }

  Future<void>? _districtsFuture;

  Future<void> getDistricts(BuildContext context,
      {bool forceRefresh = false}) async {
    if (!forceRefresh && _districtList.isNotEmpty) return;
    if (!forceRefresh && _districtsFuture != null) return _districtsFuture;
    _districtsFuture = _performGetDistricts(context);
    try {
      await _districtsFuture;
    } finally {
      _districtsFuture = null;
    }
  }

  Future<void> _performGetDistricts(BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response =
          await HttpRequest.httpGetRequest(endPoint: HttpUrls.getDistricts);

      if (response.statusCode == 200) {
        final responseData = response.data;

        if (responseData != null) {
          // Check if the response has the expected structure
          if (responseData is Map<String, dynamic> &&
              responseData.containsKey('success') &&
              responseData.containsKey('data')) {
            // Check if the request was successful
            if (responseData['success'] == true) {
              final data = responseData['data'];

              // Ensure data is a List
              if (data is List<dynamic>) {
                _districtList =
                    data.map((item) => DistrictModel.fromJson(item)).toList();
                notifyListeners();
              } else {
                print('Data is not a List: ${data.runtimeType}');
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Invalid data format')),
                );
              }
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Request failed')),
              );
            }
          } else {
            // Handle case where response doesn't have expected structure
            // Maybe the API returns data directly as a List
            if (responseData is List<dynamic>) {
              _districtList = responseData
                  .map((item) => DistrictModel.fromJson(item))
                  .toList();
              notifyListeners();
            } else {
              print(
                  'Unexpected response structure: ${responseData.runtimeType}');
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Unexpected response format')),
              );
            }
          }
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void>? _statesFuture;

  Future<void> getStatesDropdown(BuildContext context,
      {bool forceRefresh = false}) async {
    if (!forceRefresh && _stateList.isNotEmpty) return;
    if (!forceRefresh && _statesFuture != null) return _statesFuture;
    _statesFuture = _performGetStatesDropdown(context);
    try {
      await _statesFuture;
    } finally {
      _statesFuture = null;
    }
  }

  Future<void> _performGetStatesDropdown(BuildContext context) async {
    try {
      final response =
          await HttpRequest.httpGetRequest(endPoint: HttpUrls.getStatesDropdown);

      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData != null) {
          if (responseData is Map<String, dynamic> &&
              responseData.containsKey('success') &&
              responseData.containsKey('data')) {
            if (responseData['success'] == true) {
              final data = responseData['data'];
              if (data is List<dynamic>) {
                _stateList =
                    data.map((item) => StateModel.fromJson(item)).toList();
                notifyListeners();
              }
            }
          } else if (responseData is List<dynamic>) {
            _stateList = responseData
                .map((item) => StateModel.fromJson(item))
                .toList();
            notifyListeners();
          }
        }
      }
    } catch (e) {
      print('Exception occurred fetching states: $e');
    }
  }

  void getLandmarks(BuildContext context) async {
    try {
      final response =
          await HttpRequest.httpGetRequest(endPoint: HttpUrls.getLandmarks);

      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData != null) {
          if (responseData is Map<String, dynamic> &&
              responseData.containsKey('success') &&
              responseData.containsKey('data')) {
            if (responseData['success'] == true) {
              final data = responseData['data'];
              if (data is List<dynamic>) {
                _landmarkList =
                    data.map((item) => LandmarkModel.fromJson(item)).toList();
                notifyListeners();
              }
            }
          } else if (responseData is List<dynamic>) {
            _landmarkList = responseData
                .map((item) => LandmarkModel.fromJson(item))
                .toList();
            notifyListeners();
          }
        }
      }
    } catch (e) {
      print('Exception occurred fetching landmarks: $e');
    }
  }

  // Method to reset dropdowns
  void resetDropdowns() {
    selectedSourceId = null;
    selectedEnquirySourceId = null;
    filteredEnquiryForData = [];
    notifyListeners();
  }

  // For edit mode - set initial values and filter accordingly
  void setInitialValuues(int? sourceCategoryId, int? enquirySourceId) {
    selectedSourceId = sourceCategoryId;
    selectedEnquirySourceId = enquirySourceId;

    if (sourceCategoryId != null) {
      filterEnquiryForByCategory(sourceCategoryId);
    }

    notifyListeners();
  }

  int? _selectedEnquirySourceId;
  int? _selectedSourceId;

  int? _selectedUserId;
  int? _selectedpeUserId;
  int? _selectedcreUserId;
  int? _selectedleadtypeUserId;
  int? _selectedStatusId;
  int? _selectedTransferStatusId;
  int? _selectedFollowUpId;
  int? _selectedDepartmentId;

  int? get selectedUserId => _selectedUserId;
  int? get selectedpeUserId => _selectedpeUserId;
  String _selectedPEName = '';
  String get selectedPEName => _selectedPEName;
  int? get selectedcreUserId => _selectedcreUserId;
  int? get selectedleadtypeUserId => _selectedleadtypeUserId;
  int? get selectedStatusId => _selectedStatusId;
  int? get selectedTransferStatusId => _selectedTransferStatusId;
  int? get selectedFollowUpId => _selectedFollowUpId;
  bool _showValidation = false;
  int? _selectedEnquiryForId;
  int? get selectedEnquiryForId => _selectedEnquiryForId;
  String _selectedEnquiryForName = '';
  String get selectedEnquiryForName => _selectedEnquiryForName;
  int? get selectedDepartmentId => _selectedDepartmentId;

  final TextEditingController addressController = TextEditingController();
  final TextEditingController invoiceNoController = TextEditingController();
  final TextEditingController invoiceDateController = TextEditingController();
  final TextEditingController categoryController = TextEditingController();
  final TextEditingController itemNameController = TextEditingController();

  final TextEditingController unitController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController discountController = TextEditingController();
  final TextEditingController netValueController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  final TextEditingController cgstController = TextEditingController();
  final TextEditingController sgstController = TextEditingController();

  final TextEditingController gstController = TextEditingController();
  final TextEditingController totalAmountController = TextEditingController();
  final double cgstRate = 5.0;
  final double sgstRate = 5.0;

  @override
  Future<void> close() {
    unitController.dispose();
    quantityController.dispose();
    priceController.dispose();
    amountController.dispose();
    discountController.dispose();
    netValueController.dispose();
    cgstController.dispose();
    sgstController.dispose();
    gstController.dispose();
    totalAmountController.dispose();
    return super.close();
  }

  void resetValues() {
    addressController.clear();
    invoiceNoController.clear();
    invoiceDateController.clear();
    categoryController.clear();
    unitController.clear();
    quantityController.clear();
    priceController.clear();
    amountController.clear();
    discountController.clear();
    netValueController.clear();
    cgstController.clear();
    sgstController.clear();
    gstController.clear();
    totalAmountController.clear();
    notifyListeners(); // If you're using ChangeNotifier/Provider
  }

  set selectedStatusId(int? value) {
    // You can add logic here if needed (e.g., validation, state changes, etc.)
    if (_selectedStatusId != value) {
      _selectedStatusId = value;
      // Optionally, trigger a state change, call a method, or notify listeners if using providers
      notifyListeners();
    }
  }

  set selectedUserId(int? value) {
    // You can add logic here if needed (e.g., validation, state changes, etc.)
    if (_selectedUserId != value) {
      _selectedUserId = value;
      // Optionally, trigger a state change, call a method, or notify listeners if using providers
      notifyListeners();
    }
  }

  set selectedpeUserId(int? selectedpeUserId) {
    _selectedpeUserId = selectedpeUserId;
    notifyListeners();
  }

  set selectedcreUserId(int? selectedcreUserId) {
    _selectedcreUserId = selectedcreUserId;
    notifyListeners();
  }

  set selectedleadtypeUserId(int? id) {
    _selectedleadtypeUserId = id;
    notifyListeners();
  }

  set selectedFollowUPId(int? id) {
    _selectedFollowUpId = id;
    notifyListeners();
  }

  set selectedDepartmentId(int? id) {
    _selectedDepartmentId = id;
    notifyListeners();
  }

  void setSelectedAmcPeriodicIntervalId(int id) {
    _amcPeriodIntervalId = id;
    notifyListeners();
  }

  void setSelectedAmcTotalDurationId(int id) {
    _amcTotalDurationId = id;
    notifyListeners();
  }

  void updateEnquiryForName(int? value, String enquiryForName) {
    _selectedEnquiryForId = value;
    _selectedEnquiryForName = enquiryForName;
    print(_selectedEnquiryForName);
    print(_selectedEnquiryForId);
    notifyListeners();
  }

  void updatePEName(int? value, String userDetailsName) {
    _selectedpeUserId = value;
    _selectedPEName = userDetailsName;
    print(_selectedPEName);
    print(_selectedpeUserId);
    notifyListeners();
  }

  void setShowValidation(bool value) {
    _showValidation = value;
    notifyListeners();
  }

  void resetFields() {
    _showValidation = false;
    _selectedFollowUpId = null;
    _selectedUserId = null;
    _selectedEnquiryForId = null;
    _selectedEnquiryForName = '';
    _selectedEnquirySourceId = null;
    _selectedSourceId = null;
    _selectedDepartmentId = null;
    _selectedLocationId = null;
    notifyListeners();
  }

  void resetLeadFormState() {
    _selectedStatusId = null;
    _selectedFollowUpId = null;
    _selectedTransferStatusId = null;
    notifyListeners();
  }

  bool isFormValid(
      String leadName,
      String enquirySource,
      String contactNo,
      String address,
      String city,
      String state,
      String followUpStatus,
      String assignTo) {
    return leadName.isNotEmpty &&
        enquirySource.isNotEmpty &&
        contactNo.isNotEmpty &&
        address.isNotEmpty &&
        city.isNotEmpty &&
        state.isNotEmpty &&
        followUpStatus.isNotEmpty &&
        assignTo.isNotEmpty;
  }

  void setSelectedUserId(int? id) {
    _selectedUserId = id;
    notifyListeners();
  }

  void setSelectedpeUserId(int id) {
    _selectedpeUserId = id;
    notifyListeners();
  }

  void setSelectedcreUserId(int id) {
    _selectedcreUserId = id;
    notifyListeners();
  }

  void setSelectedleadtypeUserId(int id) {
    _selectedleadtypeUserId = id;
    notifyListeners();
  }

  void setSelectedStatusId(int? id) {
    _selectedStatusId = id;
    notifyListeners();
  }

  void setSelectedTransferStatusId(int? id) {
    _selectedTransferStatusId = id;
    notifyListeners();
  }

  void setSelectedFollowUPId(int? id) {
    _selectedFollowUpId = id;
    notifyListeners();
  }

  bool isFollowupRequired() {
    if (_selectedFollowUpId != null) {
      final selectedStatus = _followUpstatus.firstWhere(
        (status) => status.statusId == _selectedFollowUpId,
        orElse: () => SearchLeadStatusModel(
          statusId: -1,
        ),
      );
      print(selectedStatus.isShowFollowupDate == 1);
      return selectedStatus.isShowFollowupDate == 1;
    }
    return false;
  }

  bool isFollowupRequiredNew() {
    if (_selectedStatusId != null) {
      final selectedStatus = _followUpstatus.firstWhere(
        (status) => status.statusId == _selectedStatusId,
        orElse: () => SearchLeadStatusModel(
          statusId: -1,
        ),
      );
      print(selectedStatus.isShowFollowupDate == 1);
      return selectedStatus.isShowFollowupDate == 1;
    }
    return false;
  }

  void getDuration(BuildContext context) async {
    try {
      final response =
          await HttpRequest.httpGetRequest(endPoint: HttpUrls.amcDuration);

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final dataItem = data['data'] ?? [];

          _amcDuration = (dataItem as List<dynamic>)
              .map((item) => DurationModel.fromJson(item))
              .toList();
        }
      }
    } catch (e) {
      print('Exception occurred in getDuration: $e');
    }
    // Fallback hardcoded values if API fails or returns empty
    if (_amcDuration.isEmpty) {
      _amcDuration = [
        DurationModel(durationId: 1, durationName: '1 Year', durationNo: 1),
        DurationModel(durationId: 2, durationName: '2 Years', durationNo: 2),
        DurationModel(durationId: 3, durationName: '3 Years', durationNo: 3),
        DurationModel(durationId: 4, durationName: '4 Years', durationNo: 4),
        DurationModel(durationId: 5, durationName: '5 Years', durationNo: 5),
      ];
    }
    notifyListeners();
  }

  void getIntervals(BuildContext context) async {
    try {
      final response =
          await HttpRequest.httpGetRequest(endPoint: HttpUrls.amcInterval);

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final dataItem = data['data'] ?? [];

          _amcInterval = (dataItem as List<dynamic>)
              .map((item) => IntervalModel.fromJson(item))
              .toList();
        }
      }
    } catch (e) {
      print('Exception occurred in getIntervals: $e');
    }
    // Fallback hardcoded values if API fails or returns empty
    if (_amcInterval.isEmpty) {
      _amcInterval = [
        IntervalModel(intervalsId: 1, intervalsName: 'Monthly', intervalsNo: 1),
        IntervalModel(
            intervalsId: 2, intervalsName: 'Quarterly', intervalsNo: 3),
        IntervalModel(
            intervalsId: 3, intervalsName: 'Half Yearly', intervalsNo: 6),
        IntervalModel(intervalsId: 4, intervalsName: 'Yearly', intervalsNo: 12),
      ];
    }
    notifyListeners();
  }

  void getCategoryPeriodicService(BuildContext context) async {
    try {
      final response =
          await HttpRequest.httpGetRequest(endPoint: HttpUrls.getCategoryPeriodicService);

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final dataItem = data['data'] ?? [];

          _categoryPeriodicService = (dataItem as List<dynamic>)
              .map((item) => CategoryModel.fromJson(item))
              .toList();
        }
      }
    } catch (e) {
      print('Exception occurred in getIntervals: $e');
    }
    // Fallback hardcoded values if API fails or returns empty
    if (_categoryPeriodicService.isEmpty) {
      _categoryPeriodicService = [
        CategoryModel(categoryId: 1, categoryName: 'AMC', deleteStatus: 0),
        CategoryModel(categoryId: 2, categoryName: 'Warranty', deleteStatus: 0),
        CategoryModel(categoryId: 3, categoryName: 'Repair', deleteStatus: 0),
      ];
    }
    notifyListeners();
  }

  Future<void>? _enquirySourceFuture;

  Future<void> getEnquirySource(BuildContext context,
      {bool fetchUserSpecific = false, bool forceRefresh = false}) async {
    if (!forceRefresh && _enquiryData.isNotEmpty) return;
    if (!forceRefresh && _enquirySourceFuture != null) {
      return _enquirySourceFuture;
    }
    _enquirySourceFuture = _performGetEnquirySource(context);
    try {
      await _enquirySourceFuture;
    } finally {
      _enquirySourceFuture = null;
    }
  }

  Future<void> _performGetEnquirySource(BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await HttpRequest.httpGetRequest(
          endPoint: '${HttpUrls.enquirySource}?Enquiry_Source_Name=');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          List<Enquirysourcemodel> allSources = (data as List<dynamic>)
              .map((item) => Enquirysourcemodel.fromJson(item))
              .toList();

          // Removed duplicate filtering logic (fetchUserSpecific) that was removing valid records
          // _enquiryData = allSources;

          _enquiryData = allSources;
          notifyListeners();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  void getAllFollowUpStatus(BuildContext context, String viewId) async {
    try {
      // Build endpoint and add pagination parameters. Only include ViewIn_Id when provided.
      String endPoint =
          '${HttpUrls.searchStatus}?status_Name=&Page_Index=1&PageSize=1000';
      if (viewId.isNotEmpty) {
        endPoint =
            "${HttpUrls.searchStatus}?status_Name=&ViewIn_Id=$viewId&Page_Index=1&PageSize=1000";
      }
      final response = await HttpRequest.httpGetRequest(endPoint: endPoint);

      if (response.statusCode == 200) {
        final data = response.data;
        print('DEBUG getAllFollowUpStatus: Data type=${data.runtimeType}');

        if (data != null) {
          List<dynamic> rawList = [];
          if (data is List) {
            if (data.isNotEmpty && data.first is List) {
              rawList = data.first as List;
            } else {
              rawList = data;
            }
          } else if (data is Map) {
            if (data['data'] is List) {
              if ((data['data'] as List).isNotEmpty &&
                  (data['data'] as List).first is List) {
                rawList = (data['data'] as List).first as List;
              } else {
                rawList = data['data'] as List;
              }
            } else if (data['Data'] is List) {
              rawList = data['Data'] as List;
            }
          }

          _followUpStatusList = rawList
              .whereType<Map>()
              .map((item) =>
                  FollowUpStatusModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
          print(
              'DEBUG getAllFollowUpStatus: Loaded ${_followUpStatusList.length} statuses');
          notifyListeners();
        }
      } else {
        print(
            'DEBUG getAllFollowUpStatus: Server error ${response.statusCode}');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void>? _enquiryForFuture;

  Future<void> getEnquiryFor(BuildContext context,
      {bool fetchUserSpecific = false, bool forceRefresh = false}) async {
    if (!forceRefresh && _enquiryForList.isNotEmpty) return;
    if (!forceRefresh && _enquiryForFuture != null) return _enquiryForFuture;
    _enquiryForFuture = _performGetEnquiryFor(context);
    try {
      await _enquiryForFuture;
    } finally {
      _enquiryForFuture = null;
    }
  }

  Future<void> _performGetEnquiryFor(BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await HttpRequest.httpGetRequest(
          endPoint: '${HttpUrls.enquiryFor}?Enquiry_For_Name=');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          List<EnquiryForModel> allEnquiryFor = (data as List<dynamic>)
              .map((item) => EnquiryForModel.fromJson(item))
              .toList();

          print(
              'DEBUG: getEnquiryFor - Total records received from API: ${allEnquiryFor.length}');

          // Removed duplicate filtering logic (fetchUserSpecific) that was removing valid records
          _enquiryForList = allEnquiryFor;
          filteredEnquiryForData = List.from(allEnquiryFor);
          print(
              'DEBUG: getEnquiryFor - Total records bound to dropdown: ${filteredEnquiryForData.length}');

          notifyListeners();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  void clearUserCache() {
    _searchUserDetails.clear();
  }

  Future<void>? _userDetailsFuture;

  Future<void> getUserDetails(BuildContext context,
      {bool forceRefresh = false}) async {
    if (!forceRefresh && _searchUserDetails.isNotEmpty) return;
    if (!forceRefresh && _userDetailsFuture != null) return _userDetailsFuture;
    _userDetailsFuture = _performGetUserDetails(context);
    try {
      await _userDetailsFuture;
    } finally {
      _userDetailsFuture = null;
    }
  }

  Future<void> _performGetUserDetails(BuildContext context) async {
    final startTime = DateTime.now().millisecondsSinceEpoch;
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await HttpRequest.httpGetRequest(
          endPoint: '${HttpUrls.searchUserDetails}?user_details_Name=');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          _searchUserDetails = (data as List<dynamic>)
              .map((item) => SearchUserDetails.fromJson(item))
              .toList();
          print('[PERF] Dropdown getUserDetails completed: ${DateTime.now().millisecondsSinceEpoch - startTime} ms');
          notifyListeners();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  final Map<String, Future<void>> _followUpStatusFutures = {};

  Future<void> getFollowUpStatus(BuildContext context, String viewId,
      {bool forceRefresh = false}) async {
    if (!forceRefresh) {
      if (viewId == "1" && _leadStatuses.isNotEmpty) return;
      if (viewId == "3" && _taskStatuses.isNotEmpty) return;
      if (viewId != "1" && viewId != "3" && _followUpstatus.isNotEmpty) return;
      if (_followUpStatusFutures.containsKey(viewId)) {
        return _followUpStatusFutures[viewId];
      }
    }
    final future = _performGetFollowUpStatus(context, viewId);
    _followUpStatusFutures[viewId] = future;
    try {
      await future;
    } finally {
      _followUpStatusFutures.remove(viewId);
    }
  }

  Future<void> _performGetFollowUpStatus(
      BuildContext context, String viewId) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      // Build endpoint and add pagination parameters. Only include ViewIn_Id when provided.
      String endPoint =
          '${HttpUrls.searchStatus}?status_Name=&Page_Index=1&PageSize=1000';
      if (viewId.isNotEmpty) {
        endPoint =
            '${HttpUrls.searchStatus}?status_Name=&ViewIn_Id=$viewId&Page_Index=1&PageSize=1000';
      }
      final response = await HttpRequest.httpGetRequest(endPoint: endPoint);

      if (response.statusCode == 200) {
        final data = response.data;
        print(
            'DEBUG getFollowUpStatus: Data type=${data.runtimeType}, Value=$data');

        if (data != null) {
          List<dynamic> rawList = [];
          if (data is List) {
            if (data.isNotEmpty && data.first is List) {
              rawList = data.first as List;
            } else {
              rawList = data;
            }
          } else if (data is Map) {
            if (data['data'] is List) {
              if ((data['data'] as List).isNotEmpty &&
                  (data['data'] as List).first is List) {
                rawList = (data['data'] as List).first as List;
              } else {
                rawList = data['data'] as List;
              }
            } else if (data['Data'] is List) {
              rawList = data['Data'] as List;
            }
          }

          List<SearchLeadStatusModel> parsedData = rawList
              .whereType<Map>()
              .map((item) => SearchLeadStatusModel.fromJson(
                  Map<String, dynamic>.from(item)))
              .toList();

          if (viewId == "1") {
            _leadStatuses = parsedData;
          } else if (viewId == "3") {
            _taskStatuses = parsedData;
          } else {
            _followUpstatus = parsedData;
          }

          print(
              'DEBUG getFollowUpStatus: Loaded ${parsedData.length} statuses for viewId $viewId');
          notifyListeners();
        }
      } else {
        print('DEBUG getFollowUpStatus: Server error ${response.statusCode}');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void>? _followUpStatusCustomerFuture;

  Future<void> getFollowUpStatusCustomer(BuildContext context,
      {bool forceRefresh = false}) async {
    if (!forceRefresh && _followUpstatus.isNotEmpty) return;
    if (!forceRefresh && _followUpStatusCustomerFuture != null) {
      return _followUpStatusCustomerFuture;
    }
    _followUpStatusCustomerFuture =
        _performGetFollowUpStatusCustomer(context);
    try {
      await _followUpStatusCustomerFuture;
    } finally {
      _followUpStatusCustomerFuture = null;
    }
  }

  Future<void> _performGetFollowUpStatusCustomer(BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      // Build endpoint and add pagination parameters. Only include ViewIn_Id when provided.
      String endPoint =
          '${HttpUrls.getFollowUpStatusCustomer}?status_Name=&Page_Index=1&PageSize=1000';

      final response = await HttpRequest.httpGetRequest(endPoint: endPoint);

      if (response.statusCode == 200) {
        final data = response.data;
        print(
            'DEBUG getFollowUpStatus: Data type=${data.runtimeType}, Value=$data');

        if (data != null) {
          // Handle both list and map responses
          if (data is List<dynamic>) {
            _followUpstatus = data
                .map((item) => SearchLeadStatusModel.fromJson(item))
                .toList();
          } else if (data is Map<String, dynamic> && data.containsKey('data')) {
            _followUpstatus = (data['data'] as List<dynamic>)
                .map((item) => SearchLeadStatusModel.fromJson(item))
                .toList();
          } else {
            _followUpstatus = [];
          }
          print(
              'DEBUG getFollowUpStatus: Loaded ${_followUpstatus.length} statuses');
          notifyListeners();
        }
      } else {
        print('DEBUG getFollowUpStatus: Server error ${response.statusCode}');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  final Map<String, Future<void>> _taskTypeFutures = {};

  Future<void> getTaskType(BuildContext context,
      {String enquiryForId = '0',
      bool fetchUserSpecific = true,
      bool forceRefresh = false}) async {
    if (!forceRefresh && _taskType.isNotEmpty) return;
    final key = '$enquiryForId|$fetchUserSpecific';
    if (!forceRefresh && _taskTypeFutures.containsKey(key)) {
      return _taskTypeFutures[key];
    }
    final future = _performGetTaskType(context,
        enquiryForId: enquiryForId, fetchUserSpecific: fetchUserSpecific);
    _taskTypeFutures[key] = future;
    try {
      await future;
    } finally {
      _taskTypeFutures.remove(key);
    }
  }

  Future<void> _performGetTaskType(BuildContext context,
      {String enquiryForId = '0', bool fetchUserSpecific = true}) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.searchTaskType,
          bodyData: {
            'Task_Type_Name': '',
            'Enquiry_For_Id': enquiryForId,
          });

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          List<TaskTypeModel> allTaskTypes = (data as List<dynamic>)
              .map((item) => TaskTypeModel.fromJson(item))
              .toList();

          if (fetchUserSpecific && userId.isNotEmpty) {
            try {
              final userResponse = await HttpRequest.httpGetRequest(
                endPoint: '${HttpUrls.getUserTaskType}/$userId',
              );
              if (userResponse.statusCode == 200 &&
                  userResponse.data != null &&
                  userResponse.data['data'] != null) {
                final responseData = userResponse.data['data'];
                List<dynamic> dataList;
                if (responseData is Map &&
                    responseData['task_type_list'] != null) {
                  dataList = responseData['task_type_list'] as List<dynamic>;
                } else if (responseData is List) {
                  dataList = responseData;
                } else {
                  dataList = [];
                }
                final userTaskTypes = dataList
                    .map((item) => UserTaskTypeModel.fromJson(item))
                    .toList();

                allTaskTypes = allTaskTypes.where((taskType) {
                  final matched = userTaskTypes.firstWhere(
                    (u) => u.taskTypeId == taskType.taskTypeId,
                    orElse: () => UserTaskTypeModel(isview: 0),
                  );
                  return matched.isview == 1;
                }).toList();
              } else {
                allTaskTypes = [];
              }
            } catch (e) {
              print('Exception occurred while fetching user task types: $e');
              allTaskTypes = [];
            }
          }

          _taskType = allTaskTypes;
          notifyListeners();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void>? _amcStatusFuture;

  Future<void> getAMCStatus(BuildContext context,
      {bool forceRefresh = false}) async {
    if (!forceRefresh && _amcStatus.isNotEmpty) return;
    if (!forceRefresh && _amcStatusFuture != null) return _amcStatusFuture;
    _amcStatusFuture = _performGetAMCStatus(context);
    try {
      await _amcStatusFuture;
    } finally {
      _amcStatusFuture = null;
    }
  }

  Future<void> _performGetAMCStatus(BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.searchAMCStatus,
          bodyData: {'amc_status_Name': ''});

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          _amcStatus = (data as List<dynamic>)
              .map((item) => AMCStatusModel.fromJson(item))
              .toList();
          notifyListeners();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  final Map<String, List<TaskTypeStatusModel>> _taskTypeStatusCache = {};
  final Map<String, Future<List<TaskTypeStatusModel>>> _taskTypeStatusPendingFutures = {};

  List<TaskTypeStatusModel>? getCachedStatusByTaskTypeId(
      String taskTypeId, String viewInId) {
    return _taskTypeStatusCache['$taskTypeId-$viewInId'];
  }

  Future<List<TaskTypeStatusModel>> getStatusByTaskTypeId(
      BuildContext context, String taskTypeId, String viewInId,
      {bool forceRefresh = false}) async {
    final cacheKey = '$taskTypeId-$viewInId';
    if (!forceRefresh && _taskTypeStatusCache.containsKey(cacheKey)) {
      return _taskTypeStatusCache[cacheKey]!;
    }
    if (!forceRefresh && _taskTypeStatusPendingFutures.containsKey(cacheKey)) {
      return await _taskTypeStatusPendingFutures[cacheKey]!;
    }

    final future = _fetchStatusByTaskTypeIdInternal(context, taskTypeId, viewInId, cacheKey);
    _taskTypeStatusPendingFutures[cacheKey] = future;
    try {
      final result = await future;
      return result;
    } finally {
      _taskTypeStatusPendingFutures.remove(cacheKey);
    }
  }

  Future<List<TaskTypeStatusModel>> _fetchStatusByTaskTypeIdInternal(
      BuildContext context, String taskTypeId, String viewInId, String cacheKey) async {
    List<TaskTypeStatusModel> statusList = [];

    try {
      final response = await HttpRequest.httpGetRequest(
          endPoint: "${HttpUrls.getStatusByTaskTypeId}/$taskTypeId/$viewInId");

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          statusList = (data as List<dynamic>)
              .map((item) => TaskTypeStatusModel.fromJson(item))
              .toList();
        }
        _taskTypeStatusCache[cacheKey] = statusList;
        return statusList;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        return statusList;
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      return statusList;
    }
  }

  void getDocumentType(BuildContext context, {String searchQuery = "", bool forceRefresh = false}) async {
    if (!forceRefresh && searchQuery.isEmpty && _documentType.isNotEmpty) return;
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.searchDocumentType,
          bodyData: {'Document_Type_Name': searchQuery});

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          _documentType = (data as List<dynamic>)
              .map((item) => DocumentTypeModel.fromJson(item))
              .toList();
          notifyListeners();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  void getLocations(BuildContext context) async {
    try {
      final response = await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.getLocation, bodyData: {'Location_Name': ''});

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          _locationList = (data as List<dynamic>)
              .map((item) => LocationModel.fromJson(item))
              .toList();
          notifyListeners();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> fetchAndSetAssignedUser({
    required BuildContext context,
    required String leadId,
    required int? branchId,
    required int? departmentId,
    required dynamic leadProvider,
  }) async {
    if (leadId.isEmpty ||
        leadId == '0' ||
        departmentId == null ||
        departmentId == 0) {
      return;
    }

    try {
      final int effectiveBranchId =
          (branchId != null && branchId > 0) ? branchId : (branchId ?? 0);
      final response = await HttpRequest.httpGetRequest(
        endPoint: HttpUrls.getFollowupAssignedUser,
        bodyData: {
          'Lead_Id': leadId,
          'Department_Id': departmentId,
          'Branch_Id': effectiveBranchId,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        dynamic responseData = response.data;
        if (responseData is Map<String, dynamic> &&
            responseData.containsKey('success') &&
            responseData['success'] == true) {
          responseData = responseData['data'];
        }

        Map<String, dynamic>? userMap;
        if (responseData is List<dynamic> && responseData.isNotEmpty) {
          userMap = responseData.first as Map<String, dynamic>;
        } else if (responseData is Map<String, dynamic>) {
          userMap = responseData;
        }

        if (userMap != null) {
          int? parsedUserId;
          final rawUserId = userMap['User_Details_Id'] ??
              userMap['user_details_id'] ??
              userMap['User_Id'] ??
              userMap['user_id'] ??
              userMap['Id'] ??
              userMap['id'];
          if (rawUserId != null) {
            parsedUserId = int.tryParse(rawUserId.toString());
          }

          final String parsedUserName = (userMap['User_Details_Name'] ??
                  userMap['user_details_name'] ??
                  userMap['User_Name'] ??
                  userMap['user_name'] ??
                  userMap['To_User_Name'] ??
                  userMap['to_user_name'] ??
                  userMap['Name'] ??
                  userMap['name'] ??
                  '')
              .toString()
              .trim();

          if (parsedUserId != null &&
              parsedUserId > 0 &&
              parsedUserName.isNotEmpty) {
            final alreadyInSearchUser =
                _searchUserDetails.any((u) => u.userDetailsId == parsedUserId);
            if (!alreadyInSearchUser) {
              _searchUserDetails.add(SearchUserDetails(
                userDetailsId: parsedUserId,
                userDetailsName: parsedUserName,
                workingStatus: "1",
                branchId: branchId?.toString(),
                departmentId: departmentId.toString(),
              ));
            }

            final alreadyInFilteredStaff =
                filteredStaffData.any((u) => u.userDetailsId == parsedUserId);
            if (!alreadyInFilteredStaff) {
              filteredStaffData.add(SearchUserDetails(
                userDetailsId: parsedUserId,
                userDetailsName: parsedUserName,
                workingStatus: "1",
                branchId: branchId?.toString(),
                departmentId: departmentId.toString(),
              ));
            }

            setSelectedUserId(parsedUserId);
            leadProvider.searchUserController.text = parsedUserName;
            notifyListeners();
          }
        }
      }
    } catch (e) {
      print('Exception occurred in fetchAndSetAssignedUser: $e');
    }
  }
}
