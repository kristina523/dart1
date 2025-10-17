
import 'dart:math';

/// Перечисление для игроков
enum Player { X, O, none }

/// Перечисление для режимов игры
enum GameMode { vsHuman, vsRobot }

/// Основной класс игры в крестики-нолики
class TicTacToe {
  late List<List<Player>> board;
  late int size;
  Player currentPlayer = Player.X;
  GameMode mode = GameMode.vsHuman;
  bool gameOver = false;
  Player winner = Player.none;
  
  // Статистика игр
  int player1Wins = 0;
  int player2Wins = 0;
  int draws = 0;
  
  // Константы для отображения
  static const String _horizontalLine = '═';
  static const String _verticalLine = '║';
  static const String _corner = '║';

  /// Инициализирует игровое поле заданного размера
  void initializeBoard(int boardSize) {
    size = boardSize;
    board = List.generate(size, (_) => List.filled(size, Player.none));
    _resetGameState();
    currentPlayer = _getRandomPlayer();
  }
  
  /// Сбрасывает состояние игры
  void _resetGameState() {
    gameOver = false;
    winner = Player.none;
  }

  /// Выбирает случайного игрока для первого хода
  Player _getRandomPlayer() {
    return Random().nextBool() ? Player.X : Player.O;
  }

  /// Выводит игровое поле в консоль
  void printBoard() {
    final horizontalLine = _horizontalLine * (size * 4 + 1);
    print('\n$horizontalLine');
    
    for (int i = 0; i < size; i++) {
      String row = _verticalLine;
      for (int j = 0; j < size; j++) {
        final symbol = _getPlayerSymbol(board[i][j]);
        row += ' $symbol $_verticalLine';
      }
      print(row);
      print(horizontalLine);
    }
    print('');
  }

  /// Возвращает символ для игрока
  String _getPlayerSymbol(Player player) {
    switch (player) {
      case Player.X:
        return 'X';
      case Player.O:
        return 'O';
      case Player.none:
        return ' ';
    }
  }

  /// Выполняет ход игрока
  bool makeMove(int row, int col) {
    if (!_isValidMove(row, col)) {
      return false;
    }
    
    board[row][col] = currentPlayer;
    
    if (checkWin(row, col)) {
      _handleWin();
    } else if (isBoardFull()) {
      _handleDraw();
    } else {
      _switchPlayer();
    }
    
    return true;
  }

  /// Проверяет, является ли ход валидным
  bool _isValidMove(int row, int col) {
    return row >= 0 && 
           row < size && 
           col >= 0 && 
           col < size && 
           board[row][col] == Player.none;
  }

  /// Обрабатывает победу
  void _handleWin() {
    gameOver = true;
    winner = currentPlayer;
    if (winner == Player.X) {
      player1Wins++;
    } else {
      player2Wins++;
    }
  }

  /// Обрабатывает ничью
  void _handleDraw() {
    gameOver = true;
    draws++;
  }

  /// Переключает текущего игрока
  void _switchPlayer() {
    currentPlayer = currentPlayer == Player.X ? Player.O : Player.X;
  }

  /// Проверяет, есть ли победа после последнего хода
  bool checkWin(int lastRow, int lastCol) {
    return _checkRowWin(lastRow) ||
           _checkColumnWin(lastCol) ||
           _checkMainDiagonalWin(lastRow, lastCol) ||
           _checkAntiDiagonalWin(lastRow, lastCol);
  }

  /// Проверяет победу в строке
  bool _checkRowWin(int row) {
    return board[row].every((cell) => cell == currentPlayer);
  }

  /// Проверяет победу в столбце
  bool _checkColumnWin(int col) {
    return board.every((row) => row[col] == currentPlayer);
  }

  /// Проверяет победу на главной диагонали
  bool _checkMainDiagonalWin(int row, int col) {
    if (row != col) return false;
    for (int i = 0; i < size; i++) {
      if (board[i][i] != currentPlayer) {
        return false;
      }
    }
    return true;
  }

  /// Проверяет победу на побочной диагонали
  bool _checkAntiDiagonalWin(int row, int col) {
    if (row + col != size - 1) return false;
    for (int i = 0; i < size; i++) {
      if (board[i][size - 1 - i] != currentPlayer) {
        return false;
      }
    }
    return true;
  }

  /// Проверяет, заполнено ли все поле
  bool isBoardFull() {
    return board.every((row) => row.every((cell) => cell != Player.none));
  }
  
  // Добавьте этот метод в класс TicTacToe

