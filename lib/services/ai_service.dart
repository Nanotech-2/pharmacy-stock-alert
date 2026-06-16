import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/medicine.dart';

class AIService {
  const AIService();

  String get _apiKey => dotenv.env['OPENAI_API_KEY'] ?? '';
  String get _model => dotenv.env['AI_MODEL'] ?? 'gpt-3.5-turbo';
  String get _baseUrl =>
      dotenv.env['AI_API_URL'] ?? 'https://api.openai.com/v1/chat/completions';
  bool get _isEnabled => _apiKey.isNotEmpty;

  Future<String> inventoryInsight(List<Medicine> medicines) async {
    if (medicines.isEmpty) {
      return 'Welcome to Pharmacy Stock Alert! Add your first medicine to begin tracking stock, expiry, supplier insights, and smart restock recommendations.';
    }

    final prompt = _buildInventoryPrompt(medicines);
    return await _queryAI(prompt, fallback: _localInventoryInsight(medicines));
  }

  Future<String> answerPrompt(String prompt, List<Medicine> medicines) async {
    if (prompt.trim().isEmpty) {
      return 'Please type a question about your inventory, reorders, expiry risk, or supplier availability.';
    }

    final fullPrompt =
        '''You are ChatGPT, a knowledgeable pharmacy inventory assistant for an independent Ghanaian pharmacist.
Only answer questions related to pharmacy stock management, medication safety, expiry planning, reorder recommendations, suppliers, and related health guidance appropriate for a pharmacy app.
If the user asks anything outside those topics, politely explain that your scope is limited to pharmacy inventory, health-safe recommendations, and app-related business guidance.
Use the current stock list and provide practical, locally relevant guidance.

Inventory data:
${_formatMedicineList(medicines)}

Question: $prompt

Answer clearly, politely, and include suggested next steps in cedis where applicable.''';

    return await _queryAI(fullPrompt,
        fallback: _localAnswerPrompt(prompt, medicines));
  }

