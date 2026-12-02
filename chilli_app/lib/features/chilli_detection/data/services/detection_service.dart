import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/storage/token_storage.dart';
import '../models/detection_model.dart';

class DetectionService {
  // 1. Kirim Foto Daun Cabai & Otomatis Tersimpan ke Riwayat Akun Petani
  static Future<DetectionResult> predictAndSave(XFile imageFile) async {
    final token = await TokenStorage.getToken();
    if (token == null) {
      throw Exception('Sesi berakhir, silakan login terlebih dahulu.');
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse(ApiConstants.predictEndpoint),
    );

    request.headers['Authorization'] = 'Bearer $token';

    final bytes = await imageFile.readAsBytes();
    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: imageFile.name.isNotEmpty ? imageFile.name : 'leaf.jpg',
        contentType: MediaType('image', 'jpeg'),
      ),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return DetectionResult.fromJson(jsonDecode(response.body));
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['detail'] ?? 'Gagal memproses deteksi gambar');
    }
  }

  // 2. Ambil Daftar Riwayat Khusus Milik Petani yang Sedang Login
  static Future<List<DetectionResult>> getMyHistories() async {
    final token = await TokenStorage.getToken();
    if (token == null) {
      throw Exception('Sesi berakhir, silakan login terlebih dahulu.');
    }

    final response = await http.get(
      Uri.parse(ApiConstants.historiesEndpoint),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> listJson = jsonDecode(response.body);
      return listJson.map((item) => DetectionResult.fromJson(item)).toList();
    } else {
      throw Exception('Gagal memuat riwayat deteksi');
    }
  }

  // 3. Hapus Beberapa Riwayat yang Dipilih
  static Future<void> deleteSelectedHistories(List<int> ids) async {
    final token = await TokenStorage.getToken();
    if (token == null) {
      throw Exception('Sesi berakhir, silakan login terlebih dahulu.');
    }

    final response = await http.delete(
      Uri.parse(ApiConstants.historiesEndpoint),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'history_ids': ids}),
    );

    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw Exception(error['detail'] ?? 'Gagal menghapus riwayat terpilih');
    }
  }

  // 4. Hapus Semua Riwayat Milik Akun
  static Future<void> deleteAllHistories() async {
    final token = await TokenStorage.getToken();
    if (token == null) {
      throw Exception('Sesi berakhir, silakan login terlebih dahulu.');
    }

    final response = await http.delete(
      Uri.parse('${ApiConstants.historiesEndpoint}/all'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw Exception(error['detail'] ?? 'Gagal menghapus semua riwayat');
    }
  }
}
