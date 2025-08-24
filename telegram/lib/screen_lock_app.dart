// Ta'lim maqsadida Screen Lock App
// Parol: 0000

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:io';

class ScreenLockApp extends StatelessWidget {
  const ScreenLockApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Screen Lock Demo',
      theme: ThemeData(primarySwatch: Colors.red, brightness: Brightness.dark),
      home: const LockScreen(),
      debugShowCheckedModeBanner: false,
      // Qo'shimcha xavfsizlik
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            // System gesture'larni o'chirish
            systemGestureInsets: EdgeInsets.zero,
          ),
          child: child!,
        );
      },
    );
  }
}

class LockScreen extends StatefulWidget {
  const LockScreen({Key? key}) : super(key: key);

  @override
  State<LockScreen> createState() => _LockScreenState();
}

// App lifecycle observer
class _AppLifecycleObserver extends WidgetsBindingObserver {
  final _LockScreenState lockScreenState;

  _AppLifecycleObserver(this.lockScreenState);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        // App background ga ketganda yoki yopilganda
        lockScreenState._preventExit();
        break;
      case AppLifecycleState.resumed:
        // App qaytib kelganda lock screen ni ko'rsatish
        lockScreenState._ensureLockScreen();
        break;
      case AppLifecycleState.inactive:
        break;
    }
  }
}

class _LockScreenState extends State<LockScreen> with WidgetsBindingObserver {
  String enteredPassword = '';
  String correctPassword = '0000';
  bool isLocked = true;
  bool showError = false;
  int attemptCount = 0;
  bool isBlocked = false;
  int blockTimeRemaining = 0;
  Timer? blockTimer;
  late _AppLifecycleObserver _lifecycleObserver;

  @override
  void initState() {
    super.initState();

    // System navigation ni to'liq yashirish
    _hideSystemUI();

    // Back button ni o'chirish
    SystemChannels.platform.setMethodCallHandler(_handleBackButton);

    // App lifecycle ni kuzatish
    _lifecycleObserver = _AppLifecycleObserver(this);
    WidgetsBinding.instance.addObserver(_lifecycleObserver);
    WidgetsBinding.instance.addObserver(this);

    // Doimiy ravishda system UI ni yashirish (har 100ms da)
    Timer.periodic(Duration(milliseconds: 100), (timer) {
      if (isLocked) {
        _blockSystemGestures();
      } else {
        timer.cancel();
      }
    });

    // Qo'shimcha himoya - har 500ms da
    Timer.periodic(Duration(milliseconds: 500), (timer) {
      if (isLocked) {
        _hideSystemUI();
        // Agar system UI ko'rinib qolgan bo'lsa, qayta yashirish
        SystemChrome.setEnabledSystemUIMode(
          SystemUiMode.immersiveSticky,
          overlays: [],
        );
      } else {
        timer.cancel();
      }
    });
  }

  // System UI ni to'liq yashirish va barcha gesture'larni bloklash
  void _hideSystemUI() {
    // Immersive sticky mode - eng kuchli bloklash
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
      overlays: [],
    );

