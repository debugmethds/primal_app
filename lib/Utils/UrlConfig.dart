class UrlConfig {
  String baseUrl;
  final String name;

  UrlConfig._({
    required this.name,
    required this.baseUrl,
  }) {
    baseUrl = baseUrl;
  }

  String get appSuffix {
    if (name == "prod") return "";
    return " - $name".toUpperCase();
  }

  static UrlConfig uat = UrlConfig._(
      name: "UAT",
      baseUrl: "https://api-uat.lybl.com/gateway/",
     );

  static UrlConfig stage = UrlConfig._(
      name: "STAGE",
      baseUrl: "https://api-stage.lybl.com/gateway/",
    );

  static UrlConfig prod = UrlConfig._(
      name: "PROD",
      baseUrl: "https://api.lybl.com/gateway/",
     );

  @override
  String toString() {
    return "UrlConfig("
        "\n\tbaseUrl: $baseUrl,"
        "\n)";
  }
}
