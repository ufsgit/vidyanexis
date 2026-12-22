import 'package:vidyanexis/controller/models/added_multi_item.dart';
import 'package:vidyanexis/controller/models/commercial_item_model.dart';
import 'package:vidyanexis/controller/models/new_bill_of_material_model.dart';
import 'package:vidyanexis/controller/models/quotaion_list_model.dart';
import 'package:vidyanexis/controller/models/scope_of_work_model.dart';

class GetQuotationbyMasterIdmodel {
  final int quotationMasterId;
  final int customerId;
  final String entryDate;
  final String quotationNo;

  final String paymentTerms;
  final String paymentTermDescription;

  final String totalAmount;
  final String subsidyAmount;
  final int subsidyticked;
  final String discountAmount;
  final String netTotal;

  final String productName;

  final String workCompletionPercentage;
  final String onDeliveryPercentage;
  final String advancePercentage;

  final String warranty;
  final String termsAndConditions;

  final String ksebRegistrationFee;
  final String ksebFeasibilityFee;
  final String additionalStructure;
  final String ksebSystemPrice;
  final String ksebRegistrationFeeThreePhase;
  final String ksebFeasibilityFeeThreePhase;

  final String isConfirm;
  final String? orderNo;
  final String? orderDate;
  final String confirmedBy;

  final int quotationStatusId;
  final String quotationStatusName;
  final String activeStatus;

  final int createdBy;
  final String description;
  final String deleteStatus;
  final String createdByName;

  final String taxableAmount;
  final String gstAmount;
  final String gstPer;
  final String adCess;

  final List<QuotationDetail> quotationDetails;
  final List<BillOfMaterial> billOfMaterials;
  final List<NewBillOfMaterialItem> newBillOfMaterials;
  final List<ProductionChartModel> productionChart;
  final List<CommercialItemModel> commercialItems;
  final List<ScopeOfWorkModel> scopeOfWorkItems;

  final int quotationTypeId;
  final String quotationTypeName;
  final String cableStructure;
  final String cableType;
  final String cableShortCircuitTemp;
  final String cableStandard;
  final String cableConductorClass;
  final String cableMaterial;
  final String cableProtection;
  final String cableWarranty;
  final String cableTensileStrength;
  final String plantCapacity;
  final String moduleTechnologies;
  final String mountingStructureTechnologies;
  final String projectScheme;
  final String powerEvacuation;
  final String areaApproximate;
  final String solarPlantOutputConnection;
  final String scheme;
  final String validity;
  final String tendorNumber;
  final String paymentTermsName;
  final String incoTerms;
  final String shippingCharges;
  final String totalCgstAmount;
  final String totalSgstAmount;
  final String totalIgstAmount;
  final String otherTax;
  final String description2;
  final String description3;
  final String roundoff;
  final List<Map<String, dynamic>> quotationCustomFields;
  final List<StructureMaterial> structureMaterials;
  final int branchId;
  final String leadBranchName;
  final BranchDetails? branchDetails;
  final String purchaseTotal;
  final String itemId;
  final String profit;
  final String isProfitPercentage;
  final List<AddedMultiItem> multiItems;
  final double multipleItemsTotalAmount;
  final String rejectionReason;
  final int isRejected;
  final String? rejectedBy;
  final String? rejectedByName;

  GetQuotationbyMasterIdmodel({
    required this.quotationMasterId,
    required this.customerId,
    required this.entryDate,
    required this.quotationNo,
    required this.paymentTerms,
    required this.paymentTermDescription,
    required this.totalAmount,
    required this.subsidyAmount,
    required this.subsidyticked,
    required this.discountAmount,
    required this.netTotal,
    required this.productName,
    required this.workCompletionPercentage,
    required this.onDeliveryPercentage,
    required this.advancePercentage,
    required this.warranty,
    required this.termsAndConditions,
    required this.ksebRegistrationFee,
    required this.ksebFeasibilityFee,
    required this.additionalStructure,
    required this.ksebSystemPrice,
    required this.ksebFeasibilityFeeThreePhase,
    required this.ksebRegistrationFeeThreePhase,
    required this.isConfirm,
    this.orderNo,
    this.orderDate,
    required this.confirmedBy,
    required this.quotationStatusId,
    required this.quotationStatusName,
    required this.activeStatus,
    required this.createdBy,
    required this.description,
    required this.deleteStatus,
    required this.createdByName,
    required this.taxableAmount,
    required this.gstAmount,
    required this.gstPer,
    required this.adCess,
    required this.quotationDetails,
    required this.billOfMaterials,
    required this.productionChart,
    required this.quotationTypeId,
    required this.quotationTypeName,
    required this.cableStructure,
    required this.cableType,
    required this.cableShortCircuitTemp,
    required this.cableStandard,
    required this.cableConductorClass,
    required this.cableMaterial,
    required this.cableProtection,
    required this.cableWarranty,
    required this.cableTensileStrength,
    required this.plantCapacity,
    required this.moduleTechnologies,
    required this.mountingStructureTechnologies,
    required this.projectScheme,
    required this.powerEvacuation,
    required this.areaApproximate,
    required this.solarPlantOutputConnection,
    required this.scheme,
    required this.validity,
    required this.tendorNumber,
    required this.paymentTermsName,
    required this.incoTerms,
    required this.commercialItems,
    required this.shippingCharges,
    required this.totalCgstAmount,
    required this.totalSgstAmount,
    required this.totalIgstAmount,
    required this.otherTax,
    required this.scopeOfWorkItems,
    required this.description2,
    required this.description3,
    required this.roundoff,
    required this.quotationCustomFields,
    required this.structureMaterials,
    this.newBillOfMaterials = const [],
    required this.branchId,
    required this.leadBranchName,
    this.branchDetails,
    this.purchaseTotal = "0.0",
    this.itemId = "0",
    this.profit = "0",
    this.isProfitPercentage = "0",
    this.multiItems = const [],
    this.multipleItemsTotalAmount = 0.0,
    this.rejectionReason = "",
    this.isRejected = 0,
    this.rejectedBy,
    this.rejectedByName,
  });

