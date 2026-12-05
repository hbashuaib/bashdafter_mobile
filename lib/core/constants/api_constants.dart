import 'environment.dart';

class ApiConstants {
  static const String baseUrl =
      Environment.isProduction
          ? 'https://bashdafter-hbashuaib.pythonanywhere.com/api'
          : 'http://192.168.8.207:8000/api';
}