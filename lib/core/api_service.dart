import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  final String baseUrl = "https://reqres.in/api";
  final String apiKey = "reqres-free-v1"; // header for ReqRes

  Future<dynamic> get(String endpoint) async => _request("GET", endpoint);
  Future<dynamic> post(String endpoint, Map<String, dynamic> body) async =>
      _request("POST", endpoint, body: body);
  Future<dynamic> put(String endpoint, Map<String, dynamic> body) async =>
      _request("PUT", endpoint, body: body);
  Future<dynamic> delete(String endpoint) async => _request("DELETE", endpoint);

  Future<dynamic> _request(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse("$baseUrl/$endpoint");

    final headers = {"Content-Type": "application/json", "x-api-key": apiKey};

    try {
      http.Response response;
      switch (method) {
        case "POST":
          response = await http.post(
            uri,
            headers: headers,
            body: jsonEncode(body),
          );
          break;
        case "PUT":
          response = await http.put(
            uri,
            headers: headers,
            body: jsonEncode(body),
          );
          break;
        case "DELETE":
          response = await http.delete(uri, headers: headers);
          break;
        default:
          response = await http.get(uri, headers: headers);
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return json.decode(response.body.isNotEmpty ? response.body : "{}");
      } else {
        throw Exception("API Error ${response.statusCode}: ${response.body}");
      }
    } catch (e) {
      throw Exception("API Request Failed: $e");
    }
  }
}
