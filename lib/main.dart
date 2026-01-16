import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'tic_tac_toe.dart'; // Import the new page
import 'guess_game.dart';
import 'rock_paper_scissors.dart';

void main() {
  runApp(const SnakeGameApp());
}

class SnakeGameApp extends StatelessWidget {
  const SnakeGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Snake Game',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.dark,
        ),
      ),
      home: const GuessGame(),
    );
  }
}

class SnakeGamePage extends StatefulWidget {
  const SnakeGamePage({super.key});

  @override
  State<SnakeGamePage> createState() => _SnakeGamePageState();
}

enum Direction { up, down, left, right }

class _SnakeGamePageState extends State<SnakeGamePage> {
  // Grid ayarları
  static const int squaresPerRow = 20;
  static const int squaresPerCol = 30; // Yaklaşık oran
  static const int totalSquares = squaresPerRow * squaresPerCol;

  // Oyun durumu
  List<int> snake = [];
  int food = 0;
  Direction direction = Direction.down;
  bool isPlaying = false;
  Timer? gameTimer;
  int score = 0;
  
  // Hız ayarı (ms)
  int speed = 300;

  @override
  void initState() {
    super.initState();
    _resetGame();
  }

  void _resetGame() {
    setState(() {
      snake = [
        (squaresPerCol ~/ 2) * squaresPerRow + (squaresPerRow ~/ 2), // Başlangıç kafası
        ((squaresPerCol ~/ 2) - 1) * squaresPerRow + (squaresPerRow ~/ 2), // Gövde
      ];
      direction = Direction.down;
      isPlaying = false;
      score = 0;
      speed = 300;
      _generateFood();
    });
    gameTimer?.cancel();
  }

  void _startGame() {
    setState(() {
      isPlaying = true;
    });
    gameTimer = Timer.periodic(Duration(milliseconds: speed), (Timer timer) {
      _updateSnake();
    });
  }

  void _generateFood() {
    final random = Random();
    int newFood;
    do {
      newFood = random.nextInt(totalSquares);
    } while (snake.contains(newFood));
    setState(() {
      food = newFood;
    });
  }

  void _updateSnake() {
    setState(() {
      int newHead;
      int head = snake.first;

      switch (direction) {
        case Direction.up:
          if (head < squaresPerRow) {
            newHead = head + (totalSquares - squaresPerRow); // Alttan çık
          } else {
            newHead = head - squaresPerRow;
          }
          break;
        case Direction.down:
          if (head >= totalSquares - squaresPerRow) {
            newHead = head - (totalSquares - squaresPerRow); // Üstten çık
          } else {
            newHead = head + squaresPerRow;
          }
          break;
        case Direction.left:
          if (head % squaresPerRow == 0) {
            newHead = head + squaresPerRow - 1; // Sağdan çık
          } else {
            newHead = head - 1;
          }
          break;
        case Direction.right:
          if ((head + 1) % squaresPerRow == 0) {
            newHead = head - squaresPerRow + 1; // Soldan çık
          } else {
            newHead = head + 1;
          }
          break;
      }

      if (snake.contains(newHead)) {
        _gameOver();
        return;
      }

      snake.insert(0, newHead);

      if (newHead == food) {
        score++;
        // Hızlandırma mekanizması: Daha belirgin hızlanma (her yem -10ms)
        if (speed > 50) speed -= 10;
        
        // Timer'ı yeni hızla güncelle
        gameTimer?.cancel();
        gameTimer = Timer.periodic(Duration(milliseconds: speed), (Timer timer) {
          _updateSnake();
        });
        _generateFood();
      } else {
        snake.removeLast();
      }
    });
  }

  void _togglePause() {
    setState(() {
      if (isPlaying) {
        gameTimer?.cancel();
        isPlaying = false;
      } else {
        isPlaying = true;
        gameTimer = Timer.periodic(Duration(milliseconds: speed), (Timer timer) {
          _updateSnake();
        });
      }
    });
  }

