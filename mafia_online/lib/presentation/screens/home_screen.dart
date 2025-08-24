import 'package:flutter/material.dart';
import 'offline_game_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.red.shade900, Colors.black],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Game Logo/Title
                const Icon(Icons.masks, size: 120, color: Colors.white),
                const SizedBox(height: 24),
                Text(
                  'MAFIA ONLINE',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Real-time multiplayer Mafia game',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 60),

                // Main Menu Buttons
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Navigator.of(context).push(
                      //   MaterialPageRoute(
                      //     builder: (context) => const CreateRoomScreen(),
                      //   ),
                      // );
                    },
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('Xona yaratish'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade600,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Navigator.of(context).push(
                      //   MaterialPageRoute(
                      //     builder: (context) => const JoinRoomScreen(),
                      //   ),
                      // );
                    },
                    icon: const Icon(Icons.login),
                    label: const Text('Xonaga qo\'shilish'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade700,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Offline Game button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const OfflineGameScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.offline_bolt),
                    label: const Text('Offline O\'yin'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple.shade700,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _showRulesDialog(context);
                    },
                    icon: const Icon(Icons.help_outline),
                    label: const Text('O\'yin qoidalari'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                    ),
                  ),
                ),

                const Spacer(),

                // Footer
                Text(
                  'v1.0.0',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.white54),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showRulesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('O\'yin qoidalari'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Maqsad:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(
                '• Mafia: Barcha tinch aholini yo\'q qiling\n'
                '• Tinch aholi: Barcha mafiyalarni toping\n',
              ),

              Text('Ro\'llar:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(
                '• Mafia: Tunda o\'ldiradi\n'
                '• Shifokor: Tunda himoya qiladi\n'
                '• Detektiv: Tunda tekshiradi\n'
                '• Tinch aholi: Ovoz beradi\n',
              ),

              Text(
                'O\'yin jarayoni:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                '1. Tun: Maxfiy harakatlar\n'
                '2. Kun: Ochiq muhokama\n'
                '3. Ovoz berish: Kimni chiqarish\n'
                '4. Takrorlash\n',
              ),

              Text(
                'Qo\'shimcha:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                '• 5 tadan kam o\'yinchi bo\'lsa bot qo\'shiladi\n'
                '• Har bosqich vaqt bilan cheklangan\n'
                '• Real-time chat mavjud',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Yopish'),
          ),
        ],
      ),
    );
  }
}
