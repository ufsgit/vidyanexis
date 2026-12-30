import 'dart:io';
import 'dart:typed_data';
import 'package:vidyanexis/core/bloc/base_cubit.dart';

import 'package:archive/archive.dart';
import 'package:dio/dio.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:developer';
import 'dart:convert';
import 'dart:math' as math;

import 'package:universal_html/html.dart' as html;
import 'package:flutter/foundation.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vidyanexis/controller/models/added_multi_item.dart';
import 'package:vidyanexis/controller/models/commercial_item_model.dart';
import 'package:vidyanexis/controller/models/document_category_model.dart';
import 'package:vidyanexis/controller/models/get_refund_model.dart';
import 'package:vidyanexis/controller/models/item_settings_model.dart';
import 'package:vidyanexis/controller/models/maintenance_model.dart';
import 'package:vidyanexis/controller/models/quotation_type_model.dart';
import 'package:vidyanexis/controller/models/scope_of_work_model.dart';
import 'package:vidyanexis/controller/models/task_page_provider.dart';
import 'package:vidyanexis/controller/models/user_location_model.dart';
import 'package:vidyanexis/controller/models/tab_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vidyanexis/controller/models/custom_field_by_status.dart';
import 'package:vidyanexis/controller/settings_provider.dart';
import 'package:vidyanexis/http/cloudflare_upload.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_field_section_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/controller/customer_provider.dart';
import 'package:vidyanexis/controller/drop_down_provider.dart';
import 'package:vidyanexis/controller/dashboard_provider.dart';
import 'package:vidyanexis/controller/expense_provider.dart';
import 'package:vidyanexis/controller/models/add_task_model.dart';
import 'package:vidyanexis/controller/models/amc_report_model.dart';
import 'package:vidyanexis/controller/models/bill_of_material_model.dart';
import 'package:vidyanexis/controller/models/new_bill_of_material_model.dart';
import 'package:vidyanexis/controller/models/customer_invoice_model.dart';
import 'package:vidyanexis/controller/models/document_list_model.dart';

import 'package:vidyanexis/controller/models/get_quotation_master_id_model.dart'
    as ql;
import 'package:vidyanexis/controller/models/item_model.dart';
import 'package:vidyanexis/controller/models/lead_details_model.dart';
import 'package:vidyanexis/controller/models/quotaion_list_model.dart';
import 'package:vidyanexis/controller/models/reciept_list_model.dart';
import 'package:vidyanexis/controller/models/serive_report_model.dart';

import 'package:vidyanexis/controller/models/service_detail_model.dart';
import 'package:vidyanexis/controller/models/solar_panel_details_model.dart';
import 'package:vidyanexis/controller/models/task_customer_model.dart';
import 'package:vidyanexis/controller/models/task_details_model.dart';
import 'package:vidyanexis/controller/models/task_document_model.dart';
import 'package:vidyanexis/controller/models/task_user_list_model.dart';

import 'package:vidyanexis/http/http_requests.dart';
import 'package:vidyanexis/http/loader.dart';

import 'package:vidyanexis/utils/extensions.dart';

import 'package:vidyanexis/controller/side_bar_provider.dart';
import '../http/http_urls.dart';
import 'models/production_chart_item.dart';
import 'models/quotation_field_model.dart';
import 'models/periodic_service_field_model.dart';
import 'package:vidyanexis/controller/models/payment_model.dart';
import 'package:vidyanexis/controller/models/follow_up_history_model.dart';
import 'package:vidyanexis/controller/models/expense_management_model.dart';
import 'package:vidyanexis/controller/models/expense_type_model.dart';
import 'package:vidyanexis/controller/models/dashboard_task_model.dart';
import 'package:vidyanexis/controller/models/task_history_model.dart';
import 'package:vidyanexis/controller/models/structure_material_model.dart';
import 'package:vidyanexis/controller/models/lead_history_report_model.dart';

class CustomerDetailsProvider extends BaseControllerCubit {
  AddTaskModel addTaskModel = AddTaskModel();

  String? _initialTabName;
  String? get initialTabName => _initialTabName;
  void setInitialTabName(String? name) {
    _initialTabName = name;
  }

  bool _isLoading = false;
  bool _isLoadingDetails = false;
  bool get isLoading => _isLoading;

  //expense
  String? _lastFetchedExpenseCustomerId;
  bool _isFetchingExpenses = false;
  List<ExpenseModel> _expenseList = [];
  List<ExpenseModel> get expenseList => _expenseList;
  List<ExpenseTypeModel> _expenseTypeList = [];
  List<ExpenseTypeModel> get expenseTypeList => _expenseTypeList;
  final TextEditingController expenseDescriptionController =
      TextEditingController();
  final TextEditingController expenseAmountController = TextEditingController();
  final TextEditingController expenseTypeController = TextEditingController();
  int? _selectedExpenseType;
  int? get selectedExpenseType => _selectedExpenseType;
  set selectedExpenseType(int? value) {
    _selectedExpenseType = value;
    notifyListeners();
  }

  DateTime _selectedExpenseDate = DateTime.now();
  DateTime get selectedExpenseDate => _selectedExpenseDate;
  void setExpenseDate(DateTime date) {
    _selectedExpenseDate = date;
    notifyListeners();
  }

  String? _expenseFilePath;
  String? get expenseFilePath => _expenseFilePath;
  void setExpenseFilePath(String? path) {
    _expenseFilePath = path;
    notifyListeners();
  }

  bool _isSavingExpense = false;
  bool get isSavingExpense => _isSavingExpense;

  bool _isSavingReciept = false;
  bool get isSavingReciept => _isSavingReciept;

  void clearExpenseDetails() {
    expenseDescriptionController.clear();
    expenseAmountController.clear();
    expenseTypeController.clear();
    _selectedExpenseType = null;
    _selectedExpenseDate = DateTime.now();
    _expenseFilePath = null;
    _isSavingExpense = false;
    notifyListeners();
  }

  bool get isLoadingDetails => _isLoadingDetails;
  bool _isDeleteLoading = false;
  bool get isDeleteLoading => _isDeleteLoading;
  int? _selectedTaskType;
  int? get selectedTaskType => _selectedTaskType;
  int? _selectedAssignWorker;
  int? get selectedAssignWorker => _selectedAssignWorker;
  String _selectedAssignWorkerName = '';
  String get selectedAssignWorkerName => _selectedAssignWorkerName;
  int? _selectedServiceStatus;
  int? get selectedServiceStatus => _selectedServiceStatus;
  int? _selectedServiceTypeId;
  int? get selectedServiceTypeId => _selectedServiceTypeId;
  bool _isQuotationListLoading = false;
  bool get isQuotationListLoading => _isQuotationListLoading;
  bool _isAmcListLoading = false;
  bool get isAmcListLoading => _isAmcListLoading;
  bool _isLoadingQuotationCustomFields = false;
  bool get isLoadingQuotationCustomFields => _isLoadingQuotationCustomFields;
  List<CustomFieldByStatusId> _customFieldQuotation = [];
  List<CustomFieldByStatusId> get customFieldQuotation => _customFieldQuotation;

  List<CustomFieldByStatusId> _additionalCustomFieldsQuotation = [];
  List<CustomFieldByStatusId> get additionalCustomFieldsQuotation =>
      _additionalCustomFieldsQuotation;

  List<Map<String, dynamic>> _savedMasterCustomFields = [];

  List<CustomFieldByStatusId> _commercialCustomFields = [];
  List<CustomFieldByStatusId> get commercialCustomFields =>
      _commercialCustomFields;

  List<CustomFieldByStatusId> _selectedCommercialFields = [];
  List<CustomFieldByStatusId> get selectedCommercialFields =>
      _selectedCommercialFields;
  set selectedCommercialFields(List<CustomFieldByStatusId> value) {
    _selectedCommercialFields = value;
    notifyListeners();
  }

  final Map<int, TextEditingController> commercialTableRowControllers = {};
  final Map<int, String> commercialTableRowDropdowns = {};
  final Map<int, String> commercialTableRowTexts = {};

  int? _editingCommercialRowIndex;
  int? get editingCommercialRowIndex => _editingCommercialRowIndex;

  void initCommercialTableRow({bool clearExisting = false}) {
    if (clearExisting) {
      commercialTableRowControllers.clear();
      commercialTableRowDropdowns.clear();
      commercialTableRowTexts.clear();
      _editingCommercialRowIndex = null;
    }
    for (var field in _commercialCustomFields) {
      if (field.customFieldId != null) {
        if (!commercialTableRowControllers.containsKey(field.customFieldId!)) {
          commercialTableRowControllers[field.customFieldId!] =
              TextEditingController(
                  text: commercialTableRowTexts[field.customFieldId!] ?? '');
        } else if (clearExisting) {
          commercialTableRowControllers[field.customFieldId!]!.clear();
        }
      }
    }
  }

  void updateCommercialTableRowDropdown(int id, String value) {
    commercialTableRowDropdowns[id] = value;
    notifyListeners();
  }

  void updateCommercialTableRowText(int id, String value) {
    commercialTableRowTexts[id] = value;
    if (commercialTableRowControllers.containsKey(id)) {
      if (commercialTableRowControllers[id]!.text != value) {
        commercialTableRowControllers[id]!.text = value;
      }
    }
  }

  TextEditingController getCommercialTableRowController(int fieldId) {
    if (!commercialTableRowControllers.containsKey(fieldId)) {
      commercialTableRowControllers[fieldId] =
          TextEditingController(text: commercialTableRowTexts[fieldId] ?? '');
    }
    return commercialTableRowControllers[fieldId]!;
  }

  List<Map<int, CustomFieldByStatusId>> get commercialTableRows {
    List<Map<int, CustomFieldByStatusId>> rows = [];
    Map<int, CustomFieldByStatusId> currentRow = {};

    for (var field in _selectedCommercialFields) {
      int realId = virtualToRealCommercialFieldId[field.customFieldId!] ??
          field.customFieldId!;

      if (currentRow.containsKey(realId)) {
        rows.add(currentRow);
        currentRow = {};
      }
      currentRow[realId] = field;
    }
    if (currentRow.isNotEmpty) {
      rows.add(currentRow);
    }
    return rows;
  }

  void addCommercialTableRow() {
    int minVirtualId = -1000;
    virtualToRealCommercialFieldId.keys.forEach((vId) {
      if (vId < minVirtualId) minVirtualId = vId;
    });
    int virtualIdCounter = minVirtualId - 1;

    for (var field in _commercialCustomFields) {
      final clonedField = CustomFieldByStatusId.fromJson(field.toJson());
      clonedField.isChecked = 1;

      String val = '';
      if (field.customFieldTypeId == 3 || field.customFieldTypeId == 4) {
        val = commercialTableRowDropdowns[field.customFieldId!] ?? '';
      } else {
        val = commercialTableRowTexts[field.customFieldId!] ??
            commercialTableRowControllers[field.customFieldId!]?.text ??
            '';
      }
      clonedField.datavalue = val;

      final vId = virtualIdCounter--;
      virtualToRealCommercialFieldId[vId] = field.customFieldId!;
      clonedField.customFieldId = vId;
      _selectedCommercialFields.add(clonedField);
    }

    for (var controller in commercialTableRowControllers.values) {
      controller.clear();
    }
    commercialTableRowDropdowns.clear();
    commercialTableRowTexts.clear();
    _editingCommercialRowIndex = null;
    notifyListeners();
  }

  void deleteCommercialTableRow(int rowIndex) {
    var rows = commercialTableRows;
    if (rowIndex >= 0 && rowIndex < rows.length) {
      var rowToDelete = rows[rowIndex];
      for (var field in rowToDelete.values) {
        _selectedCommercialFields.remove(field);
      }
      if (_editingCommercialRowIndex == rowIndex) {
        _editingCommercialRowIndex = null;
        for (var controller in commercialTableRowControllers.values) {
          controller.clear();
        }
        commercialTableRowDropdowns.clear();
        commercialTableRowTexts.clear();
      } else if (_editingCommercialRowIndex != null &&
          rowIndex < _editingCommercialRowIndex!) {
        _editingCommercialRowIndex = _editingCommercialRowIndex! - 1;
      }
      notifyListeners();
    }
  }

  void editCommercialTableRow(int rowIndex) {
    var rows = commercialTableRows;
    if (rowIndex >= 0 && rowIndex < rows.length) {
      _editingCommercialRowIndex = rowIndex;
      var rowToEdit = rows[rowIndex];

      for (var field in _commercialCustomFields) {
        int realId = field.customFieldId!;
        var existingField = rowToEdit[realId];
        String val = existingField?.datavalue ?? '';

        if (field.customFieldTypeId == 3 || field.customFieldTypeId == 4) {
          commercialTableRowDropdowns[realId] = val;
        } else {
          commercialTableRowTexts[realId] = val;
          getCommercialTableRowController(realId).text = val;
        }
      }

      notifyListeners();
    }
  }

  void updateCommercialTableRow() {
    if (_editingCommercialRowIndex == null) return;
    var rows = commercialTableRows;
    if (_editingCommercialRowIndex! >= 0 &&
        _editingCommercialRowIndex! < rows.length) {
      var rowToEdit = rows[_editingCommercialRowIndex!];

      int minVirtualId = -1000;
      virtualToRealCommercialFieldId.keys.forEach((vId) {
        if (vId < minVirtualId) minVirtualId = vId;
      });
      int virtualIdCounter = minVirtualId - 1;

      for (var field in _commercialCustomFields) {
        int realId = field.customFieldId!;
        var existingField = rowToEdit[realId];
        String val = '';
        if (field.customFieldTypeId == 3 || field.customFieldTypeId == 4) {
          val = commercialTableRowDropdowns[realId] ?? '';
        } else {
          val = commercialTableRowTexts[realId] ??
              commercialTableRowControllers[realId]?.text ??
              '';
        }

        if (existingField != null) {
          existingField.datavalue = val;
        } else {
          final clonedField = CustomFieldByStatusId.fromJson(field.toJson());
          clonedField.isChecked = 1;
          clonedField.datavalue = val;
          final vId = virtualIdCounter--;
          virtualToRealCommercialFieldId[vId] = realId;
          clonedField.customFieldId = vId;

          int lastIndex = -1;
          for (var ef in rowToEdit.values) {
            final idx = _selectedCommercialFields.indexOf(ef);
            if (idx > lastIndex) {
              lastIndex = idx;
            }
          }
          if (lastIndex != -1 &&
              lastIndex + 1 <= _selectedCommercialFields.length) {
            _selectedCommercialFields.insert(lastIndex + 1, clonedField);
          } else {
            _selectedCommercialFields.add(clonedField);
          }
          rowToEdit[realId] = clonedField;
        }
      }

      for (var controller in commercialTableRowControllers.values) {
        controller.clear();
      }
      commercialTableRowDropdowns.clear();
      commercialTableRowTexts.clear();
      _editingCommercialRowIndex = null;
      notifyListeners();
    }
  }

  Map<int, int> virtualToRealCommercialFieldId = {};
  String customerId = '0';
  String _selectedTaskTypeName = '';

  List<LeadDetails> _leadDetails = [];
  List<LeadDetails>? get leadDetails => _leadDetails;

  List<TaskCustomerModel> _taskList = [];
  List<TaskCustomerModel> get taskList => _taskList;

  int taskListPageIndex = 1;
  int taskListPageSize = 20;

  List<TaskDetails> _taskDetails = [];
  List<TaskDetails> get taskDetails => _taskDetails;

  List<TaskUserListModel> _taskUsers = [];
  List<TaskUserListModel> get taskUsers => _taskUsers;

  List<ServiceReportModel> _serviceList = [];
  List<ServiceReportModel> get serviceList => _serviceList;

  List<AmcReportModeld> _amcList = [];
  List<AmcReportModeld> get amcList => _amcList;

  List<ServiceDetailsModel> _serviceDetails = [];
  List<ServiceDetailsModel> get serviceDetails => _serviceDetails;

  List<QuatationListModel> _quotationList = [];
  List<QuatationListModel> get quotationList => _quotationList;

  List<DocumentListModel> _documentList = [];
  List<DocumentListModel> get documentList => _documentList;

  List<TaskDocumentList> _taskDocuments = [];
  List<TaskDocumentList> get taskDocuments => _taskDocuments;

  List<ql.GetQuotationbyMasterIdmodel> _quotationListByMaster = [];
  List<ql.GetQuotationbyMasterIdmodel> get quotationListByMaster =>
      _quotationListByMaster;

  List<QuotationField> _quotationFields = [];
  List<PeriodicServiceField> _periodicServiceFields = [];
  final TabState<List<TaskCustomerModel>> taskListState = TabState();
  final TabState<List<DocumentListModel>> documentListState = TabState();
  final TabState<List<QuatationListModel>> quotationListState = TabState();
  final TabState<List<TaskUserListModel>> taskOverviewState = TabState();
  final TabState<List<FollowUpHistoryModel>> historyState = TabState();
  final TabState<List<FollowUpHistoryModel>> followUpHistoryState =
      TabState(); // for activity?
  final TabState<List<PaymentModel>> paymentListState = TabState();

  List<QuotationField> get quotationFields => _quotationFields;
  List<PeriodicServiceField> get periodicServiceFields =>
      _periodicServiceFields;

  List<FollowUpHistoryModel> _followUpHistory = [];
  List<FollowUpHistoryModel> get followUpHistory => _followUpHistory;
  bool _isFollowUpHistoryLoading = false;
  bool get isFollowUpHistoryLoading => _isFollowUpHistoryLoading;

  List<PaymentModel> _paymentList = [];
  List<PaymentModel> get paymentList => _paymentList;
  bool _isPaymentListLoading = false;
  bool get isPaymentListLoading => _isPaymentListLoading;

  List<TaskHistoryModel> _taskHistoryList = [];
  List<TaskHistoryModel> get taskHistoryList => _taskHistoryList;
  bool _isHistoryLoading = false;
  bool get isHistoryLoading => _isHistoryLoading;

  List<LeadHistoryReportModel> _leadHistoryReportList = [];
  List<LeadHistoryReportModel> get leadHistoryReportList =>
      _leadHistoryReportList;
  bool _isLeadHistoryLoading = false;
  bool get isLeadHistoryLoading => _isLeadHistoryLoading;

  // Multi Items List
  List<AddedMultiItem> _multiItems = [];
  List<AddedMultiItem> get multiItems => _multiItems;

  double _mutipleItemsTotalAmount = 0.0;
  double get mutipleItemsTotalAmount => _mutipleItemsTotalAmount;
  set mutipleItemsTotalAmount(double value) {
    _mutipleItemsTotalAmount = value;
    final settingsProvider = SettingsProvider();
    if (settingsProvider.quotationItem == 1) {
      subtotalController.text = value.toStringAsFixed(2);
      gstTaxableAmountController.text = value.toStringAsFixed(2);
      cgstTaxableAmountController.text = (value / 2).toStringAsFixed(2);
      sgstTaxableAmountController.text = (value / 2).toStringAsFixed(2);
      totalGstAmountController.text = "0.00";
      totalCgstAmountController.text = "0.00";
      totalSgstAmountController.text = "0.00";
      totalGstPerController.text = "0.00";
      updateTotal();
    } else {
      notifyListeners();
    }
  }

  void clearMultiItems() {
    _multiItems.clear();
    mutipleItemsTotalAmount = 0.0;
  }

  void removeMultiItem(int index) {
    if (index >= 0 && index < _multiItems.length) {
      final removedItem = _multiItems[index];

      // Calculate total amount of all materials in this item
      final totalAmount = removedItem.materials
          .map((m) => double.parse(m.amount.toStringAsFixed(2)))
          .fold<double>(0.0, (a, b) => a + b);

      _multiItems.removeAt(index);
      mutipleItemsTotalAmount = double.parse(
          (mutipleItemsTotalAmount - totalAmount).toStringAsFixed(2));

      // Rebuild combined materials from the remaining items
      List<BillOfMaterialItem> combinedMaterials = [];
      for (var item in _multiItems) {
        for (var mat in item.materials) {
          combinedMaterials.add(BillOfMaterialItem(
            description: mat.itemMaterialName,
            brand: mat.specification,
            quantity: mat.quantity.toStringAsFixed(2),
            uom: mat.unit,
            distributor: mat.manufacture,
            price: mat.price.toString(),
            amount: mat.amount.toStringAsFixed(2),
            priceFrom: mat.priceFrom,
            priceTo: mat.priceTo,
            itemId: item.itemId,
            itemName: item.itemName,
          ));
        }
      }
      _billOfMaterialsItems = combinedMaterials;

      if (_multiItems.isNotEmpty) {
        _newItemId = _multiItems.first.itemId;
      } else {
        _newItemId = 0;
      }

      final settingsProvider = SettingsProvider();
      if (settingsProvider.quotationItem == 1) {
        recalculateCompanyQuotationItem();
      }

      notifyListeners();
    }
  }

  void addMultiItems(List<Map<String, dynamic>> newItemsData) {
    final newItems = newItemsData.map((map) {
      return AddedMultiItem.fromJson(map); // Use fromJson
    }).toList();

    _multiItems = newItems; // Append only
    notifyListeners();
  }

  String? _lastPaymentCustomerId;

