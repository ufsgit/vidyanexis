import 'dart:convert';
import 'package:vidyanexis/utils/extensions.dart';

class SearchLeadModel {
  // ─────────────────── Core Fields ───────────────────
  final int customerId;
  final String customerName;
  final String contactNumber;
  final String contactPerson;
  final String email;
  final String address1;
  final String address2;
  final String address3;
  final String address4;
  final int followUpId;
  final String nextFollowUpDate;
  final int toUserId;
  final String toUserName;
  final int followUp;
  final int quotationCount;
  final int taskCount;
  final int requestCount;
  final int createdBy;
  final String createdByName;
  final String entryDate;
  final String leadDuration;
  final int statusId;
  final String statusName;
  final int byUserId;
  final String byUserName;
  final String consumerNo;
  final String subDistrict;
  final String village;
  final String section;
  final String subDivision;
  final String division;
  final String circle;
  final String connectedLoad;
  final String proposedKw;
  final String roofType;
  final String orderNo;
  final String description;
  final String remark;
  final int deleteStatus;
  final int lateFollowUp;
  final String colorCode;
  final String enquiryFor;
  final int enquirySourceId;
  final String enquirySourceName;
  final String totalProjectCost;
  final String commission;
  final String consumerName;
  final String contactNo;
  final String leadCode;
  final String leadCode2;
  final String priorityName;
  final String priorityId;
  final String priorityColor;
  final String amcDate;
  final String workCompletionDate;
  final String totalExpense;
  final String balanceAmount;

  String get amcDateDisplay {
    final trimmed = amcDate.trim();
    if (trimmed.isEmpty || trimmed == '-' || trimmed.toLowerCase() == 'null') {
      return '-';
    }
    final formatted = trimmed.toDayMonthYearFormat();
    if (formatted.isEmpty ||
        formatted == '-' ||
        formatted.toLowerCase() == 'null') {
      return '-';
    }
    return formatted;
  }

  String get workCompletionDateDisplay {
    final trimmed = workCompletionDate.trim();
    if (trimmed.isEmpty || trimmed == '-' || trimmed.toLowerCase() == 'null') {
      return '-';
    }
    final formatted = trimmed.toDayMonthYearFormat();
    if (formatted.isEmpty ||
        formatted == '-' ||
        formatted.toLowerCase() == 'null') {
      return '-';
    }
    return formatted;
  }

  String get displayPlace {
    if (address2.trim().isNotEmpty &&
        address2.trim() != 'null' &&
        address2.trim() != '0') {
      return address2.trim();
    }
    if (address1.trim().isNotEmpty &&
        address1.trim() != 'null' &&
        address1.trim() != '0') {
      return address1.trim();
    }
    if (address3.trim().isNotEmpty &&
        address3.trim() != 'null' &&
        address3.trim() != '0') {
      return address3.trim();
    }
    if (address4.trim().isNotEmpty &&
        address4.trim() != 'null' &&
        address4.trim() != '0') {
      return address4.trim();
    }
    if (subDistrict.trim().isNotEmpty &&
        subDistrict.trim() != 'null' &&
        subDistrict.trim() != '0') {
      return subDistrict.trim();
    }
    if (village.trim().isNotEmpty &&
        village.trim() != 'null' &&
        village.trim() != '0') {
      return village.trim();
    }
    return '-';
  }

  String getDisplayLeadCode(int leadCodeWithEnquiryCodePermission) {
    if (leadCode2.isNotEmpty) {
      return leadCode2;
    }
    return leadCode;
  }

  // ─────────────────── Additional Fields ───────────────────
  final int tp;
  final String address;
  final String phoneNumber;
  final dynamic isRegistered;
  final String registeredBy;
  final String registeredDate;
  final String registrationNo;
  final String customerCode;

  String get displayCustomerCode => customerCode;
  final int enquiryForId;
  final String stageId;
  final String stageName;
  final String sourceCategoryId;
  final String sourceCategoryName;
  final String districtId;
  final String departmentId;
  final String departmentName;
  final String referenceName;
  final String branchName;
  final int branchId;
  final int rowNo;
  final List<AudioFileLead> audioFiles;
  final List<CustomerCustomField> customFields;
  final String amount;

