import 'package:flutter/material.dart';
import 'package:vidyanexis/core/bloc/base_cubit.dart';
import 'package:intl/intl.dart';
import 'package:vidyanexis/controller/models/dashboard_count_model.dart';
import 'package:vidyanexis/controller/models/dashboard_info_model.dart';
import 'package:vidyanexis/controller/models/dashboard_task_model.dart';
import 'package:vidyanexis/controller/models/follow_up_summary_model.dart';
import 'package:vidyanexis/controller/models/lead_conversion_model.dart';
import 'package:vidyanexis/controller/models/lead_progress_model.dart';
import 'package:vidyanexis/controller/models/search_leads_model.dart';
import 'package:vidyanexis/controller/models/task_allocation_model.dart';
import 'package:vidyanexis/controller/models/work_report_summary_model.dart';
import 'package:vidyanexis/controller/models/lead_enquiry_report_model.dart';
import 'package:vidyanexis/controller/models/customer_outstanding_summary_model.dart';
import 'package:vidyanexis/controller/models/day_wise_count_model.dart';
import 'package:vidyanexis/controller/models/task_count_summary_model.dart';
import 'package:vidyanexis/model/dashboard/user_activity_report_model.dart';
import 'package:vidyanexis/http/http_requests.dart';
import 'package:vidyanexis/http/http_urls.dart';
import 'package:vidyanexis/http/loader.dart';

import 'package:vidyanexis/controller/warrenty_report_provider.dart';
import 'package:vidyanexis/controller/travel_allowance_provider.dart';
import 'package:vidyanexis/controller/settings_provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';

// Top-level parsing functions for compute()
List<TaskInfoDashboardModel> _parseTaskInfo(List<dynamic> data) {
  return data.map((item) => TaskInfoDashboardModel.fromJson(item)).toList();
}

List<DayWiseCountModel> _parseDayWiseCount(List<dynamic> data) {
  return data.map((item) => DayWiseCountModel.fromJson(item)).toList();
}

DashBoardTaskModel _parseDashBoardTask(Map<String, dynamic> data) {
  return DashBoardTaskModel.fromJson(data);
}

List<DashBoardCountModel> _parseDashBoardCount(List<dynamic> data) {
  return data.map((item) => DashBoardCountModel.fromJson(item)).toList();
}

List<TaskTypeSummaryModel> _parseTaskCountSummary(List<dynamic> data) {
  final List<TaskTypeSummaryModel> result = [];
  final Map<String, TaskTypeSummaryModel> grouped = {};

  for (var item in data.whereType<Map<String, dynamic>>()) {
    if (item.containsKey('Status_Counts') || item.containsKey('status_counts')) {
      result.add(TaskTypeSummaryModel.fromJson(item));
    } else {
      final taskName = (item['Task_Type_Name'] ?? '').toString();
      if (!grouped.containsKey(taskName)) {
        grouped[taskName] = TaskTypeSummaryModel.fromJson(item);
      } else {
        final existing = grouped[taskName]!;
        existing.statusCounts.add(StatusCountModel.fromJson(item));
      }
    }
  }

  if (result.isNotEmpty) {
    return result;
  }
  return grouped.values.toList();
}

List<LeadCoversionChartModel> _parseLeadConversion(List<dynamic> data) {
  return data.map((item) => LeadCoversionChartModel.fromJson(item)).toList();
}

List<CountLeadCoversionChartModel> _parseLeadConversionCount(
    List<dynamic> data) {
  return data
      .map((item) => CountLeadCoversionChartModel.fromJson(item))
      .toList();
}

List<LeadProgressReportModel> _parseLeadProgress(List<dynamic> data) {
  return data.map((item) => LeadProgressReportModel.fromJson(item)).toList();
}

List<LeadEnquiryReportModel> _parseLeadEnquiry(List<dynamic> data) {
  return data.map((item) => LeadEnquiryReportModel.fromJson(item)).toList();
}

List<FollowUpSummaryModel> _parseFollowUpSummary(List<dynamic> data) {
  return data.map((item) => FollowUpSummaryModel.fromJson(item)).toList();
}

List<TaskAllocationSummaryModel> _parseTaskAllocationSummary(
    List<dynamic> data) {
  return data.map((item) => TaskAllocationSummaryModel.fromJson(item)).toList();
}

List<TaskAllocationStatusModel> _parseTaskAllocationStatus(List<dynamic> data) {
  return data.map((item) => TaskAllocationStatusModel.fromJson(item)).toList();
}

List<WorkSummaryReportModel> _parseWorkSummary(List<dynamic> data) {
  return data.map((item) => WorkSummaryReportModel.fromJson(item)).toList();
}

class DashboardProvider extends BaseControllerCubit {
  int _tabIndex = 0;
  int get tabIndex => _tabIndex;
  final Map<int, bool> _hoverStates = {};
  bool isDashBoardLoading = false;
  bool isLeadLoaded = false;
  bool isWorkLoaded = false;
  bool isCustomerLoaded = false;
  bool isTaskInfoLoaded = false;
  bool isDashboardCountLoaded = false;
  bool isWorkDashboardCountLoaded = false;
  bool isTaskOverviewLoaded = false;
  bool isAmcLoaded = false;
  bool isPaymentLoaded = false;
  bool isCustomerOutstandingSummaryLoaded = false;
  CustomerOutstandingSummaryModel? customerOutstandingSummary;
  bool isUserActivityLoaded = false;
  bool isAttendanceDashboardLoaded = false;
  bool isLeadFlowLoaded = false;
  bool isTaskCountSummaryLoaded = false;
  bool isTaskCountSummaryLoading = false;
  List<TaskCountSummaryModel> taskCountSummaryList = [];
  UserActivityReportModel? userActivityReport;
  String userActivityDateType = 'TaskType'; // Default or as per requirement

  String? selectedTaskFilterType;
  List<Map<String, dynamic>>? adminDashboardTasks;
  bool isAdminDashboardTasksLoading = false;

  void clearAdminDashboardTasks() {
    selectedTaskFilterType = null;
    adminDashboardTasks = null;
    notifyListeners();
  }

  String? selectedeLeadConversionValue;
  String? selectedeLeadProgressValue;
  String? selectedeTaskAllocationValue;
  String? selectedDashboardCountValue;

