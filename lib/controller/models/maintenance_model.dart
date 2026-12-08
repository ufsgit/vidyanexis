class MaintenanceDate {
  // final String id; // ID as a String
  final String date; // Date of the maintenance in 'yyyy-MM-dd' format
  final int completed; // 1 if completed, else 0
  final String? imagePath;
  final String? technicianName;
  final String? serviceName;

  MaintenanceDate({
    // required this.id,
    required this.date,
    this.completed = 0,
    this.imagePath,
    this.technicianName,
    this.serviceName,
  });

  // Convert the object to a map (like JSON format)
  Map<String, dynamic> toJson() {
    return {
      // 'id': id,
      'Interval_Date': date,
      'Completed_Status': completed,
      if (technicianName != null) 'Technician_Name': technicianName,
      if (serviceName != null) 'Service_Number': serviceName,
    };
  }

  // Convert a JSON map to a MaintenanceDate object
  factory MaintenanceDate.fromJson(Map<String, dynamic> json) {
    return MaintenanceDate(
      // id: json['id']?.toString() ?? '0', // Now expect id to be a String
      date: json['Interval_Date']?.toString() ?? '',
      completed: int.tryParse((json['Completed_Status'] ?? 0).toString()) ?? 0,
      imagePath: json['File_Path']?.toString() ?? '',
      technicianName: json['Technician_Name']?.toString(),
      serviceName:
          (json['Service_Number'] ?? json['Service_Name'])?.toString(),
    );
  }
}
