/// Appends [customerId] as a query parameter to API paths.
class ApiQueryHelper {
  static String withCustomerId(String path, int customerId) {
    final sep = path.contains('?') ? '&' : '?';
    return '$path${sep}customerId=$customerId';
  }

  static String withCacheBuster(String url) {
    if (url.trim().isEmpty) return url;
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) return url;

    final updatedQuery = Map<String, String>.from(uri.queryParameters)
      ..['t'] = DateTime.now().millisecondsSinceEpoch.toString();

    return uri.replace(queryParameters: updatedQuery).toString();
  }
}