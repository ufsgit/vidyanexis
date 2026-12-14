import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:dio/dio.dart' as dio;
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vidyanexis/controller/models/custom_field_by_status.dart';
import 'package:vidyanexis/controller/models/field_value_model.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_field_section_widget.dart';
import 'package:vidyanexis/utils/csv_function.dart';
import 'package:vidyanexis/controller/models/document_type_model.dart';
import 'package:vidyanexis/controller/models/mandatory_status_model.dart';
import 'package:vidyanexis/controller/models/task_report_model.dart';
import 'package:vidyanexis/controller/models/task_type_model.dart';
import 'package:vidyanexis/controller/models/task_field_model.dart';
import 'package:vidyanexis/controller/models/task_type_status_model.dart';
import 'package:vidyanexis/controller/models/sub_status_model.dart';
import 'package:vidyanexis/controller/models/task_history_model.dart';
import 'package:vidyanexis/http/http_requests.dart';
import 'package:vidyanexis/http/http_urls.dart';
import 'package:vidyanexis/http/loader.dart';
import 'package:provider/provider.dart';
import 'package:vidyanexis/utils/extensions.dart';
import 'package:vidyanexis/controller/drop_down_provider.dart';
import 'package:vidyanexis/controller/models/form_settings_provider.dart';
import 'package:vidyanexis/controller/dashboard_provider.dart';
import 'package:vidyanexis/controller/settings_provider.dart';
import 'package:vidyanexis/constants/app_styles.dart';

class TaskPageProvider extends ChangeNotifier {
  bool _isTaskLoading = false;
  bool get isTaskLoading => _isTaskLoading;

  String _loginUserId = '';
  String get loginUserId => _loginUserId;

  List<TaskReportModel> _taskReport = [];
  List<TaskReportModel> get rawTaskReport => _taskReport;

  String _jbSearchQuery = '';
  String get jbSearchQuery => _jbSearchQuery;

  bool _isJbSearchActive = false;
  bool get isJbSearchActive => _isJbSearchActive;

  List<TaskReportModel> get taskReport {
    if (!_isJbSearchActive || _jbSearchQuery.trim().isEmpty) {
      return _taskReport;
    }
    return applyJbSearchFilter(_taskReport, _jbSearchQuery);
  }

  void setJbSearch(String query) {
    _jbSearchQuery = query;
    _isJbSearchActive = query.trim().isNotEmpty;
    notifyListeners();
  }

  void setJbSearchCriteria(String query, [String option = 'Everything']) {
    _jbSearchQuery = query;
    _isJbSearchActive = query.trim().isNotEmpty;
    notifyListeners();
  }

  void clearJbSearch() {
    _jbSearchQuery = '';
    _isJbSearchActive = false;
    notifyListeners();
  }

  List<TaskReportModel> applyJbSearchFilter(
      List<TaskReportModel> tasks, String query, [String option = 'Everything']) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return tasks;

