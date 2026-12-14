import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/controller/models/search_leads_model.dart';

class TaskReportModel {
  final int taskId;
  final int taskMasterId;
  final String description;
  final String entryDate;
  final int taskStatusId;
  final String taskStatusName;
  final int toUserId;
  final int customerId;
  final int enquiryForId;
  final String enquiryForName;
  final int createdBy;
  final int taskTypeId;
  final String taskTypeName;
  final String taskTypeColor;
  final Color? parsedTaskTypeColor;
  final int locationTracking;
  final String location;
  final String locationName;
  final String latitude;
  final String longitude;

  final String taskDate;
  final String taskTime;
  final String? completionDate;
  final String? completionTime;
  final int deleteStatus;
  final String customerName;
  final String mobile;
  String toUserName;
  final String address1;
  final String address2;
  final String address3;
  final String address4;
  final Color? colorCode;
  final String taskName;
  final String taskDetail;
  final String userDetailsName;
  final String taskDuration;
  final String taskStartDate;
  final String taskEndDate;
  final bool isRepeating;
  final int userDetailsId;
  final String? nextFollowupDate;
  final String? leadCode;
  final String priorityName;
  final String priorityId;
  final String priorityColor;
  final String consumerNo;
  final String leadDuration;
  final String overdue;
  final String isLead;
  final String remark;
  final String consumerName;
  final String projectCapacity;
  final String quotationAmount;
  final String siteEngineer;
  final String bankNameBranch;
  final List<CustomerCustomField> customFields;
  final Map<String, dynamic>? rawJson;

  DateTime? get parsedCreationDate {
    final dateStr = entryDate.trim();
    if (dateStr.isEmpty || dateStr.toLowerCase() == 'null') return null;
    final parsed = DateTime.tryParse(dateStr);
    if (parsed != null) return parsed;
    try {
      int hour = 0, minute = 0, second = 0;
      if (dateStr.contains(' ')) {
        final spaceParts = dateStr.split(' ');
        if (spaceParts.length > 1) {
          final timeParts = spaceParts[1].split(':');
          if (timeParts.isNotEmpty) hour = int.tryParse(timeParts[0]) ?? 0;
          if (timeParts.length > 1) minute = int.tryParse(timeParts[1]) ?? 0;
          if (timeParts.length > 2) second = int.tryParse(timeParts[2]) ?? 0;
        }
      }
      if (dateStr.contains('/')) {
        final parts = dateStr.split(' ');
        final dateParts = parts[0].split('/');
        if (dateParts.length == 3) {
          int day = int.parse(dateParts[0]);
          int month = int.parse(dateParts[1]);
          int year = int.parse(dateParts[2]);
          return DateTime(year, month, day, hour, minute, second);
        }
      } else if (dateStr.contains('-')) {
        final parts = dateStr.split(' ');
        final dateParts = parts[0].split('-');
        if (dateParts.length == 3) {
          if (dateParts[0].length == 4) {
            int year = int.parse(dateParts[0]);
            int month = int.parse(dateParts[1]);
            int day = int.parse(dateParts[2]);
            return DateTime(year, month, day, hour, minute, second);
          } else {
            int day = int.parse(dateParts[0]);
            int month = int.parse(dateParts[1]);
            int year = int.parse(dateParts[2]);
            return DateTime(year, month, day, hour, minute, second);
          }
        }
      }
    } catch (_) {}
    return null;
  }

