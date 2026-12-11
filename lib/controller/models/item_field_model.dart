class ItemField {
  int? itemFieldsId;
  String? itemFieldsName;
  int? captionLoad;
  int? isVisibility;

  ItemField({
    this.itemFieldsId,
    this.itemFieldsName,
    this.captionLoad,
    this.isVisibility,
  });

  factory ItemField.fromJson(Map<String, dynamic> json) => ItemField(
        itemFieldsId: json["item_fields_id"] is int
            ? json["item_fields_id"]
            : int.tryParse(json["item_fields_id"]?.toString() ?? ''),
        itemFieldsName: json["item_fields_name"]?.toString(),
        captionLoad: json["caption_load"] is int
            ? json["caption_load"]
            : int.tryParse(json["caption_load"]?.toString() ?? ''),
        isVisibility: json["is_visibility"] is int
            ? json["is_visibility"]
            : int.tryParse(json["is_visibility"]?.toString() ?? ''),
      );

  Map<String, dynamic> toJson() => {
        "item_fields_id": itemFieldsId,
        "item_fields_name": itemFieldsName,
        "caption_load": captionLoad,
        "is_visibility": isVisibility,
      };
}