    return tasks.where((task) {
      final nameMatch = task.customerName.toLowerCase().contains(q) ||
          task.consumerName.toLowerCase().contains(q);
      final mobileMatch = task.mobile.toLowerCase().contains(q);
      final taskTypeMatch = task.taskTypeName.toLowerCase().contains(q) ||
          task.taskName.toLowerCase().contains(q) ||
          task.taskDetail.toLowerCase().contains(q);
      final statusMatch = task.taskStatusName.toLowerCase().contains(q);
      final staffMatch = task.toUserName.toLowerCase().contains(q) ||
          task.userDetailsName.toLowerCase().contains(q);
      final sourceMatch = task.enquiryForName.toLowerCase().contains(q);
      final remarkMatch = task.remark.toLowerCase().contains(q) ||
          task.description.toLowerCase().contains(q);
      final consumerNoMatch = task.consumerNo.toLowerCase().contains(q);
      final priorityMatch = task.priorityName.toLowerCase().contains(q);
      final leadCodeMatch = (task.leadCode ?? '').toLowerCase().contains(q);
      final capacityMatch = task.projectCapacity.toLowerCase().contains(q);
      final quotationMatch = task.quotationAmount.toLowerCase().contains(q);
      final engineerMatch = task.siteEngineer.toLowerCase().contains(q);
      final bankMatch = task.bankNameBranch.toLowerCase().contains(q);
      final locationMatch = task.locationName.toLowerCase().contains(q) ||
          task.location.toLowerCase().contains(q);
      final addressMatch = task.address1.toLowerCase().contains(q) ||
          task.address2.toLowerCase().contains(q) ||
          task.address3.toLowerCase().contains(q) ||
          task.address4.toLowerCase().contains(q);
      final idMatch = task.taskId.toString().contains(q) ||
          task.customerId.toString().contains(q);

      final dateMatch = task.taskDate.toLowerCase().contains(q) ||
          task.taskDate.toDayMonthYearFormat().toLowerCase().contains(q) ||
          task.entryDate.toLowerCase().contains(q) ||
          task.entryDate.toDayMonthYearFormat().toLowerCase().contains(q) ||
          (task.nextFollowupDate ?? '').toLowerCase().contains(q) ||
          (task.nextFollowupDate ?? '')
              .toDayMonthYearFormat()
              .toLowerCase()
              .contains(q) ||
          (task.completionDate ?? '').toLowerCase().contains(q) ||
          (task.completionDate ?? '')
              .toDayMonthYearFormat()
              .toLowerCase()
              .contains(q) ||
          (task.parsedCreationDate != null &&
              ('${task.parsedCreationDate!.day.toString().padLeft(2, '0')}-${task.parsedCreationDate!.month.toString().padLeft(2, '0')}-${task.parsedCreationDate!.year}'
                      .contains(q) ||
                  '${task.parsedCreationDate!.day.toString().padLeft(2, '0')}/${task.parsedCreationDate!.month.toString().padLeft(2, '0')}/${task.parsedCreationDate!.year}'
                      .contains(q))) ||
          task.taskTime.toLowerCase().contains(q);

      final cfMatch = _matchesCustomFields(task, q);

      return nameMatch ||
          mobileMatch ||
          taskTypeMatch ||
          statusMatch ||
          staffMatch ||
          sourceMatch ||
          remarkMatch ||
          consumerNoMatch ||
          priorityMatch ||
          leadCodeMatch ||
          capacityMatch ||
          quotationMatch ||
          engineerMatch ||
          bankMatch ||
          locationMatch ||
          addressMatch ||
          idMatch ||
          dateMatch ||
          cfMatch;
    }).toList();
  }

  bool _matchesCustomFields(TaskReportModel task, String q) {
    for (final cf in task.customFields) {
      if (cf.datavalue.toLowerCase().contains(q) ||
          cf.customFieldName.toLowerCase().contains(q)) {
        return true;
      }
    }
    if (task.rawJson != null) {
      for (final entry in task.rawJson!.entries) {
        final keyLower = entry.key.toLowerCase();
        // Specifically check custom field keys (avoid matching customer_name / customer_id)
        if (keyLower.startsWith('custom_') ||
            keyLower.startsWith('cf_') ||
            keyLower == 'customfield' ||
            keyLower == 'customfields') {
          final val = entry.value;
          if (val is List) {
            for (var item in val) {
              if (item is Map) {
                final name = (item['custom_field_name'] ??
                        item['Custom_Field_Name'] ??
                        '')
                    .toString()
                    .toLowerCase();
                final dataVal = (item['data_value'] ??
                        item['datavalue'] ??
                        item['DataValue'] ??
                        '')
                    .toString()
                    .toLowerCase();
                if (name.contains(q) || dataVal.contains(q)) return true;
              }
            }
          } else {
            final valStr = val?.toString().toLowerCase() ?? '';
            if (valStr.contains(q)) return true;
          }
        }
      }
    }
    return false;
  }

  List<TaskField> _taskFields = [];
  List<TaskField> get taskFields => _taskFields;

  Future<void>? _taskFieldsFuture;

  Future<void> getTaskFieldsApi({bool forceRefresh = false}) async {
    if (!forceRefresh && _taskFields.isNotEmpty) return;
    if (!forceRefresh && _taskFieldsFuture != null) {
      return _taskFieldsFuture;
    }
    _taskFieldsFuture = _performGetTaskFieldsApi();
    try {
      await _taskFieldsFuture;
    } finally {
      _taskFieldsFuture = null;
    }
  }

  Future<void> _performGetTaskFieldsApi() async {
    try {
      final response = await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.getTaskFields);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null && data is List) {
          _taskFields =
              data.map((e) => TaskField.fromJson(e)).toList();
        } else if (data != null &&
            data['data'] != null &&
            data['data'] is List) {
          _taskFields = (data['data'] as List)
              .map((e) => TaskField.fromJson(e))
              .toList();
        } else {
          _taskFields = [];
        }
      } else {
        _taskFields = [];
      }
    } catch (e) {
      print('Exception occurred in getTaskFieldsApi: $e');
      _taskFields = [];
    }
    notifyListeners();
  }

  String getTaskFieldName(int fieldId, String defaultName) {
    if (_taskFields.isEmpty) return defaultName;
    try {
      final field = _taskFields.firstWhere(
        (e) => e.taskFieldsId == fieldId,
      );
      return (field.taskFieldsName != null &&
              field.taskFieldsName!.isNotEmpty)
          ? field.taskFieldsName!
          : defaultName;
    } catch (_) {
      return defaultName;
    }
  }

  bool isTaskFieldVisible(int fieldId) {
    if (_taskFields.isEmpty) return true;
    try {
      final field = _taskFields.firstWhere(
        (e) => e.taskFieldsId == fieldId,
      );
      return field.isVisibility == 1;
    } catch (_) {
      return true;
    }
  }

  double getTaskFieldSort(int fieldId, double defaultSort) {
    if (_taskFields.isEmpty) return defaultSort;
    try {
      final field = _taskFields.firstWhere(
        (e) => e.taskFieldsId == fieldId,
      );
      return (field.sort ?? defaultSort).toDouble();
    } catch (_) {
      return defaultSort;
    }
  }
  List<TaskTypeModel> _taskTypeModel = [];
  List<TaskTypeModel> get taskTypeModel => _taskTypeModel;
  List<DocumentTypeModel> _documentTypeModel = [];
  List<DocumentTypeModel> get documentTypeModel => _documentTypeModel;

  void addOrUpdateDocumentType(DocumentTypeModel doc) {
    final index = _documentTypeModel
        .indexWhere((d) => d.documentTypeId == doc.documentTypeId);
    if (index == -1) {
      _documentTypeModel.add(doc);
    } else {
      _documentTypeModel[index] = doc;
    }
    notifyListeners();
  }

  List<MandatoryStatusModel> _statusData = [];
  List<MandatoryStatusModel> get statusData => _statusData;
  List<TaskReportModel> _taskData = [];
  List<TaskReportModel> get taskData => _taskData;

  void updateAssignedStaffLocally(List<int> taskIds, String staffName) {
    bool updated = false;
    for (var task in _taskData) {
      if (taskIds.contains(task.taskId)) {
        task.toUserName = staffName;
        updated = true;
      }
    }
    for (var task in _taskReport) {
      if (taskIds.contains(task.taskId)) {
        task.toUserName = staffName;
        updated = true;
      }
    }
    if (updated) {
      notifyListeners();
    }
  }

  List<TaskHistoryModel> _taskHistoryList = [];
  List<TaskHistoryModel> get taskHistoryList => _taskHistoryList;

  List<CustomFieldByStatusId> _showCustomFields = [];
  List<CustomFieldByStatusId> get showCustomFields => _showCustomFields;

  bool _isHistoryLoading = false;
  bool get isHistoryLoading => _isHistoryLoading;
  DateTime? _fromDate;
  DateTime? _toDate;
  String _formattedFromDate = '';
  String _formattedToDate = '';
  String get formattedFromDate => _formattedFromDate;
  String get formattedToDate => _formattedToDate;
  DateTime? get fromDate => _fromDate;
  DateTime? get toDate => _toDate;

  bool _isFilter = false;
  bool get isFilter => _isFilter;
  String _Search = '';
  String _fromDateS = '';
  String _toDateS = '';
  String _Status = '';
  String _AssignedTo = '';
  String _TaskType = '';
  String _enquiryForS = '';
  String _Department_Id = '';
  String _Branch_Id = '';

  String get Search => _Search;
  String get fromDateS => _fromDateS;
  String get toDateS => _toDateS;
  String get Status => _Status;
  String get AssignedTo => _AssignedTo;
  String get TaskType => _TaskType;
  String get enquiryForS => _enquiryForS;
  String get Department_Id => _Department_Id;
  String get Branch_Id => _Branch_Id;

  String _entryType = 'myown';
  String get entryType => _entryType;
  void setEntryType(String value) {
    _entryType = value;
    notifyListeners();
  }

  int _customerTypeId = 0; // 0=Combined, 1=Lead, 2=Customer
  int get customerTypeId => _customerTypeId;
  void setCustomerTypeId(int value) {
    _customerTypeId = value;
    notifyListeners();
  }

  int? _selectedStatus;
  int? _selectedAMCStatus;
  int? _selectedUser;
  int? _selectedTaskType;
  int? _selectedEnquiryFor;
  int? _selectedDepartment;
  int? _selectedBranch;
  int _selectedSortOption = 0;
  int get selectedSortOption => _selectedSortOption;

  int? _selectedDateFilterIndex;
  int? get selectedDateFilterIndex => _selectedDateFilterIndex;
  int? get selectedStatus => _selectedStatus;
  int? get selectedAMCStatus => _selectedAMCStatus;
  int? get selectedUser => _selectedUser;
  int? get selectedTaskType => _selectedTaskType;
  int? get selectedEnquiryFor => _selectedEnquiryFor;
  int? get selectedDepartment => _selectedDepartment;
  int? get selectedBranch => _selectedBranch;

  List<int> _selectedStatusIds = [0];
  List<int> _selectedUserIds = [0];
  List<int> _selectedTaskTypeFilterIds = [0];
  List<int> _selectedEnquiryForIds = [0];
  List<int> _selectedDepartmentIds = [0];
  List<int> _selectedBranchIds = [0];

  String _lastFetchPayload = "";

  List<int> get selectedStatusIds => _selectedStatusIds;
  List<int> get selectedUserIds => _selectedUserIds;
  List<int> get selectedTaskTypeFilterIds => _selectedTaskTypeFilterIds;
  List<int> get selectedEnquiryForIds => _selectedEnquiryForIds;
  List<int> get selectedDepartmentIds => _selectedDepartmentIds;
  List<int> get selectedBranchIds => _selectedBranchIds;
  int? _expandedIndex;
  int? get expandedIndex => _expandedIndex;
  int _flowId = 0;
  int get flowId => _flowId;
  String? _processFlowMessage;
  String? get processFlowMessage => _processFlowMessage;

  Future<void>? _activeFetchTaskTypesFuture;
  Future<void>? get activeFetchTaskTypesFuture => _activeFetchTaskTypesFuture;
  bool _isFetchingTaskTypes = false;
  bool get isFetchingTaskTypes => _isFetchingTaskTypes;
  bool _hasFetchedProcessFlow = false;
  int _processFlowRequestId = 0;

  Map<String, dynamic>? _cachedLocationData;
  DateTime? _cachedLocationTime;
  Future<Map<String, dynamic>>? _pendingLocationFuture;
  final Map<String, String> _reverseGeocodeCache = {};

  int _lastTaskTypeId = 0;
  int _lastStatusId = 0;
  int _lastCustomerId = 0;
  int _lastEnquiryForId = 0;

  Map<String, int> _taskTypeToUserMap = {};
  Map<String, int> get taskTypeToUserMap => _taskTypeToUserMap;

  int _selectedPriority = 0; // for filter
  int get selectedPriority => _selectedPriority;
  void setPriorityFilter(int priorityId) {
    _selectedPriority = priorityId;
    notifyListeners();
  }

  void setTaskUser(String taskTypeId, int? userId) {
    if (userId != null && userId > 0) {
      _taskTypeToUserMap[taskTypeId] = userId;
    } else {
      _taskTypeToUserMap.remove(taskTypeId);
    }
    notifyListeners();
  }

  void clearTaskUserAssignments({bool notify = true}) {
    _taskTypeToUserMap.clear();
    if (notify) notifyListeners();
  }

  void clearProcessFlowData({bool clearTextFields = false, bool notify = true}) {
    _flowId = 0;
    _taskTypeModel = [];
    _documentTypeModel = [];
    _statusData = [];
    _showCustomFields = [];
    _selectedTaskTypeIds.clear();
    _taskTypeToUserMap.clear();
    _processFlowMessage = null;
    _activeFetchTaskTypesFuture = null;
    _isFetchingTaskTypes = false;
    _hasFetchedProcessFlow = false;
    _lastFetchPayload = "";
    _lastTaskTypeId = 0;
    _lastStatusId = 0;
    _lastCustomerId = 0;
    _lastEnquiryForId = 0;
    _processFlowRequestId++;
    if (clearTextFields) {
      descriptionController.clear();
      remarksController.clear();
      followUpDateController.clear();
      followUpTimeController.clear();
    }
    if (notify) notifyListeners();
  }

  void removePendingDocument(int documentTypeId) {
    _documentTypeModel
        .removeWhere((doc) => doc.documentTypeId == documentTypeId);
    notifyListeners();
  }

  void toggleExpansion(int index) {
    if (_expandedIndex == index) {
      _expandedIndex = null;
    } else {
      _expandedIndex = index;
    }
    notifyListeners();
  }

  void resetExpansion() {
    _expandedIndex = null;
    notifyListeners();
  }

  bool get hasMorePages => _pageIndex < _totalPages;

  final List<String> _selectedTaskTypeIds = [];
  List<String> get selectedTaskTypeIds => _selectedTaskTypeIds;

  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController remarksController = TextEditingController();
  final TextEditingController followUpDateController = TextEditingController();
  final TextEditingController followUpTimeController = TextEditingController();

  void clearDescription({bool notify = true}) {
    descriptionController.clear();
    remarksController.clear();
    followUpDateController.clear();
    followUpTimeController.clear();
    if (notify) notifyListeners();
  }

  int _pageIndex = 1;
  int _pageSize = 20;
  int _totalSize = 0;
  int _totalPages = 1;

  int get pageIndex => _pageIndex;
  int get pageSize => _pageSize;
  int get totalSize => _totalSize;
  int get totalPages => _totalPages;

  void setPageSize(int newSize) {
    if (newSize < 1) return;
    _pageSize = newSize;
    // _pageIndex = 1; // Reset to first page
    notifyListeners();
  }

  void goToPage(int page) {
    if (page >= 1 && page <= _totalPages) {
      _pageIndex = page;
      notifyListeners();
    }
  }

  Future<String> _getOnlineAddress(double latitude, double longitude) async {
    final cacheKey =
        '${latitude.toStringAsFixed(3)}|${longitude.toStringAsFixed(3)}';
    final cached = _reverseGeocodeCache[cacheKey];
    if (cached != null) return cached;

    try {
      final dioInstance = dio.Dio(dio.BaseOptions(
        connectTimeout: const Duration(seconds: 2),
        receiveTimeout: const Duration(seconds: 2),
        headers: {
          "User-Agent": "SuryaprabhaApp/1.0",
        },
      ));
      final response = await dioInstance.get(
        "https://nominatim.openstreetmap.org/reverse",
        queryParameters: {
          "format": "json",
          "lat": latitude,
          "lon": longitude,
          "zoom": 18,
          "addressdetails": 1,
        },
      );
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        if (data is Map) {
          final displayName = data["display_name"];
          if (displayName != null && displayName.toString().isNotEmpty) {
            final resolved = displayName.toString();
            _reverseGeocodeCache[cacheKey] = resolved;
            return resolved;
          }

          final addressMap = data["address"];
          if (addressMap is Map) {
            List<String> parts = [];
            final road = addressMap["road"] ?? addressMap["suburb"];
            final city = addressMap["city"] ??
                addressMap["town"] ??
                addressMap["village"] ??
                addressMap["county"];
            final state = addressMap["state"];
            if (road != null) parts.add(road.toString());
            if (city != null) parts.add(city.toString());
            if (state != null) parts.add(state.toString());
            if (parts.isNotEmpty) {
              final resolved = parts.join(", ");
              _reverseGeocodeCache[cacheKey] = resolved;
              return resolved;
            }
          }
        }
      }
    } catch (e) {
      debugPrint("Error fetching online address from Nominatim: $e");
    }
    return "";
  }

  Future<Map<String, dynamic>> resolveLocationForSave(
      Future<Map<String, dynamic>>? locationFuture,
      {Duration timeout = const Duration(seconds: 2)}) async {
    if (locationFuture == null) return _cachedLocationData ?? {};
    try {
      final result = await locationFuture.timeout(timeout);
      return result;
    } catch (_) {
      return _cachedLocationData ?? {};
    }
  }

  Future<Map<String, dynamic>> getCurrentLocation(
      {bool forceRefresh = false}) async {
    if (!forceRefresh &&
        _cachedLocationData != null &&
        _cachedLocationTime != null &&
        DateTime.now().difference(_cachedLocationTime!).inSeconds < 90) {
      return _cachedLocationData!;
    }
    if (!forceRefresh && _pendingLocationFuture != null) {
      return _pendingLocationFuture!;
    }
    final future = _fetchCurrentLocationInternal();
    _pendingLocationFuture = future;
    try {
      return await future;
    } finally {
      if (_pendingLocationFuture == future) {
        _pendingLocationFuture = null;
      }
    }
  }

  Future<Map<String, dynamic>> _fetchCurrentLocationInternal() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return {};
      }

      if (!kIsWeb) {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          return {};
        }
      }

      LocationSettings locationSettings;
      if (kIsWeb) {
        locationSettings = WebSettings(
          accuracy: LocationAccuracy.medium,
          maximumAge: const Duration(minutes: 2),
          timeLimit: const Duration(seconds: 4),
        );
      } else if (defaultTargetPlatform == TargetPlatform.android) {
        locationSettings = AndroidSettings(
          accuracy: LocationAccuracy.medium,
          forceLocationManager: true,
          timeLimit: const Duration(seconds: 4),
        );
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        locationSettings = AppleSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: const Duration(seconds: 4),
        );
      } else {
        locationSettings = const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 4),
        );
      }

      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: locationSettings,
        ).timeout(const Duration(seconds: 4));
      } catch (e) {
        if (!kIsWeb) {
          try {
            position = await Geolocator.getLastKnownPosition();
          } catch (_) {}
        }
      }

      if (position == null) {
        return _cachedLocationData ?? {};
      }

      String address = "";

      // Try native geocoding first (only on Mobile)
      if (!kIsWeb) {
        try {
          List<Placemark> placemarks = await placemarkFromCoordinates(
            position.latitude,
            position.longitude,
          ).timeout(const Duration(seconds: 2));

          if (placemarks.isNotEmpty) {
            Placemark place = placemarks.first;

            String? locality = place.locality;
            String? subLocality = place.subLocality;
            String? subAdminArea = place.subAdministrativeArea;
            String? adminArea = place.administrativeArea;

            List<String> addressParts = [];
            if (subLocality != null && subLocality.isNotEmpty) {
              addressParts.add(subLocality);
            }
            if (locality != null && locality.isNotEmpty) {
              addressParts.add(locality);
            } else if (subAdminArea != null && subAdminArea.isNotEmpty) {
              addressParts.add(subAdminArea);
            }
            if (adminArea != null && adminArea.isNotEmpty) {
              addressParts.add(adminArea);
            }

            address = addressParts.join(', ');
          }
        } catch (_) {}
      }

      // If native geocoding fails or is empty, or if we are on Web, fallback to online OSM reverse geocoding API
      if (address.isEmpty) {
        address =
            await _getOnlineAddress(position.latitude, position.longitude);
      }

      final resolvedLocation = {
        "latitude": position.latitude,
        "longitude": position.longitude,
        "address": address.isNotEmpty ? address : "Unknown Location"
      };
      _cachedLocationData = resolvedLocation;
      _cachedLocationTime = DateTime.now();
      return resolvedLocation;
    } catch (e) {
      debugPrint("General error in getCurrentLocation: $e");
      return _cachedLocationData ?? {};
    }
  }

  void toggleFilter() {
    _isFilter = !_isFilter;
    notifyListeners();
  }

  void setFilterState(bool value) {
    _isFilter = value;
    notifyListeners();
  }

  void nextPage() {
    if (_pageIndex < _totalPages) {
      _pageIndex++;
      notifyListeners();
    }
  }

  // Go to previous page
  void previousPage() {
    if (_pageIndex > 1) {
      _pageIndex--;
      notifyListeners();
    }
  }

  Future<void> loadMoreData(BuildContext context) async {
    if (hasMorePages) {
      nextPage();
      await searchTaskByCustomer(context, isShowLoader: false);
    }
  }

  void selectDateFilterOption(int? index) {
    if (index == null) {
      // If the index is null, we are clearing the filter
      _selectedDateFilterIndex = null; // Reset to the default "no filter" state
      _fromDate = null;
      _toDate = null;
      _formattedFromDate = '';
      _formattedToDate = '';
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
      case 'Last Month':
        _fromDate = DateTime(now.year, now.month - 1, 1);
        _toDate = DateTime(now.year, now.month, 0);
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

  void setStatus(int newStatus) {
    _selectedStatus = newStatus;
    _selectedStatusIds = [newStatus];
    print(_selectedStatus.toString());
    notifyListeners(); // Notify listeners about the change
  }

  void setUserFilterStatus(int newStatus) {
    _selectedUser = newStatus;
    _selectedUserIds = [newStatus];
    print(_selectedUser.toString());
    notifyListeners(); // Notify listeners about the change
  }

  void setTaskType(int newStatus) {
    _selectedTaskType = newStatus;
    _selectedTaskTypeFilterIds = [newStatus];
    print(_selectedTaskType.toString());
    notifyListeners(); // Notify listeners about the change
  }

  void setEnquiryFor(int newId) {
    _selectedEnquiryFor = newId;
    _selectedEnquiryForIds = [newId];
    print(_selectedEnquiryFor.toString());
    notifyListeners();
  }

  void setDepartmentFilter(int newId) {
    _selectedDepartment = newId;
    _selectedDepartmentIds = [newId];
    print(_selectedDepartment.toString());
    notifyListeners();
  }

  void setBranchFilter(int newId) {
    _selectedBranch = newId;
    _selectedBranchIds = [newId];
    notifyListeners();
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

  void toggleUserFilter(int value) {
    if (value == 0) {
      _selectedUserIds = [0];
    } else {
      _selectedUserIds.remove(0);
      if (_selectedUserIds.contains(value)) {
        _selectedUserIds.remove(value);
      } else {
        _selectedUserIds.add(value);
      }
      if (_selectedUserIds.isEmpty) {
        _selectedUserIds = [0];
      }
    }
    _selectedUser = _selectedUserIds.isNotEmpty ? _selectedUserIds.first : null;
    notifyListeners();
  }

  void toggleTaskTypeFilter(int value) {
    if (value == 0) {
      _selectedTaskTypeFilterIds = [0];
    } else {
      _selectedTaskTypeFilterIds.remove(0);
      if (_selectedTaskTypeFilterIds.contains(value)) {
        _selectedTaskTypeFilterIds.remove(value);
      } else {
        _selectedTaskTypeFilterIds.add(value);
      }
      if (_selectedTaskTypeFilterIds.isEmpty) {
        _selectedTaskTypeFilterIds = [0];
      }
    }
    _selectedTaskType = _selectedTaskTypeFilterIds.isNotEmpty
        ? _selectedTaskTypeFilterIds.first
        : null;
    notifyListeners();
  }

  void toggleEnquiryForFilter(int value) {
    if (value == 0) {
      _selectedEnquiryForIds = [0];
    } else {
      _selectedEnquiryForIds.remove(0);
      if (_selectedEnquiryForIds.contains(value)) {
        _selectedEnquiryForIds.remove(value);
      } else {
        _selectedEnquiryForIds.add(value);
      }
      if (_selectedEnquiryForIds.isEmpty) {
        _selectedEnquiryForIds = [0];
      }
    }
    _selectedEnquiryFor =
        _selectedEnquiryForIds.isNotEmpty ? _selectedEnquiryForIds.first : null;
    notifyListeners();
  }

  void toggleDepartmentFilter(int value) {
    if (value == 0) {
      _selectedDepartmentIds = [0];
    } else {
      _selectedDepartmentIds.remove(0);
      if (_selectedDepartmentIds.contains(value)) {
        _selectedDepartmentIds.remove(value);
      } else {
        _selectedDepartmentIds.add(value);
      }
      if (_selectedDepartmentIds.isEmpty) {
        _selectedDepartmentIds = [0];
      }
    }
    _selectedDepartment =
        _selectedDepartmentIds.isNotEmpty ? _selectedDepartmentIds.first : null;
    notifyListeners();
  }

  void toggleBranchFilter(int value) {
    if (value == 0) {
      _selectedBranchIds = [0];
    } else {
      _selectedBranchIds.remove(0);
      if (_selectedBranchIds.contains(value)) {
        _selectedBranchIds.remove(value);
      } else {
        _selectedBranchIds.add(value);
      }
      if (_selectedBranchIds.isEmpty) {
        _selectedBranchIds = [0];
      }
    }
    _selectedBranch =
        _selectedBranchIds.isNotEmpty ? _selectedBranchIds.first : null;
    notifyListeners();
  }

  void setSortOption(int option, BuildContext context) {
    switch (option) {
      case 0: // Default
        _selectedSortOption = 0;
        _sortOrder = 'DESC';
        break;

      case 9: // Latest
        _selectedSortOption = 2; // Creation Date
        _sortOrder = 'DESC';
        break;

      case 1: // ID No (Descending)
        _selectedSortOption = 1;
        _sortOrder = 'DESC';
        break;
      case 2: // ID No (Ascending)
        _selectedSortOption = 1;
        _sortOrder = 'ASC';
        break;

      case 3: // Creation Date (Newest)
        _selectedSortOption = 2;
        _sortOrder = 'DESC';
        break;
      case 4: // Creation Date (Oldest)
        _selectedSortOption = 2;
        _sortOrder = 'ASC';
        break;

      case 5: // Followup Date (Newest)
        _selectedSortOption = 3;
        _sortOrder = 'DESC';
        break;
      case 6: // Followup Date (Oldest)
        _selectedSortOption = 3;
        _sortOrder = 'ASC';
        break;

      case 7: // Name (A-Z)
        _selectedSortOption = 4;
        _sortOrder = 'ASC';
        break;
      case 8: // Name (Z-A)
        _selectedSortOption = 4;
        _sortOrder = 'DESC';
        break;

      case 12: // Project Capacity (ASC)
        _selectedSortOption = 5;
        _sortOrder = 'ASC';
        break;
      case 13: // Project Capacity (DESC)
        _selectedSortOption = 5;
        _sortOrder = 'DESC';
        break;

      case 14: // Task (A-Z)
        _selectedSortOption = 6;
        _sortOrder = 'ASC';
        break;
      case 15: // Task (Z-A)
        _selectedSortOption = 6;
        _sortOrder = 'DESC';
        break;

      case 16: // Staff (A-Z)
        _selectedSortOption = 7;
        _sortOrder = 'ASC';
        break;
      case 17: // Staff (Z-A)
        _selectedSortOption = 7;
        _sortOrder = 'DESC';
        break;

      case 18: // Site Engineer (A-Z)
        _selectedSortOption = 8;
        _sortOrder = 'ASC';
        break;
      case 19: // Site Engineer (Z-A)
        _selectedSortOption = 8;
        _sortOrder = 'DESC';
        break;

      case 20: // Enquiry Source (A-Z)
        _selectedSortOption = 9;
        _sortOrder = 'ASC';
        break;
      case 21: // Enquiry Source (Z-A)
        _selectedSortOption = 9;
        _sortOrder = 'DESC';
        break;

      case 22: // Bank Name & Branch (A-Z)
        _selectedSortOption = 10;
        _sortOrder = 'ASC';
        break;
      case 23: // Bank Name & Branch (Z-A)
        _selectedSortOption = 10;
        _sortOrder = 'DESC';
        break;

      default:
        _selectedSortOption = 0;
        _sortOrder = 'DESC';
    }

    _pageIndex = 1;
    notifyListeners();
    searchTaskByCustomer(context);
  }

  String _sortOrder = 'DESC'; // ASC or DESC
  String get sortOrder => _sortOrder;

  void toggleSortOrder(BuildContext context) {
    _sortOrder = _sortOrder == 'ASC' ? 'DESC' : 'ASC';
    _pageIndex = 1;
    searchTaskByCustomer(context);
    notifyListeners();
  }

  void removeStatus() {
    clearAllFilters();
  }

  void clearAllFilters() {
    _selectedStatus = null;
    _selectedUser = null;
    _selectedTaskType = null;
    _selectedEnquiryFor = null;
    _selectedDepartment = null;
    _selectedBranch = null;
    _selectedStatusIds = [0];
    _selectedUserIds = [0];
    _selectedTaskTypeFilterIds = [0];
    _selectedEnquiryForIds = [0];
    _selectedDepartmentIds = [0];
    _selectedBranchIds = [0];
    _fromDate = null;
    _toDate = null;
    _formattedFromDate = '';
    _formattedToDate = '';
    _fromDateS = '';
    _toDateS = '';
    _Search = '';
    _Status = '';
    _AssignedTo = '';
    _TaskType = '';
    _enquiryForS = '';
    _Department_Id = '';
    _Branch_Id = '';
    _entryType = 'myown';
    _customerTypeId = 0;
    _isFilter = false;
    _pageIndex = 1;
    _selectedPriority = 0;
    _taskFromDate = null;
    _taskToDate = null;
    _formattedTaskFromDate = '';
    _formattedTaskToDate = '';
    _taskFromDateS = '';
    _taskToDateS = '';
    _selectedTaskDateFilterIndex = null;
    notifyListeners();
  }

  void setTaskSearchCriteria(String search, String fromDate, String toDate,
      String status, String assignedTo, String taskType, String enquiryFor,
      [String departmentId = '', String branchId = '']) {
    _Search = search;
    _fromDateS = fromDate;
    _toDateS = toDate;
    _Status = status;
    _AssignedTo = assignedTo;
    _TaskType = taskType;
    _enquiryForS = enquiryFor;
    _Department_Id = departmentId;
    _Branch_Id = branchId;
    _pageIndex = 1;
    _pageSize = 20;
    notifyListeners(); // Notify listeners so that UI can rebuild
  }

  //task report
  //task report
  Future<void> searchTaskByCustomer(BuildContext context,
      {bool isShowLoader = true}) async {
    try {
      if (isShowLoader) Loader.showLoader(context);

      if (_Status.isEmpty || _Status == 'null') {
        _Status = '0';
      }

      String isDate = "0";
      if (_fromDateS.isEmpty && _toDateS.isEmpty) {
        isDate = "0";
        if (_fromDateS.isEmpty) {
          _fromDateS = "";
        }
        if (_toDateS.isEmpty) {
          _toDateS = "";
        }
      } else {
        isDate = "1";
      }

      String isTaskDate = "0";
      if (_taskFromDateS.isEmpty && _taskToDateS.isEmpty) {
        isTaskDate = "0";
        _taskFromDateS = "";
        _taskToDateS = "";
      } else {
        isTaskDate = "1";
      }
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      String toUserId = _selectedUserIds.join(',');
      _Status = _selectedStatusIds.join(',');
      _TaskType = _selectedTaskTypeFilterIds.join(',');
      _enquiryForS = _selectedEnquiryForIds.join(',');
      _Department_Id = _selectedDepartmentIds.join(',');
      _Branch_Id = _selectedBranchIds.join(',');

      if (_Status.isEmpty || _Status == 'null') {
        _Status = '0';
      }

      if (_TaskType.isEmpty || _TaskType == 'null') {
        _TaskType = '0';
      }

      if (_enquiryForS.isEmpty || _enquiryForS == 'null') {
        _enquiryForS = '0';
      }

      if (_Department_Id.isEmpty || _Department_Id == 'null') {
        _Department_Id = '0';
      }

      if (_Branch_Id.isEmpty || _Branch_Id == 'null') {
        _Branch_Id = '0';
      }

      int apiSortOption = _selectedSortOption;
      int apiPageIndex = _pageIndex;

      var response = await HttpRequest.httpGetRequest(
          endPoint:
              '${HttpUrls.searchTaskByCustomer}?Customer_Name=$_Search&Phone_Number=$_Search&Consumer_Number=$_Search&Task_Status_Id=$_Status&To_User=$toUserId&Is_Date=$isDate&Fromdate=$_fromDateS&Todate=$_toDateS&Task_Type_Id=$_TaskType&Enquiry_For_Id=$_enquiryForS&Department_Id=$_Department_Id&Branch_Id=$_Branch_Id&Page_Index=$apiPageIndex&PageSize=$_pageSize&Order_By_=$apiSortOption&Order_Type_=$_sortOrder&Entry_Type_=$_entryType&Priority_Id_=$_selectedPriority&Customer_Type_Id_=$_customerTypeId&Is_Task_Date=$isTaskDate&Task_Fromdate=$_taskFromDateS&Task_Todate=$_taskToDateS');

      if (response.statusCode == 200) {
        var data = response.data;

        if (data != null) {
          final metaData = data['metadata'] ?? {};

          // Update metadata
          _totalSize = data['Total_Task_Count'] ??
              metaData['Total_Task_Count'] ??
              metaData['Total_Items'] ??
              1;
          _totalPages = metaData['Total_Pages'] ??
              ((_totalSize / _pageSize).ceil() > 0
                  ? (_totalSize / _pageSize).ceil()
                  : 1);

          final newData = data['data'] ?? [];

          // Convert new data to TaskReportModel list
          final newTasks = (newData as List<dynamic>)
              .map((item) => TaskReportModel.fromJson(item))
              .toList();

          // Check if it's mobile screen using app-wide threshold
          final isMobile = !AppStyles.isWebScreen(context);

          if (isMobile && _pageIndex > 1) {
            // For mobile scroll pagination, append new tasks to existing list
            _taskReport.addAll(newTasks);
          } else {
            // For web or first page load (e.g. filter change), replace the entire list
            _taskReport = newTasks;
          }

          // // Apply local sorting to guarantee proper ordering
          // if (_selectedSortOption == 1) {
          //   if (_sortOrder == 'ASC') {
          //     _taskReport.sort((a, b) => a.taskId.compareTo(b.taskId));
          //   } else {
          //     _taskReport.sort((a, b) => b.taskId.compareTo(a.taskId));
          //   }
          // } else if (_selectedSortOption == 2) {
          //   _taskReport.sort((a, b) {
          //     final dateA = a.parsedCreationDate;
          //     final dateB = b.parsedCreationDate;
          //     if (dateA != null && dateB != null) {
          //       final dateComp = _sortOrder == 'ASC'
          //           ? dateA.compareTo(dateB)
          //           : dateB.compareTo(dateA);
          //       if (dateComp != 0) return dateComp;
          //     } else if (dateA == null && dateB != null) {
          //       return 1;
          //     } else if (dateA != null && dateB == null) {
          //       return -1;
          //     }
          //     return _sortOrder == 'ASC'
          //         ? a.taskId.compareTo(b.taskId)
          //         : b.taskId.compareTo(a.taskId);
          //   });
          // } else if (_selectedSortOption == 3) {
          //   if (_sortOrder == 'ASC') {
          //     _taskReport.sort((a, b) => (a.nextFollowupDate ?? '')
          //         .compareTo(b.nextFollowupDate ?? ''));
          //   } else {
          //     _taskReport.sort((a, b) => (b.nextFollowupDate ?? '')
          //         .compareTo(a.nextFollowupDate ?? ''));
          //   }
          // } else if (_selectedSortOption == 4) {
          //   if (_sortOrder == 'ASC') {
          //     _taskReport.sort((a, b) => a.customerName
          //         .toLowerCase()
          //         .compareTo(b.customerName.toLowerCase()));
          //   } else {
          //     _taskReport.sort((a, b) => b.customerName
          //         .toLowerCase()
          //         .compareTo(a.customerName.toLowerCase()));
          //   }
          // }
        }
        if (isShowLoader) Loader.stopLoader(context);
        notifyListeners();
      } else {
        if (isShowLoader) Loader.stopLoader(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      if (isShowLoader) Loader.stopLoader(context);
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> fetchTasksForExport(BuildContext context) async {
    try {
      Loader.showLoader(context);

      if (_Status.isEmpty || _Status == 'null') _Status = '0';
      String isDate = "0";
      if (_fromDateS.isEmpty && _toDateS.isEmpty) {
        isDate = "0";
      } else {
        isDate = "1";
      }

      String toUserId = _selectedUserIds.join(',');
      _Status = _selectedStatusIds.join(',');
      _TaskType = _selectedTaskTypeFilterIds.join(',');
      _enquiryForS = _selectedEnquiryForIds.join(',');
      _Department_Id = _selectedDepartmentIds.join(',');
      _Branch_Id = _selectedBranchIds.join(',');

      if (_Status.isEmpty || _Status == 'null') _Status = '0';
      if (_TaskType.isEmpty || _TaskType == 'null') _TaskType = '0';
      if (_enquiryForS.isEmpty || _enquiryForS == 'null') _enquiryForS = '0';
      if (_Department_Id.isEmpty || _Department_Id == 'null')
        _Department_Id = '0';
      if (_Branch_Id.isEmpty || _Branch_Id == 'null') _Branch_Id = '0';

      final response = await HttpRequest.httpGetRequest(
          endPoint:
              '${HttpUrls.exportTaskByCustomer}?Customer_Name=$_Search&Task_Status_Id=$_Status&To_User=$toUserId&Is_Date=$isDate&Fromdate=$_fromDateS&Todate=$_toDateS&Task_Type_Id=$_TaskType&Enquiry_For_Id=$_enquiryForS&Department_Id=$_Department_Id&Branch_Id=$_Branch_Id&Entry_Type_=$_entryType',
          returnBytes: true);

      Loader.stopLoader(context);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null && data is List<int>) {
          await saveBytesAsExcel(bytes: data, fileName: 'Task');
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Failed to load format or empty bytes')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to load export data')),
        );
      }
    } catch (e) {
      Loader.stopLoader(context);
      print('Exception occurred during export: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred during export')),
      );
    }
  }

  Future<bool> changeTaskStatus(
      BuildContext context,
      TaskTypeStatusModel statusModel,
      int taskId,
      Map<String, dynamic>? locationData,
      {SubStatus? subStatus,
      List<Map<String, String>>? audioFiles,
      int? customerId,
      int? enquiryForId,
      int? taskTypeId}) async {
    try {
      // 1. Wait for in-flight fetchTaskTypes to complete if one is running
      if (_activeFetchTaskTypesFuture != null) {
        try {
          debugPrint("changeTaskStatus: Awaiting active fetchTaskTypes to prevent race condition...");
          await _activeFetchTaskTypesFuture;
        } catch (e) {
          debugPrint("changeTaskStatus: Error awaiting active fetchTaskTypes: $e");
        }
      }

      // 2. Resolve IDs
      int sId = statusModel.statusId ?? _lastStatusId;
      int tId = taskTypeId ?? statusModel.taskTypeId ?? _lastTaskTypeId;
      int cId = customerId ?? _lastCustomerId;
      int eId = enquiryForId ?? _lastEnquiryForId;

      // 3. Fallback: If process flow has never been fetched for this status, fetch it now
      final bool alreadyFetchedForSelection = _hasFetchedProcessFlow &&
          (_lastStatusId == sId ||
              (subStatus != null && _lastStatusId == subStatus.subStatusId));
      if (!alreadyFetchedForSelection &&
          _taskTypeModel.isEmpty &&
          _selectedTaskTypeIds.isEmpty &&
          sId != 0 &&
          (cId != 0 || eId != 0)) {
        try {
          debugPrint(
              "changeTaskStatus: Task types not yet loaded for status $sId, fetching now...");
          await fetchTaskTypes(tId, sId, cId, eId, context);
        } catch (e) {
          debugPrint("changeTaskStatus: Direct fetchTaskTypes failed: $e");
        }
      }

      // 4. Ensure _selectedTaskTypeIds is populated if _taskTypeModel has items
      if (_selectedTaskTypeIds.isEmpty && _taskTypeModel.isNotEmpty) {
        initializeSelectedTaskTypes(notify: false);
      }

      // 5. Construct Tasks payload string
      String tasksPayload = _selectedTaskTypeIds
          .map((id) => id.split('_').first)
          .where((s) => s.isNotEmpty && s != '0')
          .join(",");

      // Secondary Fallback: If still empty but _taskTypeModel is not empty, extract directly
      if (tasksPayload.isEmpty && _taskTypeModel.isNotEmpty) {
        tasksPayload = _taskTypeModel
            .map((t) => t.taskTypeId.toString())
            .where((s) => s.isNotEmpty && s != '0')
            .join(",");
      }

      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      // Extract location data
      String location = locationData?['address'] ?? "";
      double latitude = locationData?['latitude'] ?? 0.0;
      double longitude = locationData?['longitude'] ?? 0.0;

      // Build TaskUsers list - ONLY where user is selected
      List<Map<String, dynamic>> taskUsers = _taskTypeToUserMap.entries
          .where((entry) => _selectedTaskTypeIds.contains(entry.key))
          .map((entry) => {
                "task_type_id": int.tryParse(entry.key.split('_').first) ?? 0,
                "to_user_id": entry.value,
              })
          .toList();

      List<Map<String, dynamic>> customFieldsData = [];
      if (customFieldTaskStatusKey.currentState != null) {
        final fieldValues =
            customFieldTaskStatusKey.currentState!.getFieldValues();

        customFieldsData = fieldValues.map((field) => field.toJson()).toList();
      }

      final response = await HttpRequest.httpPostRequest(
          endPoint: HttpUrls.changeTaskStatus,
          bodyData: {
            "Task_Id": taskId,
            "Location": location,
            "Latitude": latitude,
            "Longitude": longitude,
            "Status_Id": statusModel.statusId,
            "Status_Name": statusModel.statusName,
            "By_User_Id": userId,
            "Description": descriptionController.text,
            "Remarks": remarksController.text,
            // "Next_FollowUp_Date":
            //     DateFormat('yyyy-MM-dd').format(DateTime.now()),
            "Next_FollowUp_Date":
                (statusModel.followup == 1 || statusModel.viewDateFollowup == 1)
                    ? followUpDateController.text.toyyyymmdd()
                    : "",
            "Followup_Time":
                statusModel.isTime == 1 ? followUpTimeController.text : "",
            "Tasks": tasksPayload,
            "CustomFields": customFieldsData,
            "flow_id": _flowId,
            "Sub_Status_Id": subStatus?.subStatusId,
            "Sub_Status_Name": subStatus?.subStatusName,
            "sub_status_id": subStatus?.subStatusId,
            "sub_status_name": subStatus?.subStatusName,
            "Sub_Status": subStatus != null ? [subStatus.toJson()] : null,
            "TaskUsers": taskUsers,
            "Task_Files": audioFiles ?? [],
          });

      if (response?.statusCode == 200) {
        final data = response?.data;

        if (data != null) {
          bool isSuccess = data["success"];
          if (isSuccess) {
            final String? updatedFollowUp =
                (statusModel.followup == 1 || statusModel.viewDateFollowup == 1)
                    ? (followUpDateController.text.trim().isNotEmpty
                        ? followUpDateController.text.toyyyymmdd()
                        : null)
                    : null;
            final int taskIdx =
                _taskReport.indexWhere((t) => t.taskId == taskId);
            if (taskIdx != -1) {
              _taskReport[taskIdx] = _taskReport[taskIdx].copyWith(
                taskStatusId: statusModel.statusId,
                taskStatusName: statusModel.statusName,
                colorCode: statusModel.colorCode,
                nextFollowupDate: updatedFollowUp,
              );
            }
            clearProcessFlowData(clearTextFields: true, notify: true);
            try {
              final dbProvider =
                  Provider.of<DashboardProvider>(context, listen: false);
              dbProvider.clearDashboardFlags();
              dbProvider.getTaskInfoDashBoard(context,
                  isSilent: true, shouldNotify: true);
            } catch (_) {}
          }
          return isSuccess;
        } else {
          return false;
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Server Error')),
          );
        }
      }
      return false;
    } catch (e) {
      print('Exception occurred: $e');
      if (e.toString().contains("Server timeout")) {
        rethrow;
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred')),
        );
      }
      return false;
    }
  }

  Future<bool> saveTaskData(
      BuildContext context,
      int userId,
      int taskId,
      String taskName,
      bool isRepeating,
      TextEditingController durationController,
      TextEditingController endDateController) async {
    try {
      final bodyData = {
        "Task_Id": taskId,
        "Task_name": taskName,
        "User_Id": userId,
        "Task_date": DateFormat('yyyy-MM-dd').format(DateTime.now()),
        "Is_Repeating_Task": isRepeating,
        "Duration": durationController.text,
        "End_Date": endDateController.text,
      };
      print('=== TaskPageProvider: HTTP POST Request Body ===');
      print(bodyData);
      print('================================================');
      final response = await HttpRequest.httpPostRequest(
          endPoint: HttpUrls.saveTaskData, bodyData: bodyData);

      if (response?.statusCode == 200) {
        final data = response?.data;

        if (data != null) {
          bool isSuccess = data["success"];
          return isSuccess;
        } else {
          return false;
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
      return false;
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      return false;
    }
  }

  Future<void> getTaskData(String taskId, BuildContext context) async {
    try {
      final response = await HttpRequest.httpGetRequest(
          endPoint: '${HttpUrls.getTaskData}/$taskId');

      if (response.statusCode == 200) {
        final data = response.data;
        _taskData = (data as List<dynamic>)
            .map((item) => TaskReportModel.fromJson(item))
            .toList();
        notifyListeners();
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

  Future<void> fetchTaskHistory(int userDetailsId, int taskId) async {
    try {
      _isHistoryLoading = true;
      notifyListeners();

      String isDate =
          (_fromDateS.isNotEmpty || _toDateS.isNotEmpty) ? "1" : "0";

      final response = await HttpRequest.httpGetRequest(
        endPoint:
            '${HttpUrls.getTaskHistory}?User_Details_Id=$userDetailsId&Task_Id=$taskId&Is_Date=$isDate&Fromdate=$_fromDateS&Todate=$_toDateS',
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final list = data['data'] ?? [];

        _taskHistoryList =
            (list as List).map((e) => TaskHistoryModel.fromJson(e)).toList();
      } else {
        _taskHistoryList = [];
      }
    } catch (e) {
      _taskHistoryList = [];
    } finally {
      _isHistoryLoading = false;
      notifyListeners();
    }
  }

  //Status Dialogue
  Future<bool> updateTaskData(
    BuildContext context,
    String statusName,
  ) async {
    try {
      final bodyData = {
        "Task_status": statusName,
      };
      print('=== TaskPageProvider: HTTP POST Request Body ===');
      print(bodyData);
      print('================================================');
      final response = await HttpRequest.httpPostRequest(
          endPoint: HttpUrls.updateTaskData, bodyData: bodyData);

      if (response?.statusCode == 200) {
        final data = response?.data;

        if (data != null) {
          bool isSuccess = data["success"];
          return isSuccess;
        } else {
          return false;
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
      return false;
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      return false;
    }
  }

  Future<void> getSearchTaskReportNoContext() async {
    try {
      if (_Status.isEmpty || _Status == 'null') {
        _Status = '0';
      }
      String isDate = "0";
      if (_fromDateS.isEmpty && _toDateS.isEmpty) {
        isDate = "0";
        if (_fromDateS.isEmpty) {
          _fromDateS = "2024-01-01";
        }
        if (_toDateS.isEmpty) {
          _toDateS = "2024-01-01";
        }
      } else {
        isDate = "1";
      }
      print(_fromDateS);
      print(_toDateS);
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      String toUserId = (_selectedUser ?? 0).toString();

      final response = await HttpRequest.httpGetRequest(
          endPoint:
              '${HttpUrls.searchTaskReport}?Customer_Name=$_Search&Task_Status_Id=$_Status&To_User=$toUserId&Is_Date=$isDate&Fromdate=$_fromDateS&Todate=$_toDateS&Task_Type_Id=$_TaskType');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          // log(data.toString());

          _taskReport = (data as List<dynamic>)
              .map((item) => TaskReportModel.fromJson(item))
              .toList();

          notifyListeners();
        }
      } else {}
    } catch (e) {
      print('Exception occurred: $e');
    }
  }

  void duplicateTask(int index) {
    if (index >= 0 && index < _taskTypeModel.length) {
      final original = _taskTypeModel[index];
      final duplicate = original.copyWithNewUniqueId();
      _taskTypeModel.insert(index + 1, duplicate);
      if (duplicate.uniqueId != null) {
        _selectedTaskTypeIds.add(duplicate.uniqueId!);
      }
      notifyListeners();
    }
  }

  void toggleTaskTypeSelection(String uniqueId) {
    if (_selectedTaskTypeIds.contains(uniqueId)) {
      _selectedTaskTypeIds.remove(uniqueId);
    } else {
      _selectedTaskTypeIds.add(uniqueId);
      try {
        final selectedType = _taskTypeModel.firstWhere(
          (t) => (t.uniqueId ?? t.taskTypeId.toString()) == uniqueId,
        );
        followUpDateController.text = DateFormat('dd MMM yyyy')
            .format(DateTime.now().add(Duration(days: selectedType.duration)));
      } catch (e) {
        debugPrint("Error updating follow-up date in toggle: $e");
      }
    }
    print(_selectedTaskTypeIds);
    notifyListeners();
  }

  void initializeSelectedTaskTypes({bool notify = true}) {
    // Clear any existing selections
    _selectedTaskTypeIds.clear();

    // Add all task type IDs to the selected list
    for (var task in _taskTypeModel) {
      _selectedTaskTypeIds.add(task.uniqueId ?? task.taskTypeId.toString());
    }

    if (notify) notifyListeners();
  }

  //
  Future<void> fetchTaskTypes(int tasktypeId, int statusId, int customerId,
      int enquiryForId, BuildContext context) async {
    _lastTaskTypeId = tasktypeId;
    _lastStatusId = statusId;
    _lastCustomerId = customerId;
    _lastEnquiryForId = enquiryForId;
    _hasFetchedProcessFlow = false;
    _isFetchingTaskTypes = true;
    final int requestId = ++_processFlowRequestId;
    notifyListeners();

    final future = _fetchTaskTypesInternal(
        tasktypeId, statusId, customerId, enquiryForId, context,
        requestId: requestId);
    _activeFetchTaskTypesFuture = future;
    try {
      await future;
    } finally {
      if (_activeFetchTaskTypesFuture == future) {
        _activeFetchTaskTypesFuture = null;
        _isFetchingTaskTypes = false;
        notifyListeners();
      }
    }
  }

  void _applyProcessFlowResponse(dynamic data, BuildContext context,
      {bool preserveCustomFieldsIfEmpty = false}) {
    if (data == null || data is! Map<String, dynamic>) {
      return;
    }
    _hasFetchedProcessFlow = true;

    _selectedTaskTypeIds.clear();
    final newData = data['data'] ?? data['task_types'] ?? [];
    final documentData =
        data['document_types'] ?? data['documents'] ?? [];
    final statusData = data['mandatory_status'] ?? [];
    final formsData = data['forms'] ?? [];

    dynamic customFieldData = data['show_custom_field'] ??
        data['show_custom_fields'] ??
        data['custom_fields'];
    if (customFieldData == null ||
        (customFieldData is List && customFieldData.isEmpty)) {
      for (final entry in data.entries) {
        final k = entry.key.toString().toLowerCase().replaceAll('_', '');
        if (k == 'showcustomfield' ||
            k == 'showcustomfields' ||
            k == 'customfields' ||
            k == 'customfield') {
          if (entry.value is List && (entry.value as List).isNotEmpty) {
            customFieldData = entry.value;
            break;
          }
        }
      }
    }

    final flowDetails = data['flow_details'];
    final enquiry = data['enquiry'] ?? [];
    if (flowDetails is Map) {
      _flowId = flowDetails['FlowId'] ?? flowDetails['flow_id'] ?? 0;
      final msg = flowDetails['message'];
      if (msg != null &&
          msg.toString().trim().isNotEmpty &&
          msg.toString().trim().toLowerCase() != 'null') {
        _processFlowMessage = msg.toString().trim();
      } else {
        _processFlowMessage = null;
      }
    } else if (enquiry is List && enquiry.isNotEmpty) {
      final firstEnquiry = enquiry.first;
      if (firstEnquiry is Map) {
        _flowId = firstEnquiry['FlowId'] ?? firstEnquiry['flow_id'] ?? 0;
        final msg = firstEnquiry['message'];
        if (msg != null &&
            msg.toString().trim().isNotEmpty &&
            msg.toString().trim().toLowerCase() != 'null') {
          _processFlowMessage = msg.toString().trim();
        } else {
          _processFlowMessage = null;
        }
      } else {
        _flowId = 0;
        _processFlowMessage = null;
      }
    } else {
      _flowId = 0;
      _processFlowMessage = null;
    }
    print(
        "FlowId: ${_flowId.toString()} | ProcessFlowMessage: $_processFlowMessage");

    debugPrint("DEBUG: Process flow received ${formsData.length} forms");

    try {
      final dropDownProvider =
          Provider.of<DropDownProvider>(context, listen: false);
      _taskTypeModel = (newData as List<dynamic>).map((item) {
        if (item is Map<String, dynamic>) {
          final tId = item["Task_Type_Id"] ?? item["task_type_id"];
          final master = dropDownProvider.taskType.firstWhere(
            (t) => t.taskTypeId == tId,
            orElse: () => TaskTypeModel.fromJson(item),
          );
          if (master.taskTypeId == tId) {
            final mergedJson = master.toJson();
            item.forEach((k, v) {
              if (v != null) mergedJson[k] = v;
            });
            if (item["Show_User"] == null && item["show_user"] == null) {
              mergedJson["Show_User"] = master.showUser;
            }
            if (item["Department_Ids"] == null &&
                item["department_id"] == null &&
                item["department_ids"] == null) {
              mergedJson["Department_Ids"] = master.departmentIds;
            }
            if (item["Branch_Ids"] == null &&
                item["branch_id"] == null &&
                item["branch_ids"] == null) {
              mergedJson["Branch_Ids"] = master.branchIds;
            }
            if (item["Duration"] == null && item["duration"] == null) {
              mergedJson["Duration"] = master.duration;
            }
            return TaskTypeModel.fromJson(mergedJson);
          }
        }
        return TaskTypeModel.fromJson(item);
      }).toList();
    } catch (_) {
      _taskTypeModel = (newData as List<dynamic>)
          .map((item) => TaskTypeModel.fromJson(item))
          .toList();
    }

    initializeSelectedTaskTypes(notify: false); // deafult checkbox

    for (var task in _taskTypeModel) {
      final taskKey = task.uniqueId ?? task.taskTypeId.toString();
      final uId = task.userDetailsId ?? task.userId;
      if (uId != null && uId > 0) {
        _taskTypeToUserMap[taskKey] = uId;
      }
    }

    if (_taskTypeModel.isNotEmpty) {
      followUpDateController.text = DateFormat('dd MMM yyyy').format(
          DateTime.now()
              .add(Duration(days: _taskTypeModel.first.duration)));
    }

    _documentTypeModel = (documentData as List<dynamic>)
        .map((item) => DocumentTypeModel.fromJson(item))
        .toList();

    _statusData = (statusData as List<dynamic>)
        .map((item) => MandatoryStatusModel.fromJson(item))
        .toList();

    if (customFieldData is List && customFieldData.isNotEmpty) {
      _showCustomFields = (customFieldData as List)
          .map((e) => CustomFieldByStatusId.fromJson(e))
          .toList();
    } else if (!preserveCustomFieldsIfEmpty) {
      _showCustomFields = [];
    }

    // Update forms in FormProvider if present
    if (context.mounted) {
      try {
        final formProvider = Provider.of<FormProvider>(context, listen: false);
        formProvider.setCustomerForms(data);
      } catch (e) {
        debugPrint("Error updating customer forms: $e");
      }
    }
  }

  Future<void> _fetchTaskTypesInternal(int tasktypeId, int statusId,
      int customerId, int enquiryForId, BuildContext context,
      {required int requestId}) async {
    _lastFetchPayload = "";
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      if (requestId != _processFlowRequestId) return;
      String userId = preferences.getString('userId') ?? "";
      _loginUserId = userId;

      final Map<String, dynamic> queryParams = {
        "Task_Type_Id": tasktypeId,
        "Customer_Id": customerId,
        "Status_Id": statusId,
        "Login_User_Id": userId,
        "Enquiry_For_Id": enquiryForId,
      };

      final response = await HttpRequest.httpGetRequest(
        endPoint: HttpUrls.getTaskTypesOfProcessFlow,
        bodyData: queryParams,
      );

      if (requestId != _processFlowRequestId) return;

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          _applyProcessFlowResponse(data, context,
              preserveCustomFieldsIfEmpty: false);
        }
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      debugPrint('Exception occurred in _fetchTaskTypesInternal: $e');
      if (requestId == _processFlowRequestId && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred')),
        );
      }
    }
  }

  Future<void> fetchTaskTypesWithCustomFields(int tasktypeId, int statusId,
      int customerId, int enquiryForId, BuildContext context,
      {bool forceRefresh = false}) async {
    _lastTaskTypeId = tasktypeId;
    _lastStatusId = statusId;
    _lastCustomerId = customerId;
    _lastEnquiryForId = enquiryForId;
    _isFetchingTaskTypes = true;
    final int requestId = ++_processFlowRequestId;
    notifyListeners();

    final future = _fetchTaskTypesWithCustomFieldsInternal(
        tasktypeId, statusId, customerId, enquiryForId, context,
        forceRefresh: forceRefresh, requestId: requestId);
    _activeFetchTaskTypesFuture = future;
    try {
      await future;
    } finally {
      if (_activeFetchTaskTypesFuture == future) {
        _activeFetchTaskTypesFuture = null;
        _isFetchingTaskTypes = false;
        notifyListeners();
      }
    }
  }

  Future<void> _fetchTaskTypesWithCustomFieldsInternal(
      int tasktypeId,
      int statusId,
      int customerId,
      int enquiryForId,
      BuildContext context,
      {bool forceRefresh = false,
      required int requestId}) async {

    // Check if there are custom fields with is_checked == 1
    final checkedFields = _showCustomFields
        .where((cf) => cf.isChecked == 1 && cf.customFieldId != null)
        .toList();

    if (checkedFields.isEmpty) {
      if (forceRefresh) {
        return fetchTaskTypes(
            tasktypeId, statusId, customerId, enquiryForId, context);
      }
      return;
    }

    final settingsProvider =
        Provider.of<SettingsProvider>(context, listen: false);
    final bool isCombinationFlow =
        settingsProvider.processFlowCombination == 1;

    if (isCombinationFlow) {
      // Sort ascending by custom_field_id: smallest id first (e.g. 1 then 2 then 3, 384 then 385)
      checkedFields.sort((a, b) => a.customFieldId!.compareTo(b.customFieldId!));

      final fieldValues =
          customFieldTaskStatusKey.currentState?.getFieldValues() ?? [];

      final List<String> combinationParts = ["$tasktypeId", "$statusId"];
      bool hasAnyCheckedFieldSelected = false;

      for (final field in checkedFields) {
        final fv = fieldValues.firstWhere(
          (v) => v.customFieldId == field.customFieldId,
          orElse: () =>
              FieldValueModel(customFieldId: field.customFieldId, value: ''),
        );
        final valStr = (fv.value ?? '').trim();
        if (valStr.isEmpty) continue;

        int? slno;
        if (field.dropdownValues != null && field.dropdownValues!.isNotEmpty) {
          for (int i = 0; i < field.dropdownValues!.length; i++) {
            final item = field.dropdownValues![i];
            final itemVal = (item.dropdownValue ?? '').trim().toLowerCase();
            final itemId =
                (item.dropdownId ?? '').toString().trim().toLowerCase();
            if (itemVal == valStr.toLowerCase() ||
                itemId == valStr.toLowerCase()) {
              slno = item.slno ?? (i + 1);
              break;
            }
          }
        } else {
          slno = int.tryParse(valStr);
        }

        if (slno != null) {
          hasAnyCheckedFieldSelected = true;
          combinationParts.add("${field.customFieldId}");
          combinationParts.add("$slno");
        }
      }

      if (hasAnyCheckedFieldSelected) {
        final combination = combinationParts.join("-");
        if (!forceRefresh && combination == _lastFetchPayload) {
          return;
        }
        _lastFetchPayload = combination;

        try {
          final Map<String, dynamic> queryParams = {
            "combination": combination,
            if (customerId > 0) "Customer_Id": customerId,
          };

          final response = await HttpRequest.httpGetRequest(
            endPoint: HttpUrls.getFlowByCustomFieldCombination,
            bodyData: queryParams,
          );

          if (requestId != _processFlowRequestId) return;

          if (response.statusCode == 200) {
            final data = response.data;
            if (data != null) {
              _applyProcessFlowResponse(data, context,
                  preserveCustomFieldsIfEmpty: true);
            }
          } else if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Server Error')),
            );
          }
        } catch (e) {
          debugPrint('Exception occurred in custom field combination: $e');
          if (requestId == _processFlowRequestId && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('An error occurred')),
            );
          }
        }
        return;
      } else {
        if (forceRefresh) {
          return fetchTaskTypes(
              tasktypeId, statusId, customerId, enquiryForId, context);
        }
        return;
      }
    } else {
      // Permission 78 == 0 or absent: Call process_flow/Get_Task_Types_Of_Process_Flow_With_Custom_Field
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      List<Map<String, dynamic>> customFieldsData = [];
      if (customFieldTaskStatusKey.currentState != null) {
        final fieldValues =
            customFieldTaskStatusKey.currentState!.getFieldValues();
        customFieldsData = fieldValues.map((field) => field.toJson()).toList();
      }

      final cacheKey =
          "$tasktypeId|$statusId|$customerId|$enquiryForId|$customFieldsData";
      if (!forceRefresh && cacheKey == _lastFetchPayload) {
        return;
      }
      _lastFetchPayload = cacheKey;

      try {
        final Map<String, dynamic> queryParams = {
          "Task_Type_Id": tasktypeId,
          "Status_Id": statusId,
          if (customerId > 0) "Customer_Id": customerId,
          if (userId.isNotEmpty) "Login_User_Id": userId,
          if (enquiryForId > 0) "Enquiry_For_Id": enquiryForId,
          "Custom_Fields": customFieldsData,
        };

        final response = await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.getTaskTypesOfProcessFlowWithCustomFields,
          bodyData: queryParams,
        );

        if (requestId != _processFlowRequestId) return;

        if (response.statusCode == 200) {
          final data = response.data;
          if (data != null) {
            _applyProcessFlowResponse(data, context,
                preserveCustomFieldsIfEmpty: true);
          }
        } else if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Server Error')),
          );
        }
      } catch (e) {
        debugPrint('Exception occurred in custom field process flow: $e');
        if (requestId == _processFlowRequestId && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('An error occurred')),
          );
        }
      }
      return;
    }
  }

  Future<void> updateTaskPriority(
      {required BuildContext context,
      required int taskId,
      required int priorityId}) async {
    try {
      final response = await HttpRequest.httpPostRequest(
          endPoint: HttpUrls.updateTaskPriority,
          bodyData: {"Task_Id_": taskId, "Priority_Id_": priorityId});

      if (response != null && response.statusCode == 200) {
        await searchTaskByCustomer(context, isShowLoader: false);
      }
    } catch (e) {
      print('Error converting lead: $e');
    }
  }

  Future<bool> transferTasks(
      {required List<int> taskIds, required int toUserId}) async {
    try {
      final response = await HttpRequest.httpPostRequest(
        endPoint: HttpUrls.transferTasks,
        bodyData: {
          "Task_Ids": taskIds,
          "To_User_Id": toUserId,
        },
      );

      if (response != null &&
          (response.statusCode == 200 || response.statusCode == 201)) {
        return true;
      }
      return false;
    } catch (e) {
      print('Error transferring tasks: $e');
      return false;
    }
  }
  
  bool _isDashboardStatus = false;
  bool get isDashboardStatus => _isDashboardStatus;

  void clearDashboardStatusFlag() {
    _isDashboardStatus = false;
  }

  void setDashboardStatus(int statusId) {
    _selectedStatus = statusId;
    _selectedStatusIds = [statusId];
    _Status = statusId == 0 ? '0' : statusId.toString();

    _pageIndex = 1;
    _pageSize = 20;
    _totalSize = 0;
    _totalPages = 1;

    _taskData.clear();
    _taskReport.clear();

    _isDashboardStatus = true;

    debugPrint('Dashboard Task Status: $_selectedStatusIds');

    notifyListeners();
  }

  // Task Date filter (separate from Follow-up Date)
  DateTime? _taskFromDate;
  DateTime? _taskToDate;
  String _formattedTaskFromDate = '';
  String _formattedTaskToDate = '';
  String get formattedTaskFromDate => _formattedTaskFromDate;
  String get formattedTaskToDate => _formattedTaskToDate;
  DateTime? get taskFromDate => _taskFromDate;
  DateTime? get taskToDate => _taskToDate;
  String _taskFromDateS = '';
  String _taskToDateS = '';
  String get taskFromDateS => _taskFromDateS;
  String get taskToDateS => _taskToDateS;
  int? _selectedTaskDateFilterIndex;
  int? get selectedTaskDateFilterIndex => _selectedTaskDateFilterIndex;

