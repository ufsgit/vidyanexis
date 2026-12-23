class AdvanceModel {
  final int advanceId;
  final int userId;
  final String userName;
  final String date;
  final String description;
  final double amount;

  AdvanceModel({
    this.advanceId = 0,
    this.userId = 0,
    this.userName = '',
    this.date = '',
    this.description = '',
    this.amount = 0.0,
  });

  factory AdvanceModel.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic val) {
      if (val == null) return 0;
      if (val is int) return val;
      return int.tryParse(val.toString()) ?? 0;
    }

    double parseDouble(dynamic val) {
      if (val == null) return 0.0;
      if (val is double) return val;
      if (val is int) return val.toDouble();
      return double.tryParse(val.toString()) ?? 0.0;
    }

    return AdvanceModel(
      advanceId: parseInt(
          json['Advance_Id'] ?? json['advance_id'] ?? json['Id'] ?? json['id']),
      userId: parseInt(json['User_Id'] ?? json['user_id']),
      userName: (json['User_Name'] ??
              json['user_name'] ??
              json['User_Details_Name'] ??
              '')
          .toString(),
      date: (json['Date'] ?? json['Advance_Date'] ?? json['advance_date'] ?? '')
          .toString(),
      description:
          (json['Description'] ?? json['description'] ?? json['Remark'] ?? '')
              .toString(),
      amount: parseDouble(json['Amount'] ?? json['amount']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Advance_Id': advanceId,
      'User_Id': userId,
      'User_Name': userName,
      'Date': date,
      'Description': description,
      'Amount': amount,
    };
  }
}