  /// Выполняет ход робота
  void makeRobotMove() {
    final availableMoves = _getAvailableMoves();
    
    if (availableMoves.isNotEmpty) {
      final move = _findBestMove() ?? _getRandomMove(availableMoves);
      board[move[0]][move[1]] = currentPlayer;
    }
  }
  
  /// Получает список доступных ходов
  List<List<int>> _getAvailableMoves() {
    final moves = <List<int>>[];
    for (int i = 0; i < size; i++) {
      for (int j = 0; j < size; j++) {
        if (board[i][j] == Player.none) {
          moves.add([i, j]);
        }
      }
    }
    return moves;
  }
  
  /// Находит лучший ход для робота
  List<int>? _findBestMove() {
    // 1. Попытка выиграть
    final winningMove = _findWinningMove(currentPlayer);
    if (winningMove != null) return winningMove;

    // 2. Попытка заблокировать игрока
    final blockingMove = _findWinningMove(_getOpponent());
    if (blockingMove != null) return blockingMove;

    return null; // Случайный ход будет выбран в makeRobotMove
  }
  
  /// Получает случайный ход из доступных
  List<int> _getRandomMove(List<List<int>> availableMoves) {
    final random = Random();
    return availableMoves[random.nextInt(availableMoves.length)];
  }

  /// Находит выигрышный ход для указанного игрока
  List<int>? _findWinningMove(Player player) {
    for (int i = 0; i < size; i++) {
      for (int j = 0; j < size; j++) {
        if (board[i][j] == Player.none) {
          board[i][j] = player;
          final isWin = _checkWinForPlayer(i, j, player);
          board[i][j] = Player.none;
          if (isWin) {
            return [i, j];
          }
        }
      }
    }
    return null;
  }

  /// Проверяет победу для конкретного игрока
  bool _checkWinForPlayer(int row, int col, Player player) {
    // Временно устанавливаем игрока для проверки
    final originalValue = board[row][col];
    board[row][col] = player;

    final isWin = _checkRowWinForPlayer(row, player) ||
                  _checkColumnWinForPlayer(col, player) ||
                  _checkMainDiagonalWinForPlayer(player) ||
                  _checkAntiDiagonalWinForPlayer(player);

    // Восстанавливаем оригинальное значение
    board[row][col] = originalValue;
    return isWin;
  }

  /// Проверяет победу в строке для конкретного игрока
  bool _checkRowWinForPlayer(int row, Player player) {
    return board[row].every((cell) => cell == player);
  }

  /// Проверяет победу в столбце для конкретного игрока
  bool _checkColumnWinForPlayer(int col, Player player) {
    return board.every((row) => row[col] == player);
  }

  /// Проверяет победу на главной диагонали для конкретного игрока
  bool _checkMainDiagonalWinForPlayer(Player player) {
    for (int i = 0; i < size; i++) {
      if (board[i][i] != player) {
        return false;
      }
    }
    return true;
  }

  /// Проверяет победу на побочной диагонали для конкретного игрока
  bool _checkAntiDiagonalWinForPlayer(Player player) {
    for (int i = 0; i < size; i++) {
      if (board[i][size - 1 - i] != player) {
        return false;
      }
    }
    return true;
  }

  /// Возвращает противоположного игрока
  Player _getOpponent() {
    return currentPlayer == Player.X ? Player.O : Player.X;
  }

  /// Выводит статистику игр
  void printStats() {
    final stats = '''
╔══════════════════════════════╗
║          СТАТИСТИКА          ║
╠══════════════════════════════╣
║ Игрок X побед: ${player1Wins.toString().padRight(12)}  ║
║ Игрок O побед: ${player2Wins.toString().padRight(12)}  ║
║ Ничьих:       ${draws.toString().padRight(12)}   ║
╚══════════════════════════════╝
''';
    
    print(stats);
  }

  /// Сбрасывает статистику
  void resetStats() {
    player1Wins = 0;
    player2Wins = 0;
    draws = 0;
  }

  /// Возвращает символ текущего игрока
  String getCurrentPlayerSymbol() {
    return _getPlayerSymbol(currentPlayer);
  }

  /// Возвращает символ победителя
  String getWinnerSymbol() {
    return _getPlayerSymbol(winner);
  }

  /// Проверяет, является ли текущий режим игры против робота
  bool isAgainstRobot() {
    return mode == GameMode.vsRobot;
  }

  /// Проверяет, является ли текущий ход робота
  bool isRobotTurn() {
    return mode == GameMode.vsRobot && currentPlayer == Player.O;
  }
}