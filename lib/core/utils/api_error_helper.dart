class ApiErrorHelper {
  static String? extractErrorCode(dynamic data) {
    if (data is! Map<String, dynamic>) {
      return null;
    }

    if (data['detail'] != null) {
      return data['detail'].toString();
    }

    for (final value in data.values) {
      if (value is List && value.isNotEmpty) {
        return value.first.toString();
      }
    }

    return null;
  }
}
