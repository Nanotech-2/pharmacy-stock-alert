import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_stock_alert/providers/medicine_provider.dart';

class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final _promptController = TextEditingController();
  String _response = '';
  String _insight = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadInitialInsight();
  }

  Future<void> _loadInitialInsight() async {
    final insight =
        await ref.read(medicineListProvider.notifier).getInventoryInsight();
    if (mounted) {
      setState(() {
        _insight = insight;
      });
    }
  }

  Future<void> _askAssistant() async {
    if (_promptController.text.trim().isEmpty) return;
    setState(() {
      _isLoading = true;
      _response = '';
    });

    final answer = await ref
        .read(medicineListProvider.notifier)
        .askAI(_promptController.text.trim());
    if (mounted) {
      setState(() {
        _response = answer;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Assistant'),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Ask the inventory assistant for reorder recommendations, expiry advice, or supplier planning.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _promptController,
              decoration: InputDecoration(
                labelText: 'Ask a question',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.question_answer_outlined),
              ),
              minLines: 1,
              maxLines: 4,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                'reorder',
                'expiry',
                'stock status',
                'value',
                'zincovit'.split(',').first
              ]
                  .map((t) => ActionChip(
                        label: Text(t[0].toUpperCase() + t.substring(1)),
                        onPressed: () {
                          _promptController.text = t;
                          _askAssistant();
                        },
                      ))
                  .toList(),
            ),
            ElevatedButton(
              onPressed: _isLoading ? null : _askAssistant,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
              child: Text(_isLoading ? 'Thinking...' : 'Get Recommendation'),
            ),
            const SizedBox(height: 20),
            if (_insight.isNotEmpty && _response.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.teal.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.teal.withValues(alpha: 0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Inventory Snapshot',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(_insight,
                        style: const TextStyle(fontSize: 14, height: 1.5)),
                  ],
                ),
              ),
            if (_response.isNotEmpty)
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.teal[50],
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(_response,
                        style: const TextStyle(fontSize: 16, height: 1.5)),
                  ),
                ),
              ),
            if (!_isLoading && _response.isEmpty)
              Expanded(
                child: Center(
                  child: Text(
                    _insight.isEmpty
                        ? 'Enter a prompt and tap Get Recommendation to receive smart guidance.'
                        : 'Ask a question about your inventory, then tap Get Recommendation.',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
