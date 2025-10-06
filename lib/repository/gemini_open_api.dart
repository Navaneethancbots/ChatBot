import 'dart:convert';
import 'package:http/http.dart' as http;

class OpenRouterGeminiApi {
  final String _apiKey = '<OPENROUTER_API_KEY>'; // Replace with secure storage in production
  final String _url = 'https://openrouter.ai/api/v1/chat/completions';

  Future<String> generateReply(String userMessage) async {
    try {
      final response = await http.post(
        Uri.parse(_url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
          // 'HTTP-Referer': '<YOUR_SITE_URL>', // Optional
          // 'X-Title': '<YOUR_SITE_NAME>',     // Optional
        },
        body: jsonEncode({
          "model": "google/gemini-2.5-pro-preview",
          "messages": [
            {
              "role": "user",
              "content": userMessage,
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final choices = data['choices'] as List?;
        if (choices != null && choices.isNotEmpty) {
          return choices[0]['message']['content'];
        }
        return 'No valid response from OpenRouter.';
      } else {
        return 'Error ${response.statusCode}: ${response.body}';
      }
    } catch (e) {
      return 'Exception: $e';
    }
  }
}