  String? appointmentDate;
  int? appointment;
  int? siteVisit;
  String? siteVisitDate;
  String? quoteProvidedDate;
  int? quoteProvidedToCustomer;
  String? revisitDate;
  int? revisitDone;
  int? leadTypeId;
  String? leadTypeName;
  String? age;
  String? peName;
  String? peId;
  String? creId;
  String? creName;
  String? location;
  String? locations;
  int? locationId;
  String? locationName;
  String? closedDate;
  String? latitude;
  String? longitude;
  String? mapLink;

  String get displayAddress {
    final List<String> parts = [
      address,
      address1,
      address2,
      address3,
    ].where((s) => s.isNotEmpty).toList();
    return parts.join(', ');
  }

  DateTime? get parsedCreationDate {
    final dateStr = entryDate.trim();
    if (dateStr.isEmpty || dateStr.toLowerCase() == 'null') return null;
    final parsed = DateTime.tryParse(dateStr);
    if (parsed != null) return parsed;
    try {
      if (dateStr.contains('/')) {
        final parts = dateStr.split(' ');
        final dateParts = parts[0].split('/');
        if (dateParts.length == 3) {
          int day = int.parse(dateParts[0]);
          int month = int.parse(dateParts[1]);
          int year = int.parse(dateParts[2]);
          return DateTime(year, month, day);
        }
      } else if (dateStr.contains('-')) {
        final parts = dateStr.split(' ');
        final dateParts = parts[0].split('-');
        if (dateParts.length == 3 && dateParts[0].length <= 2) {
          int day = int.parse(dateParts[0]);
          int month = int.parse(dateParts[1]);
          int year = int.parse(dateParts[2]);
          return DateTime(year, month, day);
        }
      }
    } catch (_) {}
    return null;
  }

  DateTime? get parsedRegistrationDate {
    final dateStr = (registeredDate ?? '').trim();
    if (dateStr.isEmpty || dateStr.toLowerCase() == 'null') return null;
    final parsed = DateTime.tryParse(dateStr);
    if (parsed != null) return parsed;
    try {
      if (dateStr.contains('/')) {
        final parts = dateStr.split(' ');
        final dateParts = parts[0].split('/');
        if (dateParts.length == 3) {
          int day = int.parse(dateParts[0]);
          int month = int.parse(dateParts[1]);
          int year = int.parse(dateParts[2]);
          return DateTime(year, month, day);
        }
      } else if (dateStr.contains('-')) {
        final parts = dateStr.split(' ');
        final dateParts = parts[0].split('-');
        if (dateParts.length == 3 && dateParts[0].length <= 2) {
          int day = int.parse(dateParts[0]);
          int month = int.parse(dateParts[1]);
          int year = int.parse(dateParts[2]);
          return DateTime(year, month, day);
        }
      }
    } catch (_) {}
    return null;
  }

