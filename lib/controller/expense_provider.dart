import 'dart:developer';
import 'package:vidyanexis/core/bloc/base_cubit.dart';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:mime/mime.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/controller/models/Sales_model.dart';
import 'package:vidyanexis/controller/models/customer_details_model.dart';
import 'package:vidyanexis/controller/models/expense_management_model.dart';
import 'package:vidyanexis/controller/models/expense_type_model.dart';
import 'package:vidyanexis/controller/models/item_document_model.dart';
import 'package:vidyanexis/controller/models/item_field_model.dart';
import 'package:vidyanexis/controller/models/item_list_model.dart';
import 'package:vidyanexis/controller/models/item_lists_model.dart';
import 'package:vidyanexis/controller/models/item_settings_model.dart';
import 'package:vidyanexis/controller/models/item_type_model.dart';
import 'package:vidyanexis/controller/models/purchase_item_model.dart';
import 'package:vidyanexis/controller/models/purchase_model.dart';
import 'package:vidyanexis/controller/models/sales_item_model.dart';
import 'package:vidyanexis/controller/models/stock_list_model.dart';
import 'package:vidyanexis/controller/models/stock_model.dart';
import 'package:vidyanexis/http/cloudflare_upload.dart';
import 'package:vidyanexis/http/http_urls.dart';
import 'package:vidyanexis/http/loader.dart';
import 'package:vidyanexis/http/http_requests.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_dropdown_widget.dart';
import 'package:vidyanexis/utils/extensions.dart';

class ExpenseProvider extends BaseControllerCubit {
  List<ItemField> _itemFields = [];
  List<ItemField> get itemFields => _itemFields;

  Future<void> getItemFieldsApi() async {
    try {
      final response =
          await HttpRequest.httpGetRequest(endPoint: HttpUrls.getItemFields);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null && data is List) {
          _itemFields = data.map((e) => ItemField.fromJson(e)).toList();
        } else if (data is Map<String, dynamic> && data['data'] is List) {
          _itemFields = (data['data'] as List)
              .map((e) => ItemField.fromJson(e))
              .toList();
        } else {
          _itemFields = [];
        }
      } else {
        _itemFields = [];
      }
      notifyListeners();
    } catch (e) {
      print('Exception occurred in getItemFieldsApi: $e');
      _itemFields = [];
      notifyListeners();
    }
  }

  String getItemFieldName(int fieldId, String defaultName) {
    if (_itemFields.isEmpty) return defaultName;
    try {
      final field = _itemFields.firstWhere(
        (element) => element.itemFieldsId == fieldId,
      );
      return (field.itemFieldsName != null &&
              field.itemFieldsName!.trim().isNotEmpty)
          ? field.itemFieldsName!
          : defaultName;
    } catch (e) {
      return defaultName;
    }
  }

  bool isItemFieldVisible(int fieldId) {
    if (_itemFields.isEmpty) return false;
    try {
      final field = _itemFields.firstWhere(
        (element) => element.itemFieldsId == fieldId,
      );
      return field.isVisibility == 1;
    } catch (e) {
      return false;
    }
  }

  bool isItemFieldCaptionLoad(int fieldId) {
    if (_itemFields.isEmpty) return false;
    try {
      final field = _itemFields.firstWhere(
        (element) => element.itemFieldsId == fieldId,
      );
      return field.captionLoad == 1 || field.captionLoad == 2;
    } catch (e) {
      return false;
    }
  }

  String _selectedMenu = 'Item';
  String get selectedMenu => _selectedMenu;

  //expense management
  final TextEditingController expenseTypeController = TextEditingController();
  final TextEditingController taskController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController itemUnitPriceController = TextEditingController();
  final TextEditingController itemHSNController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController searchExpenseController = TextEditingController();
  final TextEditingController userController = TextEditingController();
  final TextEditingController projectController = TextEditingController();
  final TextEditingController leadController = TextEditingController();
  final TextEditingController commentController = TextEditingController();
  final TextEditingController expenseHeadController = TextEditingController();
  final TextEditingController amountWithoutTaxController =
      TextEditingController();
  final TextEditingController projectTypeController = TextEditingController();
  final TextEditingController taxPercentageController = TextEditingController();

  final List<Uint8List> _images = []; // List to store images
  final List<Uint8List> _pdfs = [];
  List<Uint8List> get images => _images;
  List<Uint8List> get pdfs => _pdfs;
  List<Map<String, String>> uploadedFilePaths = [];
  ScrollController scrollController = ScrollController();
  final TextEditingController suDateController = TextEditingController();
  final TextEditingController suStockIdController = TextEditingController();
  final TextEditingController suDescriptionController = TextEditingController();
  final TextEditingController suQuantityController = TextEditingController();
  final TextEditingController suUnitPriceController = TextEditingController();
  final TextEditingController suItemNameController = TextEditingController();
  final TextEditingController suAmountController = TextEditingController();
  int? _selectedItemStockUseId;
  int? get selectedItemStockUseId => _selectedItemStockUseId;
  List<StockUseModel> _stockUseList = [];
  List<StockUseModel> get stockUseList => _stockUseList;
  List<StockUseItems> _stockUseItems = [];
  List<StockUseItems> get stockUseItems => _stockUseItems;
  List<ExpenseModel> _expenseModelList = [];
  List<ExpenseModel> get expenseModelList => _expenseModelList;
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  bool _isFetchingReport = false;
  bool _isSearchingExpense = false;
  int? _selectedUser;
  int? get selectedUser => _selectedUser;
  //item add
  final TextEditingController searchitemNameController =
      TextEditingController();
  final TextEditingController itemNameController = TextEditingController();
  final TextEditingController itemDescriptionController =
      TextEditingController();
  final TextEditingController itemCategoryController = TextEditingController();
  final TextEditingController itemUnitController = TextEditingController();
  int _selectedItemCategory = 0;
  int get selectedItemCategory => _selectedItemCategory;
  int _selectedItemUnit = 0;
  int get selectedItemUnit => _selectedItemUnit;
  int _selectedItemMaterialUnit = 0;
  int get selectedItemMaterialUnit => _selectedItemMaterialUnit;
  final TextEditingController cgstController = TextEditingController();
  final TextEditingController sgstController = TextEditingController();
  final TextEditingController igstController = TextEditingController();
  final TextEditingController gstController = TextEditingController();
  final TextEditingController itemMaterialController = TextEditingController();
  final TextEditingController itemQuantityController = TextEditingController();
  final TextEditingController itemMaterialOrderByController =
      TextEditingController();
  final TextEditingController itemPriceController = TextEditingController();
  final TextEditingController itemMaterialSpecificationController =
      TextEditingController();
  final TextEditingController itemMaterialManufactureController =
      TextEditingController();
  final TextEditingController itemMaterialUnitController =
      TextEditingController();
  // Item attribute controllers
  final TextEditingController itemVolumeController = TextEditingController();
  final TextEditingController itemKindsController = TextEditingController();
  final TextEditingController itemModelController = TextEditingController();
  final TextEditingController itemTotalController = TextEditingController();
  // Price range text fields
  final TextEditingController priceRangeFromController =
      TextEditingController();
  final TextEditingController priceRangeToController = TextEditingController();
  // Material price range
  final TextEditingController materialPriceFromController =
      TextEditingController();
  final TextEditingController materialPriceToController =
      TextEditingController();
  List<ItemSettings> _items = [];
  List<ItemSettings> get items => _items;
  List<ItemSettings> _RealItems = [];
  List<ItemSettings> get RealItems => _RealItems;

  String? fetchedPriceRangeFrom;
  String? fetchedPriceRangeTo;

  int? _editIndex;
  int? get editIndex => _editIndex;
  List<ItemListModel> _itemList = [];
  List<ItemListModel> get itemList => _itemList;

  List<ItemListModel> _itemDropdownList = [];
  List<ItemListModel> get itemDropdownList => _itemDropdownList;

  List<ItemTypeModel> _itemTypeDropdownList = [];
  List<ItemTypeModel> get itemTypeDropdownList => _itemTypeDropdownList;
  TextEditingController itemTypeController = TextEditingController();
  int _selectedItemTypeId = 0;
  int get selectedItemTypeId => _selectedItemTypeId;
  set selectedItemTypeId(int id) {
    _selectedItemTypeId = id;
    notifyListeners();
  }

  final TextEditingController isActiveController = TextEditingController();
  int _selectedIsActive = 0;
  int get selectedIsActive => _selectedIsActive;
  set selectedIsActive(int id) {
    _selectedIsActive = id;
    notifyListeners();
  }

  final List<DropdownItem<int>> activeStatusList = [
    DropdownItem<int>(id: 1, name: 'Active'),
    DropdownItem<int>(id: 2, name: 'Inactive'),
  ];

  //stock
  List<StockEntry> _stockList = [];
  List<StockEntry> get stockList => _stockList;
  int? _selectedCustomerId;
  int? get selectedCustomerId => _selectedCustomerId;
  int? _selectedProjectTypeId;
  int? get selectedProjectTypeId => _selectedProjectTypeId;

  int? _expenseId;
  int? get expenseId => _expenseId;
  int? _selectedExpenseTypeId;
  int? get selectedExpenseTypeId => _selectedExpenseTypeId;

  int? _selectedItemStockId;
  int? get selectedItemId => _selectedItemStockId;
  String _totalStockAmount = "";
  String get totalStockAmount => _totalStockAmount;
  int? selectedUnitId;
  int? selectedCategoryId;
  int _isChecked = 0;
  int get isChecked => _isChecked;
  int? _editStockIndex;
  String _search = '';
  String _fromDateS = '';
  String _supplier = '';
  final String _enquiryForS = '';

  String get search => _search;
  String get fromDateS => _fromDateS;
  String get toDateS => _toDateS;
  String get status => _supplier;
  String get enquiryForS => _enquiryForS;
  String _toDateS = '';
  final TextEditingController customerNameStockController =
      TextEditingController();
  final TextEditingController itemNameStockController = TextEditingController();
  final TextEditingController itemUnitStockController = TextEditingController();
  final TextEditingController itemCategoryStockController =
      TextEditingController();
  final TextEditingController itemRateStockController = TextEditingController();
  final TextEditingController itemGstStockontroller = TextEditingController();
  final TextEditingController itemQuantityStockController =
      TextEditingController(text: '1');
  final TextEditingController categoryPurchaseController =
      TextEditingController();

  final TextEditingController addressPurchaseController =
      TextEditingController();
  final TextEditingController invoiceNoPurchaseController =
      TextEditingController();
  final TextEditingController invoiceDatePurchaseController =
      TextEditingController();

  final TextEditingController itemNamePurchaseController =
      TextEditingController();
  final TextEditingController unitPurchaseController = TextEditingController();
  final TextEditingController hsnPurchaseController = TextEditingController();
  final TextEditingController quantityPurchaseController =
      TextEditingController();
  final TextEditingController pricePurchaseController = TextEditingController();
  final TextEditingController amountPurchaseController =
      TextEditingController();
  final TextEditingController discountPurchaseController =
      TextEditingController();
  final TextEditingController discountAmountPurchaseController =
      TextEditingController();
  final TextEditingController netValuePurchaseController =
      TextEditingController();
  final TextEditingController descriptionPurchaseController =
      TextEditingController();
  final TextEditingController cgstPurchaseController = TextEditingController();
  final TextEditingController sgstPurchaseController = TextEditingController();
  final TextEditingController gstPurchaseController = TextEditingController();
  final TextEditingController igstPurchaseController = TextEditingController();
  final TextEditingController cgstPerPurchaseController =
      TextEditingController();
  final TextEditingController sgstPerPurchaseController =
      TextEditingController();
  final TextEditingController gstPerPurchaseController =
      TextEditingController();
  final TextEditingController igstPerPurchaseController =
      TextEditingController();
  final TextEditingController totalAmountPurchaseController =
      TextEditingController();
  final TextEditingController itemDescriptionPurchaseController =
      TextEditingController();
  final TextEditingController itemModelPurchaseController =
      TextEditingController();
  final TextEditingController itemBrandPurchaseController =
      TextEditingController();
  final TextEditingController unitDiscountPurchaseController =
      TextEditingController();
  List<ItemListModel> _itemListPurchase = [];
  List<ItemListModel> get itemListPurchase => _itemListPurchase;
  List<ItemListModel> _itemListSales = [];
  List<ItemListModel> get itemListSales => _itemListSales;
  List<ItemListStock> _itemListStock = [];
  List<ItemListStock> get itemListStock => _itemListStock;
