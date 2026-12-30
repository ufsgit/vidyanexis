import 'package:flutter/material.dart';
import 'package:vidyanexis/core/bloc/base_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vidyanexis/controller/models/overdue_task_status_model.dart';
import 'package:vidyanexis/http/http_requests.dart';
import 'package:vidyanexis/http/http_urls.dart';

class OverdueTaskStatusProvider extends BaseControllerCubit {
  int _overdueCount = 0;
  int get overdueCount => _overdueCount;

  String _reminderMessage = '';
  String get reminderMessage => _reminderMessage;

  List<OverdueTaskStatusModel> _allReports = [];
  List<OverdueTaskStatusModel> get allReports => _allReports;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isFilter = false;
  bool get isFilter => _isFilter;

  int? _selectedTaskTypeId = 0;
  int? get selectedTaskTypeId => _selectedTaskTypeId;

  int? _selectedToUserId = 0;
  int? get selectedToUserId => _selectedToUserId;

  int? _selectedDepartmentId = 0;
  int? get selectedDepartmentId => _selectedDepartmentId;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  int _currentPage = 1;
  final int _pageSize = 20;

  int get currentPage => _currentPage;
  int get pageSize => _pageSize;

  void toggleFilter() {
    _isFilter = !_isFilter;
    notifyListeners();
  }

  void setTaskTypeId(int? id, BuildContext context) {
    _selectedTaskTypeId = id ?? 0;
    _currentPage = 1;
    notifyListeners();
    fetchOverdueTasksStatus(context);
  }

  void setToUserId(int? id, BuildContext context) {
    _selectedToUserId = id ?? 0;
    _currentPage = 1;
    notifyListeners();
    fetchOverdueTasksStatus(context);
  }

  void setDepartmentId(int? id, BuildContext context) {
    _selectedDepartmentId = id ?? 0;
    _currentPage = 1;
    notifyListeners();
    fetchOverdueTasksStatus(context);
  }

  void setSearchQuery(String query) {
    _searchQuery = query.trim().toLowerCase();
    _currentPage = 1;
    notifyListeners();
  }

  void resetFilters(BuildContext context) {
    _selectedTaskTypeId = 0;
    _selectedToUserId = 0;
    _selectedDepartmentId = 0;
    _searchQuery = '';
    _currentPage = 1;
    notifyListeners();
    fetchOverdueTasksStatus(context);
  }

  List<OverdueTaskStatusModel> get filteredReports {
    return _allReports.where((item) {
      if (_selectedTaskTypeId != null && _selectedTaskTypeId != 0) {
        if (item.taskTypeId != null && item.taskTypeId != _selectedTaskTypeId) {
          return false;
        }
      }

      if (_selectedToUserId != null && _selectedToUserId != 0) {
        if (item.toUserId != null && item.toUserId != _selectedToUserId) {
          return false;
        }
      }

      if (_selectedDepartmentId != null && _selectedDepartmentId != 0) {
        if (item.departmentId != null &&
            item.departmentId != _selectedDepartmentId) {
          return false;
        }
      }

      if (_searchQuery.isEmpty) return true;

      final customer = (item.customerName ?? '').toLowerCase();
      final taskType = (item.taskTypeName ?? '').toLowerCase();
      final user = (item.toUserName ?? '').toLowerCase();
      final status = (item.taskStatusName ?? '').toLowerCase();
      final taskId = (item.taskId?.toString() ?? '').toLowerCase();
      final masterId = (item.taskMasterId?.toString() ?? '').toLowerCase();
      final remark = (item.remark ?? '').toLowerCase();

      return customer.contains(_searchQuery) ||
          taskType.contains(_searchQuery) ||
          user.contains(_searchQuery) ||
          status.contains(_searchQuery) ||
          taskId.contains(_searchQuery) ||
          masterId.contains(_searchQuery) ||
          remark.contains(_searchQuery);
    }).toList();
  }

  List<OverdueTaskStatusModel> get paginatedReports {
    final filtered = filteredReports;
    final startIndex = (_currentPage - 1) * _pageSize;
    if (startIndex >= filtered.length) {
      return [];
    }
    final endIndex = (startIndex + _pageSize > filtered.length)
        ? filtered.length
        : startIndex + _pageSize;
    return filtered.sublist(startIndex, endIndex);
  }

