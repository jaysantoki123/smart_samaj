import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/home_data.dart';
import '../core/api/api_config.dart';

class HomeService {
  static final String apiUrl = '${ApiConfig.baseUrl}/home';

  Future<HomeData> fetchHomeData() async {
    final response = await http
        .get(Uri.parse(apiUrl))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load home data: ${response.statusCode}',
      );
    }

    final Map<String, dynamic> json =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (json['success'] != true) {
      throw Exception('API returned an unsuccessful response');
    }

    return HomeData.fromJson(json);
  }
}