  Future<void> getPaymentListApi(String customerId, BuildContext context,
      {bool forceRefresh = false}) async {
    if (!forceRefresh &&
        _lastPaymentCustomerId == customerId &&
        _paymentList.isNotEmpty) {
      return;
    }
    _lastPaymentCustomerId = customerId;
    try {
      _isPaymentListLoading = true;
      notifyListeners();
      final response = await HttpRequest.httpGetRequest(
          endPoint: '${HttpUrls.getPaymentByCustomer}/$customerId');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null && data is List) {
          _paymentList = data.map((e) => PaymentModel.fromJson(e)).toList();
        } else {
          _paymentList = [];
        }
      } else {
        _paymentList = [];
      }
    } catch (e) {
      print('Exception occurred: $e');
      _paymentList = [];
    } finally {
      _isPaymentListLoading = false;
      notifyListeners();
    }
  }

  void addAssignedWorker(UserInTaskModel user) {
    addTaskModel.taskUser ??= [];
    if (!addTaskModel.taskUser!
        .any((u) => u.userDetailsId == user.userDetailsId)) {
      addTaskModel.taskUser!.add(user);
      _selectedAssignWorker = user.userDetailsId;
      _selectedAssignWorkerName = user.userDetailsName ?? '';
      notifyListeners();
    }
  }

  void removeAssignedWorker(UserInTaskModel user) {
    addTaskModel.taskUser
        ?.removeWhere((u) => u.userDetailsId == user.userDetailsId);
    if (_selectedAssignWorker == user.userDetailsId) {
      if (addTaskModel.taskUser?.isNotEmpty ?? false) {
        _selectedAssignWorker = addTaskModel.taskUser!.first.userDetailsId;
        _selectedAssignWorkerName =
            addTaskModel.taskUser!.first.userDetailsName ?? '';
      } else {
        _selectedAssignWorker = null;
        _selectedAssignWorkerName = '';
      }
    }
    notifyListeners();
  }

  Future<void> savePaymentApi(
      PaymentModel payment, BuildContext context) async {
    try {
      Loader.showLoader(context);
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id') ??
          prefs.getString('UserId') ??
          prefs.getInt('user_id')?.toString() ??
          '1';
      payment.byUserId = int.tryParse(userId);

      final response = await HttpRequest.httpPostRequest(
          endPoint: HttpUrls.savePayment, bodyData: payment.toJson());

      if (!context.mounted) return;
      Loader.stopLoader(context);
      if (response?.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment Saved Successfully')),
        );
        getPaymentListApi(payment.customerId.toString(), context,
            forceRefresh: true);
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save payment')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Loader.stopLoader(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred')),
        );
      }
      print('Exception occurred: $e');
    }
  }

  Future<void> deletePaymentApi(
      String paymentId, String customerId, BuildContext context) async {
    try {
      Loader.showLoader(context);

      final response = await HttpRequest.httpDeleteRequest(
          endPoint: '${HttpUrls.deletePayment}/$paymentId');

      if (!context.mounted) return;
      Loader.stopLoader(context);
      if (response?.statusCode == 200) {
        getPaymentListApi(customerId, context, forceRefresh: true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment Deleted Successfully')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Failed to delete payment: ${response?.statusCode} ${response?.statusMessage}')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Loader.stopLoader(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('An error occurred: $e')),
        );
      }
      print('Exception occurred: $e');
    } finally {
      Navigator.of(context).pop();
      notifyListeners();
    }
  }

  String? _lastFollowUpHistoryCustomerId;

  Future<void> getFollowUpHistory(String customerId, BuildContext context,
      {bool forceRefresh = false}) async {
    if (!forceRefresh &&
        _lastFollowUpHistoryCustomerId == customerId &&
        _followUpHistory.isNotEmpty) {
      return;
    }
    _lastFollowUpHistoryCustomerId = customerId;
    try {
      _isFollowUpHistoryLoading = true;
      final settingsProvider =
          context.read<SettingsProvider>();
      String url = HttpUrls.followUpHistory;
      if (settingsProvider.ramcoHistory == 1) {
        url = HttpUrls.getAllHistory; // only for ramco
      }
      notifyListeners();
      final response = await HttpRequest.httpGetRequest(
          endPoint: '$url?Customer_Id=$customerId');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null && data is List) {
          _followUpHistory =
              data.map((e) => FollowUpHistoryModel.fromJson(e)).toList();
        } else {
          _followUpHistory = [];
        }
      } else {
        _followUpHistory = [];
      }
    } catch (e) {
      print('Exception occurred: $e');
      _followUpHistory = [];
    } finally {
      _isFollowUpHistoryLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateRemark({
    required BuildContext context,
    required String customerId,
    required String followUpId,
    required String updatedRemark,
    int? statusId,
    String? statusName,
    int? toUserId,
    String? toUserName,
    String? followUpDate,
  }) async {
    if (updatedRemark.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Remark cannot be empty'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    try {
      final bodyData = {
        "FollowUp": {
          if (followUpId.isNotEmpty && followUpId != "0")
            "FollowUp_Id": int.tryParse(followUpId) ?? followUpId,
          "Remark": updatedRemark.trim(),
          if (statusId != null && statusId != 0) "Status_Id": statusId,
          if (statusName != null && statusName.isNotEmpty)
            "Status_Name": statusName,
          if (toUserId != null && toUserId != 0) "To_User_Id": toUserId,
          if (toUserName != null && toUserName.isNotEmpty)
            "To_User_Name": toUserName,
          if (followUpDate != null && followUpDate.isNotEmpty)
            "Next_FollowUp_date": followUpDate,
        },
        "Customer_Id": int.tryParse(customerId) ?? customerId,
      };

      final response = await HttpRequest.httpPostRequest(
        endPoint: HttpUrls.saveFollowUp,
        bodyData: bodyData,
      );

      if (response != null &&
          (response.statusCode == 200 || response.statusCode == 201)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Remark updated successfully'),
            backgroundColor: Color(0xFF10B981),
          ),
        );

        await getFollowUpHistory(customerId, context, forceRefresh: true);
        return true;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to update remark. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
        return false;
      }
    } catch (e) {
      debugPrint('Error updating remark: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }
  }

  Future<void> getLeadHistoryReport(
      String customerId, BuildContext context) async {
    try {
      _isLeadHistoryLoading = true;
      notifyListeners();
      final response = await HttpRequest.httpGetRequest(
          endPoint:
              '${HttpUrls.searchLeadHistoryReport}?Customer_Id=$customerId');

      if (response.statusCode == 200) {
        final data = response.data;
        final newData = data["Data"] ?? [];
        if (newData != null && newData is List) {
          _leadHistoryReportList =
              newData.map((e) => LeadHistoryReportModel.fromJson(e)).toList();
        } else {
          _leadHistoryReportList = [];
        }
      } else {
        _leadHistoryReportList = [];
      }
    } catch (e) {
      print('Exception occurred: $e');
      _leadHistoryReportList = [];
    } finally {
      _isLeadHistoryLoading = false;
      notifyListeners();
    }
  }

  String? _selectedStockStatus;
  String? get selectedStockStatus => _selectedStockStatus;
  String? _selectedStockStatusName;
  String? get selectedStockStatusName => _selectedStockStatusName;

//task
  final TextEditingController taskChoosedateController =
      TextEditingController();
  final TextEditingController taskChoosetimeController =
      TextEditingController();
  final TextEditingController taskDescriptionController =
      TextEditingController();
  final TextEditingController taskTypeController = TextEditingController();
  final TextEditingController amcStatusNameController = TextEditingController();
  final TextEditingController commissionController = TextEditingController();
  int _selectedPriorityId = 0;
  int get selectedPriorityId => _selectedPriorityId;
  set selectedPriorityId(int id) {
    _selectedPriorityId = id;
    notifyListeners();
  }

  //service
  final TextEditingController serviceTypeController = TextEditingController();
  final TextEditingController serviceStatusNameController =
      TextEditingController();
  final TextEditingController serviceController = TextEditingController();
  final TextEditingController serviceAmountController = TextEditingController();
  //amc
  final TextEditingController amcProductNameController =
      TextEditingController();
  final TextEditingController amcServiceController = TextEditingController();
  final TextEditingController amcDescriptionController =
      TextEditingController();

  final TextEditingController amcAmountController = TextEditingController();
  final TextEditingController statusController = TextEditingController();

  final TextEditingController fromDateController = TextEditingController();
  final TextEditingController toDateController = TextEditingController();
  final TextEditingController amcTotalDurationController =
      TextEditingController();
  final TextEditingController amcPeriodIntervalController =
      TextEditingController();
  final TextEditingController amcCategoryController = TextEditingController();
  final TextEditingController nextServiceDateController =
      TextEditingController();

  int? _selectedAMCStatus;
  int? get selectedAMCStatus => _selectedAMCStatus;
  int? _selectedAMCCategory;
  int? get selectedAMCCategory => _selectedAMCCategory;
  String? _selectedAMCStatusName;
  String? get selectedAMCStatusName => _selectedAMCStatusName;
  List<MaintenanceDate> _maintenanceDates = [];
  List<MaintenanceDate> get maintenanceDates => _maintenanceDates;
  int _monthInterval = 0;
  int _yearInterval = 0;
  int get monthInterval => _monthInterval;
  int get yearInterval => _yearInterval;

  //quotations
  final TextEditingController qproductnameController = TextEditingController();
  final TextEditingController rejectionReasonController =
      TextEditingController();
  final TextEditingController qsubsidyAmountController =
      TextEditingController();
  final TextEditingController qDiscountController = TextEditingController();
  bool _isSubsidyChecked = false;
  bool get isSubsidyChecked => _isSubsidyChecked;
  set isSubsidyChecked(bool value) {
    _isSubsidyChecked = value;
    updateTotal();
    notifyListeners();
  }

  final TextEditingController itemNameController = TextEditingController();
  final TextEditingController itemHsnController = TextEditingController();
  final TextEditingController itemPriceController = TextEditingController();
  final TextEditingController itemMrpController = TextEditingController();
  final TextEditingController itemTotalController = TextEditingController();
  final TextEditingController itemQuantityController = TextEditingController();
  final TextEditingController itemGstController = TextEditingController();
  final TextEditingController itemGstPercentController =
      TextEditingController(text: '0'); // gst % is from backend
  final TextEditingController itemAdCessController = TextEditingController();
  final TextEditingController itemUnitController = TextEditingController();
  final TextEditingController gstTaxableAmountController =
      TextEditingController();
  final TextEditingController cgstTaxableAmountController =
      TextEditingController();
  final TextEditingController sgstTaxableAmountController =
      TextEditingController();
  final TextEditingController totalGstAmountController =
      TextEditingController();
  final TextEditingController totalCgstAmountController =
      TextEditingController();
  final TextEditingController totalSgstAmountController =
      TextEditingController();
  final TextEditingController totalGstPerController = TextEditingController();
  final TextEditingController totalCgstPerController = TextEditingController();
  final TextEditingController totalSgstPerController = TextEditingController();
  final TextEditingController totalAdCESSController = TextEditingController();
  final TextEditingController shippingChargesController =
      TextEditingController();
  TextEditingController roundoffController = TextEditingController();
  TextEditingController subtotalController = TextEditingController();
  TextEditingController totalController = TextEditingController();
  final TextEditingController qtermsConditionsController =
      TextEditingController();
  final TextEditingController qwarrentyController = TextEditingController();
  final TextEditingController billdescriptionController =
      TextEditingController();
  final TextEditingController billmakeController = TextEditingController();
  final TextEditingController billquantityController = TextEditingController();
  final TextEditingController billdistributorController =
      TextEditingController();
  final TextEditingController billinvoiceController = TextEditingController();
  final TextEditingController billuomController = TextEditingController();
  int selectedBomItemId = 0;
  String selectedBomItemName = '';
  TextEditingController quotationStatusController = TextEditingController();
  TextEditingController systemPriceController = TextEditingController();
  TextEditingController additionalStructureController = TextEditingController();
  TextEditingController feasibilityFeeController = TextEditingController();
  TextEditingController registrationFeeController = TextEditingController();
  TextEditingController feasibilityFeeThreeController = TextEditingController();
  TextEditingController registrationFeeThreeController =
      TextEditingController();
  bool _isAdditionalGstRequired = false;
  bool get isAdditionalGstRequired => _isAdditionalGstRequired;
  set isAdditionalGstRequired(bool value) {
    _isAdditionalGstRequired = value;
    notifyListeners();
  }

  // when qutaion item is tick in company
  TextEditingController newItemNameController = TextEditingController();
  int _newItemId = 0;
  int get newItemId => _newItemId;
  set newItemId(int value) {
    _newItemId = value;
    notifyListeners();
  }

  String _selectedItemName = '';
  String get selectedItemName => _selectedItemName;
  void setSelectedItemName(String name) {
    _selectedItemName = name;
    notifyListeners();
  }

  double aggregatedPriceFrom = 0.0;
  double aggregatedPriceTo = 0.0;

  final TextEditingController profitController = TextEditingController();
  bool _isPercentage = false;
  bool get isPercentage => _isPercentage;
  set isPercentage(bool value) {
    _isPercentage = value;
    updateTotal();
  }

  final TextEditingController billpriceController = TextEditingController();
  final TextEditingController billamountController = TextEditingController();

  double _billTotalAmount = 0.0;
  double get billTotalAmount => _billTotalAmount;
  set billTotalAmount(double value) {
    _billTotalAmount = value;
    notifyListeners();
  }

  void updatebillOfMaterialsItems(List<ItemSettings> expenseItems) {
    // Map each ItemSettings to BillOfMaterialItem and replace the current list
    _billOfMaterialsItems = expenseItems
        .map(
          (item) => BillOfMaterialItem(
            description: item.itemMaterialName,
            brand: item.specification,
            quantity: item.quantity.toString(),
            uom: item.unit,
            distributor: item.manufacture,
            price: item.price.toString(),
            amount: (item.price * item.quantity).toStringAsFixed(2),
            priceFrom: item.priceFrom,
            priceTo: item.priceTo,
            itemId: _newItemId != 0 ? _newItemId : null,
            itemName: _selectedItemName.isNotEmpty ? _selectedItemName : null,
          ),
        )
        .toList();
    final settingsProvider = SettingsProvider();
    if (settingsProvider.quotationItem == 1) {
      recalculateCompanyQuotationItem();
    }
    notifyListeners();
  }

  Future<void> fetchAndSetMaterialsForMultipleItems(
      List<Map<String, dynamic>> selectedItems,
      ExpenseProvider expenseProvider,
      BuildContext context) async {
    try {
      Loader.showLoader(context);
      List<BillOfMaterialItem> combinedMaterials = [];
      _newItemId = selectedItems.isNotEmpty ? selectedItems.first['itemId'] : 0;

      for (var item in selectedItems) {
        final int itemId = item['itemId'] as int;
        final double userQty = (item['quantity'] as num?)?.toDouble() ?? 1.0;

        // await expenseProvider.getItemMaterialList(itemId, context);

        final materialsData = item['materials'] as List<dynamic>? ?? [];
        if (materialsData.isNotEmpty) {
          for (var matMap in materialsData) {
            final mat = ItemSettings.fromJson(matMap as Map<String, dynamic>);
            final double totalQty = mat.quantity;
            final double amount = mat.price * totalQty;
            combinedMaterials.add(BillOfMaterialItem(
              description: mat.itemMaterialName,
              brand: mat.specification,
              quantity: totalQty.toStringAsFixed(2),
              uom: mat.unit,
              distributor: mat.manufacture,
              price: mat.price.toString(),
              amount: amount.toStringAsFixed(2),
              priceFrom: mat.priceFrom,
              priceTo: mat.priceTo,
              itemId: itemId,
              itemName: (item['itemName'] ?? item['ItemName'] ?? '').toString(),
            ));
          }
        } else {
          final materials = expenseProvider.RealItems;
          for (var mat in materials) {
            final double totalQty = mat.quantity;
            final double amount = mat.price * totalQty;
            combinedMaterials.add(BillOfMaterialItem(
              description: mat.itemMaterialName,
              brand: mat.specification,
              quantity: totalQty.toStringAsFixed(2),
              uom: mat.unit,
              distributor: mat.manufacture,
              price: mat.price.toString(),
              amount: amount.toStringAsFixed(2),
              priceFrom: mat.priceFrom,
              priceTo: mat.priceTo,
              itemId: itemId,
              itemName: (item['itemName'] ?? item['ItemName'] ?? '').toString(),
            ));
          }
        }
      }

      _billOfMaterialsItems = combinedMaterials;

      final settingsProvider = SettingsProvider();
      if (settingsProvider.quotationItem == 1) {
        recalculateCompanyQuotationItem();
      }
      notifyListeners();
    } catch (e) {
      print("Error fetching materials for multiple items: $e");
    } finally {
      Loader.stopLoader(context);
      // Navigator.pop(context);
    }
  }

  void companyQuotationItemsCalulate(BuildContext context) {
    try {
      double quantity = double.tryParse(billquantityController.text) ?? 0;
      double price = double.tryParse(billpriceController.text) ?? 0;
      print("quantity: $quantity");
      print("price: $price");
      double total = quantity * price;

      final currentItem = _billOfMaterialsItems[editBillOfMaterialsIndex!];

      double priceFrom = double.tryParse(currentItem.priceFrom ?? '0') ?? 0;
      double priceTo = double.tryParse(currentItem.priceTo ?? '0') ?? 0;

      print("priceFrom: $priceFrom");
      print("priceTo: $priceTo");
      print("total: $total");

      final bool hasMinLimit = priceFrom > 0;
      final bool hasMaxLimit = priceTo > 0;

      // Validation: Show AlertDialog if total is out of range (only when limits are configured)
      if (hasMinLimit || hasMaxLimit) {
        if ((hasMinLimit && total < priceFrom) ||
            (hasMaxLimit && total > priceTo)) {
          String rangeText;
          if (hasMinLimit && hasMaxLimit) {
            rangeText = 'between $priceFrom and $priceTo';
          } else if (hasMinLimit) {
            rangeText = 'at least $priceFrom';
          } else {
            rangeText = 'up to $priceTo';
          }

          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Invalid Amount'),
              content: Text(
                'Total amount must be $rangeText.\n\n'
                'Current total: ${total.toStringAsFixed(2)}',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
          return; // Important: Stop execution, do not update amount
        }
      }

      // If validation passes, update the amount
      billamountController.text = total.toStringAsFixed(2);

      // Update current item amount
      currentItem.amount = total.toStringAsFixed(2);

      // Recalculate total of all items
      billTotalAmount = _billOfMaterialsItems.fold(
        0.0,
        (sum, item) {
          final amount = double.tryParse(item.amount ?? '0') ?? 0.0;
          return sum + amount;
        },
      );

      final settingsProvider = SettingsProvider();
      if (settingsProvider.quotationItem == 1) {
        recalculateCompanyQuotationItem();
      }

      print('Updated billTotalAmount: $billTotalAmount');
      print(_billOfMaterialsItems.map((item) => item.toJson()).toList());
    } catch (e) {
      print('Error calculating total: $e');
    }
    notifyListeners();
  }

  /// Recalculates the single auto-managed quotation item whenever the BOM
  /// list or the selected profit changes (company-quotation mode only).
  void recalculateCompanyQuotationItem() {
    if (_billOfMaterialsItems.isEmpty) {
      _billTotalAmount = 0.0;
      _items.clear();
      _commercialItems.clear();
      subtotalController.text = "0.00";
      totalController.text = "0.00";
      gstTaxableAmountController.text = "0.00";
      cgstTaxableAmountController.text = "0.00";
      sgstTaxableAmountController.text = "0.00";
      totalGstAmountController.text = "0.00";
      totalCgstAmountController.text = "0.00";
      totalSgstAmountController.text = "0.00";
      totalGstPerController.text = "0.00";
      totalCgstPerController.text = "0.00";
      totalSgstPerController.text = "0.00";
      totalAdCESSController.text = "0.00";
      return;
    }

    // final double bomTotal = _billOfMaterialsItems.fold(0.0, (sum, item) {
    //   final amount = double.tryParse(item.amount ?? '0') ?? 0.0;
    //   return sum + amount;
    // });
    // _billTotalAmount = bomTotal;

    // final double profitValue = double.tryParse(profitController.text) ?? 0.0;
    double finalTotal = _mutipleItemsTotalAmount;

    // if (isPercentage) {
    //   finalTotal = bomTotal + (bomTotal * profitValue / 100);
    // } else {
    //   finalTotal = bomTotal + profitValue;
    // }
    // _mutipleItemsTotalAmount = finalTotal;
    final String itemName =
        _selectedItemName.isNotEmpty ? _selectedItemName : 'Item';

    // 3. Inject exactly one auto-item depending on quotation type
    if (_selectedQuotationType == 1) {
      // Residential
      final autoItem = Item(
        ItemName: itemName,
        Hsn: '',
        UnitPrice: finalTotal,
        Quantity: 1,
        MRP: '',
        GST: 0,
        GSTPercent: 0,
        AdCESS: 0,
        Unit: '',
        Amount: finalTotal,
      );
      _items = [autoItem];
      subtotalController.text = finalTotal.toStringAsFixed(2);
      gstTaxableAmountController.text = finalTotal.toStringAsFixed(2);
      cgstTaxableAmountController.text = (finalTotal / 2).toStringAsFixed(2);
      sgstTaxableAmountController.text = (finalTotal / 2).toStringAsFixed(2);
      totalGstAmountController.text = "0.00";
      totalCgstAmountController.text = "0.00";
      totalSgstAmountController.text = "0.00";
      totalGstPerController.text = "0.00";
      totalCgstPerController.text = "0.00";
      totalSgstPerController.text = "0.00";
      totalAdCESSController.text = "0.00";
      updateTotal();
    } else if (_selectedQuotationType == 2) {
      // Commercial
      final autoItem = CommercialItemModel(
        description: itemName,
        unitPrice: finalTotal.toStringAsFixed(2),
        total: finalTotal.toStringAsFixed(2),
      );
      _commercialItems = [autoItem];
      subtotalController.text = finalTotal.toStringAsFixed(2);
      updateTotal();
    } else {
      updateTotal();
    }
    notifyListeners();
  }
  //

  List<QuotationTypeModel> _quotationTypeData = [];
  List<QuotationTypeModel> get quotationTypeData => _quotationTypeData;
  set quotationTypeData(List<QuotationTypeModel> value) {
    _quotationTypeData = value;
    notifyListeners();
  }

  TextEditingController quotationTypeController = TextEditingController();
  int _selectedQuotationType = 0;
  int get selectedQuotationType => _selectedQuotationType;
  set selectedQuotationType(int value) {
    _selectedQuotationType = value;
    notifyListeners();
  }

  int _selectedQuotationTypeCustomField = 0;
  int get selectedQuotationTypeCustomField => _selectedQuotationTypeCustomField;
  set selectedQuotationTypeCustomField(int value) {
    _selectedQuotationTypeCustomField = value;
    notifyListeners();
  }

  bool get isResidential {
    if (_selectedQuotationTypeCustomField == 1) return true;
    final name = quotationTypeController.text.toLowerCase().trim();
    return name.contains('residential');
  }

  bool get isCommercial {
    if (_selectedQuotationTypeCustomField == 2) return true;
    final name = quotationTypeController.text.toLowerCase().trim();
    return name.contains('commercial');
  }

  final TextEditingController quotationDescriptionController =
      TextEditingController();
  final TextEditingController quotationDescription2Controller =
      TextEditingController();
  final TextEditingController quotationDescription3Controller =
      TextEditingController();
  final TextEditingController qEntryDateController = TextEditingController();

  final TextEditingController structureItemsController =
      TextEditingController();
  final TextEditingController structureQtyController = TextEditingController();
  final TextEditingController structureBrandController =
      TextEditingController();
  final TextEditingController structureSpecificationController =
      TextEditingController();
  List<StructureMaterialItem> _structureMaterialsItems = [];
  List<StructureMaterialItem> get structureMaterialsItems =>
      _structureMaterialsItems;
  int? _editStructureMaterialsIndex;
  int? get editStructureMaterialsIndex => _editStructureMaterialsIndex;

  int? _selectedBranchId;
  int? get selectedBranchId => _selectedBranchId;
  set selectedBranchId(int? value) {
    _selectedBranchId = value;
    notifyListeners();
  }

  //commercial
  TextEditingController commercialDescriptionController =
      TextEditingController();
  TextEditingController commercialDCCapacityController =
      TextEditingController();
  TextEditingController commercialACCapacityController =
      TextEditingController();
  TextEditingController commercialUnitPriceController = TextEditingController();
  TextEditingController commercialTotalController = TextEditingController();
  TextEditingController commercialQtyController = TextEditingController();
  TextEditingController commercialGSTController = TextEditingController();
  TextEditingController commercialGSTPercController = TextEditingController();
  List<CommercialItemModel> _commercialItems = [];
  List<CommercialItemModel> get commercialItems => _commercialItems;
  set commercialItems(List<CommercialItemModel> value) {
    _commercialItems = value;
    notifyListeners();
  }

  int? _editCommercialIndex;
  int? get editCommercialIndex => _editCommercialIndex;

  void setEditCommercialItemIndex(int? index) {
    _editCommercialIndex = index;
    notifyListeners();
  }

  //scope of work
  TextEditingController designAndEngineeringController =
      TextEditingController();
  TextEditingController a3SScopeController = TextEditingController();
  TextEditingController clientScopeController = TextEditingController();
  List<ScopeOfWorkModel> _scopeOfWorkItems = [];
  List<ScopeOfWorkModel> get scopeOfWorkItems => _scopeOfWorkItems;
  set scopeOfWorkItems(List<ScopeOfWorkModel> value) {
    _scopeOfWorkItems = value;
    notifyListeners();
  }

  int? _editScopeOfWorkIndex;
  int? get editScopeOfWorkIndex => _editScopeOfWorkIndex;

  void setEditScopeOfWorkItemIndex(int? index) {
    _editScopeOfWorkIndex = index;
    notifyListeners();
  }

  //cableDetails
  final TextEditingController cableStructureController =
      TextEditingController();
  final TextEditingController cableTypeController = TextEditingController();
  final TextEditingController cableShortCircuitTempController =
      TextEditingController();
  final TextEditingController cableStandardController = TextEditingController();
  final TextEditingController cableConductorClassController =
      TextEditingController();
  final TextEditingController cableMaterialController = TextEditingController();
  final TextEditingController cableProtectionController =
      TextEditingController();
  final TextEditingController cableWarrantyController = TextEditingController();
  final TextEditingController cableTensileStrengthController =
      TextEditingController();

  //solarPV
  final TextEditingController plantCapacityController = TextEditingController();
  final TextEditingController moduleTechnologiesController =
      TextEditingController();
  final TextEditingController mountingStructureTechnologiesController =
      TextEditingController();
  final TextEditingController projectSchemeController = TextEditingController();
  final TextEditingController powerEvacuationController =
      TextEditingController();
  final TextEditingController areaApproximateController =
      TextEditingController();
  final TextEditingController solarPlantOutputConnectionController =
      TextEditingController();
  final TextEditingController schemeController = TextEditingController();

//financial controllers
  final TextEditingController qvalidityController = TextEditingController();
  final TextEditingController qtendorNumberController = TextEditingController();
  final TextEditingController paymentTermsController = TextEditingController();
  final TextEditingController incoTermsController = TextEditingController();
  final TextEditingController advanceController = TextEditingController();
  final TextEditingController deliveryController = TextEditingController();
  final TextEditingController workCompletionController =
      TextEditingController();
//production Chart
  final TextEditingController unitProductionChartController =
      TextEditingController();
  final TextEditingController dailyController = TextEditingController();
  final TextEditingController monthlyController = TextEditingController();
  final TextEditingController remarksController = TextEditingController();
  int? _selectedQuotationStatus;
  int? get selectedQuotationStatus => _selectedQuotationStatus;
  String? _selectedQuotationStatusName;
  String? get selectedQuotationStatusName => _selectedQuotationStatusName;

  //profile
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController districtController = TextEditingController();
  final TextEditingController pincodeController = TextEditingController();
  final TextEditingController maplinkController = TextEditingController();
  final TextEditingController stateController = TextEditingController();

  List<BillOfMaterialItem> _billOfMaterialsItems = [];
  List<BillOfMaterialItem> get billOfMaterialsItems => _billOfMaterialsItems;

  List<NewBillOfMaterialItem> _newBillOfMaterialsItems = [];
  List<NewBillOfMaterialItem> get newBillOfMaterialsItems =>
      _newBillOfMaterialsItems;

  List<CustomFieldByStatusId> _bomCustomFields = [];
  List<CustomFieldByStatusId> get bomCustomFields => _bomCustomFields;
  bool _isLoadingBomCustomFields = false;
  bool get isLoadingBomCustomFields => _isLoadingBomCustomFields;

  int? _selectedNewBomItemId;
  int? get selectedNewBomItemId => _selectedNewBomItemId;
  set selectedNewBomItemId(int? value) {
    _selectedNewBomItemId = value;
    notifyListeners();
  }

  String _selectedNewBomItemName = '';
  String get selectedNewBomItemName => _selectedNewBomItemName;
  set selectedNewBomItemName(String value) {
    _selectedNewBomItemName = value;
    notifyListeners();
  }

  int? _selectedNewBomBrandId;
  int? get selectedNewBomBrandId => _selectedNewBomBrandId;
  set selectedNewBomBrandId(int? value) {
    _selectedNewBomBrandId = value;
    notifyListeners();
  }

  String _selectedNewBomBrandName = '';
  String get selectedNewBomBrandName => _selectedNewBomBrandName;
  set selectedNewBomBrandName(String value) {
    _selectedNewBomBrandName = value;
    notifyListeners();
  }

  int? _selectedNewBomSpecId;
  int? get selectedNewBomSpecId => _selectedNewBomSpecId;
  set selectedNewBomSpecId(int? value) {
    _selectedNewBomSpecId = value;
    notifyListeners();
  }

  String _selectedNewBomSpecName = '';
  String get selectedNewBomSpecName => _selectedNewBomSpecName;
  set selectedNewBomSpecName(String value) {
    _selectedNewBomSpecName = value;
    notifyListeners();
  }

  int? _selectedNewBomRatingId;
  int? get selectedNewBomRatingId => _selectedNewBomRatingId;
  set selectedNewBomRatingId(int? value) {
    _selectedNewBomRatingId = value;
    notifyListeners();
  }

  String _selectedNewBomRatingName = '';
  String get selectedNewBomRatingName => _selectedNewBomRatingName;
  set selectedNewBomRatingName(String value) {
    _selectedNewBomRatingName = value;
    notifyListeners();
  }

  final TextEditingController newBomQuantityController =
      TextEditingController();
  int? _editNewBomIndex;
  int? get editNewBomIndex => _editNewBomIndex;
  void setNewBomIndex(int? index) {
    _editNewBomIndex = index;
    notifyListeners();
  }

  List<ProductionChartItem> _productionItems = [];
  List<ProductionChartItem> get productionItems => _productionItems;
  List<Item> _items = [];
  List<Item> get items => _items;
  int? _selectedQuotationItemId;
  int? get selectedQuotationItemId => _selectedQuotationItemId;
  set selectedQuotationItemId(int? value) {
    _selectedQuotationItemId = value;
    notifyListeners();
  }
  int? _editIndex;
  int? get editIndex => _editIndex;
  int? _editBillOfMaterialsIndex;
  int? _editProductionIndex;

  int? _totalAmount;
  int get totalAmount => _totalAmount ?? 0;
  int? get editBillOfMaterialsIndex => _editBillOfMaterialsIndex;
  int? get editProductionIndex => _editProductionIndex;

  void setBillOfMaterialIndex(int? index) {
    _editBillOfMaterialsIndex = index;
    notifyListeners();
  }

  void setStructureMaterialsIndex(int? index) {
    _editStructureMaterialsMaterialsIndex(index);
  }

  void _editStructureMaterialsMaterialsIndex(int? index) {
    _editStructureMaterialsIndex = index;
    notifyListeners();
  }

  ScrollController imageScrollController = ScrollController();
  ScrollController imageScrollControllerList = ScrollController();
  ScrollController taskScrollController = ScrollController();
  ScrollController taskScrollControllerList = ScrollController();

  //refund
  final TextEditingController electricalsectioncontroller =
      TextEditingController();
  final TextEditingController electricalsectionplacecontroller =
      TextEditingController();
  final TextEditingController consumernumbercontroller =
      TextEditingController();
  final TextEditingController kwcapacitycontroller = TextEditingController();
  final TextEditingController accountnamecontroller = TextEditingController();
  final TextEditingController accountnumbercontroller = TextEditingController();
  final TextEditingController banknamecontroller = TextEditingController();
  final TextEditingController ifsccontroller = TextEditingController();
  final TextEditingController refundamountcontroller = TextEditingController();
  final TextEditingController reasoncontroller = TextEditingController();

  List<RefundData> _refundList = [];
  List<RefundData> get refundList => _refundList;

  //reciept
  List<ReceiptListModel> _receiptList = [];
  List<ReceiptListModel> get receiptList => _receiptList;
  final TextEditingController recieptDescriptionController =
      TextEditingController();
  final TextEditingController recieptAmountController = TextEditingController();

  //payment
  final TextEditingController paymentDateController = TextEditingController();
  final TextEditingController paymentAmountController = TextEditingController();
  final TextEditingController paymentModeController = TextEditingController();
  final TextEditingController paymentDescriptionController =
      TextEditingController();

  //invoice
  List<CustomerInvoice> _invoiceList = [];
  List<CustomerInvoice> get invoiceList => _invoiceList;
  final TextEditingController invoiceDescriptionController =
      TextEditingController();
  final TextEditingController invoiceAmountController = TextEditingController();

  String invoiceTotal = '';
  String recieptTotal = '';
  String balanceTotal = '';

  //job sheet
  List<SolarPanelDetails> _formDetails = [];
  List<SolarPanelDetails> get formDetails => _formDetails;

  set monthInterval(int value) {
    _monthInterval = value;
  }

  set yearInterval(int value) {
    _yearInterval = value;
  }

  // Task Overview Tab Data
  List<Department> _customerTaskDepartments = [];
  List<Department> get customerTaskDepartments => _customerTaskDepartments;

  List<TaskCustomerModel> _customerTaskOverviewTasks = [];
  List<TaskCustomerModel> get customerTaskOverviewTasks =>
      _customerTaskOverviewTasks;

  bool _isTaskOverviewLoading = false;
  bool get isTaskOverviewLoading => _isTaskOverviewLoading;

  String? _lastTaskOverviewCustomerId;

  Future<void> getCustomerTaskOverview(String customerId,
      {bool forceRefresh = false}) async {
    if (!forceRefresh &&
        _lastTaskOverviewCustomerId == customerId &&
        _customerTaskOverviewTasks.isNotEmpty) {
      return;
    }
    _lastTaskOverviewCustomerId = customerId;
    try {
      _isTaskOverviewLoading = true;
      notifyListeners();

      final response = await HttpRequest.httpGetRequest(
        endPoint: '${HttpUrls.getTaskOverview}?Customer_Id=$customerId',
      );

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null && data is List && data.isNotEmpty) {
          // Use the existing fromJson â€“ this is the correct way
          _customerTaskOverviewTasks = data
              .map<TaskCustomerModel>(
                  (json) => TaskCustomerModel.fromJson(json))
              .toList();

          // Create simple departments (optional â€“ for Gantt/Timeline if needed)
          final Map<String, List<TaskCustomerModel>> groups = {};
          for (var t in _customerTaskOverviewTasks) {
            groups.putIfAbsent(t.taskTypeName, () => []).add(t);
          }

          _customerTaskDepartments = groups.entries.map((entry) {
            return Department(
              departmentName: 'Overview',
              taskCount: entry.value.length,
              tasks: [
                Task(
                  taskTypeName: entry.key,
                  subTaskCount: entry.value.length,
                  taskTypeId: entry.value.first.taskTypeId,
                )
              ],
            );
          }).toList();
        } else {
          _customerTaskOverviewTasks = [];
          _customerTaskDepartments = [];
        }
      } else {
        _customerTaskOverviewTasks = [];
        _customerTaskDepartments = [];
      }
    } catch (e) {
      print('Exception occurred in getCustomerTaskOverview: $e');
      _customerTaskOverviewTasks = [];
      _customerTaskDepartments = [];
    } finally {
      _isTaskOverviewLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchTaskHistory(String taskId) async {
    try {
      _isHistoryLoading = true;
      _taskHistoryList = [];
      notifyListeners();

      final response = await HttpRequest.httpGetRequest(
        endPoint: '${HttpUrls.getTaskHistory}?Task_Id=$taskId&Is_Date=0',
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
      print('Error fetching task history: $e');
      _taskHistoryList = [];
    } finally {
      _isHistoryLoading = false;
      notifyListeners();
    }
  }

  Future<void> getCustomFieldsByQuotationId(BuildContext context) async {
    try {
      _isLoadingQuotationCustomFields = true;

      // Preserve user-entered/selected values before refreshing fields
      final Map<int, String> preservedValues = {};
      for (final field in _customFieldQuotation) {
        final id = field.customFieldId;
        final val = field.datavalue?.trim() ?? '';
        if (id != null && val.isNotEmpty) {
          preservedValues[id] = field.datavalue!;
        }
      }
      final currentWidgetValues =
          customFieldQuotationKey.currentState?.getFieldValues() ?? [];
      for (final fv in currentWidgetValues) {
        final id = fv.customFieldId;
        final val = fv.value?.trim() ?? '';
        if (id != null && val.isNotEmpty) {
          preservedValues[id] = fv.value!;
        }
      }

      _customFieldQuotation.clear();
      final response = await HttpRequest.httpGetRequest(
          endPoint:
              "${HttpUrls.getCustomFieldQuotation}/$_selectedQuotationType/$customerId");

      if (response.statusCode == 200) {
        _isLoadingQuotationCustomFields = false;

        final data = response.data;
        print('Custom fields by quotation ID: $data');
        if (data != null && data.isNotEmpty) {
          _customFieldQuotation = (data as List<dynamic>)
              .map((e) => CustomFieldByStatusId.fromJson(e))
              .toList();
        }

        if (_savedMasterCustomFields.isNotEmpty) {
          populateCustomFieldsFromMaster(_savedMasterCustomFields);
        } else {
          for (final field in _customFieldQuotation) {
            final id = field.customFieldId;
            if (id != null && preservedValues.containsKey(id)) {
              field.datavalue = preservedValues[id];
            }
            if (id != null && (field.datavalue?.isNotEmpty ?? false)) {
              customFieldQuotationKey.currentState
                  ?.updateFieldValue(id, field.datavalue);
            }
          }
        }

        notifyListeners();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('An error occurred')));
    } finally {
      _isLoadingQuotationCustomFields = false;
      notifyListeners();
    }
  }

  Future<void> getAdditionalCustomFields(BuildContext context) async {
    try {
      final response = await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.getAllCustomField);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null) {
          List<dynamic> fieldsData = [];
          if (data is Map<String, dynamic> && data.containsKey('data')) {
            fieldsData = data['data'] as List<dynamic>;
          } else if (data is List) {
            fieldsData = data;
          }

          if (fieldsData.isNotEmpty) {
            final allFields = fieldsData
                .map((e) => CustomFieldByStatusId.fromJson(e))
                .toList();
            _additionalCustomFieldsQuotation = allFields
                .where((f) => f.customFieldId == 361 || f.customFieldId == 362)
                .toList();
            print(
                "Successfully loaded additional custom fields: ${_additionalCustomFieldsQuotation.length}");
          } else {
            _additionalCustomFieldsQuotation = [];
          }
        } else {
          _additionalCustomFieldsQuotation = [];
        }

        if (quotationListByMaster.isNotEmpty) {
          final quotation = quotationListByMaster.first;
          populateCustomFieldsFromMaster(quotation.quotationCustomFields);
        }

        notifyListeners();
      }
    } catch (e) {
      print('Exception occurred: $e');
    }
  }

  Future<void> getBomCustomFields(BuildContext context) async {
    try {
      _isLoadingBomCustomFields = true;
      notifyListeners();

      final response = await HttpRequest.httpGetRequest(
        endPoint: HttpUrls.getAllCustomField,
      );

      debugPrint('========== getBomCustomFields RAW ==========');
      debugPrint('Status: ${response.statusCode}');
      debugPrint('Data type: ${response.data.runtimeType}');

      if (response.statusCode == 200 && response.data != null) {
        List<dynamic> fieldsData = [];

        final data = response.data;

        // Handle all possible response formats
        if (data is List) {
          fieldsData = data;
        } else if (data is Map) {
          if (data['data'] is List) {
            fieldsData = data['data'];
          } else if (data['Data'] is List) {
            fieldsData = data['Data'];
          } else {
            // Sometimes the whole map contains the list under different keys
            for (var value in data.values) {
              if (value is List && value.isNotEmpty) {
                fieldsData = value;
                break;
              }
            }
          }
        }

        debugPrint('fieldsData length: ${fieldsData.length}');

        if (fieldsData.isNotEmpty) {
          final allFields = <CustomFieldByStatusId>[];

          for (var item in fieldsData) {
            try {
              if (item is Map<String, dynamic>) {
                allFields.add(CustomFieldByStatusId.fromJson(item));
              } else if (item is Map) {
                allFields.add(CustomFieldByStatusId.fromJson(
                    Map<String, dynamic>.from(item)));
              }
            } catch (e) {
              debugPrint('Error parsing field: $e');
            }
          }

          // Filter Brand (335) + Specification (336) + Rating (400)
          _bomCustomFields = allFields
              .where((f) =>
                  f.customFieldId == 335 ||
                  f.customFieldId == 336 ||
                  f.customFieldId == 400)
              .toList();

          debugPrint('========== BOM FIELDS AFTER FILTER ==========');
          debugPrint('Found ${_bomCustomFields.length} BOM fields');

          for (var f in _bomCustomFields) {
            debugPrint(
              'â†’ ID: ${f.customFieldId} | Name: ${f.customFieldName} | '
              'Dropdowns: ${f.dropdownValues?.length ?? 0}',
            );

            if (f.dropdownValues != null && f.dropdownValues!.isNotEmpty) {
              for (var d in f.dropdownValues!) {
                debugPrint('     ${d.dropdownId} â†’ ${d.dropdownValue}');
              }
            } else {
              debugPrint('     âš  dropdownValues is EMPTY');
            }
          }
          debugPrint('=============================================');
        } else {
          _bomCustomFields = [];
          debugPrint('âš  fieldsData is empty');
        }
      } else {
        _bomCustomFields = [];
        debugPrint('API failed or returned null');
      }
    } catch (e, stack) {
      debugPrint('Exception in getBomCustomFields: $e');
      debugPrint(stack.toString());
      _bomCustomFields = [];
    } finally {
      _isLoadingBomCustomFields = false;
      notifyListeners();
    }
  }
  
  Future<void> getCommercialCustomFieldsApi(BuildContext context) async {
    try {
      final response = await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.getCommercialCustomFields);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null) {
          List<dynamic> fieldsData = [];
          if (data is Map<String, dynamic> && data.containsKey('data')) {
            fieldsData = data['data'] as List<dynamic>;
          } else if (data is List) {
            fieldsData = data;
          }

          if (fieldsData.isNotEmpty) {
            _commercialCustomFields = fieldsData
                .map((e) => CustomFieldByStatusId.fromJson(e))
                .toList();
            initCommercialTableRow();
            if (_savedMasterCustomFields.isNotEmpty &&
                _selectedCommercialFields.isEmpty) {
              populateCustomFieldsFromMaster(_savedMasterCustomFields);
            }
          } else {
            _commercialCustomFields = [];
          }
        } else {
          _commercialCustomFields = [];
        }
        notifyListeners();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Error fetching commercial custom fields: $e');
      _commercialCustomFields = [];
    } finally {
      notifyListeners();
    }
  }

  Future<void> getQuotationFieldsApi() async {
    try {
      final response = await HttpRequest.httpGetRequest(
          endPoint: "${HttpUrls.getQuotationFields}/$_selectedQuotationType");

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null && data is List) {
          _quotationFields =
              data.map((e) => QuotationField.fromJson(e)).toList();
        } else {
          _quotationFields = [];
        }
      } else {
        _quotationFields = [];
      }
      notifyListeners();
    } catch (e) {
      print('Exception occurred in getQuotationFieldsApi: $e');
      _quotationFields = [];
      notifyListeners();
    }
  }

  String getQuotationFieldName(int fieldId, String defaultName) {
    if (_quotationFields.isEmpty) return defaultName;
    try {
      final field = _quotationFields.firstWhere(
        (element) => element.quotationFieldsId == fieldId,
      );
      return field.quotationFieldsName ?? defaultName;
    } catch (e) {
      return defaultName;
    }
  }

  bool isQuotationFieldVisible(int fieldId) {
    // if (fieldId == 44 && SettingsProvider().hideWarranty == 1) {
    //   return false;
    // }
    // if (fieldId == 57 && SettingsProvider().solarPvSystemSpecification == 0) {
    //   return false;
    // }
    if (_quotationFields.isEmpty) return false;
    try {
      final field = _quotationFields.firstWhere(
        (element) => element.quotationFieldsId == fieldId,
      );
      print('field.isVisibility ${field.isVisibility == 1}'
          'field.id ${fieldId}');
      return field.isVisibility == 1;
    } catch (e) {
      return false;
    }
  }

  bool isQuotationFieldCaptionLoad(int fieldId) {
    if (_quotationFields.isEmpty) return false;
    try {
      final field = _quotationFields.firstWhere(
        (element) => element.quotationFieldsId == fieldId,
      );
      return field.captionLoad == 1 || field.captionLoad == 2;
    } catch (e) {
      return false;
    }
  }

  // â”€â”€ Periodic Service Fields â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Future<void> getPeriodicServiceFieldsApi() async {
    try {
      final response = await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.getPeriodicServiceFields);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null && data['data'] != null && data['data'] is List) {
          _periodicServiceFields = (data['data'] as List)
              .map((e) => PeriodicServiceField.fromJson(e))
              .toList();
        } else if (data != null && data is List) {
          _periodicServiceFields =
              data.map((e) => PeriodicServiceField.fromJson(e)).toList();
        } else {
          _periodicServiceFields = [];
        }
      } else {
        _periodicServiceFields = [];
      }
      notifyListeners();
    } catch (e) {
      print('Exception occurred in getPeriodicServiceFieldsApi: $e');
      _periodicServiceFields = [];
      notifyListeners();
    }
  }

  /// Returns the caption from the API if captionLoad == 2, otherwise [defaultName].
  String getPeriodicServiceFieldName(int fieldId, String defaultName) {
    if (_periodicServiceFields.isEmpty) return defaultName;
    try {
      final field = _periodicServiceFields.firstWhere(
        (e) => e.periodicServiceFieldsId == fieldId,
      );
      return (field.periodicServiceFieldsName != null &&
              field.periodicServiceFieldsName!.isNotEmpty)
          ? field.periodicServiceFieldsName!
          : defaultName;
    } catch (_) {
      return defaultName;
    }
  }

  /// Returns true if the field should be visible (is_visibility == 1).
  bool isPeriodicServiceFieldVisible(int fieldId) {
    if (_periodicServiceFields.isEmpty) return true; // default: show all
    try {
      final field = _periodicServiceFields.firstWhere(
        (e) => e.periodicServiceFieldsId == fieldId,
      );
      return field.isVisibility == 1;
    } catch (_) {
      return true;
    }
  }

  bool isPeriodicServiceFieldCaptionLoad(int fieldId) {
    if (_periodicServiceFields.isEmpty) return false;
    try {
      final field = _periodicServiceFields.firstWhere(
        (e) => e.periodicServiceFieldsId == fieldId,
      );
      return field.captionLoad == 1 || field.captionLoad == 2;
    } catch (_) {
      return false;
    }
  }

  void updateAMCCategory(int? value, String categoryName) {
    _selectedAMCCategory = value;
    amcCategoryController.text = categoryName;
    notifyListeners();
  }

  void updateStockStatus(String value) {
    _selectedStockStatus = value;
    print(_selectedStockStatus);
    notifyListeners();
  }

  Future<void> getExpenseListApi(String customerId, BuildContext context,
      {bool forceRefresh = false}) async {
    if (!forceRefresh &&
        _lastFetchedExpenseCustomerId == customerId &&
        (_expenseList.isNotEmpty || !_isLoading)) {
      return;
    }
    if (_isFetchingExpenses) return;
    _isFetchingExpenses = true;
    _lastFetchedExpenseCustomerId = customerId;

    _isLoading = true;
    debugPrint(
        '[EXPENSE_LOADING] CustomerDetailsProvider.getExpenseListApi start for customerId=$customerId, isLoading=$_isLoading');
    notifyListeners();
    try {
      final response = await HttpRequest.httpGetRequest(
          endPoint: '${HttpUrls.getExpenseByCustomer}/$customerId');
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        List<dynamic> rawList = [];
        if (data is List) {
          rawList = data;
        } else if (data is Map && data["data"] != null) {
          final dataVal = data["data"];
          if (dataVal is List) {
            rawList = dataVal;
          }
        }
        _expenseList = rawList
            .whereType<Map<String, dynamic>>()
            .map((e) => ExpenseModel.fromJson(e))
            .toList();
      } else {
        _expenseList = [];
      }
    } catch (e, stack) {
      debugPrint('[EXPENSE_LOADING] Error in getExpenseListApi: $e\n$stack');
      _expenseList = [];
    } finally {
      _isLoading = false;
      _isFetchingExpenses = false;
      debugPrint(
          '[EXPENSE_LOADING] CustomerDetailsProvider.getExpenseListApi finish, isLoading=$_isLoading');
      notifyListeners();
    }
  }

  Future<void> getExpenseTypeApi(BuildContext context) async {
    try {
      final response = await HttpRequest.httpGetRequest(
          endPoint: '${HttpUrls.getExpenseTypes}?Expense_Type_Name=');
      if (response.statusCode == 200 && response.data != null) {
        List<dynamic> expenseDataList = [];
        if (response.data is Map && response.data["data"] != null) {
          final data = response.data["data"];
          if (data is List && data.isNotEmpty && data[0] is List) {
            expenseDataList = data[0];
          } else if (data is List) {
            expenseDataList = data;
          }
        } else if (response.data is List) {
          if (response.data.isNotEmpty && response.data[0] is List) {
            expenseDataList = response.data[0];
          } else {
            expenseDataList = response.data;
          }
        }
        _expenseTypeList = expenseDataList
            .whereType<Map<String, dynamic>>()
            .map((e) => ExpenseTypeModel.fromJson(e))
            .where((type) => type.deleteStatus == 0)
            .toList();
      } else {
        _expenseTypeList = [];
      }
    } catch (e, stack) {
      debugPrint('Error in getExpenseTypeApi: $e\n$stack');
      _expenseTypeList = [];
    } finally {
      notifyListeners();
    }
  }

  Future<void> saveExpenseApi(
      String expenseId, String customerId, BuildContext context) async {
    if (_isSavingExpense) return;
    try {
      _isSavingExpense = true;
      notifyListeners();
      Loader.showLoader(context);

      final prefs = await SharedPreferences.getInstance();
      final userIdStr = prefs.getString('userId') ??
          prefs.getString('user_id') ??
          prefs.getString('UserId') ??
          '1';
      final userIdInt = int.tryParse(userIdStr) ?? 1;

      if (_selectedExpenseType == null) {
        Loader.stopLoader(context);
        _isSavingExpense = false;
        notifyListeners();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select an expense type')),
        );
        return;
      }

      String expenseTypeName = '';
      try {
        expenseTypeName = _expenseTypeList
            .firstWhere(
                (element) => element.expenseTypeId == _selectedExpenseType)
            .expenseTypeName;
      } catch (e) {
        print('Error finding expense type name: $e');
      }

      final formattedDate =
          DateFormat('yyyy-MM-dd').format(_selectedExpenseDate);

      final body = {
        "Expense_Id": expenseId == 'null' || expenseId.isEmpty
            ? 0
            : (int.tryParse(expenseId) ?? 0),
        "Expense_Type_Id": _selectedExpenseType,
        "Customer_Id": int.tryParse(customerId) ?? 0,
        "Lead_Id": int.tryParse(customerId) ?? 0,
        "Expense_Type_Name": expenseTypeName,
        "Date": formattedDate,
        "Entry_Date": formattedDate,
        "Amount": double.tryParse(expenseAmountController.text) ?? 0,
        "Description": expenseDescriptionController.text,
        "File_Path": _expenseFilePath ?? "",
        "User_Details_Id": userIdInt,
        "Entry_By": userIdInt,
        "User_Id": userIdInt,
      };

      final response = await HttpRequest.httpPostRequest(
          endPoint: HttpUrls.saveExpense, bodyData: body);

      if (!context.mounted) return;
      Loader.stopLoader(context);
      _isSavingExpense = false;
      notifyListeners();

      if (response?.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Expense Saved Successfully')),
        );
        getExpenseListApi(customerId, context, forceRefresh: true);
        clearExpenseDetails();
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save expense')),
        );
      }
    } catch (e) {
      _isSavingExpense = false;
      notifyListeners();
      if (context.mounted) {
        Loader.stopLoader(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred')),
        );
      }
      print('Exception occurred: $e');
    }
  }

  Future<void> deleteExpenseApi(
      String expenseId, String customerId, BuildContext context) async {
    try {
      Loader.showLoader(context);

      // Parse expenseId to int, default to 0 if parsing fails
      final expenseIdInt = int.tryParse(expenseId) ?? 0;

      final response = await HttpRequest.httpDeleteRequest(
        endPoint: HttpUrls.deleteExpense,
        bodyData: {"Expense_Id": expenseIdInt},
      );

      if (!context.mounted) return;
      Loader.stopLoader(context);
      if (response?.statusCode == 200) {
        getExpenseListApi(customerId, context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Expense Deleted Successfully')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Failed to delete expense: ${response?.statusCode} ${response?.statusMessage}')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Loader.stopLoader(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('An error occurred: $e')),
        );
      }
      print('Exception occurred: $e');
    }
  }

  Future<void> getExpenseByIdApi(String expenseId, BuildContext context) async {
    try {
      final response = await HttpRequest.httpGetRequest(
          endPoint: '${HttpUrls.getExpenseById}/$expenseId');
      if (response.statusCode == 200) {
        var data = response.data;
        ExpenseModel? expense;

        if (data is List && data.isNotEmpty) {
          expense = ExpenseModel.fromJson(data[0]);
        } else if (data is Map<String, dynamic>) {
          if (data.containsKey('data') &&
              data['data'] is List &&
              (data['data'] as List).isNotEmpty) {
            expense = ExpenseModel.fromJson(data['data'][0]);
          } else {
            // Direct Map response
            try {
              expense = ExpenseModel.fromJson(data);
            } catch (e) {
              print('Error parsing direct map: $e');
            }
          }
        }

        if (expense != null) {
          // Populate form fields
          expenseAmountController.text = expense.amount?.toString() ?? '';
          expenseDescriptionController.text = expense.description ?? '';
          _selectedExpenseType = expense.expenseTypeId;
          notifyListeners();
        }
      }
    } catch (e) {
      print('Exception occurred in getExpenseByIdApi: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to load expense details')),
        );
      }
    }
  }

  set selectedQuotationStatus(int? value) {
    // Add any necessary validation or logic here
    if (_selectedQuotationStatus != value) {
      _selectedQuotationStatus = value;
      // If you're using a state management solution like Provider, call notifyListeners()
      // Example: notifyListeners();
    }
  }

  set selectedQuotationStatusName(String? value) {
    // Add any necessary validation or logic here
    if (_selectedQuotationStatusName != value) {
      _selectedQuotationStatusName = value;
      // Notify listeners if using Provider or any other state management solution
      // Example: notifyListeners();
    }
  }

  set maintenanceDates(List<MaintenanceDate> newDates) {
    _maintenanceDates = List.from(newDates);
    updateNextServiceDateFromList();
  }

  /// Finds the earliest incomplete service date and sets
  void updateNextServiceDateFromList() {
    try {
      final next = _maintenanceDates.firstWhere(
        (d) => d.completed != 1,
        orElse: () => MaintenanceDate(date: '', completed: 0),
      );
      if (next.date.isNotEmpty) {
        nextServiceDateController.text = next.date.toDDMMYYYY();
      } else {
        nextServiceDateController.clear();
      }
    } catch (_) {
      nextServiceDateController.clear();
    }
    notifyListeners();
  }

  /// Updates the date of the current "next" (first incomplete) service period
  /// when the user picks a new Next Service Date. Keeps list + controller in sync.
  void updateNextServiceDateInList(String newDisplayDate) {
    if (newDisplayDate.isEmpty) return;

    final idx = _maintenanceDates.indexWhere((d) => d.completed != 1);
    if (idx < 0) return;

    final ymd = newDisplayDate.toyyyymmdd();
    final old = _maintenanceDates[idx];
    _maintenanceDates[idx] = MaintenanceDate(
      date: ymd,
      completed: old.completed,
      imagePath: old.imagePath,
      technicianName: old.technicianName,
      serviceName: old.serviceName,
    );
    nextServiceDateController.text = newDisplayDate;
    notifyListeners();
  }

  /// Marks a service period completed / incomplete and refreshes next-service date.
  void updateMaintenanceCompleted(
    int index,
    bool completed, {
    String? technicianName,
    String? serviceName,
  }) {
    if (index < 0 || index >= _maintenanceDates.length) return;
    final old = _maintenanceDates[index];
    _maintenanceDates[index] = MaintenanceDate(
      date: old.date,
      completed: completed ? 1 : 0,
      imagePath: old.imagePath,
      technicianName:
          completed ? (technicianName ?? old.technicianName) : null,
      serviceName: completed ? (serviceName ?? old.serviceName) : null,
    );
    updateNextServiceDateFromList();
  }

  void updateTotalAmount(int total) {
    _totalAmount = total;
    notifyListeners();
  }

  void setEditItemIndex(int? index) {
    _editIndex = index;
    notifyListeners();
  }

  void seteditBillOfMaterialsIndex(int? index) {
    _editBillOfMaterialsIndex = index;
    notifyListeners();
  }

  void setProductionIndex(int? index) {
    _editProductionIndex = index;
    notifyListeners();
  }

  bool addOrEditItem(BuildContext context) {
    // Validate input fields
    final List<String> missingFields = [];

    if (isQuotationFieldVisible(1) && itemNameController.text.trim().isEmpty) {
      missingFields.add(getQuotationFieldName(1, 'Item Name'));
    }
    if (isQuotationFieldVisible(103) && itemNameController.text.trim().isEmpty) {
      missingFields.add(getQuotationFieldName(103, 'Item Name'));
    }
    if (isQuotationFieldVisible(104) && itemHsnController.text.trim().isEmpty) {
      missingFields.add(getQuotationFieldName(104, 'HSN'));
    }
    if (isQuotationFieldVisible(2) && itemMrpController.text.trim().isEmpty) {
      missingFields.add(getQuotationFieldName(2, 'As Per Standard Warranty'));
    }
    if (isQuotationFieldVisible(3) && itemUnitController.text.trim().isEmpty) {
      missingFields.add(getQuotationFieldName(3, 'As Per Standards'));
    }
    if (isQuotationFieldVisible(4)) {
      final priceText = itemPriceController.text.trim();
      if (priceText.isEmpty || double.tryParse(priceText) == null) {
        missingFields.add(getQuotationFieldName(4, 'Price'));
      }
    }
    if (isQuotationFieldVisible(5)) {
      final qtyText = itemQuantityController.text.trim();
      if (qtyText.isNotEmpty) {
        final qty = int.tryParse(qtyText);
        if (qty == null || qty <= 0) {
          missingFields.add(getQuotationFieldName(5, 'Quantity'));
        }
      }
    }
    if (isQuotationFieldVisible(6) || _isAdditionalGstRequired) {
      final gstText = itemGstPercentController.text.trim();
      if (gstText.isEmpty || double.tryParse(gstText) == null) {
        missingFields.add(getQuotationFieldName(6, 'GST %'));
      }
    }

    if (missingFields.isNotEmpty) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(
              'Cannot save',
              style: TextStyle(
                color: AppColors.appViolet,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Please fill in the following mandatory field(s):',
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 12),
                ...missingFields.map(
                  (field) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'â€¢ ',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            field,
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text(
                  'OK',
                  style: TextStyle(
                    color: AppColors.appViolet,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          );
        },
      );
      return false;
    }

    final settingsProvider =
        context.read<SettingsProvider>();
    if (settingsProvider.quotationItemAdhyaglobal != 1 ||
        itemTotalController.text.trim().isEmpty) {
      calculateTotalAmount();
    }

    // Create the new item
    final unitPrice = double.tryParse(itemPriceController.text.trim()) ?? 0.0;
    final mrp = itemMrpController.text.trim();
    final gstPercent =
        double.tryParse(itemGstPercentController.text.trim()) ?? 0.0;
    final adCess = double.tryParse(itemAdCessController.text.trim()) ?? 0.0;
    final gst = double.tryParse(itemGstController.text.trim()) ?? 0.0;
    final quantity = int.tryParse(itemQuantityController.text.trim()) ?? 1;
    final amount = double.tryParse(itemTotalController.text.trim()) ?? 0.0;

    final newItem = Item(
      ItemId: _selectedQuotationItemId ?? 0,
      ItemName: itemNameController.text.trim(),
      Hsn: itemHsnController.text.trim(),
      UnitPrice: unitPrice,
      Quantity: quantity,
      MRP: mrp,
      GST: gst,
      GSTPercent: gstPercent,
      AdCESS: adCess,
      Unit: itemUnitController.text.trim(),
      Amount: amount,
      AdditionalGSTRequired: _isAdditionalGstRequired ? 1 : 0,
    );

    if (_editIndex != null && _editIndex! >= 0 && _editIndex! < _items.length) {
      // Edit existing item
      _items[_editIndex!] = newItem;
    } else {
      // Add new item
      _items.add(newItem);
    }

    // Clear the text fields
    _editIndex = null;
    updateSubtotal();
    clearItemFields(context);
    notifyListeners(); // Trigger UI updates
    return true;
  }

  void updateSubtotal() {
    double total = items.fold(0.0, (total, item) => total + item.Amount);
    subtotalController.text =
        total.toStringAsFixed(2); // Update controller with formatted subtotal

    // Calculate total GST amount and GST percent
    final gstAmount = items.fold<double>(
      0.0,
      (sum, item) => sum + item.GST,
    );

    double totalGstPerc = items.fold<double>(
      0.0,
      (sum, item) => sum + item.GSTPercent,
    );
    final gstPerc = items.isNotEmpty ? totalGstPerc / items.length : 0.0;

    final taxableAmount = items.fold<double>(
      0.0,
      (sum, item) => sum + ((item.UnitPrice) * (item.Quantity)),
    );
    final adCess = items.fold<double>(
      0.0,
      (sum, item) => sum + item.AdCESS,
    );

    gstTaxableAmountController.text = taxableAmount.toStringAsFixed(2);
    cgstTaxableAmountController.text = (taxableAmount / 2).toStringAsFixed(2);
    sgstTaxableAmountController.text = (taxableAmount / 2).toStringAsFixed(2);
    totalGstAmountController.text = gstAmount.toStringAsFixed(2);
    totalCgstAmountController.text = (gstAmount / 2).toStringAsFixed(2);
    totalSgstAmountController.text = (gstAmount / 2).toStringAsFixed(2);
    totalGstPerController.text = gstPerc.toStringAsFixed(2);
    totalCgstPerController.text = (gstPerc / 2).toStringAsFixed(2);
    totalSgstPerController.text = (gstPerc / 2).toStringAsFixed(2);
    totalAdCESSController.text = adCess.toStringAsFixed(2);
    updateTotal();
    notifyListeners();
  }

  void updateTotal() {
    double subtotal = double.tryParse(subtotalController.text) ?? 0.0;
    double shipping = double.tryParse(shippingChargesController.text) ?? 0.0;
    double subsidy = _isSubsidyChecked
        ? (double.tryParse(qsubsidyAmountController.text) ?? 0.0)
        : 0.0;
    double discount = double.tryParse(qDiscountController.text) ?? 0.0;
    double roundoff = double.tryParse(roundoffController.text) ?? 0.0;
    double profit = double.tryParse(profitController.text) ?? 0.0;
    if (isPercentage) {
      profit = subtotal * profit / 100;
    } else {
      profit = profit;
    }

    double finalTotal =
        subtotal + profit + shipping - subsidy - discount + roundoff;

    // Access SettingsProvider using Singleton (No context, No global file)
    final settingsProvider = SettingsProvider();

    if (settingsProvider.additionalExpense == 1) {
      final feasibility = double.tryParse(feasibilityFeeController.text) ?? 0.0;
      final registration =
          double.tryParse(registrationFeeController.text) ?? 0.0;
      finalTotal += feasibility + registration;
    }

    totalController.text = finalTotal.toStringAsFixed(2);
    notifyListeners();
  }

  static const double _vastaFirstItemBlendedGstPercent = 8.9;

  bool _isVastaFirstItemCalculation({int? editIndex}) {
    final settingsProvider = SettingsProvider();
    if (settingsProvider.newBillOfMaterialsVasta != 1) return false;
    if (editIndex != null) return editIndex == 0;
    if (_editIndex != null) return _editIndex == 0;
    return _items.isEmpty;
  }
  
  // Common function to calculate total amount
  void calculateTotalAmount() {
    if (SettingsProvider().quotationItemAdhyaglobal == 1) return;
    final unitPrice = double.tryParse(itemPriceController.text) ?? 0.0;
    final quantity = int.tryParse(itemQuantityController.text) ?? 1;
    final gstPercent = double.tryParse(itemGstPercentController.text) ?? 0.0;
    final otherTax = double.tryParse(itemAdCessController.text) ?? 0.0;
    final baseAmount = unitPrice * quantity;

    // GST should be calculated on the total price (unitPrice * quantity)
    double gst = 0.0;
    if (isQuotationFieldVisible(6) || _isAdditionalGstRequired) {
      // if (_isVastaFirstItemCalculation()) {
      //   final partAt5 = baseAmount * 0.70;
      //   final partAt18 = baseAmount * 0.30;
      //   gst = (partAt5 * 5 / 100) + (partAt18 * 18 / 100);
      //   itemGstPercentController.text =
      //       _vastaFirstItemBlendedGstPercent.toStringAsFixed(2);
      // } else {
        gst = (baseAmount * gstPercent) / 100;
      // } // hide for now
    }
    itemGstController.text = gst.toStringAsFixed(2);
    final total = baseAmount + gst + otherTax;
    itemTotalController.text = total.toStringAsFixed(2);
  }

  void clearItemFields(BuildContext context) {
    final settingsProvider = context.read<SettingsProvider>();
    _selectedQuotationItemId = null;
    itemNameController.clear();
    itemPriceController.clear();
    itemQuantityController.clear();
    itemMrpController.clear();
    itemTotalController.clear();
    itemGstController.clear();
    // itemGstPercentController.text = '0';
    itemGstPercentController.text = settingsProvider.gstPerText;
    itemAdCessController.clear();
    itemUnitController.clear();
    itemHsnController.clear();
    _totalAmount = 0;
    _isAdditionalGstRequired = false;
    notifyListeners();
  }

  void populateItemFieldsForEditing(int index) {
    // Populate text fields with existing item's data for editing
    if (index >= 0 && index < _items.length) {
      final itemToEdit = _items[index];

      _selectedQuotationItemId = itemToEdit.ItemId;
      itemNameController.text = itemToEdit.ItemName;
      itemPriceController.text = itemToEdit.UnitPrice.toString();
      itemQuantityController.text = itemToEdit.Quantity.toString();
      itemMrpController.text = itemToEdit.MRP.toString();
      itemGstPercentController.text = itemToEdit.GSTPercent.toString();
      itemAdCessController.text = itemToEdit.AdCESS.toString();
      itemUnitController.text = itemToEdit.Unit;
      itemHsnController.text = itemToEdit.Hsn;
      itemGstController.text = itemToEdit.GST.toString();
      _isAdditionalGstRequired = itemToEdit.AdditionalGSTRequired == 1;

      if (SettingsProvider().quotationItemAdhyaglobal == 1) {
        itemTotalController.text = itemToEdit.Amount.toStringAsFixed(2);
      } else {
        calculateTotalAmount();
      }
      _totalAmount = itemToEdit.Amount.toInt();
      setEditItemIndex(index);
      notifyListeners();
    }
  }

  void deleteItem(int index) {
    if (index >= 0 && index < _items.length) {
      _items.removeAt(index);
      updateSubtotal();
      notifyListeners();
    }
  }

  double getTotalAmount() {
    double total = 0.0;
    for (var item in _items) {
      total += item.Amount;
    }
    return total;
  }

  void addOrEditBillOfMaterialsItem() {
    // Validate input fields
    // if (billdescriptionController.text.isEmpty ||
    //     billmakeController.text.isEmpty ||
    //     billquantityController.text.isEmpty ||
    //     billdistributorController.text.isEmpty ||
    //     billinvoiceController.text.isEmpty) {
    //   return;
    // }

    // Create the BOM item
    final newBillOfMaterialsItem = BillOfMaterialItem(
      description: billdescriptionController.text,
      brand: billmakeController.text,
      quantity: billquantityController.text,
      distributor: billdistributorController.text,
      comments: billinvoiceController.text,
      uom: billuomController.text,
      price: billpriceController.text,
      amount: billamountController.text,
      itemId: selectedBomItemId,
      itemName: selectedBomItemName.isNotEmpty
          ? selectedBomItemName
          : billdistributorController.text,
    );

    // Check if we're editing an existing item or adding a new one
    if (editBillOfMaterialsIndex != null &&
        editBillOfMaterialsIndex! >= 0 &&
        editBillOfMaterialsIndex! < _billOfMaterialsItems.length) {
      // Edit existing item
      _billOfMaterialsItems[editBillOfMaterialsIndex!] = newBillOfMaterialsItem;
    } else {
      // Add new item
      _billOfMaterialsItems.add(newBillOfMaterialsItem);
    }

    // Clear the text fields
    _editBillOfMaterialsIndex = null;
    clearBOMFields();
    final settingsProvider = SettingsProvider();
    if (settingsProvider.quotationItem == 1) {
      recalculateCompanyQuotationItem();
    }
    notifyListeners();
  }

  void addOrEditProductionChart() {
    // Validate input fields
    // if (unitProductionChartController.text.isEmpty ||
    //     dailyController.text.isEmpty ||
    //     monthlyController.text.isEmpty ||
    //     remarksController.text.isEmpty) {
    //   return;
    // }

    // Create the BOM item
    final newProductionItem = ProductionChartItem(
      unitProduction: unitProductionChartController.text,
      dailyTotal: dailyController.text,
      monthlyTotal: monthlyController.text,
      remark: remarksController.text,
    );

    // Check if we're editing an existing item or adding a new one
    if (editProductionIndex != null &&
        editProductionIndex! >= 0 &&
        editProductionIndex! < _productionItems.length) {
      // Edit existing item
      _productionItems[editProductionIndex!] = newProductionItem;
    } else {
      // Add new item
      _productionItems.add(newProductionItem);
    }

    // Clear the text fields
    _editProductionIndex = null;
    clearProductionFieldsFields();
    notifyListeners();
  }

  void clearProductionFieldsFields() {
    unitProductionChartController.clear();
    dailyController.clear();
    monthlyController.clear();
    remarksController.clear();
    notifyListeners();
  }

  void clearBOMFields() {
    billdescriptionController.clear();
    billmakeController.clear();
    billquantityController.clear();
    billdistributorController.clear();
    billinvoiceController.clear();
    billuomController.clear();
    _editBillOfMaterialsIndex = null;
    billpriceController.clear();
    billamountController.clear();
    selectedBomItemId = 0;
    selectedBomItemName = '';
    notifyListeners();
  }

  void populateProductionFieldsForEditing(int index) {
    // Populate text fields with existing item's data for editing
    if (index >= 0 && index < _productionItems.length) {
      final itemToEdit = _productionItems[index];

      dailyController.text = itemToEdit.dailyTotal;
      monthlyController.text = itemToEdit.monthlyTotal;
      remarksController.text = itemToEdit.remark.toString();
      unitProductionChartController.text = itemToEdit.unitProduction;

      setProductionIndex(index);
      notifyListeners();
    }
  }

  void populateBOMFieldsForEditing(int index) {
    // Populate text fields with existing item's data for editing
    if (index >= 0 && index < _billOfMaterialsItems.length) {
      final itemToEdit = _billOfMaterialsItems[index];

      billdescriptionController.text = itemToEdit.description;
      billmakeController.text = itemToEdit.brand;
      billquantityController.text = itemToEdit.quantity;
      billdistributorController.text = itemToEdit.distributor ?? '';
      billinvoiceController.text = itemToEdit.comments ?? '';
      billuomController.text = itemToEdit.uom;
      billpriceController.text = itemToEdit.price ?? '0';
      billamountController.text = itemToEdit.amount ?? '0';
      selectedBomItemId = itemToEdit.itemId ?? 0;
      selectedBomItemName = itemToEdit.itemName ?? '';
      seteditBillOfMaterialsIndex(index);
      notifyListeners();
    }
  }

  void deleteProduction(int index) {
    if (index >= 0 && index < _productionItems.length) {
      _productionItems.removeAt(index);
      notifyListeners();
    }
  }

  void deleteBillOfMaterialsItem(int index) {
    if (index >= 0 && index < _billOfMaterialsItems.length) {
      _billOfMaterialsItems.removeAt(index);
      final settingsProvider = SettingsProvider();
      if (settingsProvider.quotationItem == 1) {
        recalculateCompanyQuotationItem();
      }
      notifyListeners();
    }
  }

  void addOrEditStructureMaterial() {
    // if (structureItemsController.text.isEmpty ||
    //     structureQtyController.text.isEmpty ||
    //     structureBrandController.text.isEmpty) {
    //   return;
    // }

    final newItem = StructureMaterialItem(
      items: structureItemsController.text,
      qty: structureQtyController.text,
      brand: structureBrandController.text,
      specification: structureSpecificationController.text,
    );

    if (editStructureMaterialsIndex != null &&
        editStructureMaterialsIndex! >= 0 &&
        editStructureMaterialsIndex! < _structureMaterialsItems.length) {
      _structureMaterialsItems[editStructureMaterialsIndex!] = newItem;
    } else {
      _structureMaterialsItems.add(newItem);
    }

    _editStructureMaterialsIndex = null;
    clearStructureFields();
    notifyListeners();
  }

  void clearStructureFields() {
    structureItemsController.clear();
    structureQtyController.clear();
    structureBrandController.clear();
    structureSpecificationController.clear();
    _editStructureMaterialsIndex = null;
    notifyListeners();
  }

  void populateStructureFieldsForEditing(int index) {
    if (index >= 0 && index < _structureMaterialsItems.length) {
      final itemToEdit = _structureMaterialsItems[index];
      structureItemsController.text = itemToEdit.items;
      structureQtyController.text = itemToEdit.qty;
      structureBrandController.text = itemToEdit.brand;
      structureSpecificationController.text = itemToEdit.specification;
      setStructureMaterialsIndex(index);
      notifyListeners();
    }
  }

  void deleteStructureMaterial(int index) {
    if (index >= 0 && index < _structureMaterialsItems.length) {
      _structureMaterialsItems.removeAt(index);
      notifyListeners();
    }
  }

  void clearNewBomFields() {
    _selectedNewBomItemId = null;
    _selectedNewBomItemName = '';
    _selectedNewBomBrandId = null;
    _selectedNewBomBrandName = '';
    _selectedNewBomSpecId = null;
    _selectedNewBomSpecName = '';
    _selectedNewBomRatingId = null;
    _selectedNewBomRatingName = '';
    newBomQuantityController.clear();
    _editNewBomIndex = null;
    notifyListeners();
  }

  void populateNewBomFieldsForEditing(int index) {
    if (index >= 0 && index < _newBillOfMaterialsItems.length) {
      final item = _newBillOfMaterialsItems[index];
      _selectedNewBomItemId = item.itemId;
      _selectedNewBomItemName = item.itemName;
      _selectedNewBomBrandId = item.brandId;
      _selectedNewBomBrandName = item.brandName;
      _selectedNewBomSpecId = item.specificationId;
      _selectedNewBomSpecName = item.specificationName;
      _selectedNewBomRatingId = item.ratingId;
      _selectedNewBomRatingName = item.ratingName;
      newBomQuantityController.text = item.quantity;
      _editNewBomIndex = index;
      notifyListeners();
    }
  }

  void addOrEditNewBillOfMaterialItem() {
    final newItem = NewBillOfMaterialItem(
      itemId: _selectedNewBomItemId ?? 0,
      itemName: _selectedNewBomItemName,
      brandId: _selectedNewBomBrandId ?? 0,
      brandName: _selectedNewBomBrandName,
      specificationId: _selectedNewBomSpecId ?? 0,
      specificationName: _selectedNewBomSpecName,
      ratingId: _selectedNewBomRatingId ?? 0,
      ratingName: _selectedNewBomRatingName,
      quantity: newBomQuantityController.text.trim(),
      deleteStatus: 0,
    );

    if (_editNewBomIndex != null &&
        _editNewBomIndex! >= 0 &&
        _editNewBomIndex! < _newBillOfMaterialsItems.length) {
      _newBillOfMaterialsItems[_editNewBomIndex!] = newItem;
    } else {
      _newBillOfMaterialsItems.add(newItem);
    }

    _editNewBomIndex = null;
    clearNewBomFields();
    notifyListeners();
  }

  void deleteNewBillOfMaterialItem(int index) {
    if (index >= 0 && index < _newBillOfMaterialsItems.length) {
      _newBillOfMaterialsItems.removeAt(index);
      notifyListeners();
    }
  }

  void moveNewBillOfMaterialItemUp(int index) {
    if (index > 0 && index < _newBillOfMaterialsItems.length) {
      final item = _newBillOfMaterialsItems.removeAt(index);
      _newBillOfMaterialsItems.insert(index - 1, item);
      notifyListeners();
    }
  }

  void moveNewBillOfMaterialItemDown(int index) {
    if (index >= 0 && index < _newBillOfMaterialsItems.length - 1) {
      final item = _newBillOfMaterialsItems.removeAt(index);
      _newBillOfMaterialsItems.insert(index + 1, item);
      notifyListeners();
    }
  }

  void moveBillOfMaterialsItemUp(int index) {
    if (index > 0 && index < _billOfMaterialsItems.length) {
      final item = _billOfMaterialsItems.removeAt(index);
      _billOfMaterialsItems.insert(index - 1, item);
      final settingsProvider = SettingsProvider();
      if (settingsProvider.quotationItem == 1) {
        recalculateCompanyQuotationItem();
      }
      notifyListeners();
    }
  }

  void moveBillOfMaterialsItemDown(int index) {
    if (index >= 0 && index < _billOfMaterialsItems.length - 1) {
      final item = _billOfMaterialsItems.removeAt(index);
      _billOfMaterialsItems.insert(index + 1, item);
      final settingsProvider = SettingsProvider();
      if (settingsProvider.quotationItem == 1) {
        recalculateCompanyQuotationItem();
      }
      notifyListeners();
    }
  }

  void moveItemUp(int index) {
    if (index > 0 && index < _items.length) {
      final item = _items.removeAt(index);
      _items.insert(index - 1, item);
      updateSubtotal();
      notifyListeners();
    }
  }

  void moveItemDown(int index) {
    if (index >= 0 && index < _items.length - 1) {
      final item = _items.removeAt(index);
      _items.insert(index + 1, item);
      updateSubtotal();
      notifyListeners();
    }
  }

  void moveStructureMaterialUp(int index) {
    if (index > 0 && index < _structureMaterialsItems.length) {
      final item = _structureMaterialsItems.removeAt(index);
      _structureMaterialsItems.insert(index - 1, item);
      notifyListeners();
    }
  }

  void moveStructureMaterialDown(int index) {
    if (index >= 0 && index < _structureMaterialsItems.length - 1) {
      final item = _structureMaterialsItems.removeAt(index);
      _structureMaterialsItems.insert(index + 1, item);
      notifyListeners();
    }
  }

  Future<void> saveStructureMaterials(
      String quotationId, BuildContext context) async {
    try {
      final response = await HttpRequest.httpPostRequest(
        endPoint: HttpUrls.saveStructureMaterials,
        bodyData: {
          "Quotation_Master_Id": quotationId,
          "structure_materials": jsonEncode(
              _structureMaterialsItems.map((e) => e.toJson()).toList()),
        },
      );

      if (response?.statusCode == 200) {
        log('Structure materials saved successfully');
      } else {
        log('Failed to save structure materials');
      }
    } catch (e) {
      log('Error saving structure materials: $e');
    }
  }

  //

  void clearAmcControllers() {
    fromDateController.clear();
    toDateController.clear();
    amcAmountController.clear();
    amcDescriptionController.clear();
    amcServiceController.clear();
    amcProductNameController.clear();
    nextServiceDateController.clear();
    _maintenanceDates = [];
    amcTotalDurationController.clear();
    amcPeriodIntervalController.clear();
    amcCategoryController.clear();
    updateAMCCategory(0, '');
  }

  void updateTaskType(int value, String taskTypeName) {
    _selectedTaskType = value;
    _selectedTaskTypeName = taskTypeName;
    print(_selectedTaskType);
    notifyListeners();
  }

  void updateAMCStatus(int value, String amcStatusName) {
    _selectedAMCStatus = value;
    _selectedAMCStatusName = amcStatusName;
    print(_selectedAMCStatus);
    notifyListeners();
  }

  void updateQuotationStatus(int value) {
    _selectedQuotationStatus = value;
    // _selectedQuotationStatusName = quotationStatusName;
    if (value == 1) {
      _selectedQuotationStatusName = "Pending";
    } else if (value == 2) {
      _selectedQuotationStatusName = "Approved";
    } else if (value == 3) {
      _selectedQuotationStatusName = "Rejected";
    }
    print(_selectedQuotationStatusName);
    notifyListeners();
  }

  void updateAssignWorker(int value, DropDownProvider dropDownProvider) {
    _selectedAssignWorkerName = dropDownProvider.searchUserDetails
        .firstWhere((status) => status.userDetailsId == value)
        .userDetailsName;
    // _selectedAssignWorker = value;
    bool userExists = false;
    print('1');
    addTaskModel.taskUser ??= [];

    print('2');
    userExists = addTaskModel.taskUser!
        .any((taskUser) => taskUser.userDetailsId == value);

    print(_selectedAssignWorker);

    print(addTaskModel.taskUser);
    if (!userExists) {
      print('3');
      addTaskModel.taskUser?.add(UserInTaskModel(
          userDetailsId: value, userDetailsName: _selectedAssignWorkerName));
    }
    print(addTaskModel.taskUser);
    notifyListeners();
  }

  void updateTaskUser(List<TaskUserListModel> taskUsers) {
    if (taskUsers.isNotEmpty) {
      // Ensure addTaskModel.taskUser is initialized
      addTaskModel.taskUser ??= [];

      // Add all TaskUser objects to addTaskModel.taskUser
      for (var taskUser in taskUsers) {
        addTaskModel.taskUser!.add(UserInTaskModel(
          userDetailsId: taskUser.toUserId,
          userDetailsName: taskUser.userDetailsName,
        ));
      }

      print('All users added to addTaskModel.taskUser.');
    } else {
      print('No users available to add.');
    }
    notifyListeners(); // Notify listeners about the change
  }

  void updateServiceStatus(int value) {
    if (value == 1) {
      serviceStatusNameController.text = "Pending";
    } else if (value == 2) {
      serviceStatusNameController.text = "Completed";
    }
    // else if (value == 3) {
    //   serviceTypeController.text = "Completed";
    // }
    _selectedServiceStatus = value;
    print(_selectedServiceStatus);
    notifyListeners();
  }

  void updateServiceTypeId(int value) {
    if (value == 1) {
      serviceTypeController.text = "Paid";
    } else if (value == 2) {
      serviceTypeController.text = "Free";
    }
    _selectedServiceTypeId = value;
    print(_selectedServiceTypeId);
    notifyListeners();
  }

  String? _inFlightLeadDetailsCustomerId;
  Future<void>? _inFlightLeadDetailsFuture;

  // Method to fetch search leads
  Future<void> fetchLeadDetails(String customerId, BuildContext context) async {
    if (_inFlightLeadDetailsCustomerId == customerId &&
        _inFlightLeadDetailsFuture != null) {
      return _inFlightLeadDetailsFuture;
    }
    _inFlightLeadDetailsCustomerId = customerId;
    _inFlightLeadDetailsFuture = _performFetchLeadDetails(customerId, context);
    try {
      await _inFlightLeadDetailsFuture;
    } finally {
      if (_inFlightLeadDetailsCustomerId == customerId) {
        _inFlightLeadDetailsCustomerId = null;
        _inFlightLeadDetailsFuture = null;
      }
    }
  }

  Future<void> _performFetchLeadDetails(
      String customerId, BuildContext context) async {
    try {
      final response = await HttpRequest.httpGetRequest(
          endPoint: '${HttpUrls.leadDetails}?Customer_Id=$customerId');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          _leadDetails = (data as List<dynamic>)
              .map((item) => LeadDetails.fromJson(item))
              .toList();
        }
      } else {
        throw Exception('Failed to load lead details');
      }
    } catch (error) {
      print('Exception occurred: $error');
    }

    _isLoading = false;
    notifyListeners();
  }

  String? _lastTaskCustomerId;

  Future<bool> getTaskList(String customerId, BuildContext context,
      {bool isLoadMore = false, bool forceRefresh = false}) async {
    if (!isLoadMore &&
        !forceRefresh &&
        _lastTaskCustomerId == customerId &&
        _taskList.isNotEmpty) {
      return false;
    }

    if (!isLoadMore) {
      if (_lastTaskCustomerId != customerId) {
        _taskList = [];
      }
      _lastTaskCustomerId = customerId;
      _isLoading = true;
      taskListPageIndex = 1;
      notifyListeners();
    }

    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await HttpRequest.httpGetRequest(
          endPoint:
              '${HttpUrls.getTaskByCustomer}?Customer_Id=$customerId&Page_Index=$taskListPageIndex&PageSize=$taskListPageSize');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          print(data.toString());

          if (data is List && data.isEmpty) {
            return true; // Indicates empty response
          }

          final dataMap = data is Map ? data['data'] ?? data : data;
          if (dataMap is List && dataMap.isEmpty) {
            return true;
          }

          final newTasks = (dataMap as List<dynamic>)
              .map((item) => TaskCustomerModel.fromJson(item))
              .toList();

          if (isLoadMore) {
            _taskList.addAll(newTasks);
          } else {
            _taskList = newTasks;
          }
          print("Task List Length: ${_taskList.length}");
          notifyListeners(); // Notify listeners to rebuild with fetched data
          return newTasks.isEmpty;
        }
      } else {
        if (!isLoadMore) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Server Error')),
          );
        }
      }
    } catch (e) {
      print('Exception occurred: $e');
      if (!isLoadMore) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (!isLoadMore) {
        _isLoading = false;
        notifyListeners();
      }
    }
    return false;
  }

  Future<void> getTaskDetails(String taskId, BuildContext context) async {
    _isLoadingDetails = true;
    notifyListeners();

    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await HttpRequest.httpGetRequest(
          endPoint: '${HttpUrls.getTaskDetails}/$taskId');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          _taskDetails = [TaskDetails.fromJson(data)];
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      _isLoadingDetails = false;
      notifyListeners();
    }
  }

  Future<void> saveTask(
    String taskId,
    String taskMasterId,
    String taskType,
    String description,
    String date,
    String time,
    String assignedWorker,
    BuildContext context,
    bool isEdit,
    List<Map<String, String>>? audioFiles, {
    // Add this parameter
    bool dismissDialog = true,
  }) async {
    try {
      if (date.isNotEmpty) {
        DateTime parsedDate;
        try {
          parsedDate = DateFormat('dd MMM yyyy').parse(date);
        } catch (e) {
          parsedDate = DateTime.parse(date);
        }
        date = DateFormat('yyyy-MM-dd').format(parsedDate);
      } else {
        date = '';
      }

      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";
      String userName = preferences.getString('userName') ?? "";

      if (audioFiles != null && audioFiles.isNotEmpty) {
        addTaskModel.taskFiles = audioFiles
            .map((file) => TaskFile(
                  filePath: file['File_Path'],
                  fileName: file['File_Name'],
                  fileType: file['File_Type'],
                ))
            .toList();
      }
      addTaskModel.taskMasterId = int.tryParse(taskMasterId) ?? 0;
      addTaskModel.taskId = int.tryParse(taskId) ?? 0;
      addTaskModel.taskStatusId = _selectedAMCStatus ?? 1;
      addTaskModel.taskStatusName =
          (_selectedAMCStatusName != null && _selectedAMCStatusName!.isNotEmpty)
              ? _selectedAMCStatusName!
              : 'Not Started';
      addTaskModel.customerId = int.tryParse(customerId) ?? 0;
      addTaskModel.createdBy = int.tryParse(userId) ?? 0;
      addTaskModel.taskDate = DateTime.parse(date);
      addTaskModel.taskTypeId = int.tryParse(taskType) ?? 0;
      addTaskModel.taskTypeName = _selectedTaskTypeName.toString();
      addTaskModel.description = description.toString();
      addTaskModel.taskTime = DateFormat('HH:mm').format(DateTime.now());
      addTaskModel.completionDate = "";
      addTaskModel.completionTime = "";
      addTaskModel.commissionNumber =
          int.tryParse(commissionController.text) ?? 0;
      addTaskModel.priorityId = _selectedPriorityId;

      final response = await HttpRequest.httpPostRequest(
          endPoint: HttpUrls.saveTask, bodyData: addTaskModel.toJson());

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        int? flag;
        String? message;
        if (data is Map) {
          flag = data['Task_Master_Id_'] ??
              data['Task_Id_'] ??
              data['status_Id_'] ??
              data['Status_Id_'] ??
              data['Customer_Id_'];
          message = data['message']?.toString() ?? data['msg']?.toString();
        } else if (data is List && data.isNotEmpty && data[0] is Map) {
          flag = data[0]['Task_Master_Id_'] ??
              data[0]['Task_Id_'] ??
              data[0]['status_Id_'] ??
              data[0]['Status_Id_'] ??
              data[0]['Customer_Id_'];
          message =
              data[0]['message']?.toString() ?? data[0]['msg']?.toString();
        }

        if (flag == -1) {
          if (context.mounted) {
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: const Text(
                    'Cannot save',
                    style: TextStyle(
                      color: AppColors.appViolet,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  content: Text(
                    message ?? 'This task already exists or cannot be saved.',
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 14,
                    ),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text(
                        'OK',
                        style: TextStyle(
                          color: AppColors.appViolet,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          }
          return;
        }

        clearTaskDetails();
        await getTaskList(customerId, context, forceRefresh: true);
        if (isEdit) {
          getTaskDetails(taskMasterId, context);
        }

        try {
          final dbProvider =
              context.read<DashboardProvider>();
          dbProvider.clearDashboardFlags();
          dbProvider.getTaskInfoDashBoard(context,
              isSilent: true, shouldNotify: true);
        } catch (_) {}

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white),
                  const SizedBox(width: 10),
                  Text(isEdit
                      ? 'Task edited successfully!'
                      : 'Task added successfully!'),
                ],
              ),
              duration: const Duration(seconds: 3),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              margin: const EdgeInsets.all(10),
            ),
          );
          if (dismissDialog) {
            Navigator.pop(context);
          }
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to save task. Server Error.')),
          );
        }
      }
    } catch (e) {
      print('Exception occurred: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred while saving task')),
        );
      }
    }
  }

  String? _lastServiceCustomerId;

  Future<void> getServiceList(String customerId, BuildContext context,
      {bool forceRefresh = false}) async {
    if (!forceRefresh &&
        _lastServiceCustomerId == customerId &&
        _serviceList.isNotEmpty) {
      return;
    }
    _lastServiceCustomerId = customerId;
    _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await HttpRequest.httpGetRequest(
          endPoint: '${HttpUrls.getServiceByCustomer}?Customer_Id=$customerId');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          log(data.toString());

          _serviceList = (data as List<dynamic>)
              .map((item) => ServiceReportModel.fromJson(item))
              .toList();
          notifyListeners(); // Notify listeners to rebuild with fetched data
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      _isLoading = false; // Set loading to false once the request completes
      notifyListeners(); // Notify listeners to rebuild with the final state
    }
  }

  Future<void> getServiceDetails(String serviceId, BuildContext context) async {
    _isLoadingDetails = true;
    notifyListeners();

    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await HttpRequest.httpGetRequest(
          endPoint: '${HttpUrls.getServiceDetails}/$serviceId');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          _serviceDetails = [ServiceDetailsModel.fromJson(data)];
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
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      _isLoadingDetails = false;
      notifyListeners();
    }
  }

  void saveService(
      String serviceId,
      String customerId,
      String description,
      String serviceType,
      String service,
      BuildContext context,
      bool isEdit) async {
    print(description);
    print(customerId);
    try {
      Loader.showLoader(context);
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";
      String userName = preferences.getString('userName') ?? "";

      if (serviceStatusNameController.text.isEmpty) {
        serviceStatusNameController.text = "Pending";
      }

      String amount = serviceAmountController.text.toString();
      if (amount.isEmpty) {
        amount = '0';
      }
      final response = await HttpRequest.httpPostRequest(
        endPoint: HttpUrls.saveService,
        bodyData: {
          "Service_Id": serviceId,
          "Service_Name": service,
          "Service_Type_Id": selectedServiceTypeId,
          "Service_Type_Name": serviceType,
          // "Create_Date": "",
          "Service_Date": "",
          "Amount": amount,
          "Description": description,
          "Service_Status_Id": _selectedServiceStatus ?? 1,
          "Service_Status_Name": serviceStatusNameController.text.toString(),
          "Assigned_To": 0,
          "Created_By": userId,
          "Customer_Id": customerId
        },
      );

      if (response!.statusCode == 200) {
        final data = response.data;
        log('Success');

        clearServiceDetails();

        Loader.stopLoader(context);
        if (context.mounted) Navigator.pop(context);
        getServiceList(customerId, context, forceRefresh: true);
        if (isEdit) {
          getServiceDetails(serviceId, context);
        }
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        Loader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      Loader.stopLoader(context);
    }
  }

  String? _lastAmcCustomerId;

  Future<void> getAmc(String customerId, String amcId, BuildContext context,
      {bool forceRefresh = false}) async {
    if (!forceRefresh &&
        _lastAmcCustomerId == customerId &&
        _amcList.isNotEmpty) {
      return;
    }
    _lastAmcCustomerId = customerId;
    _isAmcListLoading = true;
    notifyListeners();

    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await HttpRequest.httpGetRequest(
          endPoint:
              '${HttpUrls.getAmc}?Customer_Id=$customerId&AMC_Status_Id=$amcId');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          log(data.toString());

          _amcList = (data as List<dynamic>)
              .map((item) => AmcReportModeld.fromJson(item))
              .toList();
          notifyListeners();
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Server Error')),
          );
        }
      }
    } catch (e) {
      print('Exception occurred: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred')),
        );
      }
    } finally {
      _isAmcListLoading = false;

      notifyListeners();
    }
  }

  Future<void> saveAmc(
      {required String description,
      required String fromDate,
      required String toDate,
      required String serviceName,
      required String productName,
      required String amount,
      required String cusId,
      required String amcId,
      required BuildContext context,
      VoidCallback? onSuccess}) async {
    print(description);
    print(customerId);
    // print(_selectedAMCStatus.toString());
    // print(_selectedAMCStatusName.toString());
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";
      String userName = preferences.getString('userName') ?? "";

      final dropDownProvider =
          context.read<DropDownProvider>();

      final response = await HttpRequest.httpPostRequest(
          endPoint: HttpUrls.saveAmcDetails,
          bodyData: {
            "AMC_Id": amcId,
            "AMC_No": "",
            "Date": fromDate,
            "AMC_Status_Id": _selectedAMCStatus ?? 1,
            "AMC_Status_Name": _selectedAMCStatusName ?? 'Not Started',
            "Product_Name": productName,
            "Service_Name": serviceName,
            "Description": description,
            "Amount": amount,
            "Created_By": userId,
            "From_Date": fromDate,
            "To_Date": toDate,
            "Customer_Id": cusId,
            "Interval_Id": dropDownProvider.amcPeriodIntervalId,
            "Intervals_No": monthInterval,
            "Duration_Id": dropDownProvider.amcTotalDurationlId,
            "Duration_No": yearInterval,
            "Category_Id": _selectedAMCCategory ?? 1,
            "Category_Name": amcCategoryController.text.isNotEmpty
                ? amcCategoryController.text
                : "AMC",
            "interval_details":
                _maintenanceDates.map((e) => e.toJson()).toList(),
          });

      if (response!.statusCode == 200) {
        final data = response.data;
        log('Success');
        getAmc(cusId, '0', context, forceRefresh: true);
        clearAmcControllers();
        if (onSuccess != null) {
          onSuccess();
        }
        print(data);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Server Error')),
          );
        }
      }
    } catch (e) {
      print('Exception occurred: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred')),
        );
      }
    } finally {
      Navigator.pop(context);
    }
  }

  String? _lastQuotationCustomerId;
  int _quotationListRequestId = 0;

  Future<void> getQuatationList(String customerId, BuildContext context,
      {bool forceRefresh = false}) async {
    // 1) Already have data for this customer â†’ skip (unless forced)
    if (!forceRefresh &&
        _lastQuotationCustomerId == customerId &&
        _quotationList.isNotEmpty) {
      if (_isQuotationListLoading) {
        _isQuotationListLoading = false;
        notifyListeners();
      }
      return;
    }

    // 2) Already fetching and not forced â†’ don't start another request
    if (_isQuotationListLoading && !forceRefresh) {
      return;
    }

    final int requestId = ++_quotationListRequestId;
    _lastQuotationCustomerId = customerId;
    _isQuotationListLoading = true;
    try {
      quotationListState.setLoading();
    } catch (_) {}
    // Do NOT clear list here â€” keep old data visible until new data arrives
    notifyListeners();

    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";
      String token = preferences.getString('token') ?? "";

      final url = '${HttpUrls.getQuatationByCustomer}?Customer_Id=$customerId';

      log('--- QUOTATION API REQUEST ---');
      log('Base URL: ${HttpUrls.baseUrl}');
      log('Endpoint: $url');
      log('Customer ID: $customerId');
      log('Request ID: $requestId forceRefresh: $forceRefresh');
      log('-------------------------------');

      final response = await HttpRequest.httpGetRequest(endPoint: url);

      // Ignore stale response if a newer request started
      if (requestId != _quotationListRequestId) return;

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          List<dynamic> rawList = [];
          if (data is List) {
            rawList = data;
          } else if (data is Map &&
              data['data'] != null &&
              data['data'] is List) {
            rawList = data['data'] as List;
          }

          final parsedList = <QuatationListModel>[];
          for (final item in rawList) {
            try {
              if (item is Map) {
                parsedList.add(
                  QuatationListModel.fromMap(Map<String, dynamic>.from(item)),
                );
              }
            } catch (parseError) {
              log('Skipping bad quotation item: $parseError');
            }
          }

          final uniqueQuotations = <int, QuatationListModel>{};
          for (var q in parsedList) {
            uniqueQuotations[q.quotationMasterId] = q;
          }

          _quotationList = uniqueQuotations.values.toList();
          _quotationList.sort(
              (a, b) => b.quotationMasterId.compareTo(a.quotationMasterId));

          log('Parsed Model Count: ${_quotationList.length}');

          if (_quotationList.isEmpty) {
            quotationListState.setEmpty();
          } else {
            quotationListState.setLoaded(_quotationList);
          }
        } else {
          quotationListState.setEmpty();
        }
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        quotationListState.setError('Unauthorized');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Unauthorized. Please login again.')),
          );
        }
      } else if (response.statusCode == 404) {
        quotationListState.setEmpty();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Quotations not found (404)')),
          );
        }
      } else {
        quotationListState.setError('Server Error: ${response.statusCode}');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Server Error: ${response.statusCode}')),
          );
        }
      }
    } catch (e) {
      print('Exception occurred in getQuatationList: $e');
      if (requestId == _quotationListRequestId) {
        quotationListState.setError('Network error');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Network or Parsing error occurred')),
          );
        }
      }
    } finally {
      // Only the latest request clears the loading flag
      if (requestId == _quotationListRequestId) {
        _isQuotationListLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> fetchQuotationListIfNeeded(
      String customerId, BuildContext context,
      {bool forceRefresh = false}) async {
    if (forceRefresh ||
        _lastQuotationCustomerId != customerId ||
        quotationListState.status == TabStatus.initial ||
        quotationListState.status == TabStatus.error) {
      _lastQuotationCustomerId = customerId;
      await getQuatationList(customerId, context, forceRefresh: true);
    }
  }

  bool hasPendingApprovalQuotation() {
    return _quotationList.any((q) =>
        q.adminApproval == 0 &&
        q.isRejected != 1 &&
        (q.rejectionReason == null || q.rejectionReason!.trim().isEmpty));
  }

  Future<bool> checkAndWarnPendingApprovalQuotation(
      String customerId, BuildContext context) async {
    await fetchQuotationListIfNeeded(customerId, context);
    if (hasPendingApprovalQuotation()) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Approval pending quotations are there , please clear that'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return true;
    }
    return false;
  }

  Future<void> getQuatationListByMasterId(
      String masterId, BuildContext context) async {
    try {
      final response = await HttpRequest.httpGetRequest(
          endPoint: '${HttpUrls.getQuotationByMasterId}/$masterId');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          log('API Response: ${data.toString()}');

          try {
            // Handle single object response
            if (data is Map<String, dynamic>) {
              _quotationListByMaster = [
                ql.GetQuotationbyMasterIdmodel.fromJson(data)
              ];
            }
            // Handle list response
            else if (data is List) {
              _quotationListByMaster = data
                  .map((item) => ql.GetQuotationbyMasterIdmodel.fromJson(item))
                  .toList();
            }

            log('Parsed Quotations: ${_quotationListByMaster.length}');
          } catch (parseError) {
            log('Data parsing error: $parseError');
            // Don't show error to user, just log it
          }
        }
      } else {
        log('Server Error: ${response.statusCode}');
        // Optional: Show error only for non-200 status codes
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Unable to load data. Please try again.')),
          );
        }
      }
    } catch (e) {
      log('Network error: $e');
      if (context.mounted) {
        String errorMessage = 'Connection error. Please check your internet.';
        if (e is DioException && e.response?.data != null) {
          final data = e.response?.data;
          if (data is Map && data.containsKey('message')) {
            errorMessage = data['message'];
          }
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage)),
        );
      }
    }

    // Notify listeners only once at the end
    notifyListeners();
  }

  Future<dynamic> saveQuotation(String quotationId, String customerId,
      BuildContext context, bool isEdit) async {
    _quotationPdfCache.remove(quotationId);
    try {
      Loader.showLoader(context);
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";
      String userName = preferences.getString('userName') ?? "";
      // double totalAmount = getTotalAmount();

      // Before API call: upload any pending files from quotation custom fields
      final quotationWidgetState = customFieldQuotationKey.currentState;
      if (quotationWidgetState != null) {
        final pendingBytes = quotationWidgetState.getPendingFileBytes();
        final pendingTypes = quotationWidgetState.getPendingFileContentTypes();
        if (pendingBytes.isNotEmpty) {
          for (final entry in pendingBytes.entries) {
            final fieldId = entry.key;
            final bytes = entry.value;
            final contentType =
                pendingTypes[fieldId] ?? 'application/octet-stream';
            final uploadKey = await CloudflareUpload.uploadToCloudflare(
                bytes, contentType, '$fieldId', context);
            if (uploadKey != null) {
              final fullUrl = HttpUrls.imgBaseUrl + uploadKey;
              quotationWidgetState.updateFieldValue(fieldId, fullUrl);
            }
          }
        }
      }
      // print("Total Amount: Rs$totalAmount");
      // double netTotal =
      //     totalAmount - double.parse(qsubsidyAmountController.text.toString());
      // print("Total Amount: Rs$netTotal");

      final response = await HttpRequest
          .httpPostRequest(endPoint: HttpUrls.saveQuotationMaster, bodyData: {
        "Quotation_Master_Id": quotationId,
        "Customer_Id": customerId,
        "Quotation_No": "",
        "Branch_Id": _selectedBranchId ?? 0,
        "PaymentTerms": 0,
        "Payment_Term_Description": "",
        "TotalAmount": double.tryParse(subtotalController.text) ?? 0,
        "Subsidy_Amount":
            double.tryParse(qsubsidyAmountController.text.toString()) ?? 0,
        "Subsidyticked": _isSubsidyChecked ? 1 : 0,
        "Discount_Amount":
            double.tryParse(qDiscountController.text.toString()) ?? 0,
        "NetTotal": double.tryParse(totalController.text) ?? 0,
        "Roundoff": double.tryParse(roundoffController.text.toString()) ?? 0,
        "Product_Name": qproductnameController.text.toString(),
        "Warranty": qwarrentyController.text.toString(),
        "Terms_And_Conditions": qtermsConditionsController.text.toString(),
        "Quotation_Status_Id": _selectedQuotationStatus ?? 1,
        "Quotation_Status_Name": _selectedQuotationStatusName ?? "Pending",
        "Created_By": userId,
        "EntryDate": qEntryDateController.text,
        "Description": quotationDescriptionController.text.toString(),
        'items': _items.map((item) => item.toJson()).toList(),
        'bill_of_materials':
            _billOfMaterialsItems.map((item) => item.toJson()).toList(),
        'bill_of_materials_new':
            _newBillOfMaterialsItems.map((item) => item.toJson()).toList(),
        'production_chart':
            _productionItems.map((item) => item.toJson()).toList(),
        "advance_percentage": advanceController.text,
        "onmaterialdelivery_percentage": deliveryController.text,
        "onWork_completetion_percentage": workCompletionController.text,
        "System_Price_Excluding_KSEB_Paperwork":
            systemPriceController.text.isNotEmpty
                ? systemPriceController.text
                : "0",
        "KSEB_Registration_Fees_KW": registrationFeeController.text.isNotEmpty
            ? registrationFeeController.text
            : "0",
        "KSEB_Feasibility_Study_Fees": feasibilityFeeController.text.isNotEmpty
            ? feasibilityFeeController.text
            : "0",
        "Additional_Structure_Work":
            additionalStructureController.text.isNotEmpty
                ? additionalStructureController.text
                : "0",
        "TaxableAmount":
            double.tryParse(gstTaxableAmountController.text) ?? 0.0,
        "TotalGSTAmount": double.tryParse(totalGstAmountController.text) ?? 0.0,
        "TotalGSTPercent": double.tryParse(totalGstPerController.text) ?? 0.0,
        "TotalAdCESS": double.tryParse(totalAdCESSController.text) ?? 0.0,
        //
        "QuotationTypeId": _selectedQuotationType,
        "QuotationTypeName": quotationTypeController.text,
        "Commercial_Description":
            commercialDescriptionController.text.toString(),
        "CommercialItems": _commercialItems.map((e) => e.toJson()).toList(),
        "CableStructure": cableStructureController.text,
        "CableType": cableTypeController.text,
        "CableShortCircuitTemp": cableShortCircuitTempController.text,
        "CableStandard": cableStandardController.text,
        "CableConductorClass": cableConductorClassController.text,
        "CableMaterial": cableMaterialController.text,
        "CableProtection": cableProtectionController.text,
        "CableWarranty": cableWarrantyController.text,
        "CableTensileStrength": cableTensileStrengthController.text,
        "PlantCapacity": plantCapacityController.text,
        "ModuleTechnologies": moduleTechnologiesController.text,
        "MountingStructureTechnologies":
            mountingStructureTechnologiesController.text,
        "ProjectScheme": projectSchemeController.text,
        "PowerEvacuation": powerEvacuationController.text,
        "AreaApproximate": areaApproximateController.text,
        "SolarPlantOutputConnection": solarPlantOutputConnectionController.text,
        "Scheme": schemeController.text,
        "Validity": qvalidityController.text,
        "TendorNumber": qtendorNumberController.text,
        "Payment_Terms_Name": paymentTermsController.text,
        "IncoTerms": incoTermsController.text,
        "totalOther_Tax": totalAdCESSController.text,
        "Total_CGST_Amount": totalCgstAmountController.text,
        "Total_SGST_Amount": totalSgstAmountController.text,
        "Total_IGST_Amount": "0",
        "Shipping_Charges":
            double.tryParse(shippingChargesController.text) ?? 0.0,
        "ScopeOfWorkItems": scopeOfWorkItems.map((e) => e.toJson()).toList(),
        "customFields": () {
          final allFields = [
            ...?customFieldQuotationKey.currentState?.getFieldValuesAsJson(),
            // Only include additional fields (361, 362) if they were actually
            // loaded and displayed â€” avoids saving fields the user never saw.
            if (_additionalCustomFieldsQuotation.isNotEmpty)
              ..._additionalCustomFieldsQuotation.map((field) {
                // Prefer the value from the widget state (user-entered) over
                // whatever is stored in the model list.
                final fromWidget = customFieldAdditionalQuotationKey
                    .currentState
                    ?.getFieldValuesAsJson()
                    .firstWhere(
                      (f) => f['custom_field_id'] == field.customFieldId,
                      orElse: () => <String, dynamic>{},
                    );
                return {
                  "custom_field_id": field.customFieldId,
                  "value": (fromWidget != null && fromWidget.isNotEmpty)
                      ? fromWidget['value']
                      : field.datavalue ?? '',
                };
              }),
            ..._selectedCommercialFields.map((field) {
              int vId = field.customFieldId!;
              return {
                "custom_field_id": virtualToRealCommercialFieldId[vId] ?? vId,
                "value": field.datavalue ?? ''
              };
            }),
          ];
          return allFields;
        }(),
        "Description_2": quotationDescription2Controller.text.toString(),
        "Description_3": quotationDescription3Controller.text.toString(),
        "Purchase_Total": _billTotalAmount.toStringAsFixed(2),
        "Item_Id": _newItemId,
        "Profit_Amount": profitController.text.toString(),
        "Is_Profit_Percentage": isPercentage ? "1" : "0",
        "Multiple_Item_Material": _multiItems.map((e) => e.toJson()).toList(),
        "Multiple_Items_TotalAmount": _mutipleItemsTotalAmount,
        "KSEB_Feasibility_Study_Fees_3Phase":
            feasibilityFeeThreeController.text.isNotEmpty
                ? feasibilityFeeThreeController.text
                : "0",
        "KSEB_Registration_Fees_3Phase":
            registrationFeeThreeController.text.isNotEmpty
                ? registrationFeeThreeController.text
                : "0",
      });

      if (response!.statusCode == 200) {
        final data = response.data;
        log('Success');
        await getQuatationList(customerId, context, forceRefresh: true);
        if (isEdit) {
          await getQuatationListByMasterId(quotationId, context);
        }

        if (context.mounted) {
          Loader.stopLoader(context);
        }
        print(data);

        // Save structure materials if any
        if (_structureMaterialsItems.isNotEmpty) {
          String masterId = '';
          if (data is Map && data.containsKey('Quotation_Master_Id')) {
            masterId = data['Quotation_Master_Id'].toString();
          } else if (data is List &&
              data.isNotEmpty &&
              data[0] is Map &&
              data[0].containsKey('Quotation_Master_Id')) {
            masterId = data[0]['Quotation_Master_Id'].toString();
          }

          if (masterId.isNotEmpty && masterId != '0') {
            await saveStructureMaterials(masterId, context);
          }
        }

        return data;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        Loader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      if (context.mounted) {
        try {
          Loader.stopLoader(context);
        } catch (_) {}
        try {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('An error occurred')),
          );
        } catch (_) {}
      }
      rethrow;
    }
  }

  void clearTaskDetails() {
    _selectedTaskType = null;
    _selectedAssignWorker = null;
    taskDescriptionController.clear();
    taskChoosedateController.clear();
    taskChoosetimeController.clear();
    amcStatusNameController.clear();
    taskTypeController.clear();
    _selectedAssignWorkerName = '';
    _selectedAMCStatusName = null;
    _selectedAMCStatus = null;
    commissionController.clear();
    addTaskModel.taskUser = [];
  }

  void clearServiceDetails() {
    _selectedServiceStatus = null;
    _selectedServiceTypeId = null;
    taskDescriptionController.clear();
    serviceTypeController.clear();
    serviceController.clear();
    serviceStatusNameController.clear();
    serviceAmountController.clear();
  }

  void setServiceEditDropDown(int serviceTypeId, String serviceTypeName,
      int serviceStatusId, String serviceStatusName) {
    _selectedServiceStatus = serviceStatusId;
    _selectedServiceTypeId = serviceTypeId;
    serviceStatusNameController.text = serviceStatusName;
    serviceTypeController.text = serviceTypeName;
  }

  void setTaskEditDropDown(int taskTypeId, String taskTypeName, int toUserId,
      String toUserName, int taskStatusId, String taskStatusName) {
    _selectedTaskType = taskTypeId;
    _selectedAssignWorker = toUserId;
    _selectedAssignWorkerName = toUserName;
    _selectedTaskTypeName = taskTypeName;
    _selectedAMCStatus = taskStatusId;
    _selectedAMCStatusName = taskStatusName;
  }

  void clearQuotationDetails({
    bool notify = true,
    bool resetFormKeys = true,
    bool preserveQuotationType = false,
    bool preserveCustomFields = false,
  }) {
    qproductnameController.clear();
    rejectionReasonController.clear();
    workCompletionController.clear();
    advanceController.clear();
    deliveryController.clear();
    quotationStatusController.clear();
    qsubsidyAmountController.clear();
    _isSubsidyChecked = false;
    qDiscountController.clear();
    qtermsConditionsController.clear();
    qwarrentyController.clear();
    _selectedQuotationItemId = null;
    itemNameController.clear();
    itemQuantityController.clear();
    itemPriceController.clear();
    itemGstController.clear();
    itemGstPercentController.text = '0';
    itemAdCessController.clear();
    itemUnitController.clear();
    itemHsnController.clear();
    billmakeController.clear();
    billquantityController.clear();
    billdistributorController.clear();
    billinvoiceController.clear();
    billdescriptionController.clear();
    systemPriceController.clear();
    additionalStructureController.clear();
    feasibilityFeeController.clear();
    registrationFeeController.clear();
    itemMrpController.clear();
    itemTotalController.clear();
    _totalAmount = 0;
    subtotalController.clear();
    totalController.clear();
    _items = [];
    _billOfMaterialsItems = [];
    _newBillOfMaterialsItems = [];
    clearNewBomFields();
    _productionItems = [];
    _structureMaterialsItems = [];
    structureItemsController.clear();
    structureQtyController.clear();
    structureBrandController.clear();
    _selectedQuotationStatus = null;
    _selectedQuotationStatusName = null;
    gstTaxableAmountController.clear();
    cgstTaxableAmountController.clear();
    sgstTaxableAmountController.clear();
    totalGstAmountController.clear();
    totalCgstAmountController.clear();
    totalSgstAmountController.clear();
    totalGstPerController.clear();
    totalCgstPerController.clear();
    totalSgstPerController.clear();
    totalAdCESSController.clear();
    _selectedBranchId = null;
    _quotationListByMaster = [];
    if (!preserveQuotationType) {
      _selectedQuotationType = 0;
      _selectedQuotationTypeCustomField = 0;
      quotationTypeController.clear();
    }
    _commercialItems = [];
    cableStructureController.clear();
    cableTypeController.clear();
    cableShortCircuitTempController.clear();
    cableStandardController.clear();
    cableConductorClassController.clear();
    cableMaterialController.clear();
    cableProtectionController.clear();
    cableWarrantyController.clear();
    cableTensileStrengthController.clear();
    plantCapacityController.clear();
    moduleTechnologiesController.clear();
    mountingStructureTechnologiesController.clear();
    projectSchemeController.clear();
    powerEvacuationController.clear();
    areaApproximateController.clear();
    solarPlantOutputConnectionController.clear();
    schemeController.clear();
    qvalidityController.clear();
    qtendorNumberController.clear();
    paymentTermsController.clear();
    incoTermsController.clear();
    shippingChargesController.clear();
    roundoffController.clear();
    designAndEngineeringController.clear();
    a3SScopeController.clear();
    clientScopeController.clear();
    _scopeOfWorkItems.clear();
    _savedMasterCustomFields.clear();
    if (!preserveCustomFields) {
      _customFieldQuotation.clear();
    }
    _additionalCustomFieldsQuotation.clear();
    _commercialCustomFields.clear();
    _selectedCommercialFields.clear();
    virtualToRealCommercialFieldId.clear();
    commercialDescriptionController.clear();
    commercialTableRowControllers.clear();
    commercialTableRowDropdowns.clear();
    commercialTableRowTexts.clear();
    if (resetFormKeys) {
      if (!preserveCustomFields) {
        customFieldQuotationKey.currentState?.resetForm();
      }
      customFieldAdditionalQuotationKey.currentState?.resetForm();
    }
    quotationDescriptionController.clear();
    quotationDescription2Controller.clear();
    quotationDescription3Controller.clear();
    qEntryDateController.clear();
    _selectedBranchId = null;
    billpriceController.clear();
    billamountController.clear();
    _selectedItemName = '';
    newItemNameController.clear();
    _newItemId = 0;
    _billTotalAmount = 0.0;
    _selectedProfitId = 0;
    _selectedProfitName = '';
    profitController.clear();
    isPercentage = false;
    clearMultiItems();
    feasibilityFeeThreeController.clear();
    registrationFeeThreeController.clear();
    aggregatedPriceFrom = 0.0;
    aggregatedPriceTo = 0.0;
    _isAdditionalGstRequired = false;
    if (notify) {
      notifyListeners();
    }
  }

  void setAmcDropDown(int amcStatusId, String amcStatusName) {
    _selectedAMCStatus = amcStatusId;
    _selectedAMCStatusName = amcStatusName;
  }

  // void updateItemsFromQuotationDetails(
  //     List<QuotationDetail> quotationDetails,
  //     List<BillOfMaterial> billOfMaterials,
  //     List<ProductionChartModel> productionChart) {
  //   //items
  //   _items = List.generate(
  //     quotationDetails.length,
  //     (index) => Item(
  //         ItemName: '',
  //         UnitPrice: 0,
  //         Quantity: 0,
  //         MRP: 0,
  //         GST: 0,
  //         GSTPercent: 0,
  //         AdCESS: 0,
  //         Unit: ''),
  //   );

  //   print("Quotation Details Length: ${quotationDetails.length}");

  //   for (int i = 0; i < quotationDetails.length; i++) {
  //     // Update the item fields
  //     items[i].ItemName = quotationDetails[i].itemName;
  //     items[i].Quantity = quotationDetails[i].quantity;
  //     items[i].UnitPrice = (quotationDetails[i].unitPrice).toDouble();
  //     items[i].Amount = quotationDetails[i].amount.toDouble();
  //     items[i].MRP = quotationDetails[i].MRP.toDouble();
  //   }

  //   // Notify listeners about the change
  //   notifyListeners();

  //   // Final debug print to confirm the updates
  //   print("Final Items List: ${items.map((e) => e.toJson()).toList()}");

  //   //bill of materails
  //   _billOfMaterialsItems = List.generate(
  //     billOfMaterials.length,
  //     (index) => BillOfMaterialItem(
  //         itemsAndDescription: '',
  //         make: '',
  //         quantity: 0,
  //         distributor: '',
  //         invoiceNo: ''),
  //   );
  //   for (int i = 0; i < billOfMaterials.length; i++) {
  //     // Update the item fields
  //     billOfMaterialsItems[i].itemsAndDescription = billOfMaterials[i].itemsAndDescription;
  //     billOfMaterialsItems[i].quantity = billOfMaterials[i].quantity;
  //     billOfMaterialsItems[i].make = billOfMaterials[i].make;
  //     billOfMaterialsItems[i].distributor = billOfMaterials[i].distributor;
  //     billOfMaterialsItems[i].invoiceNo = billOfMaterials[i].invoiceNo;
  //   }
  //   _productionItems = List.generate(
  //     productionChart.length,
  //     (index) => ProductionChartItem(
  //         dailyTotal: '', monthlyTotal: '', remark: '', unitProduction: ''),
  //   );

  //   for (int i = 0; i < productionChart.length; i++) {
  //     // Update the item fields
  //     productionItems[i].unitProduction = productionChart[i].unitProduction;
  //     productionItems[i].dailyTotal = productionChart[i].dailyTotal;
  //     productionItems[i].monthlyTotal = productionChart[i].monthlyTotal;
  //     productionItems[i].remark = productionChart[i].remark;
  //   }
  //   print("Bill Details Length: ${billOfMaterials.length}");

  //   // Notify listeners about the change
  //   notifyListeners();

  //   // Final debug print to confirm the updates
  //   print("Final Bill List: ${billOfMaterialsItems.map((e) => e.toJson()).toList()}");
  // }

  void updateItemsFromQuotationDetailsNew(
      List<ql.QuotationDetail> quotationDetails,
      List<ql.BillOfMaterial> billOfMaterials,
      List<ProductionChartModel> productionChart,
      List<ql.StructureMaterial> structureMaterials,
      {List<NewBillOfMaterialItem>? newBillOfMaterials}) {
    //items
    _items = List.generate(
      quotationDetails.length,
      (index) => Item(
          ItemName: '',
          Hsn: '',
          UnitPrice: 0,
          Quantity: 0,
          MRP: "",
          GST: 0,
          GSTPercent: 0,
          AdCESS: 0,
          Unit: '',
          Amount: 0),
    );

    print("Quotation Details Length: ${quotationDetails.length}");

    for (int i = 0; i < quotationDetails.length; i++) {
      // Update the item fields
      final qItemId = quotationDetails[i].itemId;
      items[i].ItemId = qItemId is int
          ? qItemId
          : int.tryParse(qItemId?.toString() ?? '');
      items[i].ItemName = quotationDetails[i].itemName;
      items[i].Quantity = quotationDetails[i].quantity;
      items[i].UnitPrice = (quotationDetails[i].unitPrice).toDouble();
      items[i].Amount = quotationDetails[i].amount.toDouble();
      items[i].MRP = quotationDetails[i].MRP;
      items[i].GST = quotationDetails[i].GST.toDouble();
      items[i].GSTPercent = quotationDetails[i].GSTPercent.toDouble();
      items[i].AdCESS = quotationDetails[i].AdCESS.toDouble();
      items[i].Unit = quotationDetails[i].Unit;
      items[i].Hsn = quotationDetails[i].hsn;
      items[i].AdditionalGSTRequired =
          quotationDetails[i].AdditionalGSTRequired;
    }

    // Notify listeners about the change
    notifyListeners();

    // Final debug print to confirm the updates
    print("Final Items List: ${items.map((e) => e.toJson()).toList()}");

    //bill of materails
    _billOfMaterialsItems = List.generate(
      billOfMaterials.length,
      (index) => BillOfMaterialItem(
        id: billOfMaterials[index].billOfMaterialsId,
        description: billOfMaterials[index].itemsAndDescription,
        brand: billOfMaterials[index].make,
        quantity: billOfMaterials[index].quantity.toString(),
        uom: billOfMaterials[index].uom,
        distributor: billOfMaterials[index].distributor,
        comments: billOfMaterials[index].invoiceNo,
        price: billOfMaterials[index].price,
        amount: billOfMaterials[index].amount,
        priceFrom: billOfMaterials[index].priceFrom,
        priceTo: billOfMaterials[index].priceTo,
        itemId: billOfMaterials[index].itemId,
        itemName: billOfMaterials[index].itemName,
      ),
    );

    // Notify listeners about the change
    notifyListeners();

    // Final debug print to confirm the updates
    print(
        "Final Bill List: ${billOfMaterialsItems.map((e) => e.toJson()).toList()}");

    //structure materials
    _structureMaterialsItems = List.generate(
      structureMaterials.length,
      (index) => StructureMaterialItem(
        items: '',
        qty: '0',
        brand: '',
        specification: '',
      ),
    );

    print("Structure Materials Length: ${structureMaterials.length}");

    for (int i = 0; i < structureMaterials.length; i++) {
      _structureMaterialsItems[i].items = structureMaterials[i].items;
      _structureMaterialsItems[i].qty = structureMaterials[i].qty;
      _structureMaterialsItems[i].brand = structureMaterials[i].brand;
      _structureMaterialsItems[i].specification =
          structureMaterials[i].specification;
    }

    if (newBillOfMaterials != null) {
      _newBillOfMaterialsItems = List.from(newBillOfMaterials);
    }

    notifyListeners();
  }

  void updateProfile(String customerId, BuildContext context) async {
    try {
      Loader.showLoader(context);
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";
      String userName = preferences.getString('userName') ?? "";

      final response = await HttpRequest.httpPutRequest(
        endPoint: HttpUrls.saveCustomer,
        bodyData: {
          "Customer_Id": customerId,
          "Customer_Name": nameController.text,
          "Contact_Number": phoneController.text,
          "Email": emailController.text,
          "Address1": addressController.text,
          "Address2": cityController.text,
          "Address3": districtController.text,
          "Address4": stateController.text,
          "Map_Link": maplinkController.text,
          "Pincode": pincodeController.text
        },
      );

      if (response!.statusCode == 200) {
        final data = response.data;
        log('Success');

        // _selectedTaskType = null;
        // _selectedAssignWorker = null;
        // _selectedAssignWorkerName = '';
        // taskDescriptionController.clear();
        // taskChoosedateController.clear();
        // taskChoosetimeController.clear();
        nameController.clear();
        phoneController.clear();
        emailController.clear();
        addressController.clear();
        cityController.clear();
        districtController.clear();
        stateController.clear();
        maplinkController.clear();
        pincodeController.clear();

        Loader.stopLoader(context);
        if (context.mounted) Navigator.pop(context);
        fetchLeadDetails(customerId, context);
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        Loader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      Loader.stopLoader(context);
    }
  }

  String? _lastDocumentCustomerId;

  Future<void> getDocument(String customerId, BuildContext context,
      {bool forceRefresh = false}) async {
    if (!forceRefresh &&
        _lastDocumentCustomerId == customerId &&
        _documentList.isNotEmpty) {
      return;
    }
    _lastDocumentCustomerId = customerId;
    _isLoading = true;
    _documentList.clear();
    notifyListeners();

    try {
      final response = await HttpRequest.httpGetRequest(
          endPoint: '${HttpUrls.getDocumentList}?Customer_Id=$customerId');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          log(data.toString());

          _documentList = (data as List<dynamic>)
              .map((item) => DocumentListModel.fromJson(item))
              .toList();
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Server Error')),
          );
        }
      }
    } catch (e) {
      print('Exception occurred: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred')),
        );
      }
    } finally {
      _isLoading = false; // Set loading to false once the request completes
      notifyListeners(); // Notify listeners to rebuild with the final state
    }
  }

  String? _lastReceiptCustomerId;

  Future<void> getRecieptListApi(String customerId, BuildContext context,
      {bool forceRefresh = false}) async {
    if (!forceRefresh &&
        _lastReceiptCustomerId == customerId &&
        _receiptList.isNotEmpty) {
      return;
    }
    _lastReceiptCustomerId = customerId;
    _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await HttpRequest.httpGetRequest(
          endPoint: '${HttpUrls.getRecieptList}?Customer_Id=$customerId');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          log(data.toString());

          _receiptList = (data as List<dynamic>)
              .map((item) => ReceiptListModel.fromJson(item))
              .toList();
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Server Error')),
          );
        }
      }
    } catch (e) {
      print('Exception occurred: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred')),
        );
      }
    } finally {
      _isLoading = false; // Set loading to false once the request completes
      notifyListeners(); // Notify listeners to rebuild with the final state
    }
  }

  Future<void> saveReciept(
      String recieptId, String customerId, BuildContext context,
      {String? filePath}) async {
    if (_isSavingReciept) return;
    print(customerId);
    try {
      _isSavingReciept = true;
      notifyListeners();
      Loader.showLoader(context);
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";
      String userName = preferences.getString('userName') ?? "";

      // Format date and time
      String dateTime =
          DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());

      final response = await HttpRequest.httpPostRequest(
        endPoint: HttpUrls.saveRecieptUrl,
        bodyData: {
          "Receipt_Id": recieptId,
          "Entry_Date": dateTime,
          "Description": recieptDescriptionController.text.toString(),
          "Amount": recieptAmountController.text.toString(),
          "Customer_Id": customerId,
          "By_User_Id": int.tryParse(userId) ?? 0,
          "By_User_Name": userName,
          if (filePath != null && filePath.isNotEmpty) "Report_Path": filePath,
        },
      );

      if (!context.mounted) return;
      Loader.stopLoader(context);

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        log('Success');

        clearRecieptDetails();

        Navigator.pop(context);
        getRecieptListApi(customerId, context, forceRefresh: true);
        getInvoiceRecieptTotal(customerId, context);
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      if (context.mounted) {
        Loader.stopLoader(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred')),
        );
      }
    } finally {
      _isSavingReciept = false;
      notifyListeners();
    }
  }

  void clearRecieptDetails() {
    recieptAmountController.clear();
    recieptDescriptionController.clear();
    _isSavingReciept = false;
    notifyListeners();
  }

  void clearPaymentDetails() {
    paymentDateController.clear();
    paymentAmountController.clear();
    paymentModeController.clear();
    paymentDescriptionController.clear();
  }

  Future<void> savePayment(
      String recieptId, String customerId, BuildContext context) async {
    print(customerId);
    try {
      Loader.showLoader(context);
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";
      String userName = preferences.getString('userName') ?? "";

      // Format date and time
      String dateTime = paymentDateController.text.isNotEmpty
          ? paymentDateController.text
          : DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());

      String description =
          "${paymentModeController.text} - ${paymentDescriptionController.text}";

      final response = await HttpRequest.httpPostRequest(
        endPoint: HttpUrls.saveRecieptUrl,
        bodyData: {
          "Receipt_Id": recieptId,
          "Entry_Date": dateTime,
          "Description": description,
          "Amount": paymentAmountController.text.toString(),
          "Customer_Id": customerId,
          "By_User_Id": int.parse(userId),
          "By_User_Name": userName
        },
      );

      if (response!.statusCode == 200) {
        final data = response.data;
        log('Success');

        clearPaymentDetails();

        Loader.stopLoader(context);
        if (context.mounted) Navigator.pop(context);
        getRecieptListApi(customerId, context, forceRefresh: true);
        getInvoiceRecieptTotal(customerId, context);
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        Loader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      Loader.stopLoader(context);
    }
  }

  Future<void> saveRefund(
      String refundId, String customerId, BuildContext context) async {
    print(customerId);
    try {
      Loader.showLoader(context);
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";
      String userName = preferences.getString('userName') ?? "";

      final response = await HttpRequest.httpPostRequest(
        endPoint: HttpUrls.saveRefund,
        bodyData: {
          "Refund_Id": refundId,
          "Customer_Id": customerId,
          "Electrical_Section": electricalsectioncontroller.text.toString(),
          "Place": electricalsectionplacecontroller.text.toString(),
          "Consumer_Number": consumernumbercontroller.text.toString(),
          "KW_Capacity": kwcapacitycontroller.text.toString(),
          "Account_Holder_Name": accountnamecontroller.text.toString(),
          "Account_Number": accountnumbercontroller.text.toString(),
          "Bank_Name": banknamecontroller.text.toString(),
          "IFSC_Code": ifsccontroller.text.toString(),
          "By_User_Id": int.parse(userId),
          "By_User_Name": userName
        },
      );

      if (response!.statusCode == 200) {
        final data = response.data;
        log('Success');

        clearRefundDetails();

        Loader.stopLoader(context);
        if (context.mounted) Navigator.pop(context);
        getRefundDetails(customerId, context);
        getInvoiceRecieptTotal(customerId, context);
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        Loader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      Loader.stopLoader(context);
    }
  }

  void clearRefundDetails() {
    refundamountcontroller.clear();
    electricalsectioncontroller.clear();
    electricalsectionplacecontroller.clear();
  }

  Future<void> getRefundDetails(String customerId, BuildContext context) async {
    _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await HttpRequest.httpGetRequest(
          endPoint: '${HttpUrls.getRefundDetails}?Customer_Id=$customerId');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          log(data.toString());

          _refundList = (data as List<dynamic>)
              .map((item) => RefundData.fromJson(item))
              .toList();
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Server Error')),
          );
        }
      }
    } catch (e) {
      print('Exception occurred: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred')),
        );
      }
    } finally {
      _isLoading = false; // Set loading to false once the request completes
      notifyListeners(); // Notify listeners to rebuild with the final state
    }
  }

  Future<void> deleteRefund(
      String refundId, String customerId, BuildContext context) async {
    try {
      Loader.showLoader(context);

      final response = await HttpRequest.httpDeleteRequest(
          endPoint: '${HttpUrls.deleteRefund}/$refundId');

      if (!context.mounted) return;
      Loader.stopLoader(context);
      if (response?.statusCode == 200) {
        getRefundDetails(customerId, context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Refund Deleted Successfully')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Failed to delete refund: ${response?.statusCode} ${response?.statusMessage}')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Loader.stopLoader(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('An error occurred: $e')),
        );
      }
      print('Exception occurred: $e');
    }
  }

  Future<void> getInvoiceListApi(
      String customerId, BuildContext context) async {
    _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await HttpRequest.httpGetRequest(
          endPoint: '${HttpUrls.getInvoiceList}?Customer_Id=$customerId');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          log(data.toString());

          _invoiceList = (data as List<dynamic>)
              .map((item) => CustomerInvoice.fromJson(item))
              .toList();
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Server Error')),
          );
        }
      }
    } catch (e) {
      print('Exception occurred: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred')),
        );
      }
    } finally {
      _isLoading = false; // Set loading to false once the request completes
      notifyListeners(); // Notify listeners to rebuild with the final state
    }
  }

  Future<void> saveInvoice(
      String recieptId, String customerId, BuildContext context) async {
    print(customerId);
    try {
      Loader.showLoader(context);
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";
      String userName = preferences.getString('userName') ?? "";

      // Format date and time
      String dateTime =
          DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());

      final response = await HttpRequest.httpPostRequest(
        endPoint: HttpUrls.saveInvoiceUrl,
        bodyData: {
          "customer_invoice_id": recieptId,
          "Entry_Date": dateTime,
          "Invoice_Description": invoiceDescriptionController.text.toString(),
          "Invoice_Amount": invoiceAmountController.text.toString(),
          "Customer_Id": int.parse(customerId),
          "By_User_Id": int.parse(userId),
          "By_User_Name": userName
        },
      );

      if (response!.statusCode == 200) {
        final data = response.data;
        log('Success');

        clearInvoiceDetails();

        Loader.stopLoader(context);
        if (context.mounted) Navigator.pop(context);
        getInvoiceListApi(customerId, context);
        getInvoiceRecieptTotal(customerId, context);
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        Loader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      Loader.stopLoader(context);
    }
  }

  void clearInvoiceDetails() {
    invoiceAmountController.clear();
    invoiceDescriptionController.clear();
  }

  Future<void> deleteImage(
      BuildContext context, String imageId, String customerId) async {
    try {
      _isDeleteLoading = true;
      final response = await HttpRequest.httpDeleteRequest(
          endPoint: '${HttpUrls.deleteImage}/$imageId');

      if (response != null && response.statusCode == 200) {
        log('Image deleted successfully');
        // _leadData.removeWhere((lead) => lead.toUserId == leadId);

        getDocument(customerId, context, forceRefresh: true);
        notifyListeners();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete Image')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    } finally {
      _isDeleteLoading = false;
    }
  }

  Future<void> removeRegister(String customerId, BuildContext context) async {
    try {
      final customerProvider =
          context.read<CustomerProvider>();

      // Optimistic removal and immediate navigation back
      customerProvider.removeCustomerFromList(customerId);
      // Close dialog
      Navigator.of(context).pop();

      // Go back from details
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      } else {
        // Fallback for embedded views (Web logic)
        final sidebarProvider =
            context.read<SidebarProvider>();
        sidebarProvider.replaceWidget(true, '');
        sidebarProvider.replaceWidgetCustomer(true, '');
      }

      final response = await HttpRequest.httpPutParamRequest(
          endPoint: '${HttpUrls.unregisterCustomer}?Customer_Id=$customerId');

      if (response != null && response.statusCode == 200) {
        log('Success');
        // Background refresh without blocking UI
        customerProvider.getSearchCustomers(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
    }
  }

  Future<void> deleteTask(
      String taskId, String customerId, BuildContext context) async {
    try {
      final reportsProvider =
          context.read<TaskPageProvider>();
      _isDeleteLoading = true;
      final response = await HttpRequest.httpDeleteRequest(
          endPoint: '${HttpUrls.deleteTask}/$taskId');

      if (response != null && response.statusCode == 200) {
        log('Task deleted successfully');
        // _leadData.removeWhere((lead) => lead.toUserId == leadId);
        await getTaskList(customerId, context, forceRefresh: true);
        await reportsProvider.searchTaskByCustomer(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete Task')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    } finally {
      _isDeleteLoading = false;
      Navigator.pop(context);
      notifyListeners();
    }
  }

  Future<void> deleteService(
      String serviceId, String customerId, BuildContext context) async {
    try {
      _isDeleteLoading = true;
      notifyListeners();
      final response = await HttpRequest.httpDeleteRequest(
          endPoint: '${HttpUrls.deleteService}/$serviceId');

      if (response != null && response.statusCode == 200) {
        log('Service deleted successfully');
        // _leadData.removeWhere((lead) => lead.toUserId == leadId);

        getServiceList(customerId, context, forceRefresh: true);
        notifyListeners();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete Complaint')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    } finally {
      _isDeleteLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteAMC(
      String amcId, String customerId, BuildContext context) async {
    try {
      _isDeleteLoading = true;
      final response = await HttpRequest.httpDeleteRequest(
          endPoint: '${HttpUrls.deleteAMC}/$amcId');

      if (response != null && response.statusCode == 200) {
        _quotationPdfCache.remove(amcId);
        log('AMC deleted successfully');
        // _leadData.removeWhere((lead) => lead.toUserId == leadId);

        getAmc(customerId, '0', context, forceRefresh: true);
        notifyListeners();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete Periodic Service')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    } finally {
      _isDeleteLoading = false;
    }
  }

  Future<void> deleteQuotation(
      String amcId, String customerId, BuildContext context) async {
    try {
      _isDeleteLoading = true;
      final response = await HttpRequest.httpDeleteRequest(
          endPoint: '${HttpUrls.deleteQuotation}/$amcId');

      if (response != null && response.statusCode == 200) {
        _quotationPdfCache.remove(amcId);
        log('AMC deleted successfully');
        // _leadData.removeWhere((lead) => lead.toUserId == leadId);

        await getQuatationList(customerId, context, forceRefresh: true);
        notifyListeners();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete Quotation')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    } finally {
      _isDeleteLoading = false;
    }
  }

  Future<void> deleteReciept(
      String recieptId, String customerId, BuildContext context) async {
    try {
      _isDeleteLoading = true;
      final response = await HttpRequest.httpDeleteRequest(
          endPoint: '${HttpUrls.deleteReciept}/$recieptId');

      if (response != null && response.statusCode == 200) {
        log('Reciept deleted successfully');
        // _leadData.removeWhere((lead) => lead.toUserId == leadId);

        getRecieptListApi(customerId, context, forceRefresh: true);
        notifyListeners();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete Reciept')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    } finally {
      _isDeleteLoading = false;
    }
  }

  Future<void> getTaskDocument(String customerId, BuildContext context) async {
    // _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await HttpRequest.httpGetRequest(
          endPoint:
              '${HttpUrls.getTaskDocumetsByCustomer}?Customer_Id=$customerId');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          log(data.toString());

          _taskDocuments = (data as List<dynamic>)
              .map((item) => TaskDocumentList.fromJson(item))
              .toList();
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Server Error')),
          );
        }
      }
    } catch (e) {
      print('Exception occurred: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred')),
        );
      }
    } finally {
      // _isLoading = false; // Set loading to false once the request completes
      notifyListeners(); // Notify listeners to rebuild with the final state
    }
  }

  Future<void> getForm(BuildContext context, String taskId) async {
    try {
      print(taskId);
      Loader.showLoader(context);

      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await HttpRequest.httpGetRequest(
          endPoint: '${HttpUrls.getFormPrint}?Task_Id_=$taskId');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null) {
          if (data != null && data['data'] != null && data['data'].isNotEmpty) {
            try {
              final dataItem = data['data'][0];
              print(dataItem);
              _formDetails = (dataItem as List<dynamic>)
                  .map((item) => SolarPanelDetails.fromJson(item))
                  .toList();
            } catch (e) {
              print("Error: $e");
            }
          } else {
            print("Data is empty or not available");
          }
          notifyListeners();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
      Loader.stopLoader(context);
    } catch (e) {
      // Catch and handle any exceptions that occur during the request
      Loader.stopLoader(context);
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> getTaskUsers(int taskMasterId) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await HttpRequest.httpGetRequest(
          endPoint: '${HttpUrls.getTaskUsers}/$taskMasterId');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          log(data.toString());

          _taskUsers = (data as List<dynamic>)
              .map((item) => TaskUserListModel.fromJson(item))
              .toList();

          updateTaskUser(_taskUsers);
        }
      } else {}
    } catch (e) {
      print('Exception occurred: $e');
    } finally {
      // _isLoading = false; // Set loading to false once the request completes
      notifyListeners(); // Notify listeners to rebuild with the final state
    }
  }

  Future<void> getInvoiceRecieptTotal(
      String customerId, BuildContext context) async {
    _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await HttpRequest.httpGetRequest(
          endPoint: '${HttpUrls.invoiceRecieptTotal}?Customer_Id=$customerId');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          log(data.toString());
          invoiceTotal = data[0]['Total_Invoice_Amount'] ?? '0';
          recieptTotal = data[0]['Total_Receipt_Amount'] ?? '0';
          balanceTotal = data[0]['Balance_Amount'] ?? '0';

          // _invoiceList = (data as List<dynamic>)
          //     .map((item) => CustomerInvoice.fromJson(item))
          //     .toList();
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Server Error')),
          );
        }
      }
    } catch (e) {
      print('Exception occurred: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred')),
        );
      }
    } finally {
      _isLoading = false; // Set loading to false once the request completes
      notifyListeners(); // Notify listeners to rebuild with the final state
    }
  }

  Future<List<UserLocationModel>> getUserLocationDetails(
      BuildContext context, String query) async {
    List<UserLocationModel> dataList = [];

    try {
      final response = await HttpRequest.httpGetRequest(
          endPoint:
              "${HttpUrls.getUserLocationDetails}?User_Details_Name=$query");

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          var response = data["data"];
          dataList = (response as List<dynamic>)
              .map((item) => UserLocationModel.fromJson(item))
              .toList();
        }
      } else {
        throw Exception('Failed to load location details');
      }
      return dataList;
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      return dataList;

      print('Exception occurred: $error');
    }
  }

  void calculateCommercialTotal() {
    double gstPercentage = double.tryParse(
            commercialGSTPercController.text.isEmpty
                ? '0'
                : commercialGSTPercController.text) ??
        0.0;
    double unitPrice = double.tryParse(
            commercialUnitPriceController.text.isEmpty
                ? '0'
                : commercialUnitPriceController.text) ??
        0.0;
    double qty = double.tryParse(commercialQtyController.text.isEmpty
            ? '1'
            : commercialQtyController.text) ??
        1.0;

    double total = unitPrice * qty;
    double gstAmount = 0.0;
    if (isQuotationFieldVisible(95)) {
      gstAmount = total * (gstPercentage / 100);
    }
    double totalWithGst = total + gstAmount;

    // Update the total and gst amount
    commercialGSTController.text = gstAmount.toStringAsFixed(2);
    commercialTotalController.text = totalWithGst.toStringAsFixed(2);
  }

  bool addOrEditCommercialItem(BuildContext context) {
    // Validate input fields
    bool itemNameMissing = false;
    if (isQuotationFieldVisible(1)) {
      itemNameMissing = commercialDescriptionController.text.isEmpty;
    }
    if (itemNameMissing) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(
              'Cannot save',
              style: TextStyle(
                color: AppColors.appViolet,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: const Text(
              'Missing Details',
              style: TextStyle(
                color: Colors.black87,
                fontSize: 16,
              ),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text(
                  'OK',
                  style: TextStyle(
                    color: AppColors.appViolet,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          );
        },
      );
      return false;
    }

    // Create the new commercial item
    final newItem = CommercialItemModel(
      description: commercialDescriptionController.text,
      dcCapacity: commercialDCCapacityController.text,
      acCapacity: commercialACCapacityController.text,
      unitPrice: commercialUnitPriceController.text,
      total: commercialTotalController.text,
      qty: commercialQtyController.text,
      gstPerc: commercialGSTPercController.text,
      gst: commercialGSTController.text,
    );

    if (_editCommercialIndex != null &&
        _editCommercialIndex! >= 0 &&
        _editCommercialIndex! < _commercialItems.length) {
      // Edit existing item
      _commercialItems[_editCommercialIndex!] = newItem;
    } else {
      // Add new item
      _commercialItems.add(newItem);
    }

    // Clear the text fields
    _editCommercialIndex = null;
    clearCommercialItemFields();
    print(_commercialItems.map((e) => e.toJson()).toList());
    commercialTotalCalculator();
    notifyListeners(); // Trigger UI updates
    return true;
  }

  void clearCommercialItemFields() {
    commercialDescriptionController.clear();
    commercialDCCapacityController.clear();
    commercialACCapacityController.clear();
    commercialUnitPriceController.clear();
    commercialTotalController.clear();
    commercialQtyController.clear();
    commercialGSTPercController.clear();
    commercialGSTController.clear();
  }

  void populateCommercialItemFieldsForEditing(int index) {
    // Populate text fields with existing item's data for editing
    if (index >= 0 && index < _commercialItems.length) {
      final itemToEdit = _commercialItems[index];

      commercialDescriptionController.text = itemToEdit.description ?? '';
      commercialDCCapacityController.text = itemToEdit.dcCapacity ?? '';
      commercialACCapacityController.text = itemToEdit.acCapacity ?? '';
      commercialUnitPriceController.text = itemToEdit.unitPrice ?? '';
      commercialTotalController.text = itemToEdit.total ?? '';
      commercialQtyController.text = itemToEdit.qty ?? '';
      commercialGSTPercController.text = itemToEdit.gstPerc ?? '';
      commercialGSTController.text = itemToEdit.gst ?? '';

      setEditCommercialItemIndex(index);
      notifyListeners();
    }
  }

  void deleteCommercialItem(int index) {
    if (index >= 0 && index < _commercialItems.length) {
      _commercialItems.removeAt(index);
      notifyListeners();
    }
  }

  void commercialTotalCalculator() {
    double total = 0;
    for (var item in _commercialItems) {
      total += double.tryParse(item.total ?? '0') ?? 0;
    }
    totalController.text = total.toStringAsFixed(2);
  }

  void addOrEditScopeOfWorkItem(BuildContext context) {
    // Validate input fields
    bool itemNameMissing = false;
    if (isQuotationFieldVisible(67)) {
      itemNameMissing = designAndEngineeringController.text.isEmpty;
    }
    if (itemNameMissing) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(
              'Cannot save',
              style: TextStyle(
                color: AppColors.appViolet,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: const Text(
              'Missing Details',
              style: TextStyle(
                color: Colors.black87,
                fontSize: 16,
              ),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text(
                  'OK',
                  style: TextStyle(
                    color: AppColors.appViolet,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          );
        },
      );
      return;
    }

    // Create the new commercial item
    final newItem = ScopeOfWorkModel(
      designAndEngineering: designAndEngineeringController.text,
      a3SScope: a3SScopeController.text,
      clientScope: clientScopeController.text,
    );

    if (_editScopeOfWorkIndex != null &&
        _editScopeOfWorkIndex! >= 0 &&
        _editScopeOfWorkIndex! < _scopeOfWorkItems.length) {
      // Edit existing item
      _scopeOfWorkItems[_editScopeOfWorkIndex!] = newItem;
    } else {
      // Add new item
      _scopeOfWorkItems.add(newItem);
    }

    // Clear the text fields
    _editScopeOfWorkIndex = null;
    clearScopeOfWorkItemFields();
    print(_scopeOfWorkItems.map((e) => e.toJson()).toList());
    notifyListeners(); // Trigger UI updates
  }

  void clearScopeOfWorkItemFields() {
    designAndEngineeringController.clear();
    a3SScopeController.clear();
    clientScopeController.clear();
  }

  void populateScopeOfWorkItemFieldsForEditing(int index) {
    // Populate text fields with existing item's data for editing
    if (index >= 0 && index < _scopeOfWorkItems.length) {
      final itemToEdit = _scopeOfWorkItems[index];

      designAndEngineeringController.text =
          itemToEdit.designAndEngineering ?? '';
      a3SScopeController.text = itemToEdit.a3SScope ?? '';
      clientScopeController.text = itemToEdit.clientScope ?? '';

      setEditScopeOfWorkItemIndex(index);
      notifyListeners();
    }
  }

  void deleteScopeOfWorkItem(int index) {
    if (index >= 0 && index < _scopeOfWorkItems.length) {
      _scopeOfWorkItems.removeAt(index);
      notifyListeners();
    }
  }

  void calculateMaintenanceDates({
    required String installationDate,
    required int totalDuration,
    required int monthInterval,
    required BuildContext context,
  }) {
    _maintenanceDates = [];

    if (installationDate.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Installation date is required"),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    if (monthInterval <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Select Periodic Interval"),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    if (totalDuration <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Select Total Duration"),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    DateTime installDate;
    try {
      installDate = DateTime.parse(installationDate);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Invalid date format"),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    DateTime expDate = DateTime(
        installDate.year + totalDuration, installDate.month, installDate.day);

    final formattedExpiry = "${expDate.year.toString().padLeft(4, '0')}-"
        "${expDate.month.toString().padLeft(2, '0')}-"
        "${expDate.day.toString().padLeft(2, '0')}";
    toDateController.text = formattedExpiry.toDDMMYYYY();

    // int maintenanceId = 1;

    // Add installation date
    //_maintenanceDates.add(MaintenanceDate(
    //  // id: (maintenanceId++).toString(),
    //  date: "${installDate.year.toString().padLeft(4, '0')}-"
    //      "${installDate.month.toString().padLeft(2, '0')}-"
    //      "${installDate.day.toString().padLeft(2, '0')}",
    //));

    DateTime currentDate = installDate;

    while (true) {
      int newYear = currentDate.year;
      int newMonth = currentDate.month + monthInterval;

      // Handle year overflow
      newYear += (newMonth - 1) ~/ 12;
      newMonth = ((newMonth - 1) % 12) + 1;

      // Handle day overflow (e.g., Jan 31 + 1 month)
      int lastDayOfMonth = DateTime(newYear, newMonth + 1, 0).day;
      int newDay = math.min(currentDate.day, lastDayOfMonth);

      DateTime nextDate = DateTime(newYear, newMonth, newDay);

      // Stop if we've passed the expiration date (include expiry date as a service period)
      if (nextDate.isAfter(expDate)) break;

      _maintenanceDates.add(MaintenanceDate(
        // id: (maintenanceId++).toString(),
        date: "${nextDate.year.toString().padLeft(4, '0')}-"
            "${nextDate.month.toString().padLeft(2, '0')}-"
            "${nextDate.day.toString().padLeft(2, '0')}",
      ));

      currentDate = nextDate;
    }

    // Add expiration date if it's not already in the list
    if (_maintenanceDates.isEmpty ||
        !_datesEqual(_maintenanceDates.last.date, formattedExpiry)) {
      _maintenanceDates.add(MaintenanceDate(
        // id: maintenanceId.toString(),
        date: formattedExpiry,
      ));
    }

    updateNextServiceDateFromList();
    notifyListeners();
  }

  bool _datesEqual(String date1, String date2) {
    try {
      return DateTime.parse(date1) == DateTime.parse(date2);
    } catch (e) {
      return false;
    }
  }

  Future<void> getQuotationTypes(BuildContext context,
      {bool forceRefresh = false}) async {
    if (!forceRefresh && _quotationTypeData.isNotEmpty) return;
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.getQuotationTypes);

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final newData = data['data'] ?? [];
          _quotationTypeData = (newData as List<dynamic>)
              .map((item) => QuotationTypeModel.fromJson(item))
              .toList();
          notifyListeners();
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Server Error')),
          );
        }
      }
    } catch (e) {
      print('Exception occurred: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred')),
        );
      }
    }
  }

  Future<void> loadQuotationFromCustomFields(
    BuildContext context,
    String type,
    int quotationType,
    String customerId,
  ) async {
    try {
      _quotationListByMaster = [];
      // ---------------------------------------------
      // 1. Get custom field values (only quotation custom fields)
      // ---------------------------------------------
      final quotationCustomFieldsRaw =
          customFieldQuotationKey.currentState?.getFieldValuesAsJson() ?? [];

      final filteredCustomFields = quotationCustomFieldsRaw.where((field) {
        final fieldId = int.tryParse(
          field['custom_field_id']?.toString() ?? '',
        );

        if (fieldId == null) return false;

        return _customFieldQuotation.any(
          (element) =>
              element.customFieldId == fieldId &&
              element.isQuotationCustom == 1,
        );
      }).toList();

      log('========== LOAD QUOTATION REQUEST ==========');
      log('Customer ID: $customerId');
      log('Quotation Type: $quotationType');
      log('Custom Fields: ${filteredCustomFields.length}');

      // ---------------------------------------------
      // 2. Call live API
      // ---------------------------------------------
      final response = await HttpRequest.httpPostRequest(
        endPoint: HttpUrls.loadQuotationFromCustomFields,
        bodyData: {
          "custom_fields": filteredCustomFields,
          "type": type,
          "quotation_type_id": quotationType,
          "Customer_Id": customerId,
        },
      );

      if (response == null || response.statusCode != 200) {
        log('Load quotation API failed: ${response?.statusCode}');

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Unable to load quotation. Please try again.'),
            ),
          );
        }
        return;
      }

      // ---------------------------------------------
      // 3. Normalize API response
      // ---------------------------------------------
      dynamic data = response.data;

      log('Response type: ${data.runtimeType}');

      if (data is String) {
        data = jsonDecode(data);
      }

      // Convert any nested Map/List implementation to Map<String, dynamic>.
      dynamic normalizeJson(dynamic value) {
        if (value is Map) {
          return value.map(
            (key, val) => MapEntry(key.toString(), normalizeJson(val)),
          );
        } else if (value is List) {
          return value.map(normalizeJson).toList();
        }
        return value;
      }

      Map<String, dynamic> convertMap(dynamic value) {
        if (value is Map) {
          return Map<String, dynamic>.from(normalizeJson(value) as Map);
        }

        throw FormatException(
          'Expected JSON Map but received ${value.runtimeType}',
        );
      }

      // Unwrap nested API response.
      dynamic targetData = data;

      while (targetData is Map && targetData.containsKey('data')) {
        final nestedData = targetData['data'];

        if (nestedData == null) break;

        targetData = nestedData;
      }

      // ---------------------------------------------
      // 4. Convert response into quotation list
      // ---------------------------------------------
      List<dynamic> quotationJsonList;

      if (targetData is Map) {
        quotationJsonList = [targetData];
      } else if (targetData is List) {
        quotationJsonList = targetData;
      } else {
        throw FormatException(
          'Unexpected quotation response: ${targetData.runtimeType}',
        );
      }

      if (quotationJsonList.isEmpty) {
        log('No matching quotation returned by API.');
        return;
      }

      // ---------------------------------------------
      // 5. Parse quotation without losing valid data
      // ---------------------------------------------
      final List<ql.GetQuotationbyMasterIdmodel> parsedQuotations = [];

      for (int i = 0; i < quotationJsonList.length; i++) {
        final quotationJson = convertMap(quotationJsonList[i]);

        final details = quotationJson['quotation_details'];
        final billMaterials = quotationJson['bill_of_materials'];

        log('========== QUOTATION RESPONSE $i ==========');
        log('Master ID: ${quotationJson['Quotation_Master_Id']}');
        log(
          'Quotation Details Count: '
          '${details is List ? details.length : 'INVALID'}',
        );
        log(
          'Bill Of Materials Count: '
          '${billMaterials is List ? billMaterials.length : 'INVALID'}',
        );
        log(
          'Custom Fields Count: '
          '${quotationJson['quotation_custom_fields'] is List ? (quotationJson['quotation_custom_fields'] as List).length : 'INVALID'}',
        );

        // Check array types before model parsing.
        if (details != null && details is! List) {
          throw FormatException('quotation_details is not a List');
        }

        if (billMaterials != null && billMaterials is! List) {
          throw FormatException('bill_of_materials is not a List');
        }

        final quotation =
            ql.GetQuotationbyMasterIdmodel.fromJson(quotationJson);

        log('Parsed Items: ${quotation.quotationDetails.length}');
        log('Parsed BOM: ${quotation.billOfMaterials.length}');

        parsedQuotations.add(quotation);
      }

      if (parsedQuotations.isEmpty) {
        log('No quotation could be parsed.');
        return;
      }

      // ---------------------------------------------
      // 6. Update provider only after successful parse
      // ---------------------------------------------
      _quotationListByMaster = parsedQuotations;

      log('========== FINAL PARSED DATA ==========');
      log('Quotation Count: ${_quotationListByMaster.length}');
      log(
        'Items: ${_quotationListByMaster.first.quotationDetails.length}',
      );
      log(
        'BOM: ${_quotationListByMaster.first.billOfMaterials.length}',
      );
      log('=======================================');
    } catch (e, stackTrace) {
      // Keep previous valid data if this request fails.
      log('LOAD QUOTATION ERROR: $e');
      log('STACK TRACE: $stackTrace');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load quotation: $e'),
          ),
        );
      }
    } finally {
      notifyListeners();
    }
  }

  Future<Uint8List?> getAnnexurePdfBytes(
    String endpoint, {
    void Function(int received, int total)? onReceiveProgress,
  }) async {
    try {
      final response = await HttpRequest.httpGetRequest(
        endPoint: endpoint,
        returnBytes: true,
        onReceiveProgress: onReceiveProgress,
      );

      if (response.statusCode == 200 && response.data is List<int>) {
        return Uint8List.fromList(response.data);
      }
      return null;
    } catch (e) {
      print('Exception occurred: $e');
      return null;
    }
  }

  Future<Uint8List?> getStatusImageBytes(String customerId) async {
    try {
      final bytes = await getAnnexurePdfBytes(
          '${HttpUrls.generateStatusImage}$customerId');
      if (bytes == null || bytes.isEmpty) return null;
      if (bytes.length >= 4 &&
          bytes[0] == 0x25 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x44 &&
          bytes[3] == 0x46) {
        return bytes;
      }
      try {
        final pdf = pw.Document();
        final image = pw.MemoryImage(bytes);
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            build: (pw.Context context) {
              return pw.Center(
                child: pw.Image(image, fit: pw.BoxFit.contain),
              );
            },
          ),
        );
        return await pdf.save();
      } catch (e) {
        print('Exception converting image to PDF: $e');
        return bytes;
      }
    } catch (e) {
      print('Exception in getStatusImageBytes: $e');
      return null;
    }
  }

  Future<void> getAnnexurePdf(
      String endpoint, String annexureName, BuildContext context) async {
    try {
      final data = await getAnnexurePdfBytes(endpoint);
      if (data != null) {
        print("getAnnexurePdf $annexureName response received");

        if (kIsWeb) {
          final blob = html.Blob([data], 'application/pdf');
          final url = html.Url.createObjectUrlFromBlob(blob);
          final anchor = html.AnchorElement(href: url)
            ..setAttribute("download", "$annexureName.pdf")
            ..click();

          // Delay cleanup to ensure download starts
          await Future.delayed(const Duration(seconds: 2));
          html.Url.revokeObjectUrl(url);

          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Downloading $annexureName...')));
          }
        } else {
          if (context.mounted) {
            await Printing.layoutPdf(onLayout: (format) async => data);
          }
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Server Error')),
          );
        }
      }
    } catch (e) {
      print('Exception occurred: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred')),
        );
      }
    }
  }

  /// Downloads an uploaded document or image from [fileUrl], converts images
  /// into an A4 PDF document, and opens the print/preview dialog.
  Future<void> printUploadedDocument(
      String fileUrl, String title, BuildContext context) async {
    if (fileUrl.trim().isEmpty) return;

    try {
      Loader.showLoader(context);
      final response = await Dio().get<List<int>>(
        fileUrl,
        options: Options(responseType: ResponseType.bytes),
      );

      if (response.statusCode != 200 ||
          response.data == null ||
          response.data!.isEmpty) {
        if (context.mounted) Loader.stopLoader(context);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to load document for printing')),
          );
        }
        return;
      }

      final bytes = Uint8List.fromList(response.data!);
      final bool isPdf = bytes.length >= 4 &&
          bytes[0] == 0x25 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x44 &&
          bytes[3] == 0x46;

      Uint8List pdfBytes;
      if (isPdf) {
        pdfBytes = bytes;
      } else {
        final pdf = pw.Document();
        final image = pw.MemoryImage(bytes);
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(16),
            build: (pw.Context ctx) {
              return pw.Center(
                child: pw.Image(image, fit: pw.BoxFit.contain),
              );
            },
          ),
        );
        pdfBytes = await pdf.save();
      }

      if (context.mounted) Loader.stopLoader(context);

      final docTitle = title.trim().isNotEmpty ? title.trim() : 'Document';
      await Printing.layoutPdf(
        name: docTitle,
        onLayout: (PdfPageFormat format) async => pdfBytes,
      );
    } catch (e) {
      if (context.mounted) Loader.stopLoader(context);
      print('Exception in printUploadedDocument: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Unable to print this file. Try downloading instead.')),
        );
      }
    }
  }

  final Map<String, Uint8List> _quotationPdfCache = {};
  final Map<String, Future<Uint8List?>> _inFlightQuotationPdfs = {};
  String? lastQuotationPdfError;

  Future<Uint8List?> getQuotationMasterPdfBytes(String masterId,
      {bool forceRefresh = false}) async {
    lastQuotationPdfError = null;
    if (!forceRefresh && _quotationPdfCache.containsKey(masterId)) {
      return _quotationPdfCache[masterId];
    }
    if (!forceRefresh && _inFlightQuotationPdfs.containsKey(masterId)) {
      return _inFlightQuotationPdfs[masterId];
    }

    final future = () async {
      try {
        final response = await HttpRequest.httpGetRequest(
            endPoint:
                '${HttpUrls.getQuotationMasterPdf}?quotation_master_id=$masterId',
            returnBytes: true,
            receiveTimeout: const Duration(seconds: 90));

        if (response.statusCode == 200) {
          Uint8List? bytes;
          if (response.data is Uint8List) {
            bytes = response.data as Uint8List;
          } else if (response.data is List<int>) {
            bytes = Uint8List.fromList(response.data as List<int>);
          } else if (response.data is ByteBuffer) {
            bytes = (response.data as ByteBuffer).asUint8List();
          }

          if (bytes != null && bytes.isNotEmpty) {
            _quotationPdfCache[masterId] = bytes;
            return bytes;
          }
          lastQuotationPdfError =
              'Empty or invalid PDF response (${response.data.runtimeType})';
          debugPrint('[PDF] $lastQuotationPdfError');
        } else {
          lastQuotationPdfError =
              'HTTP ${response.statusCode}: ${response.statusMessage ?? 'Server error'}';
          debugPrint('[PDF] $lastQuotationPdfError');
        }
        return null;
      } catch (e) {
        lastQuotationPdfError = e.toString();
        print('Exception occurred: $e');
        return null;
      } finally {
        _inFlightQuotationPdfs.remove(masterId);
      }
    }();

    _inFlightQuotationPdfs[masterId] = future;
    return future;
  }

  Future<void> getQuotationMasterPdf(
      String masterId, String quotationNo, BuildContext context) async {
    try {
      final data = await getQuotationMasterPdfBytes(masterId);

      if (data != null) {
        if (kIsWeb) {
          final blob = html.Blob([data], 'application/pdf');
          final url = html.Url.createObjectUrlFromBlob(blob);
          html.AnchorElement(href: url)
            ..setAttribute("download", "Quotation_$quotationNo.pdf")
            ..click();

          // Revoke object URL in background so UI/loader finishes immediately
          Future.delayed(const Duration(seconds: 2), () {
            html.Url.revokeObjectUrl(url);
          });

          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Downloading PDF...')));
          }
        } else {
          if (context.mounted) {
            await Printing.layoutPdf(onLayout: (format) async => data);
          }
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Server Error')),
          );
        }
      }
    } catch (e) {
      print('Exception occurred: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred')),
        );
      }
    }
  }

  void setCustomerId(int customerIdValue) {
    customerId = customerIdValue.toString();
    notifyListeners();
  }

  void populateAllQuotationFields(
      ql.GetQuotationbyMasterIdmodel quotation, String customerIdValue) {
    log('Populating all quotation fields for quotationMasterId: ${quotation.quotationMasterId}');

    customerId = customerIdValue;

    // ---- BASIC DETAILS ----
    qproductnameController.text = quotation.productName;
    rejectionReasonController.text = quotation.rejectionReason;
    qEntryDateController.text = quotation.entryDate;
    selectedBranchId = quotation.branchId;
    advanceController.text = quotation.advancePercentage;
    deliveryController.text = quotation.onDeliveryPercentage;
    workCompletionController.text = quotation.workCompletionPercentage;
    qsubsidyAmountController.text =
        (double.tryParse(quotation.subsidyAmount) == 0)
            ? ''
            : quotation.subsidyAmount;
    _isSubsidyChecked = quotation.subsidyticked == 1;
    qDiscountController.text = (double.tryParse(quotation.discountAmount) == 0)
        ? ''
        : quotation.discountAmount;
    qwarrentyController.text = quotation.warranty;
    qtermsConditionsController.text = quotation.termsAndConditions;
    quotationDescriptionController.text = quotation.description;
    quotationDescription2Controller.text = quotation.description2;
    quotationDescription3Controller.text = quotation.description3;
    _billTotalAmount = double.tryParse(quotation.purchaseTotal) ?? 0.0;
    _newItemId = int.tryParse(quotation.itemId) ?? 0;
    profitController.text = quotation.profit;
    isPercentage = quotation.isProfitPercentage == "1";
    _multiItems = quotation.multiItems;
    _mutipleItemsTotalAmount = quotation.multipleItemsTotalAmount;

    // String nameOfItem = '';
    // if (quotation.quotationTypeId == 1 && quotation.quotationDetails.isNotEmpty) {
    //   nameOfItem = quotation.quotationDetails.first.itemName;
    // } else if (quotation.quotationTypeId == 2 && quotation.commercialItems.isNotEmpty) {
    //   nameOfItem = quotation.commercialItems.first.description ?? '';
    // }

    // if (nameOfItem.isNotEmpty) {
    //   _selectedItemName = nameOfItem;
    //   newItemNameController.text = nameOfItem;
    // }

    // if (_billTotalAmount > 0) {
    //   final totalAmt = double.tryParse(quotation.totalAmount) ?? 0.0;
    //   double targetProfitPercent = ((totalAmt - _billTotalAmount) / _billTotalAmount) * 100;
    //   ProfitModel? bestMatch;
    //   double minDiff = 999999.0;
    //   for (var profit in _profitList) {
    //     final match = RegExp(r'[\d.]+').firstMatch(profit.name);
    //     if (match != null) {
    //       double pVal = double.tryParse(match.group(0)!) ?? 0.0;
    //       double diff = (pVal - targetProfitPercent).abs();
    //       if (diff < minDiff && diff < 0.5) { // within 0.5% tolerance
    //         minDiff = diff;
    //         bestMatch = profit;
    //       }
    //     }
    //   }
    //   if (bestMatch != null) {
    //     _selectedProfitId = bestMatch.id;
    //     _selectedProfitName = bestMatch.name;
    //   }
    // }

    // ---- STATUS ----
    selectedQuotationStatus = quotation.quotationStatusId;
    selectedQuotationStatusName = quotation.quotationStatusName;

    // ---- FEES ----
    registrationFeeController.text = quotation.ksebRegistrationFee.toString();
    feasibilityFeeController.text = quotation.ksebFeasibilityFee.toString();
    systemPriceController.text = quotation.ksebSystemPrice.toString();
    additionalStructureController.text =
        quotation.additionalStructure.toString();
    feasibilityFeeThreeController.text =
        quotation.ksebFeasibilityFeeThreePhase.toString();
    registrationFeeThreeController.text =
        quotation.ksebRegistrationFeeThreePhase.toString();

    // ---- TOTALS ----
    subtotalController.text = quotation.totalAmount.toString();
    totalController.text = quotation.netTotal.toString();

    // ---- ITEMS ----
    updateItemsFromQuotationDetailsNew(
      quotation.quotationDetails,
      quotation.billOfMaterials,
      quotation.productionChart,
      quotation.structureMaterials,
      newBillOfMaterials: quotation.newBillOfMaterials,
    );

    // ---- GST ----
    final taxable = double.tryParse(quotation.taxableAmount) ?? 0;
    final gst = double.tryParse(quotation.gstAmount) ?? 0;
    final gstPer = double.tryParse(quotation.gstPer) ?? 0;

    gstTaxableAmountController.text = taxable.toStringAsFixed(2);
    cgstTaxableAmountController.text = (taxable / 2).toStringAsFixed(2);
    sgstTaxableAmountController.text = (taxable / 2).toStringAsFixed(2);

    totalGstAmountController.text = gst.toStringAsFixed(2);
    totalCgstAmountController.text = (gst / 2).toStringAsFixed(2);
    totalSgstAmountController.text = (gst / 2).toStringAsFixed(2);

    totalGstPerController.text = gstPer.toStringAsFixed(2);
    totalCgstPerController.text = (gstPer / 2).toStringAsFixed(2);
    totalSgstPerController.text = (gstPer / 2).toStringAsFixed(2);

    // ---- QUOTATION TYPE ----
    quotationTypeController.text = quotation.quotationTypeName;
    _selectedQuotationType = quotation.quotationTypeId;
    _selectedQuotationTypeCustomField = 0;

    // ---- CABLE DETAILS ----
    cableStructureController.text = quotation.cableStructure;
    cableTypeController.text = quotation.cableType;
    cableShortCircuitTempController.text = quotation.cableShortCircuitTemp;
    cableStandardController.text = quotation.cableStandard;
    cableConductorClassController.text = quotation.cableConductorClass;
    cableMaterialController.text = quotation.cableMaterial;
    cableProtectionController.text = quotation.cableProtection;
    cableWarrantyController.text = quotation.cableWarranty;
    cableTensileStrengthController.text = quotation.cableTensileStrength;

    // ---- OTHER DETAILS ----
    plantCapacityController.text = quotation.plantCapacity;
    moduleTechnologiesController.text = quotation.moduleTechnologies;
    mountingStructureTechnologiesController.text =
        quotation.mountingStructureTechnologies;
    projectSchemeController.text = quotation.projectScheme;
    powerEvacuationController.text = quotation.powerEvacuation;
    areaApproximateController.text = quotation.areaApproximate;
    solarPlantOutputConnectionController.text =
        quotation.solarPlantOutputConnection;
    schemeController.text = quotation.scheme;
    qvalidityController.text = quotation.validity;
    qtendorNumberController.text = quotation.tendorNumber;
    paymentTermsController.text = quotation.paymentTermsName;
    incoTermsController.text = quotation.incoTerms;
    shippingChargesController.text =
        (double.tryParse(quotation.shippingCharges) == 0)
            ? ''
            : quotation.shippingCharges;
    roundoffController.text =
        (double.tryParse(quotation.roundoff) == 0) ? '' : quotation.roundoff;
    totalAdCESSController.text = quotation.otherTax;
    totalCgstAmountController.text = quotation.totalCgstAmount;
    totalSgstAmountController.text = quotation.totalSgstAmount;

    commercialItems = quotation.commercialItems;
    scopeOfWorkItems = quotation.scopeOfWorkItems;

    // ---- CUSTOM FIELDS ----
    if (quotation.quotationCustomFields.isNotEmpty) {
      _savedMasterCustomFields = quotation.quotationCustomFields;
      populateCustomFieldsFromMaster(quotation.quotationCustomFields);
    }

    notifyListeners();
  }

  void populateCustomFieldsFromMaster(
      List<Map<String, dynamic>> masterCustomFields) {
    log('Populating custom fields from master: ${masterCustomFields.length} items');

    _selectedCommercialFields.clear();
    virtualToRealCommercialFieldId.clear();
    int virtualIdCounter = -1000;

    for (var masterField in masterCustomFields) {
      final fieldId = int.tryParse(masterField['custom_field_id']?.toString() ??
          masterField['Custom_Field_Id']?.toString() ??
          masterField['field_id']?.toString() ??
          '');
      final value = masterField['value']?.toString() ??
          masterField['datavalue']?.toString() ??
          masterField['DataValue']?.toString() ??
          masterField['Value']?.toString();

      if (fieldId != null) {
        // Update the model list so it's consistent
        for (var i = 0; i < _customFieldQuotation.length; i++) {
          if (_customFieldQuotation[i].customFieldId == fieldId) {
            _customFieldQuotation[i].datavalue = value;
          }
        }

        for (var i = 0; i < _additionalCustomFieldsQuotation.length; i++) {
          if (_additionalCustomFieldsQuotation[i].customFieldId == fieldId) {
            _additionalCustomFieldsQuotation[i].datavalue = value;
          }
        }

        for (var i = 0; i < _commercialCustomFields.length; i++) {
          if (_commercialCustomFields[i].customFieldId == fieldId) {
            // Clone to support duplicates
            final clonedField = CustomFieldByStatusId.fromJson(
                _commercialCustomFields[i].toJson());
            clonedField.datavalue = value ?? '';
            clonedField.isChecked = 1;

            // Assign virtual ID
            final vId = virtualIdCounter--;
            virtualToRealCommercialFieldId[vId] = fieldId;
            clonedField.customFieldId = vId;

            _selectedCommercialFields.add(clonedField);
          }
        }
        // Update the widget state via its global key if it exists
        customFieldQuotationKey.currentState?.updateFieldValue(fieldId, value);
      }
    }
    notifyListeners();
  }

  List<ProfitModel> _profitList = [];
  List<ProfitModel> get profitList => _profitList;

  int? _selectedProfitId;
  int? get selectedProfitId => _selectedProfitId;

  String? _selectedProfitName;
  String? get selectedProfitName => _selectedProfitName;

  void setSelectedProfitId(int? id, {String? name}) {
    _selectedProfitId = id;
    if (name != null) _selectedProfitName = name;
    final settingsProvider = SettingsProvider();
    if (settingsProvider.quotationItem == 1) {
      recalculateCompanyQuotationItem();
    }
    notifyListeners();
  }

  bool _isProfitLoading = false;
  bool get isProfitLoading => _isProfitLoading;

  Future<void> getProfitList(BuildContext context) async {
    try {
      _isProfitLoading = true;
      notifyListeners();

      final response =
          await HttpRequest.httpGetRequest(endPoint: HttpUrls.getProfit);
      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null) {
          List<dynamic> items = [];
          if (data is List) {
            items = data;
          } else if (data is Map) {
            if (data['data'] != null && data['data'] is List) {
              items = data['data'];
            } else {
              // Try to find any list in the response map
              for (var v in data.values) {
                if (v is List) {
                  items = v;
                  break;
                }
              }
            }
          }

          if (items.isEmpty) {
            _profitList = [ProfitModel(id: -1, name: "Empty List from API")];
          } else {
            List<ProfitModel> temp = [];
            for (int i = 0; i < items.length; i++) {
              var item = items[i];
              if (item is Map<String, dynamic> || item is Map) {
                var map = item is Map<String, dynamic>
                    ? item
                    : Map<String, dynamic>.from(item);
                var model = ProfitModel.fromJson(map);
                if (model.id == 0) {
                  temp.add(ProfitModel(
                      id: i + 1,
                      name: model.name.isEmpty ? 'Item ${i + 1}' : model.name));
                } else {
                  temp.add(model);
                }
              } else {
                temp.add(ProfitModel(id: i + 1, name: item.toString()));
              }
            }
            _profitList = temp;
          }
        } else {
          _profitList = [ProfitModel(id: -1, name: "API returned null data")];
        }
      } else {
        _profitList = [
          ProfitModel(id: -1, name: "API Error ${response.statusCode}")
        ];
      }
    } catch (e) {
      print('Exception in getProfitList: $e');
      _profitList = [ProfitModel(id: -1, name: "API Exception")];
    } finally {
      _isProfitLoading = false;
      notifyListeners();
    }
  }

  Future<void> verifyDocument(int documentId, BuildContext context) async {
    try {
      final response = await HttpRequest.httpPostRequest(
        endPoint: HttpUrls.verifyDocument,
        bodyData: {"images_id": documentId, "is_verified": 1},
      );

      if (response?.statusCode == 200) {
        log('Structure materials saved successfully');
        getDocument(customerId, context, forceRefresh: true);
        notifyListeners();
      } else {
        log('Failed to save structure materials');
      }
    } catch (e) {
      log('Error saving structure materials: $e');
    }
  }

  Future<bool> updateQuotationApprovalStatus(String masterId, int approvedValue,
      BuildContext context, String customerId) async {
    try {
      Loader.showLoader(context);
      final bodyData = {
        "Quotation_Master_Id": int.tryParse(masterId) ?? masterId,
      };

      final response = await HttpRequest.httpPostRequest(
        endPoint: HttpUrls.updateQuotationApproval,
        bodyData: bodyData,
      );

      if (!context.mounted) return false;
      Loader.stopLoader(context);

      if (response?.statusCode == 200 || response?.statusCode == 201) {
        await getQuatationList(customerId, context, forceRefresh: true);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error updating approval status: $e');
      if (context.mounted) Loader.stopLoader(context);
      return false;
    }
  }

  Future<bool> updateQuotationRejectionStatus(String masterId,
      String rejectionReason, BuildContext context, String customerId) async {
    try {
      Loader.showLoader(context);
      final bodyData = {
        "Quotation_Master_Id": int.tryParse(masterId) ?? masterId,
        "Rejection_Reason": rejectionReason,
      };

      final response = await HttpRequest.httpPostRequest(
        endPoint: HttpUrls.updateQuotationRejection,
        bodyData: bodyData,
      );

      if (!context.mounted) return false;
      Loader.stopLoader(context);

      if (response?.statusCode == 200 || response?.statusCode == 201) {
        await getQuatationList(customerId, context, forceRefresh: true);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error updating rejection status: $e');
      if (context.mounted) Loader.stopLoader(context);
      return false;
    }
  }

  Future<bool> updateReceiptApprovalStatus(
      String receiptId, BuildContext context, String customerId) async {
    try {
      Loader.showLoader(context);
      final preferences = await SharedPreferences.getInstance();
      final String userId = preferences.getString('userId') ?? "";
      final String userName = preferences.getString('userName') ?? "";

      final bodyData = {
        "Receipt_Id": int.tryParse(receiptId) ?? receiptId,
        "Admin_Approval": 1,
        "Approved_By": int.tryParse(userId) ?? userId,
        "Approved_By_Name": userName,
      };

      final response = await HttpRequest.httpPostRequest(
        endPoint: HttpUrls.updateReceiptApproval,
        bodyData: bodyData,
        menuId: 216,
      );

      if (!context.mounted) return false;
      Loader.stopLoader(context);

      if (response?.statusCode == 200 || response?.statusCode == 201) {
        await getRecieptListApi(customerId, context, forceRefresh: true);
        return true;
      } else {
        final errorMsg = response?.data is Map &&
                response?.data['message'] != null
            ? response?.data['message'].toString()
            : 'Failed to update approval status (Status: ${response?.statusCode})';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(errorMsg ?? 'Failed to update approval status'),
              backgroundColor: Colors.red),
        );
      }
      return false;
    } catch (e) {
      debugPrint('Error updating receipt approval status: $e');
      if (context.mounted) {
        Loader.stopLoader(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error updating approval status: $e'),
              backgroundColor: Colors.red),
        );
      }
      return false;
    }
  }

  Future<bool> updateReceiptRejectionStatus(String receiptId,
      String rejectionReason, BuildContext context, String customerId) async {
    try {
      Loader.showLoader(context);
      final preferences = await SharedPreferences.getInstance();
      final String userId = preferences.getString('userId') ?? "";
      final String userName = preferences.getString('userName') ?? "";

      final bodyData = {
        "Receipt_Id": int.tryParse(receiptId) ?? receiptId,
        "Admin_Approval": 2,
        "Is_Rejected": 1,
        "Rejected_By": int.tryParse(userId) ?? userId,
        "Rejected_By_Name": userName,
        "Rejection_Reason": rejectionReason,
      };

      final response = await HttpRequest.httpPostRequest(
        endPoint: HttpUrls.updateReceiptRejection,
        bodyData: bodyData,
        menuId: 217,
      );

      if (!context.mounted) return false;
      Loader.stopLoader(context);

      if (response?.statusCode == 200 || response?.statusCode == 201) {
        await getRecieptListApi(customerId, context, forceRefresh: true);
        return true;
      } else {
        final errorMsg = response?.data is Map &&
                response?.data['message'] != null
            ? response?.data['message'].toString()
            : 'Failed to update rejection status (Status: ${response?.statusCode})';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(errorMsg ?? 'Failed to update rejection status'),
              backgroundColor: Colors.red),
        );
      }
      return false;
    } catch (e) {
      debugPrint('Error updating receipt rejection status: $e');
      if (context.mounted) {
        Loader.stopLoader(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error updating rejection status: $e'),
              backgroundColor: Colors.red),
        );
      }
      return false;
    }
  }

  Future<bool> checkQuotationConvert(
      String masterId, BuildContext context, String customerId) async {
    try {
      Loader.showLoader(context);
      final bodyData = {
        "Quotation_Master_Id": int.tryParse(masterId) ?? masterId,
      };

      final response = await HttpRequest.httpPostRequest(
        endPoint: HttpUrls.checkQuotationConvert,
        bodyData: bodyData,
      );

      if (!context.mounted) return false;
      Loader.stopLoader(context);

      final data = response?.data;
      String message = '';
      if (data is Map) {
        message = data['message']?.toString() ??
            data['Message']?.toString() ??
            data['msg']?.toString() ??
            data['Msg']?.toString() ??
            '';
      } else if (data is List && data.isNotEmpty && data[0] is Map) {
        message = data[0]['message']?.toString() ??
            data[0]['Message']?.toString() ??
            data[0]['msg']?.toString() ??
            data[0]['Msg']?.toString() ??
            '';
      }

      bool isSuccess = false;
      if (data is Map) {
        final rawSuccess = data['success'] ??
            data['Success'] ??
            data['status'] ??
            data['Status'];
        isSuccess = rawSuccess == 1 ||
            rawSuccess == '1' ||
            rawSuccess == true ||
            rawSuccess == 'true';
      } else if (data is List && data.isNotEmpty && data[0] is Map) {
        final rawSuccess = data[0]['success'] ??
            data[0]['Success'] ??
            data[0]['status'] ??
            data[0]['Status'];
        isSuccess = rawSuccess == 1 ||
            rawSuccess == '1' ||
            rawSuccess == true ||
            rawSuccess == 'true';
      } else if (response?.statusCode == 200 || response?.statusCode == 201) {
        isSuccess = true;
      }

      if (isSuccess) {
        if (message.isEmpty) {
          message = 'Quotation converted successfully';
        }
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: Colors.green,
            ),
          );
        }
        await getQuatationList(customerId, context, forceRefresh: true);
        return true;
      } else {
        if (message.isEmpty) {
          message = 'Failed to convert quotation';
        }
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: Colors.red,
            ),
          );
        }
        return false;
      }
    } catch (e) {
      debugPrint('Error converting quotation: $e');
      if (context.mounted) {
        Loader.stopLoader(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return false;
    }
  }

  // ---------- Document Categories ----------
  List<DocumentCategoryModel> _documentCategories = [];
  List<DocumentCategoryModel> get documentCategories => _documentCategories;

  bool _isDocumentCategoriesLoading = false;
  bool get isDocumentCategoriesLoading => _isDocumentCategoriesLoading;

  String? _documentCategoriesError;
  String? get documentCategoriesError => _documentCategoriesError;

  Future<void> getItemDocumentCategories(String customerId) async {
    try {
      _isDocumentCategoriesLoading = true;
      _documentCategoriesError = null;
      notifyListeners();

      final response = await HttpRequest.httpGetRequest(
        endPoint:
            '${HttpUrls.getItemDocumentCategories}?Customer_Id=$customerId',
      );

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null && data['success'] == true) {
          final List list = data['data'] ?? [];
          _documentCategories = list
              .map((e) =>
                  DocumentCategoryModel.fromJson(e as Map<String, dynamic>))
              .toList();
        } else {
          _documentCategories = [];
          _documentCategoriesError = 'No categories found';
        }
      } else {
        _documentCategories = [];
        _documentCategoriesError = 'Failed to load categories';
      }
    } catch (e) {
      print('Exception in getItemDocumentCategories: $e');
      _documentCategories = [];
      _documentCategoriesError = 'Error: $e';
    } finally {
      _isDocumentCategoriesLoading = false;
      notifyListeners();
    }
  }

  Future<void> downloadCategoryDocuments({
    required String customerId,
    required int categoryId,
    required String categoryName,
  }) async {
    try {
      final response = await HttpRequest.httpGetRequest(
        endPoint:
            '${HttpUrls.getItemDocumentsByCategory}?Customer_Id=$customerId&Document_Category_Id=$categoryId',
      );

      if (response.statusCode != 200 ||
          response.data == null ||
          response.data['success'] != true) {
        throw Exception('Failed to fetch documents');
      }

      final List documents = response.data['data'] ?? [];

      if (documents.isEmpty) {
        throw Exception('No documents found');
      }

      final archive = Archive();
      final dio = Dio();
      Fluttertoast.showToast(msg: 'Downloading ...');

      for (int i = 0; i < documents.length; i++) {
        final String fileUrl = documents[i]['File_Path'] ?? '';

        if (fileUrl.isEmpty) continue;

        try {
          final fileResponse = await dio.get<List<int>>(
            fileUrl,
            options: Options(responseType: ResponseType.bytes),
          );

          final bytes = Uint8List.fromList(fileResponse.data!);

          String fileName = fileUrl.split('/').last;

          archive.addFile(
            ArchiveFile(
              fileName,
              bytes.length,
              bytes,
            ),
          );
        } catch (e) {
          debugPrint('Failed downloading file: $fileUrl');
        }
      }

      final zipBytes = ZipEncoder().encode(archive);

      if (zipBytes == null) {
        Fluttertoast.showToast(msg: 'Failed creating zip');
        throw Exception('Failed creating zip');
      }

      final Uint8List zipData = Uint8List.fromList(zipBytes);
      final customerName = leadDetails?[0].customerName ?? '';

      if (kIsWeb) {
        _downloadZipWeb(
          zipData,
          '$customerName-$categoryName.zip',
        );
      } else {
        await _downloadZipMobile(
          zipData,
          '$customerName-$categoryName.zip',
        );
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Failed downloading file');
      rethrow;
    }
  }

  void _downloadZipWeb(
    Uint8List bytes,
    String fileName,
  ) {
    final blob = html.Blob([bytes]);

    final url = html.Url.createObjectUrlFromBlob(blob);

    final anchor = html.AnchorElement(href: url)
      ..download = fileName
      ..click();

    html.Url.revokeObjectUrl(url);
  }

  Future<void> _downloadZipMobile(
    Uint8List bytes,
    String fileName,
  ) async {
    final dir = await getApplicationDocumentsDirectory();

    final file = File(
      '${dir.path}/$fileName',
    );

    await file.writeAsBytes(bytes);
  }

  /// Auto-set Product Name when quotationProductName == 1
  /// Format: "{Plant Capacity} - {Customer Name} - Quotation for ongrid solar plant"
  void updateAutoProductName() {
    final settingsProvider = SettingsProvider();
    if (settingsProvider.quotationProductName != 1) return;

    String plantCapacity = '';

    // Check main custom fields
    for (var field in _customFieldQuotation) {
      if (field.customFieldId == 154) {
        plantCapacity = field.datavalue?.toString().trim() ?? '';
        break;
      }
    }

    // Check additional custom fields if not found
    if (plantCapacity.isEmpty) {
      for (var field in _additionalCustomFieldsQuotation) {
        if (field.customFieldId == 154) {
          plantCapacity = field.datavalue?.toString().trim() ?? '';
          break;
        }
      }
    }

    String customerName = '';
    if (_leadDetails.isNotEmpty) {
      customerName = _leadDetails.first.customerName?.toString().trim() ?? '';
    }

    final parts = <String>[];
    if (plantCapacity.isNotEmpty) parts.add(plantCapacity);
    if (customerName.isNotEmpty) parts.add(customerName);
    parts.add('Quotation for Ongrid solar plant');

    qproductnameController.text = parts.join(' - ');
    notifyListeners();
  }
}

class ProfitModel {
  final int id;
  final String name;

  ProfitModel({required this.id, required this.name});

  factory ProfitModel.fromJson(Map<String, dynamic> json) {
    return ProfitModel(
      id: int.tryParse(json['id']?.toString() ??
              json['Id']?.toString() ??
              json['profitId']?.toString() ??
              json['ProfitId']?.toString() ??
              json['profit_id']?.toString() ??
              json['Profit_Id']?.toString() ??
              '0') ??
          0,
      name: json['name']?.toString() ??
          json['Name']?.toString() ??
          json['profitName']?.toString() ??
          json['ProfitName']?.toString() ??
          json['profit_name']?.toString() ??
          json['Profit_Name']?.toString() ??
          '',
    );
  }
}