  SearchLeadModel({
    required this.customerId,
    required this.customerName,
    required this.contactNumber,
    required this.contactPerson,
    required this.email,
    required this.address1,
    required this.address2,
    required this.address3,
    required this.address4,
    required this.followUpId,
    required this.nextFollowUpDate,
    required this.toUserId,
    required this.toUserName,
    required this.followUp,
    required this.quotationCount,
    required this.taskCount,
    required this.requestCount,
    required this.createdBy,
    required this.createdByName,
    required this.entryDate,
    required this.statusId,
    required this.statusName,
    required this.byUserId,
    required this.byUserName,
    required this.consumerNo,
    required this.subDistrict,
    required this.village,
    required this.section,
    required this.subDivision,
    required this.division,
    required this.circle,
    required this.connectedLoad,
    required this.proposedKw,
    required this.roofType,
    required this.orderNo,
    required this.description,
    required this.remark,
    required this.deleteStatus,
    required this.lateFollowUp,
    required this.colorCode,
    required this.enquiryFor,
    required this.enquirySourceId,
    required this.enquirySourceName,
    required this.tp,
    required this.address,
    required this.phoneNumber,
    required this.isRegistered,
    required this.registeredBy,
    required this.registeredDate,
    required this.registrationNo,
    this.customerCode = '',
    required this.enquiryForId,
    required this.stageId,
    required this.stageName,
    required this.sourceCategoryId,
    required this.sourceCategoryName,
    required this.districtId,
    required this.departmentId,
    required this.departmentName,
    required this.referenceName,
    required this.branchName,
    required this.branchId,
    required this.rowNo,
    required this.audioFiles,
    this.appointmentDate,
    this.appointment,
    this.siteVisit,
    this.siteVisitDate,
    this.quoteProvidedDate,
    this.quoteProvidedToCustomer,
    this.revisitDate,
    this.revisitDone,
    this.leadTypeId,
    this.leadTypeName,
    this.age,
    this.peName,
    this.peId,
    this.creId,
    this.creName,
    this.location,
    this.locations,
    this.locationId,
    this.locationName,
    this.closedDate,
    required this.totalProjectCost,
    required this.commission,
    required this.consumerName,
    required this.contactNo,
    required this.amount,
    required this.leadCode,
    this.leadCode2 = '',
    required this.leadDuration,
    required this.priorityName,
    required this.priorityId,
    required this.priorityColor,
    this.amcDate = '',
    this.workCompletionDate = '',
    this.latitude,
    this.longitude,
    this.mapLink,
    this.customFields = const [],
    this.totalExpense = '',
    this.balanceAmount = '',
  });

  factory SearchLeadModel.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    String parseString(dynamic value) => value?.toString() ?? '';

