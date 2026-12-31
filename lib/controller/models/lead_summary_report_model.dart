class LeadSummaryRow {
  final int employeeId;
  final String employeeName;
  final Map<String, int> statusCounts;
  final int totalLeads;

  LeadSummaryRow({
    required this.employeeId,
    required this.employeeName,
    required this.statusCounts,
    required this.totalLeads,
  });

  factory LeadSummaryRow.fromJson(
    Map<String, dynamic> json,
    List<String> statusColumns,
  ) {
    final counts = <String, int>{};
    for (final col in statusColumns) {
      counts[col] = int.tryParse(json[col]?.toString() ?? '0') ?? 0;
    }
    return LeadSummaryRow(
      employeeId: int.tryParse(json['Employee_Id']?.toString() ?? '0') ?? 0,
      employeeName: json['Employee_Name']?.toString() ?? '',
      statusCounts: counts,
      totalLeads: int.tryParse(json['Total_Leads']?.toString() ?? '0') ?? 0,
    );
  }
}

class LeadSummaryReportData {
  final List<String> statusColumns;
  final List<LeadSummaryRow> rows;

  LeadSummaryReportData({
    required this.statusColumns,
    required this.rows,
  });

  factory LeadSummaryReportData.fromJsonList(List<dynamic> list) {
    const fixedKeys = {'Employee_Id', 'Employee_Name', 'Total_Leads'};
    final columns = <String>[];
    for (final item in list) {
      if (item is Map) {
        for (final key in item.keys) {
          final keyStr = key.toString();
          if (!fixedKeys.contains(keyStr) && !columns.contains(keyStr)) {
            columns.add(keyStr);
          }
        }
      }
    }

    final parsedRows = list
        .whereType<Map>()
        .map((e) => LeadSummaryRow.fromJson(
              Map<String, dynamic>.from(e),
              columns,
            ))
        .toList();

    return LeadSummaryReportData(
      statusColumns: columns,
      rows: parsedRows,
    );
  }
}
