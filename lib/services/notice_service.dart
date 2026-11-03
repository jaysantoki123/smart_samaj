import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/home_data.dart';
import '../core/api/api_config.dart';


class NoticeService {
  static final String apiUrl = '${ApiConfig.baseUrl}/notices';

  Future<List<Notice>> fetchAllNotices() async {
    final response = await http
        .get(Uri.parse(apiUrl))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load notices: ${response.statusCode}',
      );
    }

    final json = jsonDecode(response.body)
        as Map<String, dynamic>;

    if (json['success'] != true) {
      throw Exception('Unable to fetch notices');
    }

    final List<dynamic> data = json['data'] as List;

    return data
        .map((item) => Notice.fromJson(
              item as Map<String, dynamic>,
            ))
        .toList();
  }
}