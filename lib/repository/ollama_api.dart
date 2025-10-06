import 'dart:convert';
import 'package:http/http.dart' as http;

class OllamaApi {

  Future<String> generateReply(String prompt) async {
    final url = Uri.parse('http://192.168.1.8:8000/ask'); // Use your local IP if running on device

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"prompt": prompt}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['response'];
    } else {
      throw Exception("Failed to get response from Ollama backend");
    }
  }

}