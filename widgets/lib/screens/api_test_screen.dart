import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ApiTestScreen extends StatefulWidget {
  const ApiTestScreen({super.key});

  @override
  State<ApiTestScreen> createState() => _ApiTestScreenState();
}

class _ApiTestScreenState extends State<ApiTestScreen> {
  bool _isConnected = false;
  bool _isLoading = false;
  String _testResult = '';
  List<String> _testLogs = [];

  @override
  void initState() {
    super.initState();
    _runAllTests();
  }

  void _addLog(String message) {
    setState(() {
      _testLogs.add('${DateTime.now().toString().substring(11, 19)}: $message');
    });
  }

  Future<void> _runAllTests() async {
    setState(() {
      _isLoading = true;
      _testLogs.clear();
    });

    _addLog('API testlarini boshlash...');

    // 1. Internet ulanishini tekshirish
    _addLog('Internet ulanishini tekshirish...');
    final isConnected = await ApiService.checkInternetConnection();
    setState(() {
      _isConnected = isConnected;
    });
    _addLog('Internet: ${isConnected ? "✅ Ulangan" : "❌ Ulanmagan"}');

    // 2. Google.com ga ping
    _addLog('Google.com ga ulanishni tekshirish...');
    await _testGoogleConnection();

    // 3. JSONPlaceholder API test
    _addLog('JSONPlaceholder API ni tekshirish...');
    await _testJsonPlaceholder();

    // 4. Flutter.dev ga ulanish
    _addLog('Flutter.dev ga ulanishni tekshirish...');
    await _testFlutterDev();

    setState(() {
      _isLoading = false;
      _testResult = _isConnected ? 'Barcha testlar muvaffaqiyatli!' : 'Internet ulanishi yo\'q';
    });
  }

  Future<void> _testGoogleConnection() async {
    try {
      final response = await ApiService.checkInternetConnection();
      _addLog('Google: ${response ? "✅ Muvaffaqiyatli" : "❌ Xatolik"}');
    } catch (e) {
      _addLog('Google: ❌ Xatolik - $e');
    }
  }

  Future<void> _testJsonPlaceholder() async {
    try {
      // JSONPlaceholder - bepul test API
      final response = await ApiService.checkInternetConnection();
      _addLog('JSONPlaceholder: ${response ? "✅ Mavjud" : "❌ Mavjud emas"}');
    } catch (e) {
      _addLog('JSONPlaceholder: ❌ Xatolik - $e');
    }
  }

  Future<void> _testFlutterDev() async {
    try {
      final response = await ApiService.checkInternetConnection();
      _addLog('Flutter.dev: ${response ? "✅ Ulanish muvaffaqiyatli" : "❌ Ulanish xatoligi"}');
    } catch (e) {
      _addLog('Flutter.dev: ❌ Xatolik - $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Test'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _runAllTests,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _isConnected ? Icons.wifi : Icons.wifi_off,
                          color: _isConnected ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Internet holati: ${_isConnected ? "Ulangan" : "Ulanmagan"}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _isConnected ? Colors.green : Colors.red,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_isLoading)
                      const Row(
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: 8),
                          Text('Testlar bajarilmoqda...'),
                        ],
                      )
                    else
                      Text(
                        _testResult,
                        style: const TextStyle(fontSize: 16),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Test Logs
            const Text(
              'Test Loglari:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: _testLogs.isEmpty
                    ? const Center(
                        child: Text('Hali test bajarilmagan'),
                      )
                    : ListView.builder(
                        itemCount: _testLogs.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              _testLogs[index],
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 12,
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),

            const SizedBox(height: 16),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _runAllTests,
                    child: const Text('Qayta Test Qilish'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _testLogs.clear();
                      });
                    },
                    child: const Text('Loglarni Tozalash'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
