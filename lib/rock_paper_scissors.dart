import 'package:flutter/material.dart';
import 'dart:math';
import 'guess_game.dart';
import 'main.dart';
import 'tic_tac_toe.dart';

class RockPaperScissorsGame extends StatefulWidget {
  const RockPaperScissorsGame({super.key});

  @override
  State<RockPaperScissorsGame> createState() => _RockPaperScissorsGameState();
}

enum Move { rock, paper, scissors }

class _RockPaperScissorsGameState extends State<RockPaperScissorsGame> {
  Move? userMove;
  Move? computerMove;
  String result = 'Seçimini Yap!';
  int userScore = 0;
  int computerScore = 0;

  void _play(Move userChoice) {
    final random = Random();
    final computerChoice = Move.values[random.nextInt(Move.values.length)];

    setState(() {
      userMove = userChoice;
      computerMove = computerChoice;
      result = _determineWinner(userChoice, computerChoice);
    });
  }

  String _determineWinner(Move user, Move computer) {
    if (user == computer) {
      return 'Berabere!';
    }

    if ((user == Move.rock && computer == Move.scissors) ||
        (user == Move.paper && computer == Move.rock) ||
        (user == Move.scissors && computer == Move.paper)) {
      userScore++;
      return 'Kazandın! 🎉';
    } else {
      computerScore++;
      return 'Kaybettin! 🤖';
    }
  }

  void _resetGame() {
    setState(() {
      userMove = null;
      computerMove = null;
      result = 'Seçimini Yap!';
      userScore = 0;
      computerScore = 0;
    });
  }

  IconData _getIcon(Move move) {
    switch (move) {
      case Move.rock:
        return Icons.landscape; // Taş temsili
      case Move.paper:
        return Icons.article; // Kağıt temsili
      case Move.scissors:
        return Icons.cut; // Makas temsili
    }
  }

  String _getLabel(Move move) {
    switch (move) {
      case Move.rock:
        return 'Taş';
      case Move.paper:
        return 'Kağıt';
      case Move.scissors:
        return 'Makas';
    }
  }

  Color _getColor(Move move) {
    switch (move) {
      case Move.rock:
        return Colors.brown;
      case Move.paper:
        return Colors.blueGrey;
      case Move.scissors:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Taş Kağıt Makas'),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetGame,
            tooltip: 'Skoru Sıfırla',
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.teal),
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
              selected: true,
              onTap: () {
                 Navigator.pop(context); // Zaten buradayız
              },
            ),
          ],
        ),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Skor Tablosu
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                children: [
                  const Text('Sen', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Text('$userScore', style: const TextStyle(fontSize: 40, color: Colors.green)),
                ],
              ),
              const Text('VS', style: TextStyle(fontSize: 24, color: Colors.grey)),
              Column(
                children: [
                  const Text('Bilgisayar', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Text('$computerScore', style: const TextStyle(fontSize: 40, color: Colors.red)),
                ],
              ),
            ],
          ),

          // Oyun Alanı
          if (userMove != null && computerMove != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildChoiceDisplay(userMove!, 'Senin Seçimin'),
                _buildChoiceDisplay(computerMove!, 'Bilgisayar'),
              ],
            )
          else
            const Padding(
              padding: EdgeInsets.all(32.0),
              child: Text(
                'Başlamak için aşağıdan bir seçim yapın 👇',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            ),

          // Sonuç Mesajı
          Text(
            result,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.teal),
          ),

          // Kontroller
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildGameButton(Move.rock),
              _buildGameButton(Move.paper),
              _buildGameButton(Move.scissors),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChoiceDisplay(Move move, String label) {
    return Column(
      children: [
        Icon(_getIcon(move), size: 100, color: _getColor(move)),
        const SizedBox(height: 10),
        Text(label, style: const TextStyle(fontSize: 16)),
        Text(_getLabel(move), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildGameButton(Move move) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: _getColor(move),
        padding: const EdgeInsets.all(20),
        shape: const CircleBorder(),
      ),
      onPressed: () => _play(move),
      child: Icon(_getIcon(move), size: 40, color: Colors.white),
    );
  }
}