    return SearchLeadModel(
      customerId: parseInt(json['Customer_Id']),
      customerName: parseString(json['Customer_Name']),
      contactNumber: parseString(json['Contact_Number']),
      contactPerson: parseString(json['Contact_Person']),
      email: parseString(json['Email']),
      branchName: parseString(json['Branch_Name']),
      branchId: parseInt(json['branch_id'] ?? json['Branch_Id']),
      address1: parseString(json['Address1']),
      address2: parseString(json['Address2']),
      address3: parseString(json['Address3']),
      address4: parseString(json['Address4']),
      followUpId: parseInt(json['FollowUp_Id']),
      nextFollowUpDate: parseString(json['Next_FollowUp_date']),
      toUserId: parseInt(json['To_User_Id']),
      toUserName: parseString(json['To_User_Name']),
      followUp: parseInt(json['FollowUp']),
      quotationCount: parseInt(json['Quotation_Count']),
      taskCount: parseInt(json['Task_Count']),
      requestCount: parseInt(json['Request_Count']),
      createdBy: parseInt(json['Created_By']),
      createdByName: parseString(json['Created_By_Name']),
      entryDate: parseString(json['Entry_Date'] ??
          json['created_at'] ??
          json['createdAt'] ??
          json['created_date'] ??
          json['createdDate'] ??
          json['lead_created_date'] ??
          json['Entry_date']),
      statusId: parseInt(json['Status_Id']),
      statusName: parseString(json['Status_Name']),
      byUserId: parseInt(json['By_User_Id']),
      byUserName: parseString(json['By_User_Name']),
      consumerNo: parseString(json['Consumer_Number']),
      subDistrict: parseString(json['Sub_District']),
      village: parseString(json['Village']),
      section: parseString(json['Section']),
      subDivision: parseString(json['Sub_Division']),
      division: parseString(json['Division']),
      circle: parseString(json['Circle']),
      connectedLoad: parseString(json['Connected_Load']),
      proposedKw: parseString(json['Proposed_KW']),
      roofType: parseString(json['Roof_Type']),
      orderNo: parseString(json['Order_No']),
      description: parseString(json['Description']),
      remark: parseString(json['remark'] ?? json['Remark']),
      deleteStatus: parseInt(json['DeleteStatus']),
      lateFollowUp: parseInt(json['Late_Followup']),
      colorCode: parseString(json['Color_Code']),
      enquiryFor: parseString(json['Enquiry_For_Name']),
      enquirySourceId: parseInt(json['Enquiry_Source_Id']),
      enquirySourceName: parseString(json['Enquiry_Source_Name']),
      tp: json['tp'] != null ? parseInt(json['tp']) : 1,
      address: parseString(json['address'] ?? json['Address']),
      phoneNumber: parseString(json['Phone_Number']),
      isRegistered: json['Is_Registered'],
      registeredBy: parseString(json['Registered_By']),
      registeredDate: parseString(json['Registered_Date']),
      customerCode: parseString(
        json['Customer_Code'] ??
            json['Customer_code'] ??
            json['customer_code'],
      ),
      registrationNo: parseString(json['Registration_No']),
      enquiryForId: parseInt(json['Enquiry_For_Id']),
      stageId: parseString(json['Stage_Id']),
      stageName: parseString(json['Stage_Name']),
      sourceCategoryId: parseString(json['Source_Category_Id']),
      sourceCategoryName: parseString(json['Source_Category_Name']),
      districtId: parseString(json['District_Id']),
      departmentId: parseString(json['Department_Id']),
      departmentName: parseString(json['Department_Name']),
      referenceName: parseString(json['Reference_Name']),
      rowNo: parseInt(json['RowNo']),
      appointmentDate: json["Appointment_Date"]?.toString() ?? "",
      appointment: int.tryParse(json["Appointment"]?.toString() ?? "0") ?? 0,
      siteVisit: int.tryParse(json["Site_Visit"]?.toString() ?? "0") ?? 0,
      siteVisitDate: json["Site_Visit_Date"]?.toString() ?? "",
      quoteProvidedDate: json["Quote_Provided_Date"]?.toString() ?? "",
      quoteProvidedToCustomer:
          int.tryParse(json["Quote_Provided_To_Customer"]?.toString() ?? "0") ??
              0,
      revisitDate: json["Revisit_Date"]?.toString() ?? "",
      revisitDone: int.tryParse(json["Revisit_Done"]?.toString() ?? "0") ?? 0,
      leadTypeId: int.tryParse(json["Lead_Type_Id"]?.toString() ?? "0") ?? 0,
      leadTypeName: json["Lead_Type_Name"]?.toString(),
      age: json["Age"]?.toString(),
      peName: json["PE_Name"]?.toString(),
      peId: json["PE_Id"]?.toString(),
      creId: json["CRE_Id"]?.toString(),
      creName: json["CRE_Name"]?.toString(),
      location: parseString(json["location"]),
      locations: parseString(json["locations"]),
      locationId: parseInt(json["Location_Id"]),
      locationName: parseString(json["Location_Name"]),
      closedDate: json["Closed_Date"]?.toString() ?? "",
      latitude: json["latitude"]?.toString() ?? json["Latitude"]?.toString(),
      longitude: json["longitude"]?.toString() ?? json["Longitude"]?.toString(),
      mapLink: json["map_link"]?.toString() ?? json["mapLink"]?.toString(),
      audioFiles: (json['Audio_Files'] != null && json['Audio_Files'] is List)
          ? (json['Audio_Files'] as List<dynamic>)
              .map((item) => AudioFileLead.fromJson(item))
              .toList()
          : [],
      customFields: () {
        final rawCf = json['Custom_Fields'] ??
            json['custom_fields'] ??
            json['Custom_fields'] ??
            json['customFields'];
        if (rawCf == null) return <CustomerCustomField>[];
        if (rawCf is List) {
          return rawCf
              .map((item) => item is Map<String, dynamic>
                  ? CustomerCustomField.fromJson(item)
                  : (item is Map
                      ? CustomerCustomField.fromJson(
                          Map<String, dynamic>.from(item))
                      : CustomerCustomField()))
              .toList();
        }
        if (rawCf is String && rawCf.trim().startsWith('[')) {
          try {
            final decoded = jsonDecode(rawCf.trim());
            if (decoded is List) {
              return decoded
                  .map((item) => item is Map<String, dynamic>
                      ? CustomerCustomField.fromJson(item)
                      : (item is Map
                          ? CustomerCustomField.fromJson(
                              Map<String, dynamic>.from(item))
                          : CustomerCustomField()))
                  .toList();
            }
          } catch (_) {}
        }
        return <CustomerCustomField>[];
      }(),
      totalProjectCost: parseString(json['Total_Project_Cost']),
      commission: parseString(json['Commission']),
      consumerName: parseString(json['Consumer_Name']),
      contactNo: parseString(json['Contact_No']),
      amount: parseString(json['Amount']),
      leadCode: parseString(json['Lead_Code']),
      leadCode2: parseString(json['Lead_Code2'] ?? json['lead_code2']),
      leadDuration: parseString(json['Lead_Age_Days']),
      priorityName: parseString(json['Priority_Name']),
      priorityId: parseString(json['Priority_Id']),
      priorityColor: parseString(json['Priority_Color']),
      totalExpense: parseString(json['Total_Expense'] ??
          json['total_expense'] ??
          json['Total_expense'] ??
          json['totalExpense'] ??
          json['total_expense_amount']),
      balanceAmount: parseString(json['Balance_Amount']),
      amcDate: parseString(json['AMC_To_Date'] ??
          json['AMC_To_date'] ??
          json['AMC_Date'] ??
          json['AMC_date'] ??
          json['AMC_End_Date'] ??
          json['AMC_end_date'] ??
          json['AMC_Validity_Date'] ??
          json['AMC_validity_date'] ??
          json['AMC_Expiry_Date'] ??
          json['AMC_expiry_date'] ??
          json['amc_expiry_date'] ??
          json['AMC_Due_Date'] ??
          json['AMC_due_date'] ??
          json['amc_due_date'] ??
          json['To_Date'] ??
          json['to_date'] ??
          json['From_Date'] ??
          json['from_date'] ??
          json['AMC_From_Date'] ??
          json['AMC_From_date'] ??
          json['amc_to_date'] ??
          json['amc_date'] ??
          json['amc_end_date'] ??
          json['amc_validity_date'] ??
          json['amcToDate'] ??
          json['amcDate']),
      workCompletionDate: parseString(json['Work_Completion_Date'] ??
          json['work_completion_date'] ??
          json['Work_Completion_date'] ??
          json['Work Completion Date'] ??
          json['Work_completion_date'] ??
          json['work_completion_Date'] ??
          json['workCompletionDate'] ??
          json['WorkCompletionDate'] ??
          json['Completion_Date'] ??
          json['Completion_date'] ??
          json['Completion Date'] ??
          json['completion_date'] ??
          json['completionDate'] ??
          json['Completed_Date'] ??
          json['completed_date'] ??
          json['Work_Completed_Date'] ??
          json['work_completed_date'] ??
          json['Work_Completion_Date_'] ??
          json['work_completion_date_'] ??
          json['Work_completion'] ??
          json['work_completion'] ??
          (json['lead'] is Map
              ? (json['lead']['Work_Completion_Date'] ??
                  json['lead']['work_completion_date'])
              : null)),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Customer_Id': customerId,
      'Customer_Name': customerName,
      'Contact_Number': contactNumber,
      'Branch_Id': branchId,
      'Contact_Person': contactPerson,
      'Email': email,
      'Address1': address1,
      'Address2': address2,
      'Address3': address3,
      'Address4': address4,
      'FollowUp_Id': followUpId,
      'Next_FollowUp_date': nextFollowUpDate,
      'To_User_Id': toUserId,
      'To_User_Name': toUserName,
      'FollowUp': followUp,
      'Quotation_Count': quotationCount,
      'Task_Count': taskCount,
      'Request_Count': requestCount,
      'Created_By': createdBy,
      'Created_By_Name': createdByName,
      'Entry_Date': entryDate,
      'Status_Id': statusId,
      'Status_Name': statusName,
      'By_User_Id': byUserId,
      'By_User_Name': byUserName,
      'Consumer_Number': consumerNo,
      'Sub_District': subDistrict,
      'Village': village,
      'Section': section,
      'Sub_Division': subDivision,
      'Division': division,
      'Circle': circle,
      'Connected_Load': connectedLoad,
      'Proposed_KW': proposedKw,
      'Roof_Type': roofType,
      'Order_No': orderNo,
      'Description': description,
      'Remark': remark,
      'DeleteStatus': deleteStatus,
      'Late_Followup': lateFollowUp,
      'Color_Code': colorCode,
      'Enquiry_For_Name': enquiryFor,
      'Enquiry_Source_Id': enquirySourceId,
      'Enquiry_Source_Name': enquirySourceName,
      'tp': tp,
      'address': address,
      'Phone_Number': phoneNumber,
      'Is_Registered': isRegistered,
      'Registered_By': registeredBy,
      'Registered_Date': registeredDate,
      'Registration_No': registrationNo,
      'Customer_Code': customerCode,
      'Enquiry_For_Id': enquiryForId,
      'Stage_Id': stageId,
      'Stage_Name': stageName,
      'Source_Category_Id': sourceCategoryId,
      'Source_Category_Name': sourceCategoryName,
      'District_Id': districtId,
      'Department_Id': departmentId,
      'Department_Name': departmentName,
      'Reference_Name': referenceName,
      'Branch_Name': branchName,
      'RowNo': rowNo,
      "Appointment_Date": appointmentDate,
      "Appointment": appointment,
      "Site_Visit": siteVisit,
      "Site_Visit_Date": siteVisitDate,
      "Quote_Provided_Date": quoteProvidedDate,
      "Quote_Provided_To_Customer": quoteProvidedToCustomer,
      "Revisit_Date": revisitDate,
      "Revisit_Done": revisitDone,
      "Lead_Type_Id": leadTypeId,
      "Lead_Type_Name": leadTypeName,
      "Age": age,
      "PE_Name": peName,
      "PE_Id": peId,
      "CRE_Id": creId,
      "CRE_Name": creName,
      "location": location,
      "locations": locations,
      "Location_Id": locationId,
      "Location_Name": locationName,
      "Closed_Date": closedDate,
      'Audio_Files': audioFiles.map((item) => item.toJson()).toList(),
      'Custom_Fields': customFields.map((item) => item.toJson()).toList(),
      "Total_Project_Cost": totalProjectCost,
      "Commission": commission,
      "Consumer_Name": consumerName,
      "Contact_No": contactNo,
      "Amount": amount,
      "Lead_Code": leadCode,
      "Lead_Code2": leadCode2,
      "AMC_To_Date": amcDate,
      "Work_Completion_Date": workCompletionDate,
      "work_completion_date":
          workCompletionDate.isNotEmpty ? workCompletionDate : null,
    };
  }

  SearchLeadModel copyWith({
    int? customerId,
    String? customerName,
    String? contactNumber,
    String? contactPerson,
    String? email,
    String? address1,
    String? address2,
    String? address3,
    String? address4,
    int? followUpId,
    String? nextFollowUpDate,
    int? toUserId,
    String? toUserName,
    int? followUp,
    int? quotationCount,
    int? taskCount,
    int? requestCount,
    int? createdBy,
    String? createdByName,
    String? entryDate,
    int? statusId,
    String? statusName,
    int? byUserId,
    String? byUserName,
    String? consumerNo,
    String? subDistrict,
    String? village,
    String? section,
    String? subDivision,
    String? division,
    String? circle,
    String? connectedLoad,
    String? proposedKw,
    String? roofType,
    String? orderNo,
    String? description,
    String? remark,
    int? deleteStatus,
    int? lateFollowUp,
    String? colorCode,
    String? enquiryFor,
    int? enquirySourceId,
    String? enquirySourceName,
    int? tp,
    String? address,
    String? phoneNumber,
    dynamic isRegistered,
    String? registeredBy,
    String? registeredDate,
    String? registrationNo,
    String? customerCode,
    int? enquiryForId,
    String? stageId,
    String? stageName,
    String? sourceCategoryId,
    String? sourceCategoryName,
    String? districtId,
    String? departmentId,
    String? departmentName,
    String? referenceName,
    String? branchName,
    int? branchId,
    int? rowNo,
    String? appointmentDate,
    int? appointment,
    int? siteVisit,
    String? siteVisitDate,
    String? quoteProvidedDate,
    int? quoteProvidedToCustomer,
    String? revisitDate,
    int? revisitDone,
    int? leadTypeId,
    String? leadTypeName,
    String? age,
    String? peName,
    String? peId,
    String? creId,
    String? creName,
    String? location,
    String? locations,
    int? locationId,
    String? locationName,
    String? closedDate,
    String? totalProjectCost,
    String? commission,
    String? consumerName,
    String? contactNo,
    String? amount,
    String? leadCode,
    String? leadCode2,
    List<AudioFileLead>? audioFiles,
    List<CustomerCustomField>? customFields,
    String? leadDuration,
    String? priorityName,
    String? priorityId,
    String? priorityColor,
    String? amcDate,
    String? workCompletionDate,
    String? totalExpense,
    String? balanceAmount,
  }) {
    return SearchLeadModel(
      amount: amount ?? this.amount,
      leadCode: leadCode ?? this.leadCode,
      leadCode2: leadCode2 ?? this.leadCode2,
      audioFiles: audioFiles ?? this.audioFiles,
      customFields: customFields ?? this.customFields,
      leadDuration: leadDuration ?? this.leadDuration,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      contactNumber: contactNumber ?? this.contactNumber,
      contactPerson: contactPerson ?? this.contactPerson,
      email: email ?? this.email,
      address1: address1 ?? this.address1,
      address2: address2 ?? this.address2,
      branchId: branchId ?? this.branchId,
      address3: address3 ?? this.address3,
      address4: address4 ?? this.address4,
      followUpId: followUpId ?? this.followUpId,
      nextFollowUpDate: nextFollowUpDate ?? this.nextFollowUpDate,
      toUserId: toUserId ?? this.toUserId,
      toUserName: toUserName ?? this.toUserName,
      followUp: followUp ?? this.followUp,
      quotationCount: quotationCount ?? this.quotationCount,
      taskCount: taskCount ?? this.taskCount,
      requestCount: requestCount ?? this.requestCount,
      createdBy: createdBy ?? this.createdBy,
      createdByName: createdByName ?? this.createdByName,
      entryDate: entryDate ?? this.entryDate,
      statusId: statusId ?? this.statusId,
      statusName: statusName ?? this.statusName,
      byUserId: byUserId ?? this.byUserId,
      byUserName: byUserName ?? this.byUserName,
      consumerNo: consumerNo ?? this.consumerNo,
      subDistrict: subDistrict ?? this.subDistrict,
      village: village ?? this.village,
      section: section ?? this.section,
      subDivision: subDivision ?? this.subDivision,
      division: division ?? this.division,
      circle: circle ?? this.circle,
      connectedLoad: connectedLoad ?? this.connectedLoad,
      proposedKw: proposedKw ?? this.proposedKw,
      roofType: roofType ?? this.roofType,
      orderNo: orderNo ?? this.orderNo,
      description: description ?? this.description,
      remark: remark ?? this.remark,
      deleteStatus: deleteStatus ?? this.deleteStatus,
      lateFollowUp: lateFollowUp ?? this.lateFollowUp,
      colorCode: colorCode ?? this.colorCode,
      enquiryFor: enquiryFor ?? this.enquiryFor,
      enquirySourceId: enquirySourceId ?? this.enquirySourceId,
      enquirySourceName: enquirySourceName ?? this.enquirySourceName,
      tp: tp ?? this.tp,
      address: address ?? this.address,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      isRegistered: isRegistered ?? this.isRegistered,
      registeredBy: registeredBy ?? this.registeredBy,
      registeredDate: registeredDate ?? this.registeredDate,
      registrationNo: registrationNo ?? this.registrationNo,
      customerCode: customerCode ?? this.customerCode,
      enquiryForId: enquiryForId ?? this.enquiryForId,
      stageId: stageId ?? this.stageId,
      stageName: stageName ?? this.stageName,
      sourceCategoryId: sourceCategoryId ?? this.sourceCategoryId,
      sourceCategoryName: sourceCategoryName ?? this.sourceCategoryName,
      districtId: districtId ?? this.districtId,
      departmentId: departmentId ?? this.departmentId,
      departmentName: departmentName ?? this.departmentName,
      referenceName: referenceName ?? this.referenceName,
      branchName: branchName ?? this.branchName,
      rowNo: rowNo ?? this.rowNo,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      appointment: appointment ?? this.appointment,
      siteVisit: siteVisit ?? this.siteVisit,
      siteVisitDate: siteVisitDate ?? this.siteVisitDate,
      quoteProvidedDate: quoteProvidedDate ?? this.quoteProvidedDate,
      quoteProvidedToCustomer:
          quoteProvidedToCustomer ?? this.quoteProvidedToCustomer,
      revisitDate: revisitDate ?? this.revisitDate,
      revisitDone: revisitDone ?? this.revisitDone,
      leadTypeId: leadTypeId ?? this.leadTypeId,
      leadTypeName: leadTypeName ?? this.leadTypeName,
      age: age ?? this.age,
      peName: peName ?? this.peName,
      peId: peId ?? this.peId,
      creId: creId ?? this.creId,
      creName: creName ?? this.creName,
      location: location ?? this.location,
      locations: locations ?? this.locations,
      locationId: locationId ?? this.locationId,
      locationName: locationName ?? this.locationName,
      closedDate: closedDate ?? this.closedDate,
      totalProjectCost: totalProjectCost ?? this.totalProjectCost,
      commission: commission ?? this.commission,
      consumerName: consumerName ?? this.consumerName,
      contactNo: contactNo ?? this.contactNo,
      priorityName: priorityName ?? this.priorityName,
      priorityId: priorityId ?? this.priorityId,
      priorityColor: priorityColor ?? this.priorityColor,
      amcDate: amcDate ?? this.amcDate,
      workCompletionDate: workCompletionDate ?? this.workCompletionDate,
      totalExpense: totalExpense ?? this.totalExpense,
      balanceAmount: balanceAmount ?? this.balanceAmount,
    );
  }

  @override
  String toString() {
    return 'SearchLeadModel(${toJson().toString()})';
  }
}