  void _gameOver() {
    gameTimer?.cancel();
    setState(() {
      isPlaying = false;
    });
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Oyun Bitti!'),
          content: Text('Skorun: $score'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _resetGame();
                _startGame();
              },
              child: const Text('Tekrar Oyna'),
            ),
          ],
        );
      },
    );
  }

  // Klavye kontrolü için
  void _handleKeyEvent(RawKeyEvent event) {
    if (event is RawKeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.arrowUp && direction != Direction.down) {
        direction = Direction.up;
      } else if (event.logicalKey == LogicalKeyboardKey.arrowDown && direction != Direction.up) {
        direction = Direction.down;
      } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft && direction != Direction.right) {
        direction = Direction.left;
      } else if (event.logicalKey == LogicalKeyboardKey.arrowRight && direction != Direction.left) {
        direction = Direction.right;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return RawKeyboardListener(
      focusNode: FocusNode(),
      autofocus: true,
      onKey: _handleKeyEvent,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: const Text('Yılan Oyunu'),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              const DrawerHeader(
                decoration: BoxDecoration(color: Colors.green),
                child: Text('Oyunlar', style: TextStyle(color: Colors.white, fontSize: 24)),
              ),
            ListTile(
              leading: const Icon(Icons.casino),
              title: const Text('Sayı Tahmin'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const GuessGame()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.grid_3x3),
              title: const Text('Tic Tac Toe'),
              onTap: () {
                Navigator.pop(context); // Draweri kapat
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const TicTacToePage()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.videogame_asset),
              title: const Text('Yılan Oyunu'),
              selected: true,
              onTap: () {
                 Navigator.pop(context); // Zaten buradayız
              },
            ),
              ListTile(
                leading: const Icon(Icons.cut),
                title: const Text('Taş Kağıt Makas'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const RockPaperScissorsGame()));
                },
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            // Üst Bilgi Paneli
            Expanded(
              flex: 1,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Skor: $score',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    Row(
                      children: [
                        if (isPlaying || (gameTimer != null && !isPlaying && snake.isNotEmpty))
                          IconButton(
                            icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                            color: Colors.white,
                            iconSize: 32,
                            onPressed: _togglePause,
                            tooltip: isPlaying ? 'Durdur' : 'Devam Et',
                          )
                        else if (!isPlaying && gameTimer == null)
                          ElevatedButton(
                            onPressed: _startGame,
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                            child: const Text('BAŞLAT', style: TextStyle(color: Colors.white)),
                          ),
                        const SizedBox(width: 10),
                        IconButton(
                          icon: const Icon(Icons.refresh),
                          color: Colors.redAccent,
                          iconSize: 32,
                          onPressed: _resetGame,
                          tooltip: 'Yeniden Başlat',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            // Oyun Alanı Grid
            Expanded(
              flex: 8, // Geniş alan
              child: Center(
                child: AspectRatio(
                  aspectRatio: squaresPerRow / squaresPerCol,
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[800]!),
                    ),
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: totalSquares,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: squaresPerRow,
                      ),
                      itemBuilder: (context, index) {
                        if (snake.contains(index)) {
                          // Yılanın başı mı gövdesi mi?
                          bool isHead = snake.first == index;
                          return Container(
                            margin: const EdgeInsets.all(1),
                            decoration: BoxDecoration(
                              color: isHead ? Colors.greenAccent : Colors.green,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        } else if (index == food) {
                          return Container(
                            margin: const EdgeInsets.all(1),
                            decoration: BoxDecoration(
                              color: Colors.redAccent,
                              shape: BoxShape.circle,
                            ),
                          );
                        } else {
                          return Container(
                            color: Colors.grey[900],
                            margin: const EdgeInsets.all(1),
                          );
                        }
                      },
                    ),
                  ),
                ),
              ),
            ),

            // Mobil Kontroller (Web'de de görünür olsa da klavye öncelikli)
            Expanded(
              flex: 2,
              child: Container(
                 color: Colors.grey[900],
                 child: Row(
                   mainAxisAlignment: MainAxisAlignment.center,
                   children: [
                     // Sol butonu
                     IconButton(
                       iconSize: 50,
                       icon: const Icon(Icons.arrow_left, color: Colors.white),
                       onPressed: () {
                         if (direction != Direction.right) direction = Direction.left;
                       },
                     ),
                     Column(
                       mainAxisAlignment: MainAxisAlignment.center,
                       children: [
                         IconButton(
                           iconSize: 50,
                           icon: const Icon(Icons.arrow_drop_up, color: Colors.white),
                           onPressed: () {
                             if (direction != Direction.down) direction = Direction.up;
                           },
                         ),
                         IconButton(
                           iconSize: 50,
                           icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                           onPressed: () {
                             if (direction != Direction.up) direction = Direction.down;
                           },
                         ),
                       ],
                     ),
                     // Sağ butonu
                     IconButton(
                       iconSize: 50,
                       icon: const Icon(Icons.arrow_right, color: Colors.white),
                       onPressed: () {
                         if (direction != Direction.left) direction = Direction.right;
                       },
                     ),
                   ],
                 ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