  /// keyword for lead dashboard count (New_Leads, Missed_Leads, Followup_Leads, Not_Interested, Transferred_Leads etc)
  String? selectedLeadCountKeyword;
  String? selectedWorkSummaryValue;
  String? selectedLeadEnquiryReportValue;
  List<LeadCoversionChartModel> conversionData = [];
  List<WorkSummaryReportModel> workSummaryReportModel = [];
  List<CountLeadCoversionChartModel> conversionCountData = [];
  List<LeadProgressReportModel> leadProgressReport = [];
  List<FollowUpSummaryModel> followUpSummaryData = [];
  List<TaskAllocationSummaryModel> taskAllocationSummaryData = [];
  List<TaskAllocationStatusModel> taskAllocationSummaryDataStatus = [];
  List<DashBoardCountModel> dashBoardCountModel = [];
  List<DashBoardCountModel> leadDashboardCountData = [];
  List<DashBoardCountModel> attendanceDashboardCountData = [];

  List<DayWiseCountModel> leadCountDayWise = [];
  List<DayWiseCountModel> conversionCountDayWise = [];

  List<dynamic> attendanceDetails = [];
  List<dynamic> loginStatusDetails = []; // Cache to look up original status
  bool isAttendanceDetailsLoading = false;
  String? selectedAttendanceKeyword;

  /// map from keyword string to count returned by Get_Lead_Dashboard
  final Map<String, int> leadCountMap = {};
  final List<RenvoltDashboardSection> renvoltDashboardSections = [];
  final Map<String, int> attendanceCountMap = {};
  List<SearchLeadModel> searchCustomer = [];
  List<dynamic> taskCount = [];
  List<dynamic> customersCount = [];
  List<TaskInfoDashboardModel> _taskInfoModel = [];
  List<TaskInfoDashboardModel> get taskInfoModel => _taskInfoModel;
  final List<DashBoardTaskModel> _dashBoardTasks = [];
  List<DashBoardTaskModel>? get dashBoardTasks => _dashBoardTasks;
  List<LeadEnquiryReportModel> leadEnquiryReport = [];
  bool isLeadEnquiryReportLoading = false;
  bool _isLoading = false;
  List<Department>? _departments;
  String? _errorMessage;

  // Getters
  bool get isLoading => _isLoading;
  List<Department>? get departments => _departments;
  String? get errorMessage => _errorMessage;
  int _selectedUser = 0;
  int get selectedUser => _selectedUser;

  // Pagination for Task Summary
  int _taskCurrentPage = 0;
  final int _taskItemsPerPage = 10;
  int _taskTotalCount = 0;
  int get taskCurrentPage => _taskCurrentPage;

  int get taskItemsPerPage => _taskItemsPerPage;

  // Total items from backend metadata
  int get taskTotalCount => _taskTotalCount;

  int get taskStartLimit {
    if (_taskInfoModel.isEmpty) return 0;
    return (_taskCurrentPage * _taskItemsPerPage) + 1;
  }

  int get taskEndLimit {
    int end = (_taskCurrentPage + 1) * _taskItemsPerPage;
    return end > _taskTotalCount ? _taskTotalCount : end;
  }

  List<TaskInfoDashboardModel> get pagedTaskInfoModel {
    return _taskInfoModel;
  }

  // Date filter properties
  int? _selectedDateFilterIndex;
  DateTime? _fromDate;
  DateTime? _toDate;
  String _formattedFromDate = '';
  String _formattedToDate = '';

  int? get selectedDateFilterIndex => _selectedDateFilterIndex;
  DateTime? get fromDate => _fromDate;
  DateTime? get toDate => _toDate;
  String get formattedFromDate => _formattedFromDate;
  String get formattedToDate => _formattedToDate;

  // Fetch dashboard task data
  Future<void> fetchDashBoardTaskData({bool shouldNotify = true}) async {
    _isLoading = true;
    _errorMessage = null;
    if (shouldNotify) notifyListeners();

    try {
      final response = await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.fetchDashBoardTaskData,
          bodyData: {
            "Fromdate": _formattedFromDate,
            "Todate": _formattedToDate,
            "Is_Date_Check": _formattedFromDate.isNotEmpty ? "1" : "0",
            "User": _selectedUser
          });

      if (response.statusCode == 200) {
        // Use compute for parsing heavy JSON
        final dashboardModel = await compute(
            _parseDashBoardTask, response.data as Map<String, dynamic>);

        if (dashboardModel.success == true) {
          _departments = dashboardModel.getDepartments();
          isTaskOverviewLoaded = true;
          _errorMessage = null;
        } else {
          _errorMessage = dashboardModel.message ?? 'Unknown error occurred';
          _departments = [];
        }
      } else {
        _errorMessage = 'Failed to load dashboard data: ${response.statusCode}';
        _departments = [];
      }
    } catch (error) {
      _errorMessage = 'Exception occurred: $error';
      _departments = [];
    }

