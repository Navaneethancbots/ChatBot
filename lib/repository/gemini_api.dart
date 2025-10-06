import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
//
// class GeminiApi {
//   final String _apiKey = 'AIzaSyAgoVRlNz0P798YIeIUvcgzCHI3GPPOdR4'; // Replace with env or secure storage in production
//   final String _url =
//       'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent';
//
//   Future<String> generateReply(String userMessage) async {
//     try {
//       final response = await http.post(
//         Uri.parse('$_url?key=$_apiKey'),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({
//           'contents': [
//             {
//               'parts': [
//                 {'text': userMessage}
//               ]
//             }
//           ]
//         }),
//       );
//
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         final candidates = data['candidates'] as List?;
//         if (candidates != null && candidates.isNotEmpty) {
//           final parts = candidates[0]['content']['parts'] as List?;
//           if (parts != null && parts.isNotEmpty) {
//             return parts[0]['text'];
//           }
//         }
//         return 'No valid response from Gemini.';
//       } else if (response.statusCode == 429) {
//         return 'Quota exceeded. Try again later or check your billing plan.';
//       } else {
//         log("Error response: ${response.body}");
//         return 'Error: ${response.body}';
//       }
//     } catch (e) {
//       log('Exception: $e');
//       return 'Failed to connect to Gemini API.';
//     }
//   }
// }

class GeminiApi {
  final String _apiKey = 'AIzaSyAgoVRlNz0P798YIeIUvcgzCHI3GPPOdR4'; // Secure this in production
  final String _url =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent';

  Future<String> generateReplyWithContext(String userMessage, String context) async {
    final String prompt = '''
You are a helpful assistant. Use the context below to answer the user's question.

Context:
$context

User Question:
$userMessage
''';

    final response = await http.post(
      Uri.parse('$_url?key=$_apiKey'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': prompt}
            ]
          }
        ]
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final candidates = data['candidates'] as List?;
      if (candidates != null && candidates.isNotEmpty) {
        final parts = candidates[0]['content']['parts'] as List?;
        if (parts != null && parts.isNotEmpty) {
          return parts[0]['text'];
        }
      }
      return 'No valid response from Gemini.';
    } else {
      return 'Error: ${response.body}';
    }
  }
}
