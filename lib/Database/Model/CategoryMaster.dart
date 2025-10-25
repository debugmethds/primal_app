class CategoryMaster {
  int? sembastId;   // Local Sembast record key
  int? intId;       // Server ID (MySQL auto_increment)
  String categoryName;

  CategoryMaster({
    this.sembastId,
    this.intId,
    required this.categoryName,
  });

  Map<String, dynamic> toMap() {
    return {
      'intId': intId,
      'category_name': categoryName,
    };
  }

  factory CategoryMaster.fromMap(Map<String, dynamic> map) {
    return CategoryMaster(
      intId: map['intId'],
      categoryName: map['category_name'],
    );
  }
}
