import 'package:primal_app/Utils/FlavorConfig.dart';

class ApiEndPoints {
  // static final String baseUrl = FlavorConfig.env.baseUrl;
  // static const String baseUrl = "http://192.168.1.43:3008";
  static const String baseUrl = "https://qualityapp-a3f7d9hvg6atfqf0.centralindia-01.azurewebsites.net";
  // static const String baseUrl = "https://7be35e5da62d.ngrok-free.app";
  static final String envName = FlavorConfig.env.name;

  static const String loginEndPoint = "${baseUrl}/api/login";
  static const String syncAllEndPoint = "${baseUrl}/api/sync/syncAllData";
  static const String pushAllEndPoint = "${baseUrl}/api/sync/syncUploadData";
  static const String pushImagesEndPoint = "${baseUrl}/upload/uploadNC";



}