class AudioFileLead {
  String? filePath;
  String? fileName;
  String? fileType;

  AudioFileLead({
    this.filePath,
    this.fileName,
    this.fileType,
  });

  // Factory constructor with null checks
  factory AudioFileLead.fromJson(Map<String, dynamic> json) {
    return AudioFileLead(
      filePath: json['File_Path']?.toString() ?? '',
      fileName: json['File_Name']?.toString() ?? '',
      fileType: json['File_Type']?.toString() ?? '',
    );
  }
  Map<String, dynamic> toJson() => {
        "File_Path": filePath,
        "File_Name": fileName,
        "File_Type": fileType,
      };
}

class CustomerCustomField {
  final int order;
  final String datavalue;
  final int customFieldId;
  final String customFieldName;

  CustomerCustomField({
    this.order = 0,
    this.datavalue = '',
    this.customFieldId = 0,
    this.customFieldName = '',
  });

  factory CustomerCustomField.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    String parseString(dynamic value) => value?.toString() ?? '';

    return CustomerCustomField(
      order: parseInt(json['order'] ?? json['Order']),
      datavalue: parseString(
          json['datavalue'] ?? json['data_value'] ?? json['DataValue']),
      customFieldId: parseInt(json['custom_field_id'] ??
          json['Custom_Field_Id'] ??
          json['customFieldId']),
      customFieldName: parseString(json['custom_field_name'] ??
          json['Custom_Field_Name'] ??
          json['customFieldName']),
    );
  }

  Map<String, dynamic> toJson() => {
        'order': order,
        'datavalue': datavalue,
        'custom_field_id': customFieldId,
        'custom_field_name': customFieldName,
      };
}