// ---------- Task Date filter methods ----------
  void selectTaskDateFilterOption(int? index) {
    if (index == null) {
      _selectedTaskDateFilterIndex = null;
      _taskFromDate = null;
      _taskToDate = null;
      _formattedTaskFromDate = '';
      _formattedTaskToDate = '';
      _taskFromDateS = '';
      _taskToDateS = '';
    } else {
      _selectedTaskDateFilterIndex = index;
      formatTaskDate();
    }
    notifyListeners();
  }

  void setTaskDateFilter(String title) {
    final now = DateTime.now();
    switch (title) {
      case 'Yesterday':
        _taskFromDate = now.subtract(const Duration(days: 1));
        _taskToDate = now.subtract(const Duration(days: 1));
        break;
      case 'Today':
        _taskFromDate = now;
        _taskToDate = now;
        break;
      case 'Tomorrow':
        _taskFromDate = now.add(const Duration(days: 1));
        _taskToDate = now.add(const Duration(days: 1));
        break;
      case 'This Week':
        _taskFromDate = now.subtract(Duration(days: now.weekday - 1));
        _taskToDate = now.add(Duration(days: 7 - now.weekday));
        break;
      case 'This Month':
        _taskFromDate = DateTime(now.year, now.month, 1);
        _taskToDate = DateTime(now.year, now.month + 1, 0);
        break;
      case 'Last Month':
        _taskFromDate = DateTime(now.year, now.month - 1, 1);
        _taskToDate = DateTime(now.year, now.month, 0);
        break;
      default:
        _taskFromDate = null;
        _taskToDate = null;
        break;
    }
    notifyListeners();
  }

  void setTaskFromDate(DateTime date) {
    _taskFromDate = date;
    _selectedTaskDateFilterIndex = -1;
    formatTaskDate();
    notifyListeners();
  }

  void setTaskToDate(DateTime date) {
    _taskToDate = date;
    _selectedTaskDateFilterIndex = -1;
    formatTaskDate();
    notifyListeners();
  }

  void formatTaskDate() {
    _formattedTaskFromDate = _taskFromDate != null
        ? DateFormat('yyyy-MM-dd').format(_taskFromDate!)
        : '';
    _formattedTaskToDate = _taskToDate != null
        ? DateFormat('yyyy-MM-dd').format(_taskToDate!)
        : '';
  }

  Future<void> selectTaskDate(BuildContext context, bool isFromDate) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: isFromDate
          ? (_taskFromDate ?? DateTime.now())
          : (_taskToDate ?? DateTime.now()),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (pickedDate != null) {
      if (isFromDate) {
        setTaskFromDate(pickedDate);
      } else {
        setTaskToDate(pickedDate);
      }
    }
    notifyListeners();
  }

  void applyTaskDateFilter() {
    formatTaskDate();
    _taskFromDateS = _formattedTaskFromDate;
    _taskToDateS = _formattedTaskToDate;
    notifyListeners();
  }
}
