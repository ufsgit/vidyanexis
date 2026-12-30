class LedgerReportModel {
  final int customerId;
  final String customerName;
  final String particular;
  final String date;
  final double dr;
  final double cr;

  LedgerReportModel({
    required this.customerId,
    required this.customerName,
    required this.particular,
    required this.date,
    required this.dr,
    required this.cr,
  });

  bool get isOpeningBalance =>
      particular.trim().toLowerCase() == 'opening balance';

  bool get isTotalRow => particular.trim().toLowerCase() == 'total';

  bool get isClosingBalance =>
      particular.trim().toLowerCase() == 'closing balance';

  bool get isSummaryRow =>
      isOpeningBalance || isTotalRow || isClosingBalance;

  factory LedgerReportModel.fromJson(Map<String, dynamic> json) {
    return LedgerReportModel(
      customerId: int.tryParse(json['Customer_Id']?.toString() ?? '0') ?? 0,
      customerName: json['Customer_Name']?.toString() ?? '',
      particular: json['Particular']?.toString() ?? '',
      date: json['Date']?.toString() ?? '',
      dr: double.tryParse(json['Dr']?.toString() ?? '0') ?? 0.0,
      cr: double.tryParse(json['Cr']?.toString() ?? '0') ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Customer_Id': customerId,
      'Customer_Name': customerName,
      'Particular': particular,
      'Date': date,
      'Dr': dr.toStringAsFixed(2),
      'Cr': cr.toStringAsFixed(2),
    };
  }
}