//purchase
  List<PurchaseModel> _purchaseList = [];
  List<PurchaseModel> get purchaseList => _purchaseList;
  List<PurchaseItemModel> purchaseItems = [];
  List<PurchaseItemModel> _purchaseDetails = [];
  List<PurchaseItemModel> get purchaseDetails => _purchaseDetails;
  double grandTotal = 0.0;
  double totalCGST = 0.0;
  double totalSGST = 0.0;
  double totalGST = 0.0;
  double totalDiscount = 0.0;
  double totalTaxableAmount = 0.0;
  double finalGrandTotal = 0.0;
  int? _selectedSupplierId;
  int? get selectedSupplierId => _selectedSupplierId;
  int? _itemDrop;
  int? get itemDrop => _itemDrop;
  int? _editItemIndex;
  int? get editItemIndex => _editItemIndex;
  bool _isFilter = false;
  bool get isFilter => _isFilter;
  List<ItemListModel> _filteredItemList = [];
  //item type dropdown
  String get selectedType => _selectedType;
  final String _selectedType = 'service';
//expense
  String _formattedFromDate = '';
  String _formattedToDate = '';
  String get formattedFromDate => _formattedFromDate;
  String get formattedToDate => _formattedToDate;
  DateTime? get fromDate => _fromDate;
  DateTime? get toDate => _toDate;
  DateTime? _fromDate;
  DateTime? _toDate;
  int? _selectedSupplier;
  int? get selectedSupplier => _selectedSupplier;
  List<ExpenseTypeModel> _expenseTypeList = [];
  List<ExpenseTypeModel> get expenseTypeList => _expenseTypeList;
  int? _selectedDateFilterIndex;
  int? get selectedDateFilterIndex => _selectedDateFilterIndex;
  int? _selectedClient;
  int? get selectedClient => _selectedClient;
  bool _isQuantity = false;
  bool get isQuantity => _isQuantity;
  set isQuantity(bool value) {
    _isQuantity = value;
    notifyListeners();
  }

  bool _asPerRequired = true;
  bool get asPerRequired => _asPerRequired;
  set asPerRequired(bool value) {
    _asPerRequired = value;
    notifyListeners();
  }

  //client filter
  List<CustomerModel> _clientList = [];
  List<CustomerModel> get clientList => _clientList;

//sales-----------------
  final TextEditingController addressSalesController = TextEditingController();
  final TextEditingController invoiceNOSalesControler =
      TextEditingController(text: '0');
  final TextEditingController invoiceDateSalesController =
      TextEditingController();
  final TextEditingController categorySalesController = TextEditingController();
  final TextEditingController itemNameSalesController = TextEditingController();
  final TextEditingController unitSalesController = TextEditingController();
  final TextEditingController hsnSalesController = TextEditingController();
  final TextEditingController quantitySalesController = TextEditingController();
  final TextEditingController priceSalesController = TextEditingController();
  final TextEditingController amountSalesController = TextEditingController();
  final TextEditingController discountSalesController = TextEditingController();
  final TextEditingController discountAmountSalesController =
      TextEditingController();
  final TextEditingController netValueSalesController = TextEditingController();
  final TextEditingController descriptionSalesController =
      TextEditingController();

  final TextEditingController cgstSalesController = TextEditingController();
  final TextEditingController sgstSalesController = TextEditingController();
  final TextEditingController gstSalesController = TextEditingController();
  final TextEditingController igstSalesController = TextEditingController();
  final TextEditingController cgstPerSalesController = TextEditingController();
  final TextEditingController sgstPerSalesController = TextEditingController();
  final TextEditingController gstPerSalesController = TextEditingController();
  final TextEditingController igstPerSalesController = TextEditingController();
  final TextEditingController totalAmountSalesController =
      TextEditingController();

  String _searchSales = '';
  String _fromDateSSales = '';
  String _toDateSSales = '';
  String _customerSales = '';

// Getters
  String get searchSales => _searchSales;
  String get fromDateSSales => _fromDateSSales;
  String get toDateSSales => _toDateSSales;
  String get customerSales => _customerSales;

  List<SalesModel> _salesList = [];
  List<SalesModel> get salesList => _salesList;
  List<SalesItemModel> _salesDetails = [];
  List<SalesItemModel> get salesDetails => _salesDetails;

  List<SalesItemModel> salesItems = [];
  int? _editSalesItemIndex;
  int? get editSalesItemIndex => _editSalesItemIndex;
  int? _selectedSalesCustomerId;
  int? get selectedSalesCustomerId => _selectedSalesCustomerId;
  final String _customer = '';
  String get customer => _customer;

  bool _isFilterSales = false;
  bool get isFilterSales => _isFilterSales;

  void toggleFilterSales() {
    _isFilterSales = !_isFilterSales;
    notifyListeners();
  }

  DateTime? _fromDateSales;
  DateTime? _toDateSales;
  int? _selectedDateFilterIndexSales;

  DateTime? get fromDateSales => _fromDateSales;
  DateTime? get toDateSales => _toDateSales;
  int? get selectedDateFilterIndexSales => _selectedDateFilterIndexSales;

  List<ItemListModel> _multiItems = [];
  List<ItemListModel> get multiItems => _multiItems;

// Formatted dates for API
  String get formattedFromDateSales {
    if (_fromDateSales == null) return '';
    return DateFormat('yyyy-MM-dd').format(_fromDateSales!);
  }

  String get formattedToDateSales {
    if (_toDateSales == null) return '';
    return DateFormat('yyyy-MM-dd').format(_toDateSales!);
  }

// Select date for sales
  Future<void> selectDateSales(BuildContext context, bool isFromDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isFromDate
          ? (_fromDateSales ?? DateTime.now())
          : (_toDateSales ?? DateTime.now()),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (picked != null) {
      if (isFromDate) {
        _fromDateSales = picked;
        _selectedDateFilterIndexSales = -1;
      } else {
        _toDateSales = picked;
        _selectedDateFilterIndexSales = -1;
      }
      notifyListeners();
    }
  }

// Select date filter option for sales
  void selectDateFilterOptionSales(int? index) {
    if (index == null) {
      // If the index is null, we are clearing the filter
      _selectedDateFilterIndexSales = null;
      _fromDateSales = null;
      _toDateSales = null;
    } else {
      _selectedDateFilterIndexSales = index;
    }
    notifyListeners();
  }

// Set date filter for sales (similar to purchase)
  void setDateFilterSales(String filterType) {
    DateTime now = DateTime.now();

    switch (filterType) {
      case 'Yesterday':
        _fromDateSales = now.subtract(const Duration(days: 1));
        _toDateSales = now.subtract(const Duration(days: 1));
        break;
      case 'Today':
        _fromDateSales = now;
        _toDateSales = now;
        break;
      case 'Tomorrow':
        _fromDateSales = now.add(const Duration(days: 1));
        _toDateSales = now.add(const Duration(days: 1));
        break;
      case 'This Week':
        int currentWeekday = now.weekday;
        _fromDateSales = now.subtract(Duration(days: currentWeekday - 1));
        _toDateSales = now.add(Duration(days: 7 - currentWeekday));
        break;
      case 'This Month':
        _fromDateSales = DateTime(now.year, now.month, 1);
        _toDateSales = DateTime(now.year, now.month + 1, 0);
        break;
      default:
        _fromDateSales = null;
        _toDateSales = null;
    }
    notifyListeners();
  }

  void formatDateSales() {
    // The formatted dates are already available through getters
    notifyListeners();
  }

