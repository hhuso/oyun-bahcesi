import 'package:flutter/material.dart';
import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:confetti/confetti.dart';
import 'tic_tac_toe.dart';
import 'rock_paper_scissors.dart';
import 'main.dart'; // SnakeGamePage burada tanımlı
class GuessGame extends StatefulWidget {
  const GuessGame({super.key});

  @override
  State<GuessGame> createState() => _GuessGameState();
}

enum GameMode { userGuessing, computerGuessing }

class _GuessGameState extends State<GuessGame> {
  late ConfettiController _confettiController;
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  
  GameMode _currentMode = GameMode.userGuessing;
  
  // User Guessing Mode Variables
  late int _targetNumber;
  String _message = '';
  bool _isGameOver = false;
  List<int> _guesses = [];

  // Computer Guessing Mode Variables
  int _compMin = 1;
  int _compMax = 20;
  int _compGuess = 0;
  bool _compGameStarted = false;
  List<int> _compGuesses = [];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _startUserGuessingGame();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // --- USER GUESSING LOGIC ---

  void _startUserGuessingGame() {
    setState(() {
      _currentMode = GameMode.userGuessing;
      _targetNumber = Random().nextInt(20) + 1;
      _message = 'Ben bir sayı tuttum (1-20).\nBakalım bulabilecek misin?';
      _isGameOver = false;
      _guesses.clear();
      _controller.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  void _checkUserGuess() {
    if (_controller.text.isEmpty) return;

    final int? guess = int.tryParse(_controller.text);

    if (guess == null) {
      setState(() => _message = 'Lütfen geçerli bir sayı girin.');
      _controller.clear();
      _focusNode.requestFocus(); 
      return;
    }

    setState(() {
      _guesses.add(guess);
      
      if (guess == _targetNumber) {
        _message = 'Tebrikler! Bildin!\nSıra sende, aklından bir sayı tut.';
        _isGameOver = true;
        _confettiController.play();
        _focusNode.unfocus();
      } else if (guess < _targetNumber) {
        _message = 'Daha büyük bir sayı söyle.';
      } else {
        _message = 'Daha küçük bir sayı söyle.';
      }
    });

    _controller.clear();
    if (!_isGameOver) {
      _focusNode.requestFocus();
    }
  }

  // --- COMPUTER GUESSING LOGIC ---

  void _startComputerGuessingGame() {
    setState(() {
      _currentMode = GameMode.computerGuessing;
      _compMin = 1;
      _compMax = 20;
      _compGuesses.clear();
      _compGameStarted = false;
      _isGameOver = false;
      _message = 'Aklından 1 ile 20 arasında bir sayı tut.\nHazır olduğunda "Başla"ya bas.';
    });
  }

  void _makeComputerGuess() {
    if (_compMin > _compMax) {
      setState(() {
         _message = 'Hile yapıyorsun! Tutarlı cevaplar vermedin :)';
         _isGameOver = true;
      });
      return;
    }

    setState(() {
      // Binary search strategy with a tiny bit of randomness to feel "alive" 
      // but mostly binary search to be smart.
      if (_compMin == _compMax) {
        _compGuess = _compMin;
      } else {
        // Simple Binary Search
        _compGuess = (_compMin + _compMax) ~/ 2; 
      }
      _compGuesses.add(_compGuess);
      _message = 'Tahminim: $_compGuess';
    });
  }

  void _processFeedback(String feedback) {
    if (feedback == 'correct') {
      setState(() {
        _message = 'Yaşasın! Bildim!\nSıra tekrar bende.';
        _isGameOver = true;
        _confettiController.play();
      });
    } else if (feedback == 'higher') {
      setState(() {
        _compMin = _compGuess + 1;
        _makeComputerGuess();
      });
    } else if (feedback == 'lower') {
      setState(() {
        _compMax = _compGuess - 1;
        _makeComputerGuess();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sırayla Sayı Tahmin'),
        backgroundColor: Colors.deepPurple,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.deepPurple),
              child: Text('Oyunlar', style: TextStyle(color: Colors.white, fontSize: 24)),
            ),
            ListTile(
              leading: const Icon(Icons.casino),
              title: const Text('Sayı Tahmin'),
              selected: true,
              onTap: () {
                Navigator.pop(context); // Zaten buradayız
              },
            ),
            ListTile(
              leading: const Icon(Icons.grid_3x3),
              title: const Text('Tic Tac Toe'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const TicTacToePage()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.videogame_asset),
              title: const Text('Yılan Oyunu'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const SnakeGamePage()));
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
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  Text(
                    _message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 30),

                  // --- UI FOR USER GUESSING ---
                  if (_currentMode == GameMode.userGuessing) ...[
                    if (!_isGameOver) ...[
                      TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: 'Tahmininiz',
                        ),
                        onSubmitted: (_) => _checkUserGuess(),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _checkUserGuess,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                        ),
                        child: const Text('Tahmin Et', style: TextStyle(fontSize: 18)),
                      ),
                    ] else ...[
                      ElevatedButton(
                        onPressed: _startComputerGuessingGame,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                          backgroundColor: Colors.orange,
                        ),
                        child: const Text('Ben Tuttum, Sıra Sende', style: TextStyle(fontSize: 18)),
                      ),
                    ],
                    const SizedBox(height: 30),
                    if (_guesses.isNotEmpty) ...[
                      const Text('Senin Tahminlerin:', style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8.0,
                        children: _guesses.reversed.map((g) {
                          IconData icon;
                          if (g < _targetNumber) icon = Icons.arrow_upward;
                          else if (g > _targetNumber) icon = Icons.arrow_downward;
                          else icon = Icons.check;
                          
                          return Chip(
                            label: Text('$g'),
                            avatar: Icon(icon, size: 16),
                            backgroundColor: Colors.deepPurple.shade50,
                          );
                        }).toList(),
                      )
                    ]
                  ]
                  
                  // --- UI FOR COMPUTER GUESSING ---
                  else ...[
                    if (!_compGameStarted && !_isGameOver) ...[
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _compGameStarted = true;
                            _makeComputerGuess();
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                          backgroundColor: Colors.green,
                        ),
                        child: const Text('Tuttum, Başla!', style: TextStyle(fontSize: 18)),
                      ),
                    ] else if (_compGameStarted && !_isGameOver) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildFeedbackButton('Daha Küçük', Icons.arrow_downward, Colors.red, 'lower'),
                          const SizedBox(width: 10),
                          _buildFeedbackButton('Doğru', Icons.check, Colors.green, 'correct'),
                          const SizedBox(width: 10),
                          _buildFeedbackButton('Daha Büyük', Icons.arrow_upward, Colors.blue, 'higher'),
                        ],
                      ),
                    ] else if (_isGameOver) ...[
                      ElevatedButton(
                        onPressed: _startUserGuessingGame,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                          backgroundColor: Colors.green,
                        ),
                        child: const Text('Tekrar Oyna (Sen Tahmin Et)', style: TextStyle(fontSize: 18)),
                      ),
                    ],
                    const SizedBox(height: 30),
                    if (_compGuesses.isNotEmpty) ...[
                      const Text('Bilgisayarın Tahminleri:', style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 10),
                       Wrap(
                        spacing: 8.0,
                        children: _compGuesses.reversed.map((g) {
                          return Chip(
                            label: Text('$g'),
                            backgroundColor: Colors.orange.shade50,
                          );
                        }).toList(),
                      )
                    ]
                  ],
                ],
              ),
            ),
          ),
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              Colors.green,
              Colors.blue,
              Colors.pink,
              Colors.orange,
              Colors.purple
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackButton(String label, IconData icon, Color color, String action) {
    return ElevatedButton(
      onPressed: () => _processFeedback(action),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
        ],
      ),
    );
  }
}