    // System UI overlay'larni to'liq yashirish
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
    );

    // Ekranni doimo yoqiq saqlash
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  // Barcha system gesture'larni bloklash
  void _blockSystemGestures() {
    // Bu funksiya doimiy ravishda chaqiriladi
    _hideSystemUI();

    // Qo'shimcha himoya uchun
    Future.delayed(Duration(milliseconds: 100), () {
      if (isLocked) {
        _hideSystemUI();
      }
    });
  }

  @override
  void dispose() {
    blockTimer?.cancel();
    WidgetsBinding.instance.removeObserver(_lifecycleObserver);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        // App background ga ketganda lock screen ni qaytarish
        _preventExit();
        break;
      case AppLifecycleState.resumed:
        // App qaytib kelganda lock screen ni ta'minlash
        _ensureLockScreen();
        break;
      case AppLifecycleState.inactive:
        break;
    }
  }

  // App dan chiqishni oldini olish
  void _preventExit() {
    if (!isLocked) {
      setState(() {
        isLocked = true;
        enteredPassword = '';
        showError = false;
      });
    }
    _hideSystemUI();
    // Task manager himoyasi
    _protectFromTaskManager();
  }

  // Lock screen ni ta'minlash
  void _ensureLockScreen() {
    if (!isLocked) {
      setState(() {
        isLocked = true;
        enteredPassword = '';
        showError = false;
      });
    }
    _hideSystemUI();
  }

  Future<bool> _handleBackButton(MethodCall methodCall) async {
    if (methodCall.method == 'SystemNavigator.pop') {
      // Back button bosilganda hech narsa qilmaslik
      _preventExit();
      _blockSystemGestures();
      return false;
    }
    // Barcha boshqa system method'larni ham bloklash
    _blockSystemGestures();
    return false;
  }

  // Task manager va recent apps dan himoya
  void _protectFromTaskManager() {
    // Android uchun task manager dan yashirish
    SystemChannels.platform.invokeMethod('SystemNavigator.routeUpdated', {
      'location': '/',
      'state': null,
    });
  }

  void _onNumberPressed(String number) {
    if (isBlocked) return;

    if (enteredPassword.length < 4) {
      setState(() {
        enteredPassword += number;
        showError = false;
      });

      if (enteredPassword.length == 4) {
        _checkPassword();
      }
    }
  }

  void _checkPassword() {
    if (enteredPassword == correctPassword) {
      setState(() {
        isLocked = false;
      });
      // System navigation ni qaytarish
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      _showSuccessDialog();
    } else {
      setState(() {
        showError = true;
        attemptCount++;
        enteredPassword = '';
      });

      // Vibration
      HapticFeedback.heavyImpact();

      // 3 marta noto'g'ri kiritilsa
      if (attemptCount >= 3) {
        _blockTemporarily();
      }
    }
  }

  void _clearPassword() {
    if (isBlocked) return;

    setState(() {
      enteredPassword = '';
      showError = false;
    });
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('Muvaffaqiyat!'),
        content: Text('Telefon qulfi ochildi!'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => UnlockedScreen()),
              );
            },
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _blockTemporarily() {
    setState(() {
      isBlocked = true;
      blockTimeRemaining = 30;
      attemptCount = 0;
      enteredPassword = '';
      showError = false;
    });

    // Countdown timer
    blockTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        blockTimeRemaining--;
      });

      if (blockTimeRemaining <= 0) {
        setState(() {
          isBlocked = false;
        });
        timer.cancel();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Back button ni bloklash
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        // Back button bosilganda hech narsa qilmaslik
        _preventExit();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        // System UI ni to'liq yashirish
        extendBodyBehindAppBar: true,
        extendBody: true,
        body: GestureDetector(
          // Barcha gesture'larni tutib olish va bloklash
          onScaleStart: (details) {
            _blockSystemGestures();
            _preventExit();
          },
          onScaleUpdate: (details) {
            // Scale gesture pan ni ham qamrab oladi
            _blockSystemGestures();
            _preventExit();
          },
          onScaleEnd: (details) {
            _blockSystemGestures();
            _preventExit();
          },
          onTap: () {
            // Ekranga bosilganda system UI ni yashirish
            _blockSystemGestures();
          },
          onDoubleTap: () {
            _blockSystemGestures();
            _preventExit();
          },
          onLongPress: () {
            _blockSystemGestures();
            _preventExit();
          },
          // Barcha gesture'larni tutib olish
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.red.shade900, Colors.black],
              ),
            ),
            // To'liq ekranni qamrab olish
            constraints: BoxConstraints.expand(),
            child: SafeArea(
              child: Column(
                children: [
                  // Header
                  Expanded(
                    flex: 2,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.lock, size: 80, color: Colors.white),
                        SizedBox(height: 20),
                        Text(
                          'TELEFON QULFLANGAN',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 10),
                        if (isBlocked)
                          Text(
                            'Bloklangan: ${blockTimeRemaining}s',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        else
                          Text(
                            'Parolni kiriting',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Password display
                  Expanded(
                    flex: 1,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(4, (index) {
                            return Container(
                              margin: EdgeInsets.symmetric(horizontal: 10),
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: index < enteredPassword.length
                                    ? Colors.white
                                    : Colors.white30,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                            );
                          }),
                        ),
                        SizedBox(height: 20),
                        if (showError)
                          Text(
                            'Noto\'g\'ri parol! ($attemptCount/3)',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Number pad
                  Expanded(
                    flex: 3,
                    child: Container(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        children: [
                          // Numbers 1-3
                          Expanded(
                            child: Row(
                              children: [
                                _buildNumberButton('1'),
                                _buildNumberButton('2'),
                                _buildNumberButton('3'),
                              ],
                            ),
                          ),
                          // Numbers 4-6
                          Expanded(
                            child: Row(
                              children: [
                                _buildNumberButton('4'),
                                _buildNumberButton('5'),
                                _buildNumberButton('6'),
                              ],
                            ),
                          ),
                          // Numbers 7-9
                          Expanded(
                            child: Row(
                              children: [
                                _buildNumberButton('7'),
                                _buildNumberButton('8'),
                                _buildNumberButton('9'),
                              ],
                            ),
                          ),
                          // 0 and clear
                          Expanded(
                            child: Row(
                              children: [
                                Expanded(child: Container()), // Empty space
                                _buildNumberButton('0'),
                                _buildClearButton(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNumberButton(String number) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.all(8),
        child: ElevatedButton(
          onPressed: isBlocked ? null : () => _onNumberPressed(number),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white24,
            foregroundColor: Colors.white,
            shape: CircleBorder(),
            padding: EdgeInsets.all(20),
          ),
          child: Text(
            number,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildClearButton() {
    return Expanded(
      child: Container(
        margin: EdgeInsets.all(8),
        child: ElevatedButton(
          onPressed: isBlocked ? null : _clearPassword,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red.shade700,
            foregroundColor: Colors.white,
            shape: CircleBorder(),
            padding: EdgeInsets.all(20),
          ),
          child: Icon(Icons.backspace, size: 24),
        ),
      ),
    );
  }
}

class UnlockedScreen extends StatelessWidget {
  const UnlockedScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Telefon Ochildi'),
        backgroundColor: Colors.green,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_open, size: 100, color: Colors.green),
            SizedBox(height: 20),
            Text(
              'Telefon muvaffaqiyatli ochildi!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            Text(
              'Parol: 0000',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => LockScreen()),
                );
              },
              child: Text('Qayta Qulflash'),
            ),
          ],
        ),
      ),
    );
  }
}
