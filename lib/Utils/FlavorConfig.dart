
import 'package:primal_app/Utils/UrlConfig.dart';

class FlavorConfig {
  static late UrlConfig _config;

  FlavorConfig(UrlConfig config) {
    _config = config;
  }

  static UrlConfig get env => _config;
}