class ApiConstants {
  // Gunakan 'http://10.0.2.2:8000' untuk Android Emulator
  // Gunakan 'http://127.0.0.1:8000' untuk Chrome (Web)
  // Gunakan IP Laptop (contoh: 'http://192.168.1.10:8000') untuk HP Fisik
  static const String baseUrl = 'http://127.0.0.1:8000';

  static const String registerEndpoint = '$baseUrl/api/v1/register';
  static const String loginEndpoint = '$baseUrl/api/v1/login';
  static const String predictEndpoint = '$baseUrl/api/v1/predict';
  static const String historiesEndpoint = '$baseUrl/api/v1/histories';
}