  TaskReportModel({
    required this.taskId,
    required this.locationTracking,
    required this.location,
    required this.locationName,
    required this.latitude,
    required this.longitude,
    required this.taskMasterId,
    required this.description,
    required this.entryDate,
    required this.taskStatusId,
    required this.taskStatusName,
    required this.toUserId,
    required this.customerId,
    required this.enquiryForId,
    required this.enquiryForName,
    required this.createdBy,
    required this.taskTypeId,
    required this.taskTypeName,
    this.taskTypeColor = '',
    this.parsedTaskTypeColor,
    required this.taskDate,
    required this.taskTime,
    this.completionDate,
    this.completionTime,
    required this.deleteStatus,
    required this.customerName,
    required this.mobile,
    required this.toUserName,
    required this.address1,
    required this.address2,
    required this.address3,
    required this.address4,
    this.colorCode,
    required this.taskName,
    required this.taskDetail,
    required this.userDetailsName,
    required this.taskDuration,
    required this.taskStartDate,
    required this.taskEndDate,
    required this.isRepeating,
    required this.userDetailsId,
    this.nextFollowupDate,
    this.leadCode,
    required this.priorityName,
    required this.priorityId,
    required this.priorityColor,
    required this.consumerNo,
    required this.leadDuration,
    required this.overdue,
    this.isLead = '0',
    this.remark = '',
    this.consumerName = '',
    this.projectCapacity = '',
    this.quotationAmount = '',
    this.siteEngineer = '',
    this.bankNameBranch = '',
    this.customFields = const [],
    this.rawJson,
  });