  Future<String> _queryAI(String prompt, {required String fallback}) async {
    if (!_isEnabled) {
      return '$fallback\n\n(Enable OPENAI_API_KEY in .env for live ChatGPT access.)';
    }

    try {
      final response = await http
          .post(
            Uri.parse(_baseUrl),
            headers: {
              'Authorization': 'Bearer $_apiKey',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'model': _model,
              'messages': [
                {
                  'role': 'system',
                  'content':
                      'You are ChatGPT, a knowledgeable and safe pharmacy inventory assistant for a Ghanaian pharmacy. You only answer questions about pharmacy stock, medication safety, expiry management, reorder strategy, supplier sourcing, and related health guidance within the app scope. If asked anything outside this scope, politely refuse and redirect the user to ask about pharmacy inventory or health-related supply planning.',
                },
                {
                  'role': 'user',
                  'content': prompt,
                },
              ],
              'temperature': 0.2,
              'top_p': 1,
              'frequency_penalty': 0,
              'presence_penalty': 0,
              'max_tokens': 700,
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        return '$fallback\n\n(Unable to reach ChatGPT service: ${response.statusCode})';
      }

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final choices = payload['choices'] as List<dynamic>?;
      if (choices != null && choices.isNotEmpty) {
        final firstChoice = choices.first as Map<String, dynamic>;
        final message = firstChoice['message'] as Map<String, dynamic>?;
        final content = message?['content'];
        if (content is String) {
          return content.trim();
        }
      }

      return '$fallback\n\n(Unexpected ChatGPT response format)';
    } catch (e) {
      return '$fallback\n\n(Offline fallback used because ChatGPT call failed: $e)';
    }
  }

  String _formatMedicineList(List<Medicine> medicines) {
    if (medicines.isEmpty) return 'No medicines in inventory.';

    return medicines.map((m) {
      return '${m.name} | Qty: ${m.quantity} | Expiry: ${m.expiryDate.toIso8601String().split('T').first} | Category: ${m.category} | Supplier: ${m.supplier.isEmpty ? 'Unknown' : m.supplier}';
    }).join('\n');
  }

  String _buildInventoryPrompt(List<Medicine> medicines) {
    final lowStock = medicines.where((m) => m.isLowStock).toList();
    final expiring = medicines.where((m) => m.isExpiringSoon).toList();
    final totalValue =
        medicines.fold<double>(0, (sum, m) => sum + (m.price * m.quantity));

    final insight = StringBuffer();
    insight.writeln('Inventory Overview:');
    insight.writeln('- Total items: ${medicines.length}');
    insight.writeln('- Total value: ₵${totalValue.toStringAsFixed(2)}');
    insight.writeln('- Low stock items: ${lowStock.length}');
    insight.writeln('- Expiring soon: ${expiring.length}');
    insight.writeln(
        '- Categories: ${medicines.map((m) => m.category).toSet().join(', ')}');
    insight.writeln(
        '\nProvide a short executive summary with the top three actions the pharmacist should take today in Ghana.');
    return insight.toString();
  }

  String _localInventoryInsight(List<Medicine> medicines) {
    final lowStock = medicines.where((m) => m.isLowStock).toList();
    final expiringSoon = medicines.where((m) => m.isExpiringSoon).toList();
    final totalValue =
        medicines.fold<double>(0, (sum, m) => sum + (m.price * m.quantity));
    final categories = medicines.map((m) => m.category).toSet();

    final lines = <String>[];
    lines.add(
        'Quick Pharmacy Snapshot: ${medicines.length} items worth ₵${totalValue.toStringAsFixed(2)}');
    lines.add(lowStock.isEmpty
        ? '✅ Stock is healthy.'
        : '⚠️ ${lowStock.length} items need restocking soon.');
    lines.add(expiringSoon.isEmpty
        ? '✅ No items are expiring within 30 days.'
        : '⏰ ${expiringSoon.length} items are expiring soon.');
    if (categories.length > 1) {
      lines.add(
          '📦 You manage ${categories.length} categories. Consider grouping fast-moving items near the counter.');
    }
    lines.add(
        '💡 Ask the assistant for reorder advice, supplier options, or expiry planning.');
    return lines.join('\n\n');
  }

  String _localAnswerPrompt(String prompt, List<Medicine> medicines) {
    final lower = prompt.toLowerCase();
    final greetings = [
      'hi',
      'hello',
      'hey',
      'good morning',
      'good afternoon',
      'good evening'
    ];
    final isGreeting = greetings.any(lower.contains);

    if (isGreeting) {
      return 'Hello! I am your pharmacy inventory assistant. You can ask me about stock levels, reorders, expiries, suppliers, or general pharmacy inventory planning.';
    }
    if (lower.contains('how are you')) {
      return 'I’m ready to help with your pharmacy inventory and stock planning. What would you like to check today?';
    }
    if (lower.contains('thanks') || lower.contains('thank you')) {
      return 'You’re welcome! Let me know if you need help with reorder planning, expiry alerts, or supplier status.';
    }

    if (!(lower.contains('reorder') ||
        lower.contains('stock') ||
        lower.contains('expiry') ||
        lower.contains('supplier') ||
        lower.contains('inventory') ||
        lower.contains('medication') ||
        lower.contains('health'))) {
      return 'I am a pharmacy inventory assistant for this app. I can only answer questions about stock management, reorder planning, expiry monitoring, supplier sourcing, and pharmacy-related health guidance. Please ask a question related to your inventory or pharmacy operations.';
    }

    if (lower.contains('reorder') ||
        lower.contains('low stock') ||
        lower.contains('stock level')) {
      final lowStock = medicines.where((m) => m.isLowStock).toList();
      if (lowStock.isEmpty)
        return '✅ All medicines are above reorder threshold. No immediate reorder needed.';
      return '🔴 Reorder recommendations:\n${lowStock.map((m) => '- ${m.name}: ${m.quantity}/${m.reorderThreshold} units, supplier: ${m.supplier.isEmpty ? 'Unknown' : m.supplier}').join('\n')}';
    }
    if (lower.contains('expiry') || lower.contains('expiring')) {
      final expiring = medicines.where((m) => m.isExpiringSoon).toList();
      if (expiring.isEmpty) return '✅ No items are expiring within 30 days.';
      return '⏰ Expiry alert:\n${expiring.map((m) => '- ${m.name}: expires ${m.expiryDate.toIso8601String().split('T').first} (${m.quantity} units)').join('\n')}';
    }
    return 'I can help with reorder planning, expiry alerts, supplier status, and pharmacy inventory value. Try asking: "What should I reorder?" or "Which items expire soon?"';
  }
}