    _isLoading = false;
    if (shouldNotify) notifyListeners();
  }

  Future<void> getTaskInfoDashBoard(BuildContext context,
      {bool shouldNotify = true,
      bool isPagination = false,
      bool isSilent = false}) async {
    try {
      // isDashBoardLoading = true;
      if (shouldNotify) notifyListeners();

      int pageIndex1 = (_taskCurrentPage * _taskItemsPerPage) + 1;
      int pageIndex2 = (_taskCurrentPage + 1) * _taskItemsPerPage;

      if (!isSilent) {
        Loader.showLoader(context);
      }

      final response = await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.getTaskInfoDashBoard,
          bodyData: {
            "Page_Index1": pageIndex1,
            "Page_Index2": pageIndex2,
            "Is_Task_Created": "1",
          });
      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null) {
          final dataitem = data['data'];

          // Use compute for heavy JSON parsing
          List<TaskInfoDashboardModel> tempData =
              await compute(_parseTaskInfo, dataitem as List<dynamic>);

          if (tempData.isNotEmpty) {
            // Check if last item is metadata (tp=2) to extract total count
            final lastRaw = dataitem.last;
            if (lastRaw is Map && lastRaw['tp'] == 2) {
              _taskTotalCount = lastRaw['Customer_Id'] ?? 0;
              tempData.removeLast();
            } else {
              // Current logic removes last item regardless
              tempData.removeLast();
            }
            _taskInfoModel = tempData;
            isTaskInfoLoaded = true;
          } else {
            _taskInfoModel = [];
          }
        }
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Server Error')),
          );
        });
      }
    } catch (e) {
      print('Exception occurred: $e');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred')),
        );
      });
    } finally {
      if (shouldNotify) notifyListeners();
      if (!isSilent) {
        Loader.stopLoader(context);
      }
    }
  }

  Future<void> fetchNextPageTasks(BuildContext context,
      {bool shouldNotify = true}) async {
    if ((_taskCurrentPage + 1) * _taskItemsPerPage < _taskTotalCount) {
      _taskCurrentPage++;
      await getTaskInfoDashBoard(context,
          shouldNotify: shouldNotify, isPagination: true);
    }
  }

  Future<void> fetchPreviousPageTasks(BuildContext context,
      {bool shouldNotify = true}) async {
    if (_taskCurrentPage > 0) {
      _taskCurrentPage--;
      await getTaskInfoDashBoard(context,
          shouldNotify: shouldNotify, isPagination: true);
    }
  }

  void setCommonDateFilter(String? filterValue) {
    if (filterValue == null || filterValue == "all") {
      _fromDate = null;
      _toDate = null;
      _formattedFromDate = '';
      _formattedToDate = '';
      selectedeLeadConversionValue = null;
      selectedeLeadProgressValue = null;
      selectedLeadEnquiryReportValue = null;
    } else {
      selectedeLeadConversionValue = filterValue;
      selectedeLeadProgressValue = filterValue;
      selectedLeadEnquiryReportValue = filterValue;
      DateTime from;
      switch (filterValue) {
        case 'tdy':
          from = DateTime.now();
          break;
        case 'th_wk':
          from = DateTime.now().subtract(const Duration(days: 7));
          break;
        case 'th_mnt':
          from = DateTime.now().subtract(const Duration(days: 30));
          break;
        default:
          from = DateTime.now();
      }
      _fromDate = from;
      _toDate = DateTime.now();
      formatDate();
    }
    notifyListeners();
  }

  Future<void> getLeadConversionChartData({bool shouldNotify = true}) async {
    try {
      if (shouldNotify) notifyListeners();
      await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.enquirySourceConversionReport,
          bodyData: {
            "Fromdate": _formattedFromDate,
            "Todate": _formattedToDate,
            "Is_Date_Check": _formattedFromDate.isNotEmpty ? "1" : "0",
            "User": _selectedUser
          }).then((response) async {
        if (response.statusCode == 200) {
          List<dynamic> chartData = response.data[0];
          List<dynamic> countData = response.data[1];

          conversionData = await compute(_parseLeadConversion, chartData);
          conversionCountData =
              await compute(_parseLeadConversionCount, countData);
        }
      });
    } catch (e) {
      print(e);
    } finally {
      if (shouldNotify) notifyListeners();
    }
  }

  Future<void> getLeadProgressionReport({bool shouldNotify = true}) async {
    try {
      if (shouldNotify) notifyListeners();

      await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.leadProgressReport,
          bodyData: {
            "Fromdate": _formattedFromDate,
            "Todate": _formattedToDate,
            "Is_Date_Check": _formattedFromDate.isNotEmpty ? "1" : "0",
            "User": _selectedUser
          }).then((response) async {
        if (response.statusCode == 200) {
          List<dynamic> pieData = response.data;
          leadProgressReport = await compute(_parseLeadProgress, pieData);
        }
      });
    } catch (e) {
      print(e);
    } finally {
      if (shouldNotify) notifyListeners();
    }
  }

  Future<void> getFollowUpSummary({bool shouldNotify = true}) async {
    try {
      if (shouldNotify) notifyListeners();
      await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.followUpSummary,
          bodyData: {
            "User": "",
          }).then((response) async {
        if (response.statusCode == 200) {
          List<dynamic> leadStatuses = response.data;
          followUpSummaryData =
              await compute(_parseFollowUpSummary, leadStatuses);
        }
      });
    } catch (e) {
      print(e);
    } finally {
      if (shouldNotify) notifyListeners();
    }
  }

  Future<void> getTaskAllocationSummary(
      {bool isFilter = false,
      String? filterValue,
      bool shouldNotify = true}) async {
    try {
      selectedeTaskAllocationValue = filterValue;
      late DateTime fromDate;

      switch (filterValue) {
        case 'tdy':
          fromDate = DateTime.now();

          break;
        case 'th_wk':
          fromDate = DateTime.now().subtract(const Duration(days: 7));
          break;
        case 'th_mnt':
          fromDate = DateTime.now().subtract(const Duration(days: 30));
        default:
          fromDate = DateTime.now();
      }
      if (shouldNotify) notifyListeners();
      await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.taskAllocationSummary,
          bodyData: {
            "Fromdate": fromDate,
            "Todate": DateTime.now(),
            "Is_Date_Check": isFilter ? "1" : "0"
          }).then((response) async {
        if (response.statusCode == 200) {
          List<dynamic> taskAllocationData = response.data[0];
          List<dynamic> taskAllocationSummaryStatus = response.data[1];
          taskCount = response.data[2];

          taskAllocationSummaryData =
              await compute(_parseTaskAllocationSummary, taskAllocationData);
          taskAllocationSummaryDataStatus = await compute(
              _parseTaskAllocationStatus, taskAllocationSummaryStatus);
        }
      });
    } catch (e) {
      print(e);
    } finally {
      if (shouldNotify) notifyListeners();
    }
  }

  /// Generic dashboard count (work summary) - also supports an optional
  /// keyword parameter that will be forwarded to the server. The backend may
  /// ignore the value if it only understands lead-related keywords.
  Future<void> getDashBoardCount(
      {bool isFilter = false,
      String? filterValue,
      String? keyword,
      bool shouldNotify = true}) async {
    try {
      if (shouldNotify) notifyListeners();
      selectedDashboardCountValue = filterValue;
      late DateTime fromDate;

      switch (filterValue) {
        case 'tdy':
          fromDate = DateTime.now();

          break;
        case 'th_wk':
          fromDate = DateTime.now().subtract(const Duration(days: 7));
          break;
        case 'th_mnt':
          fromDate = DateTime.now().subtract(const Duration(days: 30));
        default:
          fromDate = DateTime.now();
      }

      final body = {
        "Fromdate": fromDate,
        "Todate": DateTime.now(),
        "Is_Date": isFilter ? "1" : "0"
      };
      if (keyword != null && keyword.isNotEmpty) {
        body["Keyword"] = keyword;
      }

      await HttpRequest.httpGetRequest(
              endPoint: HttpUrls.dashboardCount, bodyData: body)
          .then((response) async {
        if (response.statusCode == 200) {
          List<dynamic> data = response.data;
          dashBoardCountModel = await compute(_parseDashBoardCount, data);
          isWorkDashboardCountLoaded = true;
        }
      });
    } catch (e) {
      print(e);
    } finally {
      if (shouldNotify) notifyListeners();
    }
  }

  Future<void> getWorkSummary(
      {bool isFilter = false,
      String? filterValue,
      bool shouldNotify = true}) async {
    try {
      if (shouldNotify) notifyListeners();
      selectedWorkSummaryValue = filterValue;
      late DateTime fromDate;

      switch (filterValue) {
        case 'tdy':
          fromDate = DateTime.now();

          break;
        case 'th_wk':
          fromDate = DateTime.now().subtract(const Duration(days: 7));
          break;
        case 'th_mnt':
          fromDate = DateTime.now().subtract(const Duration(days: 30));
        default:
          fromDate = DateTime.now();
      }
      await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.workSummary,
          bodyData: {
            "Fromdate": fromDate,
            "Todate": DateTime.now(),
            "Is_Date_Check": isFilter ? "1" : "0"
          }).then((response) async {
        if (response.statusCode == 200) {
          List<dynamic> data = response.data[0];
          customersCount = response.data[1];

          workSummaryReportModel = await compute(_parseWorkSummary, data);
        }
      });
    } catch (e) {
      print(e);
    } finally {
      if (shouldNotify) notifyListeners();
    }
  }

  Future<void> getCustomers({bool shouldNotify = true}) async {
    if (isCustomerLoaded) return;
    try {
      if (shouldNotify) notifyListeners();

      await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.searchCustomer,
          bodyData: {
            "Customer_Name": "",
            "Is_Date": 0,
            "Fromdate": '',
            "Todate": '',
            "To_User_Id": 0,
            "Status_Id": 0,
            "Page_Index1": 1,
            "Page_Index2": 10,
          }).then((response) {
        print(response);
        if (response.statusCode == 200) {
          List<dynamic> data = response.data;

          // searchCustomer =
          //     (data).map((item) => SearchLeadModel.fromJson(item)).toList();
          List tempData =
              (data).map((item) => SearchLeadModel.fromJson(item)).toList();
          tempData.removeLast();

          searchCustomer = List.from(tempData);
          isCustomerLoaded = true;
        }
      });
    } catch (e) {
      print(e);
    } finally {
      if (shouldNotify) notifyListeners();
    }
  }

  Future<void> getLeadFlowData({bool shouldNotify = true}) async {
    try {
      isDashBoardLoading = true;
      if (shouldNotify) notifyListeners();

      String fDate = _formattedFromDate;
      String tDate = _formattedToDate;

      // The day-wise API requires a date range. If "All Dates" is selected (empty string),
      // we default to the last 30 days to ensure the chart has data to display.
      if (fDate.isEmpty || tDate.isEmpty) {
        fDate = DateFormat('yyyy-MM-dd').format(DateTime.now().subtract(const Duration(days: 30)));
        tDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
      }

      final body = <String, dynamic>{
        "fromdate": fDate,
        "todate": tDate,
        "Fromdate": fDate,
        "Todate": tDate,
      };
      
      if (_selectedUser != 0) {
        body["Staff_Id"] = _selectedUser.toString();
      }

      print('Fetching LeadFlowData with body: $body');

      // Fetch Lead Count Day Wise
      final leadResponse = await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.getLeadCountDayWise, bodyData: body);
          
      print('LeadResponse status: ${leadResponse.statusCode}, data: ${leadResponse.data}');

      if (leadResponse.statusCode == 200 && leadResponse.data != null) {
        var respData = leadResponse.data;
        if (respData is Map) {
          if ((respData['success'] == true || respData['Success'] == true) && 
              (respData['data'] != null || respData['Data'] != null)) {
            List<dynamic> dataList = respData['data'] ?? respData['Data'];
            leadCountDayWise = await compute(_parseDayWiseCount, dataList);
          } else {
            leadCountDayWise = [];
          }
        } else if (respData is List) {
           leadCountDayWise = await compute(_parseDayWiseCount, respData);
        } else {
           leadCountDayWise = [];
        }
      }

      // Fetch Conversion Count Day Wise
      final conversionResponse = await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.getConversionCountDayWise, bodyData: body);

      print('ConversionResponse status: ${conversionResponse.statusCode}, data: ${conversionResponse.data}');

      if (conversionResponse.statusCode == 200 && conversionResponse.data != null) {
        var respData = conversionResponse.data;
        if (respData is Map) {
          if ((respData['success'] == true || respData['Success'] == true) && 
              (respData['data'] != null || respData['Data'] != null)) {
            List<dynamic> dataList = respData['data'] ?? respData['Data'];
            conversionCountDayWise = await compute(_parseDayWiseCount, dataList);
          } else {
            conversionCountDayWise = [];
          }
        } else if (respData is List) {
           conversionCountDayWise = await compute(_parseDayWiseCount, respData);
        } else {
           conversionCountDayWise = [];
        }
      }
      
      isLeadFlowLoaded = true;
    } catch (e) {
      print('Error fetching lead flow data: $e');
    } finally {
      isDashBoardLoading = false;
      if (shouldNotify) notifyListeners();
    }
  }

  Future<void> getTaskCountSummaryData({bool shouldNotify = true}) async {
    final currentRequestId = ++_requestId;
    final startTime = DateTime.now().millisecondsSinceEpoch;
    print('[PERF-RELOAD] Reload started for getTaskCountSummaryData (Req #$currentRequestId)');
    print('[PERF-RELOAD] Loading state enabled');
    try {
      isTaskCountSummaryLoading = true;
      if (shouldNotify) notifyListeners();

      final body = {
        "Fromdate": _formattedFromDate,
        "Todate": _formattedToDate,
        "Is_Date": _formattedFromDate.isNotEmpty ? "1" : "0",
        "User": _selectedUser
      };

      print('[PERF-RELOAD] API getTaskCountSummaryData started');
      final response = await HttpRequest.httpGetRequest(
        endPoint: HttpUrls.getTaskCountSummary,
        bodyData: body,
        menuId: 233,
      );

      final apiTime = DateTime.now().millisecondsSinceEpoch - startTime;
      print('[PERF-RELOAD] API getTaskCountSummaryData completed: $apiTime ms');

      if (currentRequestId != _requestId) {
        print('[PERF-RELOAD] Stale request ignored (Req #$currentRequestId vs Current #$_requestId)');
        return;
      }

      if (response.statusCode == 200 && response.data != null) {
        var data = response.data;
        List<dynamic> rawList = [];

        if (data is Map) {
          if (data['data'] is List) {
            rawList = data['data'];
          } else if (data['Data'] is List) {
            rawList = data['Data'];
          }
        } else if (data is List) {
          if (data.isNotEmpty && data.first is List) {
            rawList = data.first as List;
          } else {
            rawList = data;
          }
        }

        taskCountSummaryList = await compute(_parseTaskCountSummary, rawList);
        isTaskCountSummaryLoaded = true;
      } else {
        taskCountSummaryList = [];
      }
    } catch (e) {
      print('[PERF-RELOAD] Error in getTaskCountSummaryData: $e');
      taskCountSummaryList = [];
    } finally {
      if (currentRequestId == _requestId) {
        isTaskCountSummaryLoading = false;
        print('[PERF-RELOAD] Loading state disabled for task count summary');
        if (shouldNotify) notifyListeners();
      }
    }
  }

  void changeTab(int index) {
    _tabIndex = index;
    notifyListeners();
  }

  Future<void> loadDataForTab(int activeTab, BuildContext context,
      {bool isSilent = false}) async {
    final startTime = DateTime.now().millisecondsSinceEpoch;
    print('[PERF-RELOAD] loadDataForTab started for activeTab = $activeTab (isSilent = $isSilent)');

    // Sync filters with other providers if needed
    final warrantyProvider =
        context.read<WarrentyReportProvider>();

    // Sync common filters to Warranty Provider
    warrantyProvider.syncCommonFilters(
      fromDate: _fromDate,
      toDate: _toDate,
      selectedUser: _selectedUser,
    );

    switch (activeTab) {
      case 0: // Leads Overview
        if (!isLeadLoaded) {
          await getLeadData();
        }
        break;
      case 1: // Work Overview
        if (!isWorkLoaded) {
          await getWorkData();
        }
        break;
      case 2: // Task Overview
        if (!isTaskOverviewLoaded) {
          await fetchDashBoardTaskData();
        }
        break;
      case 3: // Task Summary
        if (!isTaskInfoLoaded) {
          await getTaskInfoDashBoard(context, isSilent: isSilent);
        }
        break;
      case 4: // Amc Notification
        await warrantyProvider.getAmcNotification(context, isFilter: true);
        isAmcLoaded = true;
        break;
      case 5: // Payment Reminders
        await warrantyProvider.getPaymentReminders(context, isFilter: true);
        isPaymentLoaded = true;
        break;
      case 6: // Dashboard count
        // if (!isDashboardCountLoaded) {
          await getLeadDashboardCount(context:context);
        // }
        break;
      case 7: // Customer Outstanding Summary
        await getCustomerOutstandingSummary();
        break;
      case 8: // User Activity
        if (!isUserActivityLoaded) {
          await fetchUserActivityData(context);
        }
        break;
      case 9: // Attendance Dashboard
        if (!isAttendanceDashboardLoaded) {
          await getAttendanceDashboardCount();
        }
        break;
      case 10: // Travel Allowance
        try {
          if (SettingsProvider().hasTravelAllowancePermission) {
            context.read<TravelAllowanceProvider>()
                .fetchTAList(context: context);
          }
        } catch (_) {}
        break;
            case 11: // Lead Flow
        if (!isLeadFlowLoaded) {
          await getLeadFlowData();
        }
        break;
      case 12: // Task Count Summary
        if (!isTaskCountSummaryLoaded) {
          await getTaskCountSummaryData();
        }
        break;
    }
    print('[PERF-RELOAD] loadDataForTab completed for activeTab = $activeTab in ${DateTime.now().millisecondsSinceEpoch - startTime} ms');
  }

  void setHover(int index, bool isHovered) {
    _hoverStates[index] = isHovered;
    notifyListeners();
  }

  bool isHovered(int index) => _hoverStates[index] ?? false;

  Future<void> getLeadEnquiryReport({bool shouldNotify = true}) async {
    try {
      isLeadEnquiryReportLoading = true;
      if (shouldNotify) notifyListeners();
      await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.leadEnquiryReport,
          bodyData: {
            "Fromdate": _formattedFromDate,
            "Todate": _formattedToDate,
            "Is_Date_Check": _formattedFromDate.isNotEmpty ? "1" : "0",
            "User": _selectedUser
          }).then((response) async {
        if (response.statusCode == 200) {
          List<dynamic> pieData = response.data;
          leadEnquiryReport = await compute(_parseLeadEnquiry, pieData);
        }
      });
    } catch (e) {
      print(e);
    } finally {
      isLeadEnquiryReportLoading = false;
      if (shouldNotify) notifyListeners();
    }
  }

  int _requestId = 0;
  String? _lastDashboardCountCacheKey;

  /// like: [{"New_Leads": 1, "Missed_Leads": 117, ...}]
  Future<void> getLeadDashboardCount({
    required BuildContext context,
    bool shouldNotify = true,
    bool forceRefresh = false,
  }) async {
    final settingsProvider =
        context.read<SettingsProvider>();

    final cacheKey =
        '$_formattedFromDate|$_formattedToDate|$_selectedUser|'
        '${settingsProvider.newDashboardCount}|${settingsProvider.dashboardRenvolt}';

    if (!forceRefresh &&
        isDashboardCountLoaded &&
        _lastDashboardCountCacheKey == cacheKey) {
      return;
    }

    final currentRequestId = ++_requestId;
    final startTime = DateTime.now().millisecondsSinceEpoch;
    print('[PERF-RELOAD] Reload started for getLeadDashboardCount (Req #$currentRequestId)');
    print('[PERF-RELOAD] Loading state enabled');
    try {
      isDashBoardLoading = true;
      if (shouldNotify) notifyListeners();

      final body = {
        "Fromdate": _formattedFromDate,
        "Todate": _formattedToDate,
        "Is_Date": _formattedFromDate.isNotEmpty ? "1" : "0",
        "User": _selectedUser
      };

      print('[PERF-RELOAD] API getLeadDashboardCount started');
      final bool isRenvolt = settingsProvider.dashboardRenvolt == 1;
      final response = await HttpRequest.httpGetRequest(
          endPoint: isRenvolt
              ? HttpUrls.getLeadDashboardRenvolt
              : (settingsProvider.newDashboardCount == 1
                  ? HttpUrls.getNewLeadDashboard // only for comorin project
                  : HttpUrls.getLeadDashboard),
          bodyData: body);

      final apiTime = DateTime.now().millisecondsSinceEpoch - startTime;
      print('[PERF-RELOAD] API getLeadDashboardCount completed: $apiTime ms');

      if (currentRequestId != _requestId) {
        print('[PERF-RELOAD] Stale request ignored (Req #$currentRequestId vs Current #$_requestId)');
        return;
      }

      if (response.statusCode == 200) {
        final parseStart = DateTime.now().millisecondsSinceEpoch;
        var data = response.data;

        if (isRenvolt) {
          final parsedSections = _parseRenvoltDashboard(data);
          renvoltDashboardSections.clear();
          renvoltDashboardSections.addAll(parsedSections);
          isDashboardCountLoaded = true;
          _lastDashboardCountCacheKey = cacheKey;
          print('[PERF-RELOAD] Renvolt parsing completed: ${DateTime.now().millisecondsSinceEpoch - parseStart} ms');
          return;
        }

        Map<String, dynamic> counts = {};

        if (data is List && data.isNotEmpty) {
          if (data.first is List && data.first.isNotEmpty && data.first.first is Map) {
            counts = data.first.first as Map<String, dynamic>;
          } else if (data.first is Map) {
            counts = data.first as Map<String, dynamic>;
          }
        } else if (data is Map) {
          counts = data as Map<String, dynamic>;
        }

        if (counts.isNotEmpty) {
          // If counts contains a nested map under 'Status_Wise_Lead_Count' or similar
          dynamic statusWiseMap;
          for (var entry in counts.entries) {
            final k = entry.key.toString().trim().toLowerCase();
            if ((k == 'status_wise_lead_count' ||
                    k == 'status_wise_count' ||
                    k.contains('status_wise')) &&
                entry.value is Map) {
              statusWiseMap = entry.value;
              break;
            }
          }
          if (statusWiseMap is Map) {
            counts = Map<String, dynamic>.from(statusWiseMap);
          }

          final newMap = <String, int>{};
          final newList = <DashBoardCountModel>[];
          counts.forEach((key, value) {
            final intValue = int.tryParse(value.toString()) ?? 0;
            newMap[key] = intValue;
            newList.add(DashBoardCountModel(
              tp: 1,
              title: key,
              dataCount: intValue,
            ));
          });
          leadCountMap.clear();
          leadCountMap.addAll(newMap);
          leadDashboardCountData.clear();
          leadDashboardCountData.addAll(newList);
        } else {
          leadCountMap.clear();
          leadDashboardCountData.clear();
        }
        isDashboardCountLoaded = true;
        _lastDashboardCountCacheKey = cacheKey;
        print('[PERF-RELOAD] Parsing completed: ${DateTime.now().millisecondsSinceEpoch - parseStart} ms');
      }
    } catch (e) {
      print('[PERF-RELOAD] Error in getLeadDashboardCount: $e');
    } finally {
      if (currentRequestId == _requestId) {
        isDashBoardLoading = false;
        print('[PERF-RELOAD] Loading state disabled');
        print('[PERF-RELOAD] Dashboard visible (${DateTime.now().millisecondsSinceEpoch - startTime} ms total)');
        if (shouldNotify) notifyListeners();
      }
    }
  }

  Future<void> getAttendanceDashboardCount({bool shouldNotify = true}) async {
    final currentRequestId = ++_requestId;
    final startTime = DateTime.now().millisecondsSinceEpoch;
    print('[PERF-RELOAD] Reload started for getAttendanceDashboardCount (Req #$currentRequestId)');
    print('[PERF-RELOAD] Loading state enabled');
    try {
      isDashBoardLoading = true;
      if (shouldNotify) notifyListeners();

      final body = {
        "Fromdate": _formattedFromDate,
        "Todate": _formattedToDate,
        "Is_Date": _formattedFromDate.isNotEmpty ? "1" : "0",
      };

      print('[PERF-RELOAD] API getAttendanceDashboardCount started');
      final response = await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.getAttendanceDashboard, bodyData: body);

      final apiTime = DateTime.now().millisecondsSinceEpoch - startTime;
      print('[PERF-RELOAD] API getAttendanceDashboardCount completed: $apiTime ms');

      if (currentRequestId != _requestId) {
        print('[PERF-RELOAD] Stale request ignored (Req #$currentRequestId vs Current #$_requestId)');
        return;
      }

      if (response.statusCode == 200) {
        var data = response.data;
        Map<String, dynamic> counts = {};

        if (data is List && data.isNotEmpty) {
          if (data.first is List && data.first.isNotEmpty && data.first.first is Map) {
            counts = data.first.first as Map<String, dynamic>;
          } else if (data.first is Map) {
            counts = data.first as Map<String, dynamic>;
          }
        } else if (data is Map) {
          counts = data as Map<String, dynamic>;
        }

        if (counts.isNotEmpty) {
          final newMap = <String, int>{};
          final newList = <DashBoardCountModel>[];
          counts.forEach((key, value) {
            final intValue = int.tryParse(value.toString()) ?? 0;
            newMap[key] = intValue;
            newList.add(DashBoardCountModel(
              tp: 1,
              title: key,
              dataCount: intValue,
            ));
          });

          // Ensure Half_Day is always included in the map
          final hasHalfDay = newMap.keys.any(
            (k) => k.toLowerCase().replaceAll(' ', '_').contains('half'),
          );
          if (!hasHalfDay) {
            newMap['Half_Day'] = 0;
            newList.add(DashBoardCountModel(
              tp: 1,
              title: 'Half_Day',
              dataCount: 0,
            ));
          }

          attendanceCountMap.clear();
          attendanceCountMap.addAll(newMap);
          attendanceDashboardCountData.clear();
          attendanceDashboardCountData.addAll(newList);
        }
        isAttendanceDashboardLoaded = true;
        getLoginStatusDetails();
      }
    } catch (e) {
      print('[PERF-RELOAD] Error in getAttendanceDashboardCount: $e');
    } finally {
      if (currentRequestId == _requestId) {
        isDashBoardLoading = false;
        print('[PERF-RELOAD] Loading state disabled');
        print('[PERF-RELOAD] Attendance Dashboard visible (${DateTime.now().millisecondsSinceEpoch - startTime} ms total)');
        if (shouldNotify) notifyListeners();
      }
    }
  }

  Future<void> getLoginStatusDetails() async {
    try {
      String endPoint = "${HttpUrls.searchAdminDashboard}/login_status";
      await HttpRequest.httpGetRequest(
              endPoint: endPoint, bodyData: {})
          .then((response) async {
        if (response.statusCode == 200) {
          var data = response.data;
          if (data is List) {
            if (data.isNotEmpty && data.first is List) {
              loginStatusDetails = data.first as List;
            } else {
              loginStatusDetails = data;
            }
          } else {
            loginStatusDetails = [];
          }

          // If Half_Day count is 0, check if loginStatusDetails contains any half-day records
          final halfDayKey = attendanceCountMap.keys.firstWhere(
            (k) => k.toLowerCase().replaceAll(' ', '_').contains('half'),
            orElse: () => '',
          );
          if (halfDayKey.isNotEmpty && (attendanceCountMap[halfDayKey] == null || attendanceCountMap[halfDayKey] == 0)) {
            int halfCount = 0;
            for (var r in loginStatusDetails) {
              if (r is Map) {
                final st = (r['Status'] ?? r['status'])?.toString().toLowerCase() ?? '';
                if (st.contains('half')) halfCount++;
              }
            }
            if (halfCount > 0) {
              attendanceCountMap[halfDayKey] = halfCount;
            }
          }
        }
      });
    } catch (e) {
      print(e);
      loginStatusDetails = [];
    }
    notifyListeners();
  }

  Future<void> getSearchAdminDashboard(String keyword,
      {bool shouldNotify = true}) async {
    try {
      selectedAttendanceKeyword = keyword;
      isAttendanceDetailsLoading = true;
      if (shouldNotify) notifyListeners();

      if (keyword.toLowerCase().contains('present') && loginStatusDetails.isEmpty) {
        getLoginStatusDetails();
      }

      String pathKeyword = keyword.replaceAll('_Staff', '');
      String endPoint = "${HttpUrls.searchAdminDashboard}/$pathKeyword";

      await HttpRequest.httpGetRequest(
              endPoint: endPoint, bodyData: {})
          .then((response) async {
        if (response.statusCode == 200) {
          var data = response.data;
          if (data is List) {
            if (data.isNotEmpty && data.first is List) {
              attendanceDetails = data.first as List;
            } else {
              attendanceDetails = data;
            }
          } else {
            attendanceDetails = [];
          }
        } else {
          attendanceDetails = [];
        }

        // If specific search returns empty for Half_Day, filter from loginStatusDetails
        if (attendanceDetails.isEmpty && keyword.toLowerCase().contains('half')) {
          attendanceDetails = loginStatusDetails.where((r) {
            if (r is! Map) return false;
            final st = (r['Status'] ?? r['status'])?.toString().toLowerCase() ?? '';
            return st.contains('half');
          }).toList();
        }
      });
    } catch (e) {
      print(e);
      attendanceDetails = [];
    } finally {
      isAttendanceDetailsLoading = false;
      if (shouldNotify) notifyListeners();
    }
  }

  Future<void> getLeadData(
      {String? filterValue, bool shouldNotify = true}) async {
    final currentRequestId = ++_requestId;
    final startTime = DateTime.now().millisecondsSinceEpoch;
    print('[PERF-RELOAD] Reload started for getLeadData (Req #$currentRequestId)');
    print('[PERF-RELOAD] Loading state enabled');
    try {
      if (filterValue != null) {
        setCommonDateFilter(filterValue);
      }
      isDashBoardLoading = true;
      if (shouldNotify) notifyListeners();

      await Future.wait<void>([
        getLeadConversionChartData(shouldNotify: false),
        getLeadProgressionReport(shouldNotify: false),
        getLeadEnquiryReport(shouldNotify: false),
      ]);

      if (currentRequestId != _requestId) {
        print('[PERF-RELOAD] Stale getLeadData request ignored');
        return;
      }
      isLeadLoaded = true;
    } finally {
      if (currentRequestId == _requestId) {
        isDashBoardLoading = false;
        print('[PERF-RELOAD] Loading state disabled');
        print('[PERF-RELOAD] Lead Data visible (${DateTime.now().millisecondsSinceEpoch - startTime} ms total)');
        if (shouldNotify) notifyListeners();
      }
    }
  }

  Future<void> getWorkData({bool shouldNotify = true}) async {
    final currentRequestId = ++_requestId;
    final startTime = DateTime.now().millisecondsSinceEpoch;
    print('[PERF-RELOAD] Reload started for getWorkData (Req #$currentRequestId)');
    print('[PERF-RELOAD] Loading state enabled');
    try {
      isDashBoardLoading = true;
      if (shouldNotify) notifyListeners();

      await Future.wait([
        getTaskAllocationSummary(shouldNotify: false),
        getDashBoardCount(shouldNotify: false),
        getWorkSummary(shouldNotify: false),
      ]);

      if (currentRequestId != _requestId) {
        print('[PERF-RELOAD] Stale getWorkData request ignored');
        return;
      }
      isWorkLoaded = true;
    } finally {
      if (currentRequestId == _requestId) {
        isDashBoardLoading = false;
        print('[PERF-RELOAD] Loading state disabled');
        print('[PERF-RELOAD] Work Data visible (${DateTime.now().millisecondsSinceEpoch - startTime} ms total)');
        if (shouldNotify) notifyListeners();
      }
    }
  }

  void setUserFilterStatus(int newStatus) {
    _selectedUser = newStatus;
    clearDashboardFlags(resetTabIndex: false);
    print('[PERF-RELOAD] User filter updated: $_selectedUser');
    notifyListeners();
  }

  void clearDashboardFlags({bool resetTabIndex = false}) {
    if (resetTabIndex) {
      _tabIndex = 0;
    }
    isLeadLoaded = false;
    isWorkLoaded = false;
    isCustomerLoaded = false;
    isTaskInfoLoaded = false;
    isDashboardCountLoaded = false;
    _lastDashboardCountCacheKey = null;
    isWorkDashboardCountLoaded = false;
    isTaskOverviewLoaded = false;
    isAmcLoaded = false;
    isPaymentLoaded = false;
    isCustomerOutstandingSummaryLoaded = false;
    isUserActivityLoaded = false;
    isAttendanceDashboardLoaded = false;
    isLeadFlowLoaded = false;
    isTaskCountSummaryLoaded = false;
  }

  Future<void> refreshDashboardData(BuildContext context,
      {bool isSilent = false}) async {
    print('[PERF-RELOAD] Dashboard pull-to-refresh triggered');
    clearDashboardFlags(resetTabIndex: false);
    await loadDataForTab(tabIndex, context, isSilent: isSilent);
    notifyListeners();
  }

  // updateAllLeadKeywords removed as getLeadDashboardCount fetch all counts in one go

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
    clearDashboardFlags();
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

    clearDashboardFlags();
    notifyListeners(); // Notify listeners to rebuild the UI
  }

  void setFromDate(DateTime date) {
    _fromDate = date;
    _selectedDateFilterIndex = -1;
    formatDate();
    clearDashboardFlags();
    notifyListeners();
  }

  void setToDate(DateTime date) {
    _toDate = date;
    _selectedDateFilterIndex = -1;
    formatDate();
    clearDashboardFlags();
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

  Future<void> getCustomerOutstandingSummary({bool shouldNotify = true}) async {
    try {
      isCustomerOutstandingSummaryLoaded = false;
      if (shouldNotify) notifyListeners();
      await HttpRequest.httpGetRequest(
        endPoint: HttpUrls.getCustomerOutstandingSummary,
      ).then((response) {
        if (response.statusCode == 200) {
          final data = response.data;
          if (data is Map && data['data'] is List) {
            final list = data['data'] as List;
            if (list.isNotEmpty) {
              customerOutstandingSummary =
                  CustomerOutstandingSummaryModel.fromJson(list.first);
            }
          } else if (data is List && data.isNotEmpty) {
            customerOutstandingSummary =
                CustomerOutstandingSummaryModel.fromJson(data.first);
          }
          isCustomerOutstandingSummaryLoaded = true;
        }
      });
    } catch (e) {
      print(e);
    } finally {
      if (shouldNotify) notifyListeners();
    }
  }

  Future<void> fetchUserActivityData(BuildContext context, {bool shouldNotify = true}) async {
    isUserActivityLoaded = false;
    if (shouldNotify) notifyListeners();

    try {
      final response = await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.getAdminDashboard,
          bodyData: {
            "From_Date": _formattedFromDate,
            "To_Date": _formattedToDate,
            "Is_Date": _formattedFromDate.isNotEmpty ? 1 : 0,
            "User_Id": _selectedUser == 0 ? 0 : _selectedUser,
            "Department_Id": 0,
            "Task_Status_Id": 0,
            if (userActivityDateType == 'Estimated') "Date_Type": "Estimated_Completion_Date"
            else "Date_Type": "Task_Date",
          });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null) {
          userActivityReport = UserActivityReportModel.fromJson(data);
          isUserActivityLoaded = true;
        }
      } else {
        _errorMessage = 'Failed to load user activity data';
      }
    } catch (e) {
      _errorMessage = e.toString();
    }

    if (shouldNotify) notifyListeners();
  }

  void setUserActivityDateType(BuildContext context, String type) {
    if (userActivityDateType != type) {
      userActivityDateType = type;
      notifyListeners();
      fetchUserActivityData(context);
      if (selectedTaskFilterType != null) {
        fetchAdminDashboardTaskList(selectedTaskFilterType!);
      }
    }
  }

  Future<void> fetchAdminDashboardTaskList(String filterType, {int? userId}) async {
    selectedTaskFilterType = filterType;
    isAdminDashboardTasksLoading = true;
    notifyListeners();

    try {
      final response = await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.getAdminDashboardTaskList,
          bodyData: {
            "From_Date": _formattedFromDate,
            "To_Date": _formattedToDate,
            "Is_Date": _formattedFromDate.isNotEmpty ? 1 : 0,
            "User_Id": userId ?? (_selectedUser == 0 ? 0 : _selectedUser),
            "Department_Id": 0,
            "Filter_Type": filterType,
            if (userActivityDateType == 'Estimated') "Date_Type": "Estimated_Completion_Date"
            else "Date_Type": "Task_Date",
          });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null) {
          if (data is List) {
            adminDashboardTasks = List<Map<String, dynamic>>.from(data);
          } else if (data is Map && data.containsKey('Tasks')) {
            adminDashboardTasks = List<Map<String, dynamic>>.from(data['Tasks'] ?? []);
          } else if (data is Map && data.containsKey('data')) {
            adminDashboardTasks = List<Map<String, dynamic>>.from(data['data'] ?? []);
          } else {
             // Fallback if structure is unknown, maybe it's just the map itself or something
             adminDashboardTasks = [Map<String, dynamic>.from(data)];
          }
        } else {
           adminDashboardTasks = [];
        }
      } else {
        _errorMessage = 'Failed to load task list';
        adminDashboardTasks = [];
      }
    } catch (e) {
      _errorMessage = e.toString();
      adminDashboardTasks = [];
    }

    isAdminDashboardTasksLoading = false;
    notifyListeners();
  }
}