  factory GetQuotationbyMasterIdmodel.fromJson(Map<String, dynamic> json) {
    return GetQuotationbyMasterIdmodel(
      quotationMasterId: toInt(json['Quotation_Master_Id']),
      customerId: toInt(json['Customer_Id']),
      entryDate: toStr(json['EntryDate']),
      quotationNo: toStr(json['Quotation_No']),
      paymentTerms: toStr(json['PaymentTerms']),
      paymentTermDescription: toStr(json['Payment_Term_Description']),
      totalAmount: toStr(json['TotalAmount']),
      subsidyAmount: toStr(json['Subsidy_Amount']),
      subsidyticked: toInt(json['Subsidyticked']),
      discountAmount: toStr(json['Discount_Amount']),
      netTotal: toStr(json['NetTotal']),
      productName: toStr(json['Product_Name']),
      advancePercentage: toStr(json['advance_percentage']),
      onDeliveryPercentage: toStr(json['onmaterialdelivery_percentage']),
      workCompletionPercentage: toStr(json['onWork_completetion_percentage']),
      warranty: toStr(json['Warranty']),
      termsAndConditions: toStr(json['Terms_And_Conditions']),
      ksebSystemPrice: toStr(json['System_Price_Excluding_KSEB_Paperwork']),
      ksebRegistrationFee: toStr(json['KSEB_Registration_Fees_KW']),
      ksebFeasibilityFee: toStr(json['KSEB_Feasibility_Study_Fees']),
      additionalStructure: toStr(json['Additional_Structure_Work']),
      isConfirm: toStr(json['Is_Confirm']),
      orderNo: json['Order_No']?.toString(),
      orderDate: json['Order_Date']?.toString(),
      confirmedBy: toStr(json['Confirmed_By']),
      quotationStatusId: toInt(json['Quotation_Status_Id']),
      quotationStatusName: toStr(json['Quotation_Status_Name']),
      activeStatus: toStr(json['Active_Status']),
      createdBy: toInt(json['Created_By']),
      description: toStr(json['Description']),
      deleteStatus: toStr(json['DeleteStatus']),
      createdByName: toStr(json['Created_By_Name']),
      taxableAmount: toStr(json['TaxableAmount']),
      gstAmount: toStr(json['TotalGSTAmount']),
      gstPer: toStr(json['TotalGSTPercent']),
      adCess: toStr(json['TotalAdCESS']),
      quotationDetails: (json['quotation_details'] as List? ?? [])
          .whereType<Map>()
          .map((e) => QuotationDetail.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      billOfMaterials: (json['bill_of_materials'] as List? ?? [])
          .whereType<Map>()
          .map((e) => BillOfMaterial.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      newBillOfMaterials: ((json['new_bill_of_materials'] ??
                  json['New_Bill_Of_Materials'] ??
                  json['bill_of_materials_new'] ??
                  json['new_bill_of_material']) as List? ??
              [])
          .whereType<Map>()
          .map((e) =>
              NewBillOfMaterialItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      productionChart: (json['production_chart'] as List? ?? [])
          .whereType<Map>()
          .map((e) => ProductionChartModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      quotationTypeId: toInt(json['QuotationTypeId']),
      quotationTypeName: toStr(json['QuotationTypeName']),
      cableStructure: toStr(json['CableStructure']),
      cableType: toStr(json['CableType']),
      cableShortCircuitTemp: toStr(json['CableShortCircuitTemp']),
      cableStandard: toStr(json['CableStandard']),
      cableConductorClass: toStr(json['CableConductorClass']),
      cableMaterial: toStr(json['CableMaterial']),
      cableProtection: toStr(json['CableProtection']),
      cableWarranty: toStr(json['CableWarranty']),
      cableTensileStrength: toStr(json['CableTensileStrength']),
      plantCapacity: toStr(json['PlantCapacity']),
      moduleTechnologies: toStr(json['ModuleTechnologies']),
      mountingStructureTechnologies:
          toStr(json['MountingStructureTechnologies']),
      projectScheme: toStr(json['ProjectScheme']),
      powerEvacuation: toStr(json['PowerEvacuation']),
      areaApproximate: toStr(json['AreaApproximate']),
      solarPlantOutputConnection: toStr(json['SolarPlantOutputConnection']),
      scheme: toStr(json['Scheme']),
      validity: toStr(json['Validity']),
      tendorNumber: toStr(json['TendorNumber']),
      paymentTermsName: toStr(json['Payment_Terms_Name']),
      incoTerms: toStr(json['IncoTerms']),
      commercialItems: (json['CommercialItems'] as List? ?? [])
          .whereType<Map>()
          .map((e) => CommercialItemModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      shippingCharges: toStr(json['Shipping_Charges']),
      totalCgstAmount: toStr(json['Total_CGST_Amount']),
      totalSgstAmount: toStr(json['Total_SGST_Amount']),
      totalIgstAmount: toStr(json['Total_IGST_Amount']),
      otherTax: toStr(json['totalOther_Tax']),
      scopeOfWorkItems: (json['ScopeOfWorkItems'] as List? ?? [])
          .whereType<Map>()
          .map((e) => ScopeOfWorkModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      description2: toStr(json['Description_2']),
      description3: toStr(json['Description_3']),
      roundoff: toStr(json['Roundoff']),
      quotationCustomFields: (json['quotation_custom_fields'] as List? ?? [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList(),
      structureMaterials: (json['structure_materials'] as List? ?? [])
          .whereType<Map>()
          .map((e) => StructureMaterial.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      branchId: toInt(json['Branch_Id']),
      leadBranchName: toStr(json['LeadBranchName']),
      branchDetails: json['branch_details'] is Map
          ? BranchDetails.fromJson(
              Map<String, dynamic>.from(json['branch_details'] as Map))
          : null,
      purchaseTotal: toStr(json['Purchase_Total'] ?? "0.0"),
      itemId: toStr(json['Item_Id'] ?? "0"),
      profit: toStr(json['Profit_Amount'] ?? "0.0"),
      isProfitPercentage: toStr(json['Is_Profit_Percentage'] ?? "0"),
      multiItems: (json['Multiple_Item_Material'] as List? ?? [])
          .whereType<Map>()
          .map((e) => AddedMultiItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      multipleItemsTotalAmount:
          toDouble(json['Multiple_Items_TotalAmount'] ?? 0.0),
      ksebFeasibilityFeeThreePhase:
          toStr(json['KSEB_Feasibility_Study_Fees_3Phase'] ?? "0.0"),
      ksebRegistrationFeeThreePhase:
          toStr(json['KSEB_Registration_Fees_3Phase'] ?? "0.0"),
      rejectionReason: toStr(json['rejection_reason'] ??
          json['Rejection_Reason'] ??
          json['reason'] ??
          json['Reason'] ??
          json['reject_reason'] ??
          json['Reject_Reason'] ??
          json['admin_remark'] ??
          json['Admin_Remark'] ??
          ""),
      isRejected: toInt(json['is_rejected'] ?? json['Is_rejected'] ?? json['Is_Rejected']),
      rejectedBy: json['rejected_by']?.toString() ?? json['Rejected_By']?.toString(),
      rejectedByName: json['rejected_by_name']?.toString() ?? json['Rejected_By_Name']?.toString(),
    );
  }
}

class BranchDetails {
  final int branchId;
  final String branchName;
  final String logo;
  final String email;
  final String phone;
  final String gstNo;
  final String address;
  final String pincode;
  final String bankName;
  final String ifscCode;
  final String panCardNo;
  final String contactPerson;
  final String bankAccountNo;
  final String bankHolderName;
  final String bankBranch;

  BranchDetails({
    required this.branchId,
    required this.branchName,
    required this.logo,
    required this.email,
    required this.phone,
    required this.gstNo,
    required this.address,
    required this.pincode,
    required this.bankName,
    required this.ifscCode,
    required this.panCardNo,
    required this.contactPerson,
    required this.bankAccountNo,
    required this.bankHolderName,
    required this.bankBranch,
  });

  factory BranchDetails.fromJson(Map<String, dynamic> json) {
    return BranchDetails(
      branchId: toInt(json['Branch_Id']),
      branchName: toStr(json['Branch_Name']),
      logo: toStr(json['logo']),
      email: toStr(json['email']),
      phone: toStr(json['phone']),
      gstNo: toStr(json['gst_no']),
      address: toStr(json['address']),
      pincode: toStr(json['pincode']),
      bankName: toStr(json['bank_name']),
      ifscCode: toStr(json['ifsc_code']),
      panCardNo: toStr(json['pan_card_no']),
      contactPerson: toStr(json['contact_person']),
      bankAccountNo: toStr(json['bank_account_no']),
      bankHolderName: toStr(json['bank_holder_name']),
      bankBranch: toStr(json['bank_branch']),
    );
  }
}

class QuotationDetail {
  double amount;
  dynamic itemId;
  String itemName;
  int quantity;
  double unitPrice;
  int quotationDetailsId;
  String MRP;
  double GST;
  double GSTPercent;
  double AdCESS;
  String Unit;
  String hsn;
  int AdditionalGSTRequired;

  QuotationDetail({
    required this.amount,
    required this.itemId,
    required this.itemName,
    required this.quantity,
    required this.unitPrice,
    required this.quotationDetailsId,
    required this.MRP,
    required this.GST,
    required this.GSTPercent,
    required this.AdCESS,
    required this.Unit,
    required this.hsn,
    this.AdditionalGSTRequired = 0,
  });

  factory QuotationDetail.fromJson(Map<String, dynamic> json) {
    return QuotationDetail(
      amount: toDouble(json['Amount']),
      itemId: json['ItemId'] ?? json['Item_Id'] ?? json['item_id'],
      itemName: toStr(json['ItemName']),
      quantity: toInt(json['Quantity']),
      unitPrice: toDouble(json['UnitPrice']),
      quotationDetailsId: toInt(json['Quotation_Details_Id']),
      MRP: toStr(json['MRP']),
      GST: toDouble(json['GST']),
      GSTPercent: toDouble(json['GSTPercent']),
      AdCESS: toDouble(json['AdCESS']),
      Unit: toStr(json['Unit']),
      hsn: toStr(json['HSN']),
      AdditionalGSTRequired: json['Additional_GST'] is num
          ? (json['Additional_GST'] as num).toInt()
          : toInt(json['Additional_GST']),
    );
  }
}

class BillOfMaterial {
  String make;
  String quantity;
  String invoiceNo;
  String distributor;
  int billOfMaterialsId;
  String itemsAndDescription;
  String uom;
  String price;
  String amount;
  String priceFrom;
  String priceTo;
  int? itemId;
  String? itemName;

  BillOfMaterial({
    required this.make,
    required this.quantity,
    required this.invoiceNo,
    required this.distributor,
    required this.billOfMaterialsId,
    required this.itemsAndDescription,
    this.uom = '',
    this.price = '',
    this.amount = '',
    this.priceFrom = '',
    this.priceTo = '',
    this.itemId,
    this.itemName,
  });

  factory BillOfMaterial.fromJson(Map<String, dynamic> json) {
    return BillOfMaterial(
      make: toStr(json['make']),
      quantity: toStr(json['Quantity']),
      invoiceNo: toStr(json['Invoice_No']),
      distributor: toStr(json['Distributor']),
      billOfMaterialsId: toInt(json['Bill_Of_Materials_Id']),
      itemsAndDescription: toStr(json['Items_And_Description']),
      uom: toStr(json['UOM']),
      price: toStr(json['Price']),
      amount: toStr(json['Amount']),
      priceFrom: toStr(json['Price_Range_From']),
      priceTo: toStr(json['Price_Range_To']),
      itemId: toInt(json['Item_Id'] ?? json['itemId']),
      itemName: toStr(json['Item_Name'] ?? json['itemName']),
    );
  }
}

class StructureMaterial {
  final int id;
  final String items;
  final String qty;
  final String brand;
  final String specification;

  StructureMaterial({
    required this.id,
    required this.items,
    required this.qty,
    required this.brand,
    required this.specification,
  });

  factory StructureMaterial.fromJson(Map<String, dynamic> json) {
    return StructureMaterial(
      id: toInt(json['id']),
      items: toStr(json['Items']),
      qty: toStr(json['Qty']),
      brand: toStr(json['Brand']),
      specification: toStr(json['Specification']),
    );
  }
}

double toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is int) return value.toDouble();
  if (value is double) return value;
  return double.tryParse(value.toString()) ?? 0.0;
}

String toStr(dynamic value) {
  if (value == null) return '';
  return value.toString();
}

int toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  return int.tryParse(value.toString()) ?? 0;
}
