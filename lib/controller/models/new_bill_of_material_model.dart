class NewBillOfMaterialItem {
  int? itemId;
  String itemName;
  int? brandId;
  String brandName;
  int? specificationId;
  String specificationName;
  String quantity;
  int deleteStatus;

  NewBillOfMaterialItem({
    this.itemId,
    required this.itemName,
    this.brandId,
    required this.brandName,
    this.specificationId,
    required this.specificationName,
    required this.quantity,
    this.deleteStatus = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'Item_Id': itemId ?? 0,
      'Item_Name': itemName,
      'Brand_Id': brandId ?? 0,
      'Brand_Name': brandName,
      'Specification_Id': specificationId ?? 0,
      'Specification_Name': specificationName,
      'Quantity': quantity,
      'DeleteStatus': deleteStatus,
    };
  }

  factory NewBillOfMaterialItem.fromJson(Map<String, dynamic> json) {
    return NewBillOfMaterialItem(
      itemId: json['Item_Id'] is int
          ? json['Item_Id']
          : int.tryParse(json['Item_Id']?.toString() ??
              json['item_id']?.toString() ??
              ''),
      itemName: (json['Item_Name'] ?? json['item_name'] ?? '').toString(),
      brandId: json['Brand_Id'] is int
          ? json['Brand_Id']
          : int.tryParse(json['Brand_Id']?.toString() ??
              json['brand_id']?.toString() ??
              ''),
      brandName: (json['Brand_Name'] ?? json['brand_name'] ?? '').toString(),
      specificationId: json['Specification_Id'] is int
          ? json['Specification_Id']
          : int.tryParse(json['Specification_Id']?.toString() ??
              json['specification_id']?.toString() ??
              ''),
      specificationName: (json['Specification_Name'] ??
              json['specification_name'] ??
              '')
          .toString(),
      quantity: (json['Quantity'] ?? json['quantity'] ?? '').toString(),
      deleteStatus: json['DeleteStatus'] is int
          ? json['DeleteStatus']
          : int.tryParse(json['DeleteStatus']?.toString() ??
                  json['delete_status']?.toString() ??
                  '0') ??
              0,
    );
  }

  NewBillOfMaterialItem copyWith({
    int? itemId,
    String? itemName,
    int? brandId,
    String? brandName,
    int? specificationId,
    String? specificationName,
    String? quantity,
    int? deleteStatus,
  }) {
    return NewBillOfMaterialItem(
      itemId: itemId ?? this.itemId,
      itemName: itemName ?? this.itemName,
      brandId: brandId ?? this.brandId,
      brandName: brandName ?? this.brandName,
      specificationId: specificationId ?? this.specificationId,
      specificationName: specificationName ?? this.specificationName,
      quantity: quantity ?? this.quantity,
      deleteStatus: deleteStatus ?? this.deleteStatus,
    );
  }
}