class RenvoltDashboardSection {
  final String key;
  final String title;
  final bool isSalesSection;
  final Map<String, int> counts;

  const RenvoltDashboardSection({
    required this.key,
    required this.title,
    required this.isSalesSection,
    required this.counts,
  });
}

List<RenvoltDashboardSection> _parseRenvoltDashboard(dynamic data) {
  final List<RenvoltDashboardSection> sections = [];
  if (data is! Map) return sections;

  data.forEach((rawKey, rawValue) {
    final keyStr = rawKey.toString();
    final title = keyStr.replaceAll('_', ' ').trim();
    final Map<String, int> counts = {};
    bool isSales = keyStr.trim().toLowerCase() == 'sales';

    if (rawValue is Map) {
      rawValue.forEach((k, v) {
        if (v is Map) {
          if (k.toString().toLowerCase().contains('status_wise')) {
            isSales = true;
          }
          v.forEach((innerK, innerV) {
            counts[innerK.toString()] =
                int.tryParse(innerV?.toString() ?? '0') ?? 0;
          });
        } else {
          counts[k.toString()] = int.tryParse(v?.toString() ?? '0') ?? 0;
        }
      });
    } else if (rawValue is List) {
      for (final item in rawValue) {
        if (item is Map) {
          item.forEach((k, v) {
            if (v is Map) {
              if (k.toString().toLowerCase().contains('status_wise')) {
                isSales = true;
              }
              v.forEach((innerK, innerV) {
                counts[innerK.toString()] =
                    int.tryParse(innerV?.toString() ?? '0') ?? 0;
              });
            } else {
              counts[k.toString()] = int.tryParse(v?.toString() ?? '0') ?? 0;
            }
          });
        }
      }
    }

    if (counts.isNotEmpty) {
      sections.add(RenvoltDashboardSection(
        key: keyStr,
        title: title.isNotEmpty ? title : keyStr,
        isSalesSection: isSales,
        counts: counts,
      ));
    }
  });

  return sections;
}


