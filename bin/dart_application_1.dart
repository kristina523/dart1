// bin/main.dart
import 'dart:io';
import 'package:dart_application_1/dart_application_1.dart';

/// Главная функция - точка входа в приложение
void main() {
  _displayWelcomeMessage();
  
  final gameController = GameController();
  
  // Главный игровой цикл
  while (true) {
    gameController.startNewGame();
    if (!gameController.askToPlayAgain()) {
      break;
    }
  }

  _displayGoodbyeMessage();
}

/// Отображает приветственное сообщение
void _displayWelcomeMessage() {
  print('╔══════════════════════════════╗');
  print('║    КРЕСТИКИ-НОЛИКИ v2.1      ║');
  print('║      Улучшенная версия       ║');
  print('╚══════════════════════════════╝');
}

/// Отображает прощальное сообщение
void _displayGoodbyeMessage() {
  print('\n🎮 Спасибо за игру! До свидания!');
}

/// Контроллер игры - управляет игровым процессом
class GameController {
  final TicTacToe _game = TicTacToe();
  
  /// Запускает новую игру
  void startNewGame() {
    _chooseGameMode();
    final boardSize = _getBoardSize();
    _game.initializeBoard(boardSize);
    
    print('\n🎲 Игра начинается! Первым ходит: ${_game.getCurrentPlayerSymbol()}');
    
    _playGameSession();
    _showGameResults();
  }
  
  /// Основной игровой цикл
  void _playGameSession() {
    while (!_game.gameOver) {
      _game.printBoard();
      
      if (_game.isRobotTurn()) {
        _makeRobotMove();
      } else {
        _makePlayerMove();
      }
    }
  }
  
  /// Выбор режима игры
  void _chooseGameMode() {
    print('\n📋 Выберите режим игры:');
    print('1 - Игра против друга');
    print('2 - Игра против робота');
    
    while (true) {
      stdout.write('Ваш выбор (1/2): ');
      final input = stdin.readLineSync();
      
      if (input == '2') {
        _game.mode = GameMode.vsRobot;
        print('Выбран режим против робота');
        break;
      } else if (input == '1' || input == null || input.isEmpty) {
        _game.mode = GameMode.vsHuman;
        print('Выбран режим против друга');
        break;
      } else {
        print('Неверный ввод! Введите 1 или 2');
      }
    }
  }
  
  /// Получение размера игрового поля от пользователя
  int _getBoardSize() {
    while (true) {
      stdout.write('Введите размер игрового поля (3-10): ');
      final input = stdin.readLineSync();
      
      if (input == null || input.isEmpty) {
        print('Используется размер по умолчанию: 3x3');
        return 3;
      }
      
      try {
        final size = int.parse(input);
        if (size >= 3 && size <= 10) {
          print('Размер поля: ${size}x$size');
          return size;
        } else {
          print('Размер должен быть от 3 до 10!');
        }
      } catch (e) {
        print('Пожалуйста, введите число от 3 до 10!');
      }
    }
  }
  
  /// Обработка хода робота
  void _makeRobotMove() {
    print('Робот (${_game.getCurrentPlayerSymbol()}) думает...');
    sleep(Duration(milliseconds: 1000));

    _game.makeRobotMove();

    // Проверяем результат хода
    _checkGameState();
  }
  
  /// Обработка хода игрока
  void _makePlayerMove() {
    final currentPlayerSymbol = _game.getCurrentPlayerSymbol();
    print('Ход игрока $currentPlayerSymbol');

    while (true) {
      try {
        stdout.write('Введите строку (1-${_game.size}): ');
        final rowInput = stdin.readLineSync();
        
        stdout.write('Введите столбец (1-${_game.size}): ');
        final colInput = stdin.readLineSync();

        if (rowInput == null || colInput == null || rowInput.isEmpty || colInput.isEmpty) {
          print('Пожалуйста, введите оба значения!');
          continue;
        }

        final row = int.parse(rowInput) - 1;
        final col = int.parse(colInput) - 1;

        if (_game.makeMove(row, col)) {
          break;
        } else {
          print('Неверный ход! Ячейка занята или вне диапазона.');
        }
      } on FormatException {
        print('Пожалуйста, введите числа!');
      }
    }
  }
  
  /// Проверяет состояние игры после хода
  void _checkGameState() {
    if (_game.gameOver) return;
    
    // Находим последний ход для проверки победы
    int lastRow = -1;
    int lastCol = -1;
    
    for (int i = 0; i < _game.size; i++) {
      for (int j = 0; j < _game.size; j++) {
        if (_game.board[i][j] == _game.currentPlayer) {
          lastRow = i;
          lastCol = j;
        }
      }
    }

    if (lastRow != -1 && _game.checkWin(lastRow, lastCol)) {
      _game.gameOver = true;
      _game.winner = _game.currentPlayer;
      if (_game.winner == Player.X) {
        _game.player1Wins++;
      } else {
        _game.player2Wins++;
      }
    } else if (_game.isBoardFull()) {
      _game.gameOver = true;
      _game.draws++;
    } else {
      _game.currentPlayer = _game.currentPlayer == Player.X ? Player.O : Player.X;
    }
  }
  
  /// Показать результаты игры
  void _showGameResults() {
    print('\n' + '=' * 40);
    print('РЕЗУЛЬТАТЫ ИГРЫ');
    print('=' * 40);
    
    _game.printBoard();

    if (_game.winner != Player.none) {
      final winnerSymbol = _game.getWinnerSymbol();
      if (_game.isAgainstRobot() && _game.winner == Player.O) {
        print('РОБОТ ПОБЕДИЛ!');
      } else {
        print('ПОБЕДИЛ ИГРОК $winnerSymbol!');
      }
    } else {
      print('НИЧЬЯ!');
    }

    _game.printStats();
  }
  
  /// Спросить пользователя, хочет ли он играть снова
  bool askToPlayAgain() {
    while (true) {
      print('\n' + '-' * 40);
      stdout.write('Хотите сыграть еще раз? (y/n): ');
      final playAgain = stdin.readLineSync()?.toLowerCase();

      if (playAgain == 'n' || playAgain == 'нет') {
        return false;
      } else if (playAgain == 'y' || playAgain == 'да' || playAgain == '') {
        print('\n' + '=' * 40);
        print('НОВАЯ ИГРА');
        print('=' * 40);
        return true;
      } else {
        print('Пожалуйста, введите y или n');
      }
    }
  }
}
