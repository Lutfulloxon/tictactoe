import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ConnectionChecker extends StatefulWidget {
  final Widget child;
  
  const ConnectionChecker({super.key, required this.child});

  @override
  State<ConnectionChecker> createState() => _ConnectionCheckerState();
}

class _ConnectionCheckerState extends State<ConnectionChecker> {
  bool _isConnected = true;
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    _checkConnection();
  }

  Future<void> _checkConnection() async {
    setState(() {
      _isChecking = true;
    });
    
    final isConnected = await ApiService.checkInternetConnection();
    
    setState(() {
      _isConnected = isConnected;
      _isChecking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Internet holati ko'rsatkichi
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            color: _isConnected 
                ? Colors.green.withOpacity(0.1)
                : Colors.red.withOpacity(0.1),
            child: Row(
              children: [
                Icon(
                  _isConnected ? Icons.wifi : Icons.wifi_off,
                  color: _isConnected ? Colors.green : Colors.red,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  _isConnected 
                      ? 'Internet ulanish: Faol' 
                      : 'Internet ulanish: Yo\'q',
                  style: TextStyle(
                    color: _isConnected ? Colors.green : Colors.red,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                if (_isChecking)
                  const SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  IconButton(
                    icon: const Icon(Icons.refresh, size: 16),
                    onPressed: _checkConnection,
                    tooltip: 'Ulanishni tekshirish',
                  ),
              ],
            ),
          ),
          
          // Asosiy kontent
          Expanded(child: widget.child),
        ],
      ),
    );
  }
}

// Internet ulanishini real-time kuzatuvchi
class NetworkStatusWidget extends StatefulWidget {
  const NetworkStatusWidget({super.key});

  @override
  State<NetworkStatusWidget> createState() => _NetworkStatusWidgetState();
}

class _NetworkStatusWidgetState extends State<NetworkStatusWidget> {
  bool _isOnline = true;

  @override
  void initState() {
    super.initState();
    _startNetworkMonitoring();
  }

  void _startNetworkMonitoring() {
    // Har 30 soniyada internet ulanishini tekshirish
    Future.delayed(const Duration(seconds: 30), () {
      if (mounted) {
        _checkNetworkStatus();
        _startNetworkMonitoring();
      }
    });
  }

  Future<void> _checkNetworkStatus() async {
    final isConnected = await ApiService.checkInternetConnection();
    if (mounted && isConnected != _isOnline) {
      setState(() {
        _isOnline = isConnected;
      });
      
      // Snackbar ko'rsatish
      if (!isConnected) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Internet ulanishi uzildi'),
            backgroundColor: Colors.red,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Internet ulanishi tiklandi'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _isOnline ? Colors.green : Colors.red,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Icon(
        _isOnline ? Icons.wifi : Icons.wifi_off,
        color: Colors.white,
        size: 16,
      ),
    );
  }
}
