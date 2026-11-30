class OverdueTaskStatusModel {
  final int? taskId;
  final int? taskMasterId;
  final int? customerId;
  final String? customerName;
  final int? taskTypeId;
  final String? taskTypeName;
  final int? taskStatusId;
  final String? taskStatusName;
  final int? toUserId;
  final String? toUserName;
  final int? createdBy;
  final String? entryDate;
  final int? duration;
  final int? totalDays;
  final int? overdueDays;
  final String? taskDate;
  final String? taskTime;
  final int? departmentId;
  final String? location;
  final int? priorityId;
  final String? remark;
  final Map<String, dynamic>? rawJson;

  OverdueTaskStatusModel({
    this.taskId,
    this.taskMasterId,
    this.customerId,
    this.customerName,
    this.taskTypeId,
    this.taskTypeName,
    this.taskStatusId,
    this.taskStatusName,
    this.toUserId,
    this.toUserName,
    this.createdBy,
    this.entryDate,
    this.duration,
    this.totalDays,
    this.overdueDays,
    this.taskDate,
    this.taskTime,
    this.departmentId,
    this.location,
    this.priorityId,
    this.remark,
    this.rawJson,
  });

  factory OverdueTaskStatusModel.fromJson(Map<String, dynamic> json) {
    int? parseInt(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      return int.tryParse(value.toString());
    }

    String? parseNullableString(dynamic value) {
      if (value == null) return null;
      final str = value.toString().trim();
      return str.isEmpty || str == 'null' ? null : str;
    }

    return OverdueTaskStatusModel(
      taskId: parseInt(json['Task_Id'] ?? json['task_id'] ?? json['TaskId']),
      taskMasterId: parseInt(
          json['Task_Master_Id'] ?? json['task_master_id'] ?? json['TaskMasterId']),
      customerId: parseInt(
          json['Customer_Id'] ?? json['customer_id'] ?? json['CustomerId']),
      customerName: parseNullableString(
          json['Customer_Name'] ?? json['customer_name'] ?? json['CustomerName']) ??
          '',
      taskTypeId: parseInt(
          json['Task_Type_Id'] ?? json['task_type_id'] ?? json['TaskTypeId']),
      taskTypeName: parseNullableString(
          json['Task_Type_Name'] ?? json['task_type_name'] ?? json['TaskTypeName']) ??
          '',
      taskStatusId: parseInt(
          json['Task_Status_Id'] ?? json['task_status_id'] ?? json['TaskStatusId']),
      taskStatusName: parseNullableString(json['Task_Status_Name'] ??
              json['task_status_name'] ??
              json['TaskStatusName']) ??
          '',
      toUserId:
          parseInt(json['To_User_Id'] ?? json['to_user_id'] ?? json['ToUserId']),
      toUserName: parseNullableString(
          json['To_User_Name'] ?? json['to_user_name'] ?? json['ToUserName']) ??
          '',
      createdBy:
          parseInt(json['Created_By'] ?? json['created_by'] ?? json['CreatedBy']),
      entryDate: parseNullableString(
          json['Entry_Date'] ?? json['entry_date'] ?? json['EntryDate']) ??
          '',
      duration: parseInt(json['Duration'] ?? json['duration']),
      totalDays: parseInt(
          json['Total_Days'] ?? json['total_days'] ?? json['TotalDays']),
      overdueDays: parseInt(
          json['Overdue_Days'] ?? json['overdue_days'] ?? json['OverdueDays']),
      taskDate: parseNullableString(
          json['Task_Date'] ?? json['task_date'] ?? json['TaskDate']) ??
          '',
      taskTime: parseNullableString(
          json['Task_Time'] ?? json['task_time'] ?? json['TaskTime']) ??
          '',
      departmentId: parseInt(
          json['Department_Id'] ?? json['department_id'] ?? json['DepartmentId']),
      location: parseNullableString(json['Location'] ?? json['location']),
      priorityId: parseInt(
          json['Priority_Id'] ?? json['priority_id'] ?? json['PriorityId']),
      remark: parseNullableString(json['Remark'] ?? json['remark']),
      rawJson: json,
    );
  }
}

