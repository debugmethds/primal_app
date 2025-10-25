class CustomResponseModel {
  String? message;
  dynamic data;
  int? status;
  bool? error;

  CustomResponseModel({
    required this.message,
    required this.data,
    required this.status,
    required this.error,
  });

  factory CustomResponseModel.fromMap(Map<dynamic, dynamic> map) {
    return CustomResponseModel(
      message: map['message']?.toString(),
      data: map['data'],
      status: map['status'] is int ? map['status'] as int : (map['status'] != null ? int.tryParse(map['status'].toString()) : null),
      error: map['error'] is bool ? map['error'] as bool : (map['error'] != null ? (map['error'].toString().toLowerCase() == 'true') : null),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'message': message,
      'data': data,
      'status': status,
      'error': error,
    };
  }

  @override
  String toString() {
    return 'CustomResponseModel(message: $message, status: $status, error: $error, data: $data)';
  }
}