  int get totalCount => filteredReports.length;

  int get startLimit =>
      totalCount == 0 ? 0 : ((_currentPage - 1) * _pageSize) + 1;

  int get endLimit {
    final computed = _currentPage * _pageSize;
    return (computed < totalCount) ? computed : totalCount;
  }

  bool get hasNextPage => (_currentPage * _pageSize) < totalCount;
  bool get hasPreviousPage => _currentPage > 1;

  void fetchNextPage() {
    if (hasNextPage) {
      _currentPage++;
      notifyListeners();
    }
  }

  void fetchPreviousPage() {
    if (hasPreviousPage) {
      _currentPage--;
      notifyListeners();
    }
  }

  /// Fetches the count from `task/Get_Overdue_Task_Status_Count`.
  /// Returns the parsed count (0 if null, 0, or on error).
  Future<int> fetchOverdueTaskStatusCount() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      if (token.isEmpty) {
        return 0;
      }

      final response = await HttpRequest.httpGetRequest(
        endPoint: HttpUrls.getOverdueTaskStatusCount,
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        int parsedCount = 0;
        String parsedMessage = '';

        if (data is Map) {
          final dynamic rawCount = data['Total_Overdue_Tasks'] ??
              data['total_overdue_tasks'] ??
              data['TotalOverdueTasks'] ??
              data['count'];
          if (rawCount is int) {
            parsedCount = rawCount;
          } else if (rawCount is num) {
            parsedCount = rawCount.toInt();
          } else if (rawCount != null) {
            parsedCount = int.tryParse(rawCount.toString().trim()) ?? 0;
          }

          final dynamic rawMsg = data['message'] ?? data['Message'];
          if (rawMsg != null && rawMsg.toString().trim().isNotEmpty) {
            parsedMessage = rawMsg.toString().trim();
          }
        }

        _overdueCount = parsedCount;
        _reminderMessage = parsedMessage.isNotEmpty
            ? parsedMessage
            : 'You have $parsedCount overdue task status reminders. Please check and update them.';
        notifyListeners();
        return _overdueCount;
      }
    } catch (e) {
      debugPrint('Error fetching overdue task status count: $e');
    }
    return 0;
  }

  /// Fetches the detailed list from `task/Get_Overdue_Tasks_Status`.
  Future<void> fetchOverdueTasksStatus(BuildContext context) async {
    _isLoading = true;
    notifyListeners();

    try {
      final Map<String, dynamic> queryParams = {};
      if (_selectedTaskTypeId != null && _selectedTaskTypeId != 0) {
        queryParams['Task_Type_Id'] = _selectedTaskTypeId;
      }
      if (_selectedToUserId != null && _selectedToUserId != 0) {
        queryParams['To_User'] = _selectedToUserId;
        queryParams['User_Id'] = _selectedToUserId;
      }
      if (_selectedDepartmentId != null && _selectedDepartmentId != 0) {
        queryParams['Department_Id'] = _selectedDepartmentId;
      }

      final response = await HttpRequest.httpGetRequest(
        endPoint: HttpUrls.getOverdueTasksStatus,
        bodyData: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        List<dynamic>? rawList;

        if (data is List) {
          rawList = data;
        } else if (data is Map) {
          if (data['data'] != null && data['data'] is List) {
            rawList = data['data'] as List<dynamic>;
          } else if (data['Data'] != null && data['Data'] is List) {
            rawList = data['Data'] as List<dynamic>;
          } else if (data['results'] != null && data['results'] is List) {
            rawList = data['results'] as List<dynamic>;
          }
        }

        if (rawList != null) {
          _allReports = rawList
              .map((item) => OverdueTaskStatusModel.fromJson(
                  item as Map<String, dynamic>))
              .toList();
          _overdueCount = _allReports.length;
        } else {
          _allReports = [];
        }
      } else {
        _allReports = [];
      }
    } catch (e) {
      debugPrint('Error fetching overdue tasks status report: $e');
      _allReports = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

