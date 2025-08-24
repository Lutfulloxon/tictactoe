import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const TicTacToeApp());
}

class TicTacToeApp extends StatelessWidget {
  const TicTacToeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tic Tac Toe',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      debugShowCheckedModeBanner: false,
      home: const WelcomeScreen(),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF8E44AD), // Binafsha
              Color(0xFF9B59B6), // Ochroq binafsha
              Color(0xFFAB47BC), // Pushti-binafsha
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo yoki sarlavha
              Container(
                padding: const EdgeInsets.all(20),
                child: const Text(
                  '🎮 TIC TAC TOE',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        blurRadius: 10.0,
                        color: Colors.black26,
                        offset: Offset(2.0, 2.0),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 50),

              // Bot ga qarshi tugmasi
              Container(
                width: 250,
                height: 60,
                margin: const EdgeInsets.symmetric(vertical: 10),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const TicTacToeGame(isVsBot: true),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.smart_toy, size: 28),
                      SizedBox(width: 10),
                      Text(
                        'Bot ga qarshi',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 1 vs 1 tugmasi
              Container(
                width: 250,
                height: 60,
                margin: const EdgeInsets.symmetric(vertical: 10),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const TicTacToeGame(isVsBot: false),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.people, size: 28),
                      SizedBox(width: 10),
                      Text(
                        '1 vs 1',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Qo'shimcha ma'lumot
              const Text(
                'O\'yin rejimini tanlang',
                style: TextStyle(fontSize: 16, color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TicTacToeGame extends StatefulWidget {
  final bool isVsBot;

  const TicTacToeGame({super.key, required this.isVsBot});

  @override
  State<TicTacToeGame> createState() => _TicTacToeGameState();
}

class _TicTacToeGameState extends State<TicTacToeGame> {
  // O'yin maydoni - 3x3 grid
  List<List<String>> board = [
    ['', '', ''],
    ['', '', ''],
    ['', '', ''],
  ];

  // Hozirgi o'yinchi (X yoki O)
  String currentPlayer = 'X';

  // O'yin tugaganmi?
  bool gameOver = false;

  // G'olib
  String winner = '';

  // Durang holatimi?
  bool isDraw = false;

  // Random generator bot uchun
  final Random random = Random();

  // Katakchani bosish
  void makeMove(int row, int col) {
    if (board[row][col] == '' && !gameOver) {
      setState(() {
        board[row][col] = currentPlayer;

        // G'olibni tekshirish
        if (checkWinner()) {
          gameOver = true;
          winner = currentPlayer;
        } else if (isBoardFull()) {
          gameOver = true;
          isDraw = true;
        } else {
          // O'yinchini almashtirish
          currentPlayer = currentPlayer == 'X' ? 'O' : 'X';

          // Agar bot rejimi va O o'yinchining navbati bo'lsa, bot o'ynaydi
          if (widget.isVsBot && currentPlayer == 'O' && !gameOver) {
            Future.delayed(const Duration(milliseconds: 500), () {
              makeBotMove();
            });
          }
        }
      });
    }
  }

  // Bot harakati
  void makeBotMove() {
    if (gameOver) return;

    // Avval g'alaba qilish imkoniyatini tekshirish
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (board[i][j] == '') {
          board[i][j] = 'O';
          if (checkWinner()) {
            setState(() {
              gameOver = true;
              winner = 'O';
            });
            return;
          }
          board[i][j] = '';
        }
      }
    }

    // Keyin raqibning g'alabasini to'xtatish
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (board[i][j] == '') {
          board[i][j] = 'X';
          if (checkWinner()) {
            setState(() {
              board[i][j] = 'O';
              currentPlayer = 'X';
              if (isBoardFull()) {
                gameOver = true;
                isDraw = true;
              }
            });
            return;
          }
          board[i][j] = '';
        }
      }
    }

    // Markazni olishga harakat qilish
    if (board[1][1] == '') {
      setState(() {
        board[1][1] = 'O';
        currentPlayer = 'X';
        if (isBoardFull()) {
          gameOver = true;
          isDraw = true;
        }
      });
      return;
    }

    // Burchaklarni olishga harakat qilish
    List<List<int>> corners = [
      [0, 0],
      [0, 2],
      [2, 0],
      [2, 2],
    ];
    corners.shuffle(random);
    for (var corner in corners) {
      if (board[corner[0]][corner[1]] == '') {
        setState(() {
          board[corner[0]][corner[1]] = 'O';
          currentPlayer = 'X';
          if (isBoardFull()) {
            gameOver = true;
            isDraw = true;
          }
        });
        return;
      }
    }

    // Qolgan bo'sh joylardan tasodifiy tanlash
    List<List<int>> emptySpots = [];
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (board[i][j] == '') {
          emptySpots.add([i, j]);
        }
      }
    }

    if (emptySpots.isNotEmpty) {
      var randomSpot = emptySpots[random.nextInt(emptySpots.length)];
      setState(() {
        board[randomSpot[0]][randomSpot[1]] = 'O';
        currentPlayer = 'X';
        if (isBoardFull()) {
          gameOver = true;
          isDraw = true;
        }
      });
    }
  }

  // G'olibni tekshirish
  bool checkWinner() {
    // Qatorlarni tekshirish
    for (int i = 0; i < 3; i++) {
      if (board[i][0] == currentPlayer &&
          board[i][1] == currentPlayer &&
          board[i][2] == currentPlayer) {
        return true;
      }
    }

    // Ustunlarni tekshirish
    for (int i = 0; i < 3; i++) {
      if (board[0][i] == currentPlayer &&
          board[1][i] == currentPlayer &&
          board[2][i] == currentPlayer) {
        return true;
      }
    }

    // Diagonallarni tekshirish
    if (board[0][0] == currentPlayer &&
        board[1][1] == currentPlayer &&
        board[2][2] == currentPlayer) {
      return true;
    }

    if (board[0][2] == currentPlayer &&
        board[1][1] == currentPlayer &&
        board[2][0] == currentPlayer) {
      return true;
    }

    return false;
  }

  // Maydon to'lganmi?
  bool isBoardFull() {
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (board[i][j] == '') {
          return false;
        }
      }
    }
    return true;
  }

  // O'yinni qayta boshlash
  void resetGame() {
    setState(() {
      board = [
        ['', '', ''],
        ['', '', ''],
        ['', '', ''],
      ];
      currentPlayer = 'X';
      gameOver = false;
      winner = '';
      isDraw = false;
    });
  }

  // G'olib matnini olish
  String _getWinnerText() {
    if (widget.isVsBot) {
      if (winner == 'X') {
        return 'Siz g\'olib bo\'ldingiz! 🎉';
      } else {
        return 'Bot g\'olib bo\'ldi! 🤖';
      }
    } else {
      return '$winner g\'olib!';
    }
  }

  // Hozirgi o'yinchi matnini olish
  String _getCurrentPlayerText() {
    if (widget.isVsBot) {
      if (currentPlayer == 'X') {
        return 'Sizning navbatingiz (X)';
      } else {
        return 'Bot o\'ynayapti... 🤖';
      }
    } else {
      return '$currentPlayer o\'yinchining navbati';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Text(widget.isVsBot ? 'Bot ga qarshi' : '1 vs 1'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.deepPurple,
              Color(0xFF9B59B6), // Ochroq binafsha
              Color(0xFF9B59B6), // Pushti-binafsha
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // O'yin rejimi ko'rsatkichi
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    widget.isVsBot ? Icons.smart_toy : Icons.people,
                    color: widget.isVsBot ? Colors.orange : Colors.green,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    widget.isVsBot
                        ? 'Siz vs Bot'
                        : 'O\'yinchi 1 vs O\'yinchi 2',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: widget.isVsBot ? Colors.orange : Colors.green,
                    ),
                  ),
                ],
              ),
            ),

            // O'yin holati
            Container(
              padding: const EdgeInsets.all(20),
              child: Text(
                gameOver
                    ? (isDraw ? 'Durang!' : _getWinnerText())
                    : _getCurrentPlayerText(),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: gameOver && isDraw ? Colors.red : Colors.white,
                ),
              ),
            ),

            // O'yin maydoni
            Container(
              margin: const EdgeInsets.all(20),
              child: GridView.builder(
                shrinkWrap: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 5,
                  mainAxisSpacing: 5,
                ),
                itemCount: 9,
                itemBuilder: (context, index) {
                  int row = index ~/ 3;
                  int col = index % 3;

                  return GestureDetector(
                    onTap: () => makeMove(row, col),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF6A1B9A), // To'q binafsha
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: const Color(0xFF8E44AD),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          board[row][col],
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Qayta boshlash tugmasi
            ElevatedButton(
              onPressed: resetGame,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6A1B9A),
                foregroundColor: Colors.white,
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 15,
                ),
              ),
              child: const Text('Yangi o\'yin', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}