//-----------------

  void resetSalesValues() {
    addressSalesController.clear();
    invoiceNOSalesControler.text = '0';
    invoiceDateSalesController.clear();
    descriptionSalesController.clear();
    resetSalesEditState();
    notifyListeners();
  }

  void resetSalesEditState() {
    _editSalesItemIndex = null;
    clearSalesItemFields();
    notifyListeners();
  }

  void clearSalesItemFields() {
    itemNameSalesController.clear();
    categorySalesController.clear();
    unitSalesController.clear();
    cgstSalesController.clear();
    sgstSalesController.clear();
    gstSalesController.clear();
    priceSalesController.clear();
    quantitySalesController.clear();
    amountSalesController.clear();
    discountSalesController.clear();
    discountAmountSalesController.clear();
    netValueSalesController.clear();
    totalAmountSalesController.clear();
    hsnSalesController.clear();
    cgstPerSalesController.clear();
    sgstPerSalesController.clear();
    gstPerSalesController.clear();
    igstPerSalesController.clear();
    _itemDrop = null;
    selectedCategoryId = null;
    selectedUnitId = null;
  }

  void resetSalesItems() {
    salesItems.clear();
    grandTotal = 0.0;
    totalCGST = 0.0;
    totalSGST = 0.0;
    totalGST = 0.0;
    totalDiscount = 0.0;
    totalTaxableAmount = 0.0;
    finalGrandTotal = 0.0;
    _selectedSalesCustomerId = null;
    notifyListeners();
  }

  void setSelectedSalesCustomerId(int id) {
    _selectedSalesCustomerId = id; // This is for SALES!
    notifyListeners();
  }

  void updateSalesCalculations() {
    double quantity = double.tryParse(quantitySalesController.text) ?? 0;
    double price = double.tryParse(priceSalesController.text) ?? 0;
    double discountPer = double.tryParse(discountSalesController.text) ?? 0;

    double amount = quantity * price;
    amountSalesController.text = amount.toStringAsFixed(2);

    double discount = (discountPer * amount) / 100;
    discountAmountSalesController.text = discount.toStringAsFixed(2);

    double netValue = amount - discount;
    netValueSalesController.text = netValue.toStringAsFixed(2);
    double cgstPer = double.tryParse(cgstPerSalesController.text) ?? 0.0;
    double sgstPer = double.tryParse(sgstPerSalesController.text) ?? 0.0;
    double cgst = (netValue * cgstPer) / 100;
    double sgst = (netValue * sgstPer) / 100;
    cgstSalesController.text = cgst.toStringAsFixed(2);
    sgstSalesController.text = sgst.toStringAsFixed(2);

    double totalGst = cgst + sgst;
    gstSalesController.text = totalGst.toStringAsFixed(2);

    totalAmountSalesController.text = (netValue + totalGst).toStringAsFixed(2);
  }

  void addOrUpdateSalesItem(SalesItemModel item) {
    if (_editSalesItemIndex != null &&
        _editSalesItemIndex! >= 0 &&
        _editSalesItemIndex! < salesItems.length) {
      // Edit existing item
      salesItems[_editSalesItemIndex!] = item;
    } else {
      // Add new item
      salesItems.add(item);
    }

    _editSalesItemIndex = null;

    // Recalculate totals
    calculateSalesGrandTotal();
    notifyListeners();
  }

  void calculateSalesGrandTotal() {
    grandTotal = 0.0;
    totalCGST = 0.0;
    totalSGST = 0.0;
    totalGST = 0.0;
    totalDiscount = 0.0;
    totalTaxableAmount = 0.0;
    finalGrandTotal = 0.0;

    for (var item in salesItems) {
      grandTotal += item.amount;
      totalCGST += item.cgstAmount;
      totalSGST += item.sgstAmount;
      totalGST += item.gstAmount;
      totalTaxableAmount += item.netValue;
      totalDiscount += item.discount;
      finalGrandTotal += item.totalAmount;
    }

    notifyListeners();
  }

  void editSalesItem(int index) {
    if (index >= 0 && index < salesItems.length) {
      SalesItemModel item = salesItems[index];
      _editSalesItemIndex = index;

      // Populate fields with existing data
      itemNameSalesController.text = item.itemName;
      categorySalesController.text = item.categoryName;
      unitSalesController.text = item.unitName;
      cgstSalesController.text = item.cgstAmount.toString();
      sgstSalesController.text = item.sgstAmount.toString();
      gstSalesController.text = item.gstAmount.toString();
      priceSalesController.text = item.price.toString();
      quantitySalesController.text = item.quantity.toString();
      amountSalesController.text = item.amount.toString();
      discountSalesController.text = item.discountPercentage.toString();
      discountAmountSalesController.text = item.discount.toString();
      netValueSalesController.text = item.netValue.toString();
      totalAmountSalesController.text = item.totalAmount.toString();
      selectedCategoryId = int.tryParse(item.categoryId) ?? 0;
      selectedUnitId = int.tryParse(item.unitId) ?? 0;
      hsnSalesController.text = item.hsnCode;

      cgstPerSalesController.text = item.cgst.toString();
      sgstPerSalesController.text = item.sgst.toString();
      gstPerSalesController.text = item.gst.toString();
      igstPerSalesController.text = item.igst.toString();

      // Ensure the selected item ID is updated
      setSelectedPurchaseItemId(int.tryParse(item.itemId) ?? 0);
      notifyListeners();
    }
  }

  void removeSalesItem(int index) {
    if (index >= 0 && index < salesItems.length) {
      salesItems.removeAt(index);
      calculateSalesGrandTotal();
      notifyListeners();
    }
  }

  //------------------

  void setSelectedCustomerId(int id) {
    _selectedCustomerId = id;
    notifyListeners();
  }

  int _isPrimaryItem = 0;
  int get isPrimaryItem => _isPrimaryItem;

  void togglePrimaryCheckbox(bool value) {
    _isPrimaryItem = value ? 1 : 0;
    notifyListeners();
  }

  int? _subItemId;
  int? get subItemId => _subItemId;

  void setSubId(int id) {
    _subItemId = id;
    notifyListeners();
  }

  void setSupplier(int newSupplier) {
    _selectedSupplier = newSupplier;
    print(_selectedSupplier.toString());
    notifyListeners(); // Notify listeners about the change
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

  void removeSupplier() {
    _selectedSupplier = null;
    notifyListeners();
  }

  void toggleFilter() {
    _isFilter = !_isFilter;
    // selectDateFilterOption(null);
    // removeSupplier();
    notifyListeners();
  }

  void setSelectedSupplierId(int id) {
    _selectedSupplierId = id;
    notifyListeners();
  }

  void _showAlertDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            title,
            style: TextStyle(
              color: AppColors.primaryBlue,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            content,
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
              onPressed: () => Navigator.pop(context),
              child: Text(
                'OK',
                style: TextStyle(
                  color: AppColors.primaryBlue,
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

  // Set selected purchase item ID
  void setSelectedPurchaseItemId(int id) {
    _itemDrop = id;
    notifyListeners();
  }

  void _filterItems() {
    _filteredItemList = _itemList
        .where((item) => _selectedType == 'service'
            ? item.serviceCheckbox == 1
            : item.serviceCheckbox == 0)
        .toList();
  }

  Future<void> searchItemList(
      {required BuildContext context, required bool isFilter}) async {
    try {
      final response =
          await HttpRequest.httpGetRequest(endPoint: HttpUrls.getItemList);

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final dataitem = data['data'];
          _itemList = (dataitem as List<dynamic>)
              .map((item) => ItemListModel.fromJson(item))
              .toList();
          if (isFilter) {
            _filterItems();
          }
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

  Future<void> searchItemDropdownList(
      {required BuildContext context, required int itemTypeId}) async {
    try {
      final response = await HttpRequest.httpGetRequest(
          endPoint: '${HttpUrls.getItemsDropdown}/$itemTypeId');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final dataitem = data['data'];
          _itemDropdownList = (dataitem as List<dynamic>)
              .map((item) => ItemListModel.fromJson(item))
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

  Future<void> searchItemTypeDropdownList(
      {required BuildContext context}) async {
    try {
      final response = await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.getItemTypeDropdown);

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final dataitem = data['data'];
          _itemTypeDropdownList = (dataitem as List<dynamic>)
              .map((item) => ItemTypeModel.fromJson(item))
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

  Future<void> searchPurchaseDetails(
      String purchaseMasterId, BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await HttpRequest.httpGetRequest(
          endPoint: "${HttpUrls.getPurchaseDetails}/$purchaseMasterId");

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final rawDataList = data['data'];

          // Handle nested list safely
          final purchaseMasterList = rawDataList[0];
          if (purchaseMasterList != null && purchaseMasterList.isNotEmpty) {
            final purchaseMaster = purchaseMasterList[0];
            final dataitem = purchaseMaster['item_details'] ?? [];

            print('-------- $dataitem');

            _purchaseDetails = (dataitem as List<dynamic>)
                .map((item) => PurchaseItemModel.fromJson(item))
                .toList();

            notifyListeners();
          } else {
            print('No purchase master data found');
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

  void setUserFilter(int newUser) {
    _selectedUser = newUser;
    notifyListeners();
  }

  void setClientFilter(int newClient) {
    _selectedClient = newClient;
    notifyListeners();
  }

  void setProjectTypeFilter(int id) {
    _selectedProjectTypeId = id;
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

  void updateCalculations({bool fromUnitDiscount = false}) {
    double quantity = double.tryParse(quantityPurchaseController.text) ?? 0;
    double price = double.tryParse(pricePurchaseController.text) ?? 0;

    if (fromUnitDiscount) {
      double unitDiscount =
          double.tryParse(unitDiscountPurchaseController.text) ?? 0;
      double discountPer = price > 0 ? (unitDiscount / price) * 100 : 0;
      discountPurchaseController.text = discountPer.toStringAsFixed(2);
    }

    double discountPer = double.tryParse(discountPurchaseController.text) ?? 0;
    double amount = quantity * price;
    amountPurchaseController.text = amount.toStringAsFixed(2);

    double unitDiscount = (discountPer * price) / 100;
    if (!fromUnitDiscount) {
      unitDiscountPurchaseController.text = unitDiscount.toStringAsFixed(2);
    }

    double totalDiscount = unitDiscount * quantity;
    discountAmountPurchaseController.text = totalDiscount.toStringAsFixed(2);

    double netValue = amount - totalDiscount;
    netValuePurchaseController.text = netValue.toStringAsFixed(2);
    double cgstPer = double.tryParse(cgstPerPurchaseController.text) ?? 0.0;
    double sgstPer = double.tryParse(sgstPerPurchaseController.text) ?? 0.0;
    double cgst = (netValue * cgstPer) / 100;
    double sgst = (netValue * sgstPer) / 100;
    cgstPurchaseController.text = cgst.toStringAsFixed(2);
    sgstPurchaseController.text = sgst.toStringAsFixed(2);

    double totalGst = cgst + sgst;
    gstPurchaseController.text = totalGst.toStringAsFixed(2);

    totalAmountPurchaseController.text =
        (netValue + totalGst).toStringAsFixed(2);
  }

  void addOrUpdatePurchaseItem(PurchaseItemModel item) {
    if (_editItemIndex != null &&
        _editItemIndex! >= 0 &&
        _editItemIndex! < purchaseItems.length) {
      // Edit existing item
      purchaseItems[_editItemIndex!] = item;
    } else {
      // Add new item
      purchaseItems.add(item);
    }

    // Reset edit index
    _editItemIndex = null;

    // Recalculate totals
    calculateGrandTotal();
    notifyListeners();
  }

  void calculateGrandTotal() {
    grandTotal = 0.0;
    totalCGST = 0.0;
    totalSGST = 0.0;
    totalGST = 0.0;
    totalDiscount = 0.0;
    totalTaxableAmount = 0.0;
    finalGrandTotal = 0.0;

    for (var item in purchaseItems) {
      grandTotal += item.amount;
      totalCGST += item.cgstAmount;
      totalSGST += item.sgstAmount;
      totalGST += item.gstAmount;
      totalTaxableAmount += item.netValue;
      totalDiscount += item.discount;
      finalGrandTotal += item.totalAmount;
    }

    notifyListeners();
  }

  void editPurchaseItem(int index) {
    if (index >= 0 && index < purchaseItems.length) {
      PurchaseItemModel item = purchaseItems[index];
      _editItemIndex = index;

      // Populate fields with existing data
      itemNamePurchaseController.text = item.itemName;
      categoryPurchaseController.text = item.categoryName;
      unitPurchaseController.text = item.unitName;
      cgstPurchaseController.text = item.cgstAmount.toString();
      sgstPurchaseController.text = item.sgstAmount.toString();
      gstPurchaseController.text = item.gstAmount.toString();
      pricePurchaseController.text = item.price.toString();
      quantityPurchaseController.text = item.quantity.toString();
      amountPurchaseController.text = item.amount.toString();
      discountPurchaseController.text = item.discountPercentage.toString();
      discountAmountPurchaseController.text = item.discount.toString();
      netValuePurchaseController.text = item.netValue.toString();
      totalAmountPurchaseController.text = item.totalAmount.toString();
      selectedCategoryId = int.tryParse(item.categoryId) ?? 0;
      selectedUnitId = int.tryParse(item.unitId) ?? 0;
      hsnPurchaseController.text = item.hsnCode;

      // New fields
      itemDescriptionPurchaseController.text = item.description;
      itemModelPurchaseController.text = item.model;
      itemBrandPurchaseController.text = item.brand;
      unitDiscountPurchaseController.text = item.unitDiscount.toString();

      cgstPerPurchaseController.text = item.cgst.toString();
      sgstPerPurchaseController.text = item.sgst.toString();
      gstPerPurchaseController.text = item.gst.toString();

      // Ensure the selected item ID is updated
      setSelectedPurchaseItemId(int.tryParse(item.itemId) ?? 0);
      notifyListeners();
    }
  }

  void removePurchaseItem(int index) {
    if (index >= 0 && index < purchaseItems.length) {
      purchaseItems.removeAt(index);
      calculateGrandTotal();
      notifyListeners();
    }
  }

  void resetPurchaseItems() {
    purchaseItems.clear();
    grandTotal = 0.0;
    totalCGST = 0.0;
    totalSGST = 0.0;
    totalGST = 0.0;
    totalDiscount = 0.0;
    totalTaxableAmount = 0.0;
    finalGrandTotal = 0.0;
    _selectedSupplierId = null;
    notifyListeners();
  }

  void clearPurchaseItemFields() {
    itemNamePurchaseController.clear();
    categoryPurchaseController.clear();
    unitPurchaseController.clear();
    cgstPurchaseController.clear();
    sgstPurchaseController.clear();
    gstPurchaseController.clear();
    pricePurchaseController.clear();
    quantityPurchaseController.clear();
    amountPurchaseController.clear();
    discountPurchaseController.clear();
    discountAmountPurchaseController.clear();
    netValuePurchaseController.clear();
    totalAmountPurchaseController.clear();
    hsnPurchaseController.clear();
    itemDescriptionPurchaseController.clear();
    itemModelPurchaseController.clear();
    itemBrandPurchaseController.clear();
    unitDiscountPurchaseController.clear();
    cgstPerPurchaseController.clear();
    sgstPerPurchaseController.clear();
    gstPerPurchaseController.clear();
    _itemDrop = null;
    selectedCategoryId = null;
    selectedUnitId = null;
  }

  void resetEditState() {
    _editItemIndex = null;
    clearPurchaseItemFields();
    notifyListeners();
  }

  void resetPurchaseValues() {
    addressPurchaseController.clear();
    invoiceNoPurchaseController.clear();
    invoiceDatePurchaseController.clear();
    descriptionPurchaseController.clear();
    resetEditState();
    notifyListeners();
  }

  Future<void> searchItemListPurchase(BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.getItemListPurchase);

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final dataitem = data['data'];
          _itemListPurchase = (dataitem as List<dynamic>)
              .map((item) => ItemListModel.fromJson(item))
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

  Future<void> searchItemListSales(BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response =
          await HttpRequest.httpGetRequest(endPoint: HttpUrls.getAllItemsSales);

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final dataitem = data['data'];
          _itemListSales = (dataitem as List<dynamic>)
              .map((item) => ItemListModel.fromJson(item))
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

  void addOrEditStockUseItem(BuildContext context) {
    if (suItemNameController.text.trim().isEmpty ||
        suQuantityController.text.trim().isEmpty ||
        suUnitPriceController.text.trim().isEmpty) {
      _showAlertDialog(
          context, 'Cannot Save', 'Please fill in all required fields.');
      return;
    }

    final quantity = double.tryParse(suQuantityController.text.trim()) ?? 0.0;
    final unitPrice = double.tryParse(suUnitPriceController.text.trim()) ?? 0.0;
    final amount = unitPrice * quantity;

    final newItem = StockUseItems(
      stockId: int.tryParse(suStockIdController.text) ?? 0,
      itemId: selectedItemStockUseId ?? 0,
      itemName: suItemNameController.text.trim(),
      categoryId: selectedCategoryId ?? 0,
      categoryName: categoryPurchaseController.text.trim(),
      quantity: quantity,
      unitPrice: unitPrice,
      amount: amount,
    );

    if (_editStockIndex != null &&
        _editStockIndex! >= 0 &&
        _editStockIndex! < stockUseItems.length) {
      stockUseItems[_editStockIndex!] = newItem;
    } else {
      stockUseItems.add(newItem);
    }

    resetStockUseForm();
    notifyListeners();
  }

  set stockUseItems(List<StockUseItems> items) {
    _stockUseItems = items;
    notifyListeners();
  }

  void setSelectedStockUseItemId(int id) {
    _selectedItemStockUseId = id;
    notifyListeners();
  }

  void resetStockUseForm() {
    _editStockIndex = null;
    suItemNameController.clear();
    suQuantityController.clear();
    suUnitPriceController.clear();
    categoryPurchaseController.clear();
    selectedCategoryId = null;
    _selectedItemStockUseId = null;
  }

  void populateStockUseFieldsForEditing(int index) {
    if (index < 0 || index >= stockUseItems.length) return;

    final item = stockUseItems[index];
    _editStockIndex = index;
    suItemNameController.text = item.itemName;
    suQuantityController.text = item.quantity.toStringAsFixed(2);
    suUnitPriceController.text = item.unitPrice.toStringAsFixed(2);
    _selectedItemStockUseId = item.itemId;
    selectedCategoryId = item.categoryId;
    suStockIdController.text = item.stockId.toString();
    categoryPurchaseController.text = item.categoryName;
    notifyListeners();
  }

  void deleteStockUseItem(int index) {
    if (index >= 0 && index < stockUseItems.length) {
      stockUseItems.removeAt(index);
      notifyListeners();
    }
  }

  void toggleCheckbox(bool value) {
    _isChecked = value ? 1 : 0;
    notifyListeners();
  }

  void setSelectedExpenseTypeId(int id) {
    _selectedExpenseTypeId = id;
    notifyListeners();
  }

  void setSelectedStockItemId(int id) {
    _selectedItemStockId = id;
    notifyListeners();
  }

  void getTotalAmount({required String rate, required String quantity}) {
    try {
      double parsedRate = double.tryParse(rate) ?? 0.0;
      double parsedQuantity = double.tryParse(quantity) ?? 0.0;

      _totalStockAmount = (parsedRate * parsedQuantity).toStringAsFixed(2);
      print(_totalStockAmount);
      notifyListeners();
    } catch (e) {
      print('Error calculating total amount: $e');
    }
  }

  void setSelectedMenu(String menu) {
    _selectedMenu = menu;
    notifyListeners();
  }

  //item-----------------------------------
  void setItemCategory(int value) {
    _selectedItemCategory = value;
    notifyListeners();
  }

  void setItemUnit(int value) {
    _selectedItemUnit = value;
    notifyListeners();
  }

  void setItemMaterialUnit(int value) {
    _selectedItemMaterialUnit = value;
    notifyListeners();
  }

  Future<void> searchItemListStock(BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response =
          await HttpRequest.httpGetRequest(endPoint: HttpUrls.getItemListStock);

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final dataitem = data['data'];
          _itemListStock = (dataitem as List<dynamic>)
              .map((item) => ItemListStock.fromJson(item))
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

  //item list
  void addOrEditItem(BuildContext context) {
    // Validate input fields
    if (itemMaterialController.text.isEmpty ||
        itemPriceController.text.isEmpty) {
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
    }

    // Create the new item
    final newItem = ItemSettings(
      subItemId: subItemId ?? 0,
      itemMaterialName: itemMaterialController.text,
      quantity: double.tryParse(itemQuantityController.text) ?? 0,
      price: double.tryParse(itemPriceController.text) ?? 0,
      itemMaterialId: 0,
      deleteStatus: 0,
      specification: itemMaterialSpecificationController.text,
      manufacture: itemMaterialManufactureController.text,
      unit: itemMaterialUnitController.text,
      priceFrom: materialPriceFromController.text,
      priceTo: materialPriceToController.text,
      includeInTotal: _isQuantity ? "1" : "0",
      showQuantity: _asPerRequired ? "1" : "0",
      itemTypeId: _selectedItemTypeId.toString(),
      unitId: _selectedItemMaterialUnit.toString(),
      orderBy:
          (int.tryParse(itemMaterialOrderByController.text) ?? 0).toString(),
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

    clearItemFields();
    notifyListeners(); // Trigger UI updates
  }

  void setEditItemIndex(int? index) {
    _editIndex = index;
    notifyListeners();
  }

  void clearItemFields() {
    itemMaterialController.clear();
    itemQuantityController.clear();
    itemPriceController.clear();
    itemMaterialSpecificationController.clear();
    itemMaterialManufactureController.clear();
    itemMaterialUnitController.clear();
    materialPriceFromController.clear();
    materialPriceToController.clear();
    setSubId(-1);
    _subItemId = null;
    _isQuantity = false;
    _asPerRequired = true;
    _selectedItemMaterialUnit = 0;
    itemMaterialOrderByController.clear();
    notifyListeners();
  }

  void populateItemFieldsForEditing(int index) {
    // Populate text fields with existing item's data for editing
    if (index >= 0 && index < _items.length) {
      final itemToEdit = _items[index];

      itemMaterialController.text = itemToEdit.itemMaterialName;
      itemQuantityController.text = itemToEdit.quantity.toString();
      itemPriceController.text = itemToEdit.price.toString();
      itemMaterialSpecificationController.text = itemToEdit.specification;
      itemMaterialManufactureController.text = itemToEdit.manufacture;
      itemMaterialUnitController.text = itemToEdit.unit;
      materialPriceFromController.text = itemToEdit.priceFrom;
      materialPriceToController.text = itemToEdit.priceTo;
      _isQuantity = itemToEdit.includeInTotal == "1";
      _asPerRequired = itemToEdit.showQuantity == "1";
      itemMaterialOrderByController.text = itemToEdit.orderBy;
      setSubId(itemToEdit.subItemId);
      setEditItemIndex(index);
      setItemMaterialUnit(int.tryParse(itemToEdit.unitId) ?? 0);
      notifyListeners();
    }
  }

  void deleteItem(int index) {
    if (index >= 0 && index < _items.length) {
      _items.removeAt(index);
      notifyListeners();
    }
  }

  void clearItemAdd() {
    searchitemNameController.clear();
    itemNameController.clear();
    itemDescriptionController.clear();
    itemCategoryController.clear();
    itemUnitController.clear();
    itemUnitPriceController.clear();
    itemTotalController.clear();
    cgstController.clear();
    sgstController.clear();
    igstController.clear();
    gstController.clear();
    itemVolumeController.clear();
    itemKindsController.clear();
    itemModelController.clear();
    priceRangeFromController.clear();
    priceRangeToController.clear();
    items.clear();
    selectedItemTypeId = 0;
    itemTypeController.clear();
    isActiveController.clear();
    _selectedIsActive = 0;
    clearItemFields();
  }
  //-----------------------------------------
  //Expense Management

  void getStockUseDetails(
      {required BuildContext context, required String masterId}) {}

  void clearUserFilter() {
    _selectedUser = null;
    notifyListeners();
  }

  void clearClientFilter() {
    _selectedClient = null;
    notifyListeners();
  }

  void clearProjectTypeFilter() {
    _selectedProjectTypeId = null;
    notifyListeners();
  }

  void clearExpenseTypeFilter() {
    _selectedExpenseTypeId = null;
    notifyListeners();
  }

  //File Upload
  Future<void> addFile() async {
    if (!kIsWeb) {
      await Permission.storage.request();
      await Permission.photos.request();
    }
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf', 'doc', 'docx', 'xls', 'xlsx', 'csv'],
    );

    if (result != null) {
      for (var platformFile in result.files) {
        Uint8List? fileData;

        // Handle Web and Mobile/Platform paths
        if (platformFile.bytes != null) {
          // For Web
          fileData = platformFile.bytes;
        } else if (platformFile.path != null) {
          // For Android/iOS
          fileData = await File(platformFile.path!).readAsBytes();
        }

        if (fileData != null) {
          // Determine the file type using its content (byte data)
          String fileType = '';
          if (platformFile.bytes != null) {
            fileType = determineFileType(fileData);
          } else if (platformFile.path != null) {
            fileType =
                lookupMimeType(platformFile.path!, headerBytes: fileData) ?? '';
          }
          print(fileType);

          if (fileType == 'application/pdf') {
            _pdfs.add(fileData);
            print('PDF file added: ${platformFile.name}');
          } else if (fileType.startsWith('image/')) {
            _images.add(fileData);
            print('Image file added: ${platformFile.name}');
          } else {
            print('Unsupported file type: ${platformFile.name}');
          }

          // Notify listeners if applicable
          notifyListeners();
        } else {
          print('Unable to read file data for ${platformFile.name}');
        }
      }
    } else {
      print('No file selected.');
    }
  }

  void saveStockUse(int editId, BuildContext context) async {
    try {
      Loader.showLoader(context);
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await HttpRequest.httpPostRequest(
          endPoint: HttpUrls.saveStockUse,
          bodyData: {
            'Stock_Use_Master_Id': editId,
            'EntryDate': suDateController.text.toyyyymmdd(),
            'User_Id': userId,
            'Description': suDescriptionController.text,
            'stock_use_details': stockUseItems.map((e) => e.toJson()).toList(),
          });

      if (response!.statusCode == 200) {
        final data = response.data;
        print(data);
        searchStockUseList(context: context);
        Navigator.pop(context);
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
    } finally {
      Loader.stopLoader(context);
    }
  }

  Future<void> searchStockUseList({required BuildContext context}) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      String isDate = "0";
      if (_fromDateS.isEmpty && _toDateS.isEmpty) {
        isDate = "0";
        _fromDateS = "";
        _toDateS = "";
      } else {
        isDate = "1";
      }

      final response = await HttpRequest.httpGetRequest(
        endPoint:
            "${HttpUrls.getStockUse}?s_EntryDate_From=$_fromDateS&s_EntryDate_To=$_toDateS&Is_Date_Check=$isDate",
      );

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final dataitem = data['data'][0] ?? [];

          _stockUseList = (dataitem as List<dynamic>)
              .map((item) => StockUseModel.fromJson(item))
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

  String determineFileType(Uint8List data) {
    if (data.length >= 4) {
      if (data[0] == 0x25 &&
          data[1] == 0x50 &&
          data[2] == 0x44 &&
          data[3] == 0x46) {
        return 'application/pdf'; // PDF
      } else if (data[0] == 0xFF &&
          data[1] == 0xD8 &&
          data[data.length - 2] == 0xFF &&
          data[data.length - 1] == 0xD9) {
        return 'image/jpeg'; // JPEG
      } else if (data[0] == 0x89 &&
          data[1] == 0x50 &&
          data[2] == 0x4E &&
          data[3] == 0x47) {
        return 'image/png'; // PNG
      }
    }
    return 'unknown';
  }

  void removeImage(Uint8List image) {
    _images.remove(image);
    notifyListeners();
  }

  void removePdf(Uint8List pdf) {
    _pdfs.remove(pdf);
    notifyListeners();
  }

  void clearStockFormFields() {
    customerNameStockController.clear();
    itemNameStockController.clear();
    itemUnitStockController.clear();
    itemCategoryStockController.clear();
    itemRateStockController.clear();
    itemGstStockontroller.clear();
    itemQuantityStockController.clear();

    // Reset selected IDs and calculated values
    _selectedCustomerId = 0;
    _selectedItemStockId = 0;
    selectedUnitId = 0;
    selectedCategoryId = 0;
    _totalStockAmount = '';
  }

  // Upload images to AWS
  Future<void> uploadImagesToAws(String taskId, BuildContext context) async {
    if (_images.isEmpty) return;
    await _uploadFilesToAws(_images, 'image/jpeg', taskId, context);
  }

  // Upload PDFs to AWS
  Future<void> uploadPdfsToAws(String taskId, BuildContext context) async {
    if (_pdfs.isEmpty) return;
    await _uploadFilesToAws(_pdfs, 'application/pdf', taskId, context);
  }

  // Common method to upload files to AWS
  Future<void> _uploadFilesToAws(List<Uint8List> files, String fileType,
      String taskId, BuildContext context) async {
    try {
      Loader.showLoader(context);
      for (var fileData in files) {
        String? uploadedFilePath =
            await saveToAws(fileData, fileType, taskId, context);
        if (uploadedFilePath != null) {
          print('$fileType uploaded: $uploadedFilePath');
          uploadedFilePaths.add({'File_Path': uploadedFilePath});
        } else {
          print('Upload failed for $fileType');
          return;
        }
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All Documents uploaded successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error uploading $fileType')),
      );
      print('Error uploading $fileType: $e');
    } finally {
      Loader.stopLoader(context);
    }
  }

  // Save a single file to AWS
  Future<String?> saveToAws(Uint8List fileData, String fileType, String taskId,
      BuildContext context) async {
    try {
      final String? uploadedFilePath =
          await CloudflareUpload.uploadToCloudflare(
              fileData, fileType, taskId, context);
      return uploadedFilePath;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Upload Failed')),
      );
      print('Error uploading to AWS: $e');
      return null;
    }
  }

  Future<void> getPurchaseData(BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response =
          await HttpRequest.httpGetRequest(endPoint: HttpUrls.getPurchaseData);

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final dataitem = data['data'];
          _purchaseList = (dataitem as List<dynamic>)
              .map((item) => PurchaseModel.fromJson(item))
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

  Future<void> getExpenseType(BuildContext context) async {
    try {
      final response =
          await HttpRequest.httpGetRequest(endPoint: HttpUrls.getExpenseTypes);

      if (response.statusCode == 200 && response.data != null) {
        List<dynamic> dataArray = [];
        if (response.data is Map && response.data["data"] != null) {
          final data = response.data["data"];
          if (data is List && data.isNotEmpty && data[0] is List) {
            dataArray = data[0];
          } else if (data is List) {
            dataArray = data;
          }
        } else if (response.data is List) {
          if (response.data.isNotEmpty && response.data[0] is List) {
            dataArray = response.data[0];
          } else {
            dataArray = response.data;
          }
        }

        _expenseTypeList = dataArray
            .whereType<Map<String, dynamic>>()
            .map((item) => ExpenseTypeModel.fromJson(item))
            .where((item) => item.deleteStatus == 0)
            .toList();
      } else {
        _expenseTypeList = [];
      }
    } catch (e, stack) {
      debugPrint('Error in ExpenseProvider.getExpenseType: $e\n$stack');
      _expenseTypeList = [];
    } finally {
      notifyListeners();
    }
  }

  Future<void> getClientList(BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await HttpRequest.httpGetRequest(
          endPoint: HttpUrls.getAllLeadDropDown);

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null && data is List) {
          _clientList = data
              .map((item) =>
                  CustomerModel.fromJson(item as Map<String, dynamic>))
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

  void saveItem(int editId, BuildContext context) async {
    compareAndUpdateItems();
    log(_items.map((item) => item.toJson()).toList().toString());
    try {
      Loader.showLoader(context);

      final response = await HttpRequest.httpPostRequest(
          endPoint: HttpUrls.saveItem,
          bodyData: {
            "itemId": editId,
            "itemName": itemNameController.text.toString(),
            "categoryId": _selectedItemCategory,
            "categoryName": itemCategoryController.text.toString(),
            "unitId": _selectedItemUnit,
            "unitName": itemUnitController.text.toString(),
            "Unit_Price": itemUnitPriceController.text.toString(),
            "cgst": cgstController.text,
            "sgst": sgstController.text,
            "gst": gstController.text,
            "igst": igstController.text,
            "serviceCheckbox": _isChecked,
            "Is_Primary": selectedItemTypeId,
            "material_checkbox": _isPrimaryItem,
            "HSNCode": itemHSNController.text.toString(),
            "Price_Range_From": priceRangeFromController.text.toString(),
            "Price_Range_To": priceRangeToController.text.toString(),
            "total": int.tryParse(itemTotalController.text) ?? 0,
            "itemMaterials": _items.map((item) => item.toJson()).toList(),
            "Description": itemDescriptionController.text.toString(),
            "Is_Active": _selectedIsActive,
          });

      if (response!.statusCode == 200) {
        final data = response.data;
        searchItemList(context: context, isFilter: false);

        Loader.stopLoader(context);
        Navigator.pop(context);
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

  void saveStock(int editId, BuildContext context) async {
    try {
      Loader.showLoader(context);

      final response = await HttpRequest.httpPostRequest(
          endPoint: HttpUrls.saveStock,
          bodyData: {
            "Stock_Id": editId,
            "Customer_Id": _selectedCustomerId,
            "Customer_Name": customerNameStockController.text,
            "Entry_Date": DateFormat('dd/MM/yyyy').format(DateTime.now()),
            "Item_Id": _selectedItemStockId,
            "Item_Name": itemNameStockController.text,
            "Unit_Id": selectedUnitId,
            "Unit_Name": itemUnitStockController.text,
            "Category_Id": selectedCategoryId,
            "Category_Name": itemCategoryStockController.text,
            "Rate": itemRateStockController.text.toString(),
            "GST": itemGstStockontroller.text.toString(),
            "Quantity": itemQuantityStockController.text.toString(),
            "Amount": totalStockAmount.toString()
          });

      if (response!.statusCode == 200) {
        final data = response.data;
        searchStockList(context);
        clearStockFormFields();
        Loader.stopLoader(context);
        if (context.mounted) Navigator.pop(context);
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

  void savePurchase(
      {required int editId,
      required BuildContext context,
      required var data}) async {
    try {
      Loader.showLoader(context);

      final response = await HttpRequest.httpPostRequest(
          endPoint: HttpUrls.savePurchase, bodyData: data);

      if (response!.statusCode == 200) {
        final data = response.data;

        Loader.stopLoader(context);
        if (context.mounted) {
          Navigator.pop(context);
        }
        getPurchaseDataMaster(context);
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

  void compareAndUpdateItems() {
    // Iterate through the RealItems list
    for (var realItem in _RealItems) {
      // Check if the item exists in _items based on itemMaterialId
      bool itemExists =
          _items.any((item) => item.itemMaterialId == realItem.itemMaterialId);

      // If the item doesn't exist, add it to _items with deleteStatus set to 1
      if (!itemExists) {
        _items.add(ItemSettings(
          subItemId: realItem.subItemId,
          itemMaterialId: realItem.itemMaterialId,
          itemMaterialName: realItem.itemMaterialName,
          quantity: realItem.quantity,
          price: realItem.price,
          deleteStatus: 1, // Set deleteStatus to 1 as per the requirement
          specification: realItem.specification,
          manufacture: realItem.manufacture,
          unit: realItem.unit,
          includeInTotal: realItem.includeInTotal,
          itemTypeId: realItem.itemTypeId,
          unitId: realItem.unitId,
        ));
      }
    }
  }

  Future<void> getItemMaterialList(int itemId, BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await HttpRequest.httpGetRequest(
          endPoint: '${HttpUrls.getItemMaterials}/$itemId');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final rootData = data['data'];
          if (rootData != null) {
            fetchedPriceRangeFrom = rootData['Price_Range_From']?.toString();
            fetchedPriceRangeTo = rootData['Price_Range_To']?.toString();
          } else {
            fetchedPriceRangeFrom = null;
            fetchedPriceRangeTo = null;
          }

          final dataItem = rootData?['itemMaterials'] as List<dynamic>?;

          _RealItems = dataItem?.map((item) {
                try {
                  return ItemSettings.fromJson(item);
                } catch (e) {
                  print("Error parsing item: $e");
                  return ItemSettings(
                    subItemId: 0,
                    itemMaterialId: 0,
                    itemMaterialName: '',
                    quantity: 0.0,
                    price: 0.0,
                    deleteStatus: 0,
                    specification: '',
                    manufacture: '',
                    unit: '',
                  );
                }
              }).toList() ??
              [];

          _items = dataItem?.map((item) {
                try {
                  return ItemSettings.fromJson(item);
                } catch (e) {
                  print("Error parsing item: $e");
                  return ItemSettings(
                    subItemId: 0,
                    itemMaterialId: 0,
                    itemMaterialName: '',
                    quantity: 0.0,
                    price: 0.0,
                    deleteStatus: 0,
                    specification: '',
                    manufacture: '',
                    unit: '',
                  );
                }
              }).toList() ??
              [];
          print(dataItem);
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

  Future<void> getItemMultipleMaterialList(
      int itemId, BuildContext context) async {
    try {
      final response = await HttpRequest.httpGetRequest(
        endPoint: '${HttpUrls.getMultipleItemMaterials}/$itemId',
      );

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null && data['success'] == true) {
          final List<dynamic> dataList = data['data'] ?? [];

          _multiItems = dataList
              .map((item) =>
                  ItemListModel.fromJson(item as Map<String, dynamic>))
              .toList();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to fetch items')),
          );
        }
      }
    } catch (e) {
      print('Exception in getItemMultipleMaterialList: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('An error occurred while fetching materials')),
      );
    } finally {
      notifyListeners();
    }
  }

  void deleteItemApi(BuildContext context, int userId) async {
    try {
      Loader.showLoader(context);
      final response = await HttpRequest.httpGetRequest(
        endPoint: '${HttpUrls.deleteItem}/$userId',
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status_Id_'] == -1) {
          Loader.stopLoader(context);
          alert(context,
              "You are attempting to delete an Item \n that is currently in use on the Purchase page!");
        } else {
          searchItemList(context: context, isFilter: false);

          notifyListeners();

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Item deleted successfully')),
          );
          Loader.stopLoader(context);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete Item')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  void setSearchCriteria(String search, String fromDate, String toDate,
      String status, String enquiryFor) {
    _search = search;
    _fromDateS = fromDate;
    _toDateS = toDate;
    _supplier = status;
    notifyListeners(); // Notify listeners so that UI can rebuild
  }

  void alert(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Unable to Delete:',
            style: TextStyle(
              color: AppColors.appViolet,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            message,
            style: const TextStyle(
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
  }

  Future<void> searchStockList(BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response =
          await HttpRequest.httpGetRequest(endPoint: HttpUrls.getStockList);

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final dataitem = data['data'];
          _stockList = (dataitem as List<dynamic>)
              .map((item) => StockEntry.fromJson(item))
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

  Future<List<ExpenseModel>> searchExpense(
      String query, BuildContext context) async {
    if (_isSearchingExpense) return _expenseModelList;
    _isSearchingExpense = true;
    _isLoading = true;
    _expenseModelList = [];
    debugPrint('[EXPENSE_LOADING] ExpenseProvider.searchExpense start');
    Loader.showLoader(context);
    notifyListeners();
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String userId = preferences.getString('userId') ?? "";
    String userType = preferences.getString('userType') ?? "";
    String assignedTo = "0";
    if (userType == "1") {
      assignedTo = selectedUser == null ? "0" : selectedUser.toString();
    } else {
      assignedTo = selectedUser == null ? userId : selectedUser.toString();
    }

    String clientId = selectedClient == null ? "0" : selectedClient.toString();

    try {
      final expenseTypeId = selectedExpenseTypeId ?? 0;
      final projectTypeId = selectedProjectTypeId ?? 0;
      final response = await HttpRequest.httpGetRequest(
          endPoint:
              '${HttpUrls.getExpenseManagement}?Expense_Head=$query&reference_id=$assignedTo&expense_type_id=$expenseTypeId&project_type_id=$projectTypeId&Customer_Id=$clientId');

      if (response.statusCode == 200 && response.data != null) {
        List<dynamic> rawList = [];
        if (response.data is Map && response.data["data"] != null) {
          final data = response.data["data"];
          if (data is List && data.isNotEmpty && data[0] is List) {
            rawList = data[0];
          } else if (data is List) {
            rawList = data;
          }
        } else if (response.data is List) {
          final data = response.data;
          if (data.isNotEmpty && data[0] is List) {
            rawList = data[0];
          } else {
            rawList = data;
          }
        }

        _expenseModelList = rawList
            .whereType<Map<String, dynamic>>()
            .map((item) => ExpenseModel.fromJson(item))
            .toList();
      } else {
        _expenseModelList = [];
      }
    } catch (e, stack) {
      debugPrint('[EXPENSE_LOADING] Error in ExpenseProvider.searchExpense: $e\n$stack');
      _expenseModelList = [];
    } finally {
      _isLoading = false;
      _isSearchingExpense = false;
      Loader.stopLoader(context);
      debugPrint('[EXPENSE_LOADING] ExpenseProvider.searchExpense finish');
      notifyListeners();
    }
    return _expenseModelList;
  }

  void saveExpense(ExpenseModel expenseModel, BuildContext context,
      String customerId) async {
    try {
      Loader.showLoader(context);

      var data = expenseModel.toJson();
      final response = await HttpRequest.httpPostRequest(
          endPoint: HttpUrls.saveExpenseManagement, bodyData: data);

      if (response != null && response.statusCode == 200) {
        getExpenseReport(context, forceRefresh: true);
        searchExpense('', context);
        if (context.mounted) Navigator.pop(context);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Server Error')),
          );
        }
      }
    } catch (e, stack) {
      debugPrint('[EXPENSE_LOADING] Error in saveExpense: $e\n$stack');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred')),
        );
      }
    } finally {
      Loader.stopLoader(context);
    }
  }

  Future deleteExpense(BuildContext context, int id) async {
    try {
      Loader.showLoader(context);
      final response = await HttpRequest.httpDeleteRequest(
        endPoint: "${HttpUrls.deleteExpenseManagement}/$id",
      );

      if (response != null && response.statusCode == 200) {
        searchExpense('', context);
        searchExpenseController.clear();

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Expense deleted successfully')),
          );
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to delete expense')),
          );
        }
      }
    } catch (e, stack) {
      debugPrint('[EXPENSE_LOADING] Error in deleteExpense: $e\n$stack');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred')),
        );
      }
    } finally {
      Loader.stopLoader(context);
      notifyListeners();
    }
  }

  ExpenseHeaderModel correlationbox = ExpenseHeaderModel();

  ExpenseHeaderModel? _limitHeader;
  ExpenseHeaderModel? get limitHeader => _limitHeader;

  Future<void> getExpenseReport(BuildContext context, {bool forceRefresh = false}) async {
    if (_isFetchingReport) return;
    _isFetchingReport = true;
    _isLoading = true;
    _expenseModelList = [];
    debugPrint('[EXPENSE_LOADING] ExpenseProvider.getExpenseReport start');
    Loader.showLoader(context);
    notifyListeners();

    String assignedTo = selectedUser == null || selectedUser == 0
        ? "0"
        : selectedUser.toString();

    String expenseTypeId = (selectedExpenseTypeId ?? 0) == 0
        ? ""
        : selectedExpenseTypeId.toString();
    String projectTypeId = (selectedProjectTypeId ?? 0) == 0
        ? ""
        : selectedProjectTypeId.toString();

    String from = formattedFromDate;
    String to = formattedToDate;

    try {
      String url = '${HttpUrls.getExpenseReport}?reference_id=$assignedTo';
      if (expenseTypeId.isNotEmpty) url += '&expense_type_id=$expenseTypeId';
      if (projectTypeId.isNotEmpty) url += '&project_type_id=$projectTypeId';
      if (from.isNotEmpty) url += '&s_EntryDate_From=$from';
      if (to.isNotEmpty) url += '&s_EntryDate_To=$to';

      final response = await HttpRequest.httpGetRequest(endPoint: url);

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;

        if (data is Map) {
          if (data["header_data"] != null &&
              data["header_data"] is List &&
              (data["header_data"] as List).isNotEmpty) {
            final headerItem = data["header_data"][0];
            if (headerItem is Map<String, dynamic>) {
              _limitHeader = ExpenseHeaderModel.fromJson(headerItem);
            }
          }

          List<dynamic> expenseListRaw = [];
          if (data["expense_data"] != null && data["expense_data"] is List) {
            expenseListRaw = data["expense_data"];
          } else if (data["data"] != null && data["data"] is List) {
            expenseListRaw = data["data"];
          }

          if (expenseListRaw.isNotEmpty && expenseListRaw[0] is List) {
            expenseListRaw = expenseListRaw[0];
          }

          _expenseModelList = expenseListRaw
              .whereType<Map<String, dynamic>>()
              .map((item) => ExpenseModel.fromJson(item))
              .toList();

          double calculatedTotal = _expenseModelList.fold(
              0.0, (sum, item) => sum + (item.amount ?? 0.0));

          if (_limitHeader != null) {
            correlationbox = _limitHeader!;
            if (correlationbox.totalExpenseAmount == null ||
                correlationbox.totalExpenseAmount == 0) {
              correlationbox.totalExpenseAmount = calculatedTotal;
            }
          } else {
            correlationbox = ExpenseHeaderModel(
              totalExpenseAmount: calculatedTotal,
              totalBalance: 0.0,
              receivedAmount: 0.0,
            );
          }
        }
      } else {
        _expenseModelList = [];
      }
    } catch (e, stack) {
      debugPrint('[EXPENSE_LOADING] Error in ExpenseProvider.getExpenseReport: $e\n$stack');
      _expenseModelList = [];
    } finally {
      _isLoading = false;
      _isFetchingReport = false;
      Loader.stopLoader(context);
      debugPrint('[EXPENSE_LOADING] ExpenseProvider.getExpenseReport finish');
      notifyListeners();
    }
  }

  Future<void> getPurchaseDataMaster(BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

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
      if (_supplier.isEmpty || _supplier == 'null') {
        _supplier = '0';
      }

      final response = await HttpRequest.httpGetRequest(
          endPoint:
              "${HttpUrls.getPurchaseDataMaster}?p_Supplier_Id=$_supplier&p_EntryDate_From=$_fromDateS&p_EntryDate_To=$_toDateS&p_Invoice_No=$_search&Is_Date_Check=$isDate");

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final dataitem = data['data'][0];
          print(dataitem);
          _purchaseList = (dataitem as List<dynamic>)
              .map((item) => PurchaseModel.fromJson(item))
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

  Future<void> deletePurchaseItem(BuildContext context, int userId) async {
    try {
      Loader.showLoader(context);
      final response = await HttpRequest.httpDeleteRequest(
        endPoint: '${HttpUrls.deletePurchase}/$userId',
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['Purchase_Master_Id_'] == -1) {
          Loader.stopLoader(context);
          alert(context,
              "You are attempting to delete an Purchase \n that is currently in use on the Purchase page!");
        } else {
          getPurchaseDataMaster(context);

          notifyListeners();

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Purchase deleted successfully')),
          );
          Loader.stopLoader(context);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete Purchase')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  //sales
  void setSearchCriteriaSales(String search, String fromDate, String toDate,
      String customer, String enquiryFor) {
    _searchSales = search;
    _fromDateSSales = fromDate;
    _toDateSSales = toDate;
    _customerSales = customer;
    notifyListeners(); // Notify listeners so that UI can rebuild
  }

  Future<void> getSalesMaster(BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      String isDate = "0";
      if (_fromDateSSales.isEmpty && _toDateSSales.isEmpty) {
        isDate = "0";
        _fromDateSSales = "";
        _toDateSSales = "";
      } else {
        isDate = "1";
      }

      String customer = _customerSales;
      if (customer.isEmpty || customer == 'null') {
        customer = '0';
      }

      final response = await HttpRequest.httpGetRequest(
          endPoint:
              "${HttpUrls.getSalesDataMaster}?p_Customer_Id=$customer&p_EntryDate_From=$_fromDateSSales&p_EntryDate_To=$_toDateSSales&p_Invoice_No=$_searchSales&Is_Date_Check=$isDate");

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final dataitem = data['data'][0];
          print(dataitem);
          _salesList = (dataitem as List<dynamic>)
              .map((item) => SalesModel.fromJson(item))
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

  Future<void> searchSalesDetails(
      String salesMasterId, BuildContext context) async {
    try {
      final response = await HttpRequest.httpGetRequest(
          endPoint: "${HttpUrls.getSalesDataDetails}/$salesMasterId");

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final rawDataList = data['data'];

          // Handle nested list safely
          final salesMasterList = rawDataList[0];
          if (salesMasterList != null && salesMasterList.isNotEmpty) {
            final salesMaster = salesMasterList[0];
            final dataitem = salesMaster['sales_details'] ?? [];

            print('-------- $dataitem');

            _salesDetails = (dataitem as List<dynamic>)
                .map((item) => SalesItemModel(
                      itemId: item['Item_Id']?.toString() ?? '',
                      stockId: item['Stock_Id']?.toString() ?? '',
                      itemName: item['Item_Name']?.toString() ?? '',
                      categoryId: item['Category_Id']?.toString() ?? '',
                      categoryName: item['Category_Name']?.toString() ?? '',
                      unitId: item['Unit_Id']?.toString() ?? '',
                      unitName: item['Unit_Name']?.toString() ?? '',
                      quantity: (item['Quantity'] is int)
                          ? (item['Quantity'] as int).toDouble()
                          : double.tryParse(
                                  item['Quantity']?.toString() ?? '0') ??
                              0.0,
                      price: (item['Price'] is int)
                          ? (item['Price'] as int).toDouble()
                          : double.tryParse(item['Price']?.toString() ?? '0') ??
                              0.0,
                      amount: (item['Amount'] is int)
                          ? (item['Amount'] as int).toDouble()
                          : double.tryParse(
                                  item['Amount']?.toString() ?? '0') ??
                              0.0,
                      discount: (item['Discount'] is int)
                          ? (item['Discount'] as int).toDouble()
                          : double.tryParse(
                                  item['Discount']?.toString() ?? '0') ??
                              0.0,
                      discountPercentage: (item['Discount_Percentage'] is int)
                          ? (item['Discount_Percentage'] as int).toDouble()
                          : double.tryParse(
                                  item['Discount_Percentage']?.toString() ??
                                      '0') ??
                              0.0,
                      netValue: (item['Netvalue'] is int)
                          ? (item['Netvalue'] as int).toDouble()
                          : double.tryParse(
                                  item['Netvalue']?.toString() ?? '0') ??
                              0.0,
                      cgst: (item['CGST'] is int)
                          ? (item['CGST'] as int).toDouble()
                          : double.tryParse(item['CGST']?.toString() ?? '0') ??
                              0.0,
                      sgst: (item['SGST'] is int)
                          ? (item['SGST'] as int).toDouble()
                          : double.tryParse(item['SGST']?.toString() ?? '0') ??
                              0.0,
                      gst: (item['GST'] is int)
                          ? (item['GST'] as int).toDouble()
                          : double.tryParse(item['GST']?.toString() ?? '0') ??
                              0.0,
                      igst: (item['IGST'] is int)
                          ? (item['IGST'] as int).toDouble()
                          : double.tryParse(item['IGST']?.toString() ?? '0') ??
                              0.0,
                      gstAmount: (item['GST_Amount'] is int)
                          ? (item['GST_Amount'] as int).toDouble()
                          : double.tryParse(
                                  item['GST_Amount']?.toString() ?? '0') ??
                              0.0,
                      cgstAmount: (item['CGST_Amount'] is int)
                          ? (item['CGST_Amount'] as int).toDouble()
                          : double.tryParse(
                                  item['CGST_Amount']?.toString() ?? '0') ??
                              0.0,
                      sgstAmount: (item['SGST_Amount'] is int)
                          ? (item['SGST_Amount'] as int).toDouble()
                          : double.tryParse(
                                  item['SGST_Amount']?.toString() ?? '0') ??
                              0.0,
                      igstAmount: (item['IGST_Amount'] is int)
                          ? (item['IGST_Amount'] as int).toDouble()
                          : double.tryParse(
                                  item['IGST_Amount']?.toString() ?? '0') ??
                              0.0,
                      totalAmount: (item['Total_Amount'] is int)
                          ? (item['Total_Amount'] as int).toDouble()
                          : double.tryParse(
                                  item['Total_Amount']?.toString() ?? '0') ??
                              0.0,
                      hsnCode: item['HSNCode']?.toString() ?? '',
                    ))
                .toList();

            print('Parsed ${_salesDetails.length} items successfully');
            notifyListeners();
          } else {
            print('No sales master data found');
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

  Future<void> deleteSalesItem(BuildContext context, int salesMasterId) async {
    try {
      Loader.showLoader(context);
      final response = await HttpRequest.httpDeleteRequest(
        endPoint: '${HttpUrls.deleteSales}/$salesMasterId',
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['Sales_Master_Id_'] == -1) {
          Loader.stopLoader(context);
          alert(context,
              "You are attempting to delete a Sales entry \n that is currently in use!");
        } else {
          getSalesMaster(context);
          notifyListeners();

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Sales deleted successfully')),
          );
          Loader.stopLoader(context);
        }
      } else {
        Loader.stopLoader(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete Sales')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      Loader.stopLoader(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  void saveSales({
    required int editId,
    required BuildContext context,
    required var data,
  }) async {
    try {
      Loader.showLoader(context);

      print('Saving sales data: $data');

      final response = await HttpRequest.httpPostRequest(
        endPoint: HttpUrls.saveSales,
        bodyData: data,
      );

      if (response != null && response.statusCode == 200) {
        final responseData = response.data;
        print('Save sales response: $responseData');

        Loader.stopLoader(context);
        if (context.mounted) Navigator.pop(context);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sales saved successfully'),
          ),
        );
        getSalesMaster(context);
      } else {
        Loader.stopLoader(context);
        print('Save sales failed with status: ${response?.statusCode}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Server Error: ${response?.statusCode ?? 'Unknown'}'),
          ),
        );
      }
    } catch (e) {
      print('Exception occurred while saving sales: $e');
      Loader.stopLoader(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('An error occurred: ${e.toString()}'),
        ),
      );
    }
  }

  // ==================== ITEM DOCUMENTS ====================

  List<ItemDocumentModel> _itemDocuments = [];
  List<ItemDocumentModel> get itemDocuments => _itemDocuments;

  List<Map<String, dynamic>> _pendingItemFiles = [];
  List<Map<String, dynamic>> get pendingItemFiles => _pendingItemFiles;

  void clearPendingItemFiles() {
    _pendingItemFiles.clear();
    notifyListeners();
  }

  void removePendingItemFile(int index) {
    if (index >= 0 && index < _pendingItemFiles.length) {
      _pendingItemFiles.removeAt(index);
      notifyListeners();
    }
  }

  Future<void> getItemDocuments(int itemId, BuildContext context) async {
    try {
      _itemDocuments = [];
      notifyListeners();
      final response = await HttpRequest.httpGetRequest(
        endPoint: '${HttpUrls.getItemDocumentsByItemId}/?Item_Id=$itemId',
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        if (data['success'] == true && data['data'] is List) {
          _itemDocuments = (data['data'] as List)
              .map((e) => ItemDocumentModel.fromJson(e as Map<String, dynamic>))
              .where((e) => e.deleteStatus == 0)
              .toList();
        } else {
          _itemDocuments = [];
        }
      } else {
        _itemDocuments = [];
      }
    } catch (e) {
      debugPrint('getItemDocuments error: $e');
      _itemDocuments = [];
    } finally {
      notifyListeners();
    }
  }

  /// Pick files + upload to Cloudflare immediately (same helpers as documents)
  Future<void> pickAndUploadItemFiles({
    required int docTypeId,
    required String docTypeName,
    required BuildContext context,
  }) async {
    if (!kIsWeb) {
      await Permission.storage.request();
      await Permission.photos.request();
    }

    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: [
        'jpg',
        'jpeg',
        'png',
        'pdf',
        'doc',
        'docx',
        'xls',
        'xlsx',
        'csv'
      ],
    );

    if (result == null) return;

    try {
      Loader.showLoader(context);

      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? '0';

      for (var platformFile in result.files) {
        Uint8List? fileData;

        if (platformFile.bytes != null) {
          fileData = platformFile.bytes;
        } else if (platformFile.path != null) {
          fileData = await File(platformFile.path!).readAsBytes();
        }

        if (fileData == null) {
          print('Unable to read file data for ${platformFile.name}');
          continue;
        }

        String fileType = '';
        if (platformFile.bytes != null) {
          fileType = determineFileType(fileData);
        } else if (platformFile.path != null) {
          fileType =
              lookupMimeType(platformFile.path!, headerBytes: fileData) ?? '';
        }

        final String ext = platformFile.extension?.toLowerCase() ?? '';

        String type = 'image';
        String mimeType = 'image/jpeg';

        if (fileType == 'application/pdf' || ext == 'pdf') {
          type = 'pdf';
          mimeType = 'application/pdf';
        } else if (fileType.startsWith('image/') ||
            ['jpg', 'jpeg', 'png'].contains(ext)) {
          type = 'image';
          mimeType = 'image/${ext.isEmpty ? 'jpeg' : ext}';
        } else if (['doc', 'docx', 'xls', 'xlsx', 'csv'].contains(ext)) {
          type = 'document';
          mimeType = ext;
        } else {
          print('Unsupported file type: ${platformFile.name}');
          continue;
        }

        // Existing Cloudflare upload (same as documents)
        final String? uploadedPath = await CloudflareUpload.uploadToCloudflare(
          fileData,
          mimeType,
          userId,
          context,
        );

        if (uploadedPath != null && uploadedPath.isNotEmpty) {
          _pendingItemFiles.add({
            'name': platformFile.name,
            'type': type,
            'mimeType': mimeType,
            'filePath': HttpUrls.imgBaseUrl + uploadedPath,
            'docTypeId': docTypeId,
            'docTypeName': docTypeName,
          });
          print('File uploaded to Cloudflare: ${platformFile.name}');
        } else {
          Fluttertoast.showToast(msg: "Failed to upload ${platformFile.name}");
        }
      }
    } catch (e) {
      debugPrint('pickAndUploadItemFiles error: $e');
      Fluttertoast.showToast(msg: "An error occurred");
    } finally {
      if (context.mounted) {
        Loader.stopLoader(context);
      }
      notifyListeners();
    }
  }

  /// Save already-uploaded paths to Item API only
  Future<void> saveItemDocuments({
    required int itemId,
    required BuildContext context,
  }) async {
    if (_pendingItemFiles.isEmpty) {
      Fluttertoast.showToast(msg: "Pick at least one document");
      return;
    }

    try {
      Loader.showLoader(context);

      final documentsJson = _pendingItemFiles.map((f) {
        return {
          'Item_Document_Id': 0,
          'Document_Type_Id': f['docTypeId'] ?? 1,
          'File_Path': f['filePath'],
          'DeleteStatus': 0,
        };
      }).toList();

      final response = await HttpRequest.httpPostRequest(
        endPoint: HttpUrls.saveItemDocuments,
        bodyData: {
          'Item_Id': itemId,
          'Item_Documents_JSON': documentsJson,
        },
      );

      if (response != null && response.statusCode == 200) {
        clearPendingItemFiles();
        await getItemDocuments(itemId, context);

        Fluttertoast.showToast(msg: "Documents Uploaded Successfully");
        if (context.mounted) {
          Navigator.pop(context);
        }
      } else {
        Fluttertoast.showToast(msg: "Failed to save documents");
      }
    } catch (e) {
      debugPrint('saveItemDocuments error: $e');
      Fluttertoast.showToast(msg: "An error occurred during upload");
    } finally {
      if (context.mounted) {
      Loader.stopLoader(context);
      }
    }
  }

  Future<void> deleteItemDocument({
    required int documentId,
    required int itemId,
    required BuildContext context,
  }) async {
    try {
      Loader.showLoader(context);

      final response = await HttpRequest.httpDeleteRequest(
        endPoint: '${HttpUrls.deleteItemDocument}?Item_Document_Id=$documentId',
      );

      if (response != null && response.statusCode == 200) {
        await getItemDocuments(itemId, context);
        Fluttertoast.showToast(msg: "Document deleted");
        if (context.mounted) {
          Navigator.pop(context);
        }
      } else {
        Fluttertoast.showToast(msg: "Failed to delete document");
      }
    } catch (e) {
      debugPrint('deleteItemDocument error: $e');
      Fluttertoast.showToast(msg: "An error occurred");
    } finally {
      if (context.mounted) {
        Loader.stopLoader(context);
      }
    }
  }
}
