class AppVersionConfig {
  final String androidMinVersion;
  final String iosMinVersion;
  final bool forceUpdate;
  final String message;
  final String androidStoreUrl;
  final String iosStoreUrl;

  const AppVersionConfig({
    required this.androidMinVersion,
    required this.iosMinVersion,
    required this.forceUpdate,
    required this.message,
    required this.androidStoreUrl,
    required this.iosStoreUrl,
  });

  factory AppVersionConfig.fromJson(Map<String, dynamic> json) {
    return AppVersionConfig(
      androidMinVersion: (json['androidMinVersion'] ?? '0.0.0').toString(),
      iosMinVersion: (json['iosMinVersion'] ?? '0.0.0').toString(),
      forceUpdate: json['forceUpdate'] == true,
      message: (json['message'] ??
              'A new version is available. Please update to continue.')
          .toString(),
      androidStoreUrl: (json['androidStoreUrl'] ?? '').toString(),
      iosStoreUrl: (json['iosStoreUrl'] ?? '').toString(),
    );
  }
}