  factory TaskReportModel.fromJson(Map<String, dynamic> json) {
    String parseString(dynamic value) => value?.toString() ?? '';
    return TaskReportModel(
      taskId: json['Task_Id'] ?? json['task_id'] ?? json['taskId'] ?? 0,
      taskMasterId: json['Task_Master_Id'] ??
          json['task_master_id'] ??
          json['taskMasterId'] ??
          0,
      locationTracking: json["Location_Tracking"] ?? 0,
      latitude: parseString(json['Latitude'] ?? json['latitude']),
      longitude: parseString(json['Longitude'] ?? json['longitude']),
      location: () {
        String lat = parseString(json['Latitude'] ?? json['latitude']);
        String lng = parseString(json['Longitude'] ?? json['longitude']);
        String loc = [
              json['Location_Name'],
              json['location_name'],
              json['Location'],
              json['location'],
              json['Address'],
              json['address']
            ]
                .firstWhere(
                    (val) =>
                        val != null &&
                        val.toString().trim().isNotEmpty &&
                        val.toString().trim() != 'null' &&
                        val.toString().trim() != 'Unknown Location',
                    orElse: () => '')
                ?.toString() ??
            '';

        if (loc.isEmpty) {
          if (lat.isNotEmpty &&
              lng.isNotEmpty &&
              lat != '0.0' &&
              lng != '0.0' &&
              lat != '0' &&
              lng != '0') {
            return '$lat,$lng';
          }
        }
        return loc;
      }(),
      locationName: () {
        String loc = [
              json['Location_Name'],
              json['location_name'],
              json['Location'],
              json['location'],
              json['Address'],
              json['address']
            ]
                .firstWhere(
                    (val) =>
                        val != null &&
                        val.toString().trim().isNotEmpty &&
                        val.toString().trim() != 'null' &&
                        val.toString().trim() != 'Unknown Location',
                    orElse: () => '')
                ?.toString() ??
            '';
        return loc;
      }(),
      description: json['Description'] ?? '',
      remark: (json['Remarks'] ?? json['Remark'] ?? '').toString(),
      entryDate: (json['Entry_Date'] ??
                  json['created_at'] ??
                  json['createdAt'] ??
                  json['created_date'] ??
                  json['createdDate'] ??
                  json['Entry_date'])
              ?.toString() ??
          '',
      taskStatusId: json['Task_Status_Id'] ??
    json['taskStatusId'] ??
    json['Status_Id'] ??
    json['status_id'] ??
    0,
taskStatusName: json['Task_Status_Name'] ??
    json['taskStatusName'] ??
    json['Status_Name'] ??
    json['status_name'] ??
    json['TaskStatusName'] ??
    'Unknown',
      toUserId: json['To_User_Id'] ?? 0,
      customerId: json['Customer_Id'] ?? 0,
      enquiryForId: json['Enquiry_For_Id'] ?? 0,
      enquiryForName: json['Enquiry_For_Name'] ?? '',
      createdBy: json['Created_By'] ?? 0,
      taskTypeId: json['Task_Type_Id'] ?? 0,
      taskTypeName: json['Task_Type_Name'] ?? '',
      taskTypeColor: parseString(json['Task_Type_Color'] ??
          json['task_type_color'] ??
          json['TaskTypeColor']),
      parsedTaskTypeColor: (json['Task_Type_Color'] != null &&
              json['Task_Type_Color'].toString().isNotEmpty &&
              json['Task_Type_Color'].toString() != 'null')
          ? AppColors.parseColor(json['Task_Type_Color'].toString())
          : (json['task_type_color'] != null &&
                  json['task_type_color'].toString().isNotEmpty &&
                  json['task_type_color'].toString() != 'null')
              ? AppColors.parseColor(json['task_type_color'].toString())
              : null,
      taskDate: json['Task_Date'] ?? '',
      taskTime: json['Task_Time'] ?? '',
      completionDate: json['Completion_Date'] as String?,
      completionTime: json['Completion_Time'] as String?,
      deleteStatus: json['DeleteStatus'] ?? 0,
      customerName: parseString(json['Customer_Name']),
      mobile: parseString(json['Customer_Contact'] ??
          json['customer_contact'] ??
          json['Customer_Contact_No'] ??
          json['Customer_Phone_Number'] ??
          json['Customer_Mobile'] ??
          json['customer_mobile'] ??
          json['Customer_Phone'] ??
          json['customer_phone'] ??
          json['Phone_Number'] ??
          json['phone_number'] ??
          json['Contact_Number'] ??
          json['contact_number'] ??
          json['Contact_No'] ??
          json['contact_no'] ??
          json['Mobile_No'] ??
          json['mobile_no'] ??
          json['Mobile_Number'] ??
          json['mobile_number'] ??
          json['Mobile'] ??
          json['mobile'] ??
          json['Phone'] ??
          json['phone']),
      address1: parseString(json['Address1']),
      address2: json['Address2'] ?? '',
      address3: json['Address3'] ?? '',
      address4: json['Address4'] ?? '',
      toUserName: (json['To_User_Name'] ?? json['User_Details_Name'] ?? '').toString(),
      colorCode: json["Color_Code"] == null
          ? Colors.black
          : AppColors.parseColor(json["Color_Code"]),
      taskName: json['Task_Name'] ?? '',
      taskDetail: json['Task_Detail'] ?? '',
      userDetailsName: json['User_Details_Name'] ?? '',
      taskDuration: json['Task_Duration'] ?? '',
      taskStartDate: json['Task_Start_Date'] ?? '',
      taskEndDate: json['Task_End_Date'] ?? '',
      isRepeating: json['Is_Repeating'] ?? false,
      userDetailsId: json['User_Details_Id'] ?? 0,
      nextFollowupDate: json['next_followup_date'],
      leadCode: json['Lead_Code'],
      priorityName: json['Priority_Name']?.toString() ?? '',
      priorityId: json['Priority_Id']?.toString() ?? '',
      priorityColor: json['Priority_Color']?.toString() ?? '',
      consumerNo: (json['consumer_number'] ?? json['Consumer_Number'] ?? json['consumer_no'] ?? json['Consumer_No'] ?? '').toString(),
      leadDuration: json['Lead_Age_Days']?.toString() ?? '',
      overdue: json['Overdue']?.toString() ?? '',
      isLead: json['Is_Lead']?.toString() ?? '0',
      consumerName: (json['Consumer_Name'] ?? json['consumer_name'] ?? '').toString(),
      projectCapacity: (json['Project_Capacity'] ?? json['project_capacity'] ?? json['Capacity'] ?? json['capacity'] ?? '').toString(),
      quotationAmount: (json['Quotation_Amount'] ?? json['quotation_amount'] ?? json['Total_Amount'] ?? json['total_amount'] ?? '').toString(),
      siteEngineer: (json['Site_Engineer'] ?? json['site_engineer'] ?? json['Site_Engineer_Name'] ?? json['site_engineer_name'] ?? '').toString(),
      bankNameBranch: (json['Bank_Name'] ?? json['bank_name'] ?? json['Bank_Name_Branch'] ?? json['bank_name_branch'] ?? json['Bank_Branch'] ?? json['bank_branch'] ?? '').toString(),
      customFields: () {
        final rawCf = json['custom_fields'] ??
            json['Custom_Fields'] ??
            json['Custom_fields'] ??
            json['customFields'] ??
            json['show_custom_fields'] ??
            json['show_custom_field'] ??
            json['Show_Custom_Fields'];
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
      rawJson: json,
    );
  }

  TaskReportModel copyWith({
    int? taskStatusId,
    String? taskStatusName,
    Color? colorCode,
    String? nextFollowupDate,
  }) {
    return TaskReportModel(
      taskId: taskId,
      locationTracking: locationTracking,
      location: location,
      locationName: locationName,
      latitude: latitude,
      longitude: longitude,
      taskMasterId: taskMasterId,
      description: description,
      entryDate: entryDate,
      taskStatusId: taskStatusId ?? this.taskStatusId,
      taskStatusName: taskStatusName ?? this.taskStatusName,
      toUserId: toUserId,
      customerId: customerId,
      enquiryForId: enquiryForId,
      enquiryForName: enquiryForName,
      createdBy: createdBy,
      taskTypeId: taskTypeId,
      taskTypeName: taskTypeName,
      taskTypeColor: taskTypeColor,
      parsedTaskTypeColor: parsedTaskTypeColor,
      taskDate: taskDate,
      taskTime: taskTime,
      completionDate: completionDate,
      completionTime: completionTime,
      deleteStatus: deleteStatus,
      customerName: customerName,
      mobile: mobile,
      toUserName: toUserName,
      address1: address1,
      address2: address2,
      address3: address3,
      address4: address4,
      colorCode: colorCode ?? this.colorCode,
      taskName: taskName,
      taskDetail: taskDetail,
      userDetailsName: userDetailsName,
      taskDuration: taskDuration,
      taskStartDate: taskStartDate,
      taskEndDate: taskEndDate,
      isRepeating: isRepeating,
      userDetailsId: userDetailsId,
      nextFollowupDate: nextFollowupDate ?? this.nextFollowupDate,
      leadCode: leadCode,
      priorityName: priorityName,
      priorityId: priorityId,
      priorityColor: priorityColor,
      consumerNo: consumerNo,
      leadDuration: leadDuration,
      overdue: overdue,
      isLead: isLead,
      remark: remark,
      consumerName: consumerName,
      projectCapacity: projectCapacity,
      quotationAmount: quotationAmount,
      siteEngineer: siteEngineer,
      bankNameBranch: bankNameBranch,
      customFields: customFields,
      rawJson: rawJson,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Task_Id': taskId,
      'Task_Master_Id': taskMasterId,
      'Location': location,
      'Location_Name': locationName,
      'Latitude': latitude,
      'Longitude': longitude,
      'Description': description,
      'Entry_Date': entryDate,
      'Task_Status_Id': taskStatusId,
      'Task_Status_Name': taskStatusName,
      'To_User_Id': toUserId,
      'Customer_Id': customerId,
      'Enquiry_For_Id': enquiryForId,
      'Enquiry_For_Name': enquiryForName,
      'Created_By': createdBy,
      'Task_Type_Id': taskTypeId,
      'Task_Type_Name': taskTypeName,
      'Task_Type_Color': taskTypeColor,
      'Task_Date': taskDate,
      'Task_Time': taskTime,
      'Completion_Date': completionDate,
      'Completion_Time': completionTime,
      'DeleteStatus': deleteStatus,
      'Customer_Name': customerName,
      'Contact_Number': mobile,
      'Address1': address1,
      'Address2': address2,
      'Address3': address3,
      'Address4': address4,
      'To_User_Name': toUserName,
      'next_followup_date': nextFollowupDate,
    };
  }
}
