import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pharmacy_stock_alert/services/firebase_service.dart';

class TokenScreen extends StatefulWidget {
  const TokenScreen({super.key});

  @override
  State<TokenScreen> createState() => _TokenScreenState();
}

class _TokenScreenState extends State<TokenScreen> {
  String? _token;

  @override
  void initState() {
    super.initState();
    _loadToken();
  }

  Future<void> _loadToken() async {
    final token = await FirebaseService.instance.getSavedToken();
    setState(() => _token = token);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FCM Token')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Device FCM token (copy to test pushes):'),
            const SizedBox(height: 12),
            SelectableText(_token ?? 'No token yet',
                style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.copy),
              label: const Text('Copy token'),
              onPressed: _token == null
                  ? null
                  : () {
                      final tok = _token ?? '';
                      Clipboard.setData(ClipboardData(text: tok));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Token copied to clipboard')));
                    },
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadToken,
              child: const Text('Refresh'),
            ),
          ],
        ),
      ),
    );
  }
}
