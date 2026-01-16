import 'package:flutter/material.dart';
import 'main.dart'; // For SnakeGamePage
import 'guess_game.dart';
import 'rock_paper_scissors.dart';

class TicTacToePage extends StatefulWidget {
  const TicTacToePage({super.key});

  @override
  State<TicTacToePage> createState() => _TicTacToePageState();
}

class _TicTacToePageState extends State<TicTacToePage> {
  List<String> board = List.filled(9, '');
  String currentPlayer = 'X';
  String winner = '';
  bool isDraw = false;
  int xScore = 0;
  int oScore = 0;

  void _handleTap(int index) {
    if (board[index] == '' && winner == '') {
      setState(() {
        board[index] = currentPlayer;
        if (_checkWinner(currentPlayer)) {
          winner = currentPlayer;
          if (winner == 'X') xScore++;
          if (winner == 'O') oScore++;
        } else if (!board.contains('')) {
          isDraw = true;
        } else {
          currentPlayer = currentPlayer == 'X' ? 'O' : 'X';
        }
      });
    }
  }

  bool _checkWinner(String player) {
    List<List<int>> winPatterns = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8], // Rows
      [0, 3, 6], [1, 4, 7], [2, 5, 8], // Cols
      [0, 4, 8], [2, 4, 6]             // Diagonals
    ];

    for (var pattern in winPatterns) {
      if (board[pattern[0]] == player &&
          board[pattern[1]] == player &&
          board[pattern[2]] == player) {
        return true;
      }
    }
    return false;
  }

  void _resetGame() {
    setState(() {
      board = List.filled(9, '');
      winner = '';
      isDraw = false;
      currentPlayer = 'X';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: const Text('Tic Tac Toe'),
        backgroundColor: Colors.grey[850],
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
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const GuessGame()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.grid_3x3),
              title: const Text('Tic Tac Toe'),
              selected: true,
              onTap: () {
                 Navigator.pop(context); // Close drawer
              },
            ),
            ListTile(
              leading: const Icon(Icons.videogame_asset),
              title: const Text('Yılan Oyunu'),
              onTap: () {
                Navigator.pop(context); // Close drawer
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
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildScoreBoard('Oyuncu X', xScore, Colors.blue),
                  const SizedBox(width: 20),
                  _buildScoreBoard('Oyuncu O', oScore, Colors.red),
                ],
              ),
              const SizedBox(height: 20),
              if (winner != '')
                Text('$winner Kazandı!', style: const TextStyle(fontSize: 32, color: Colors.green, fontWeight: FontWeight.bold))
              else if (isDraw)
                const Text('Berabere!', style: TextStyle(fontSize: 32, color: Colors.orange, fontWeight: FontWeight.bold))
              else
                Text('Sıra: $currentPlayer', style: TextStyle(fontSize: 24, color: currentPlayer == 'X' ? Colors.blue : Colors.red)),
              
              const SizedBox(height: 20),
              // GridView'i sınırlandırmak için ConstrainedBox veya Container kullanıyoruz
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(), // Scroll cakismasini onle
                      shrinkWrap: true,
                      itemCount: 9,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 5,
                        mainAxisSpacing: 5,
                      ),
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () => _handleTap(index),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[800],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Text(
                                board[index],
                                style: TextStyle(
                                  // Font boyutunu dinamik yap veya küçült
                                  fontSize: 48, 
                                  fontWeight: FontWeight.bold,
                                  color: board[index] == 'X' ? Colors.blue : Colors.red,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _resetGame,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  backgroundColor: Colors.white,
                ),
                child: const Text('Oyunu Sıfırla', style: TextStyle(fontSize: 18, color: Colors.black)),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScoreBoard(String player, int score, Color color) {
    return Column(
      children: [
        Text(player, style: TextStyle(fontSize: 20, color: color, fontWeight: FontWeight.bold)),
        Text(score.toString(), style: const TextStyle(fontSize: 24, color: Colors.white)),
      ],
    );
  }
}
