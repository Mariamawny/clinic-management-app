import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  final String _openAiApiKey = "YOUR_OPENAI_API_KEY"; // Replace with secure storage / environment variable

  /// 1. Medical Record AI: Generates summary and clinical insights from medical record
  Future<Map<String, dynamic>> generateMedicalInsights({
    required String diagnosis,
    required List<String> symptoms,
    required String treatmentPlan,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('https://api.openai.com/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_openAiApiKey',
        },
        body: jsonEncode({
          'model': 'gpt-4o-mini',
          'messages': [
            {
              'role': 'system',
              'content': 'You are a professional medical research AI assistant. Analyze the clinical data and provide a JSON response with keys: "summary" (concise overview) and "insights" (list of clinical recommendations or potential risks to look out for).'
            },
            {
              'role': 'user',
              'content': 'Diagnosis: $diagnosis\nSymptoms: ${symptoms.join(", ")}\nTreatment Plan: $treatmentPlan'
            }
          ],
          'response_format': {'type': 'json_object'}
        }),
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final content = decoded['choices'][0]['message']['content'];
        return jsonDecode(content);
      } else {
        throw Exception("OpenAI API failed: ${response.body}");
      }
    } catch (e) {
      return {
        'summary': 'Clinical Summary generation failed. Running in offline/standard mode.',
        'insights': ['Standard care protocol recommended.', 'Review symptoms on next follow-up.']
      };
    }
  }

  /// 2. AI Receptionist Chatbot
  Future<String> chatWithReceptionist(String userMessage, List<Map<String, String>> history) async {
    try {
      final messages = [
        {
          'role': 'system',
          'content': 'You are ClinicOS AI Receptionist, a polite and helpful assistant for a premium clinic. Answer patient questions, provide clinic details, and assist them elegantly in Arabic or English depending on their input.'
        }
      ];
      
      for (var msg in history) {
        messages.add({'role': msg['role']!, 'content': msg['content']!});
      }
      messages.add({'role': 'user', 'content': userMessage});

      final response = await http.post(
        Uri.parse('https://api.openai.com/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_openAiApiKey',
        },
        body: jsonEncode({
          'model': 'gpt-4o-mini',
          'messages': messages,
        }),
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return decoded['choices'][0]['message']['content'].toString().trim();
      } else {
        return "I apologize, I am experiencing temporary connection issues. How can I help you otherwise?";
      }
    } catch (e) {
      return "عذراً، أواجه مشكلة في الاتصال بالخادم حالياً. كيف يمكنني مساعدتك؟";
    }
  }
}
