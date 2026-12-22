class Item {
  int? ItemId;
  String ItemName;
  String Hsn;
  double UnitPrice;
  int Quantity;
  double Amount;
  String MRP;
  double GST;
  double GSTPercent;
  double AdCESS;
  String Unit;
  int AdditionalGSTRequired;
  String? priceRangeFrom;
  String? priceRangeTo;

  Item({
    this.ItemId,
    required this.ItemName,
    required this.Hsn,
    required this.UnitPrice,
    required this.Quantity,
    required this.MRP,
    required this.GST,
    required this.GSTPercent,
    required this.AdCESS,
    required this.Unit,
    required this.Amount,
    this.AdditionalGSTRequired = 0,
    this.priceRangeFrom,
    this.priceRangeTo,
  });

  Map<String, dynamic> toJson() {
    return {
      'ItemId': ItemId,
      'ItemName': ItemName,
      'HSN': Hsn,
      'UnitPrice': UnitPrice,
      'Quantity': Quantity,
      'MRP': MRP,
      'Amount': Amount,
      'GST': GST,
      'GSTPercent': GSTPercent,
      'AdCESS': AdCESS,
      'Unit': Unit,
      'Additional_GST': AdditionalGSTRequired,
      'Price_Range_From': priceRangeFrom,
      'Price_Range_To': priceRangeTo,
    };
  }

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      ItemId: json['ItemId'] is int
          ? json['ItemId']
          : int.tryParse(
              (json['ItemId'] ?? json['Item_Id'] ?? json['item_id'] ?? '')
                  .toString()),
      ItemName: json['ItemName'],
      Hsn: json['HSN']?.toString() ?? '',
      MRP: json['MRP']?.toString() ?? '',
      UnitPrice: json['UnitPrice'].toDouble(),
      Quantity: json['Quantity'],
      GST: json['GST'],
      GSTPercent: json['GSTPercent'],
      AdCESS: json['AdCESS'],
      Unit: json['Unit'],
      Amount: json['Amount'],
      AdditionalGSTRequired: _toFlagInt(json['Additional_GST']),
      priceRangeFrom: json['Price_Range_From']?.toString(),
      priceRangeTo: json['Price_Range_To']?.toString(),
    );
  }
}

int _toFlagInt(dynamic value) {
  if (value is bool) return value ? 1 : 0;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
