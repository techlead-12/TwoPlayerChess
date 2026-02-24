import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game_state.dart';
import '../models/chess_board.dart';
import '../models/chess_piece.dart';
import '../models/move.dart';
import '../widgets/board_widget.dart';
import '../widgets/move_history_widget.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int? selectedRow;
  int? selectedCol;
  List<Move> validMoves = [];
  bool _isGameOverDialogShowing = false;

  void _onSquareTap(int row, int col) {
    final gameState = Provider.of<GameState>(context, listen: false);
    final piece = gameState.board.getPiece(row, col);

    // If a piece is already selected, try to move
    if (selectedRow != null && selectedCol != null) {
      final move = validMoves.firstWhere(
        (m) => m.toRow == row && m.toCol == col,
        orElse: () => const Move(fromRow: -1, fromCol: -1, toRow: -1, toCol: -1),
      );

      if (move.fromRow != -1) {
        gameState.saveUndoState();
        if (move.flag == MoveFlag.promotion) {
          _showPromotionDialog(move);
        } else {
          gameState.makeMove(move);
          _clearSelection();
        }
        return;
      }
    }

    // Select a piece
    if (piece != null && piece.color == gameState.turn) {
      setState(() {
        selectedRow = row;
        selectedCol = col;
        validMoves = gameState.generateLegalMoves(gameState.turn)
            .where((m) => m.fromRow == row && m.fromCol == col)
            .toList();
      });
    } else {
      _clearSelection();
    }
  }

  void _clearSelection() {
    setState(() {
      selectedRow = null;
      selectedCol = null;
      validMoves = [];
    });
  }

  void _showPromotionDialog(Move move) async {
    final gameState = Provider.of<GameState>(context, listen: false);
    final PieceType? type = await showDialog<PieceType>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Promote Pawn to:'),
        actions: [
          _promotionOption(PieceType.queen),
          _promotionOption(PieceType.rook),
          _promotionOption(PieceType.bishop),
          _promotionOption(PieceType.knight),
        ],
      ),
    );

    if (type != null) {
      gameState.makeMove(Move(
        fromRow: move.fromRow,
        fromCol: move.fromCol,
        toRow: move.toRow,
        toCol: move.toCol,
        flag: MoveFlag.promotion,
        promotionPiece: type,
      ));
      _clearSelection();
    }
  }

  Widget _promotionOption(PieceType type) {
    return TextButton(
      onPressed: () => Navigator.of(context).pop(type),
      child: Text(type.name.toUpperCase()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Game'),
        actions: [
          Consumer<GameState>(
            builder: (context, gameState, _) => Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.undo),
                  onPressed: gameState.canUndo ? () => gameState.undo() : null,
                ),
                IconButton(
                  icon: const Icon(Icons.redo),
                  onPressed: gameState.canRedo ? () => gameState.redo() : null,
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () {
                    gameState.board = ChessBoard.initial();
                    gameState.turn = PieceColor.white;
                    gameState.moveHistory = [];
                    _isGameOverDialogShowing = false;
                    _clearSelection();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      body: Consumer<GameState>(
        builder: (context, gameState, child) {
          final status = gameState.status;
          if ((status == GameStatus.checkmate || status == GameStatus.stalemate) && !_isGameOverDialogShowing) {
            _isGameOverDialogShowing = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
               _showGameOverDialog(status, gameState.turn);
            });
          }

          return Column(
            children: [
              _buildPlayerInfo(PieceColor.black, gameState),
              MoveHistoryWidget(moves: gameState.moveHistory),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: BoardWidget(
                      gameState: gameState,
                      selectedRow: selectedRow,
                      selectedCol: selectedCol,
                      validMoves: validMoves,
                      onSquareTap: _onSquareTap,
                    ),
                  ),
                ),
              ),
              _buildPlayerInfo(PieceColor.white, gameState),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPlayerInfo(PieceColor color, GameState state) {
    final captured = color == PieceColor.white ? state.whiteCaptured : state.blackCaptured;
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            color == PieceColor.white ? "White" : "Black",
            style: TextStyle(
              fontSize: 20,
              fontWeight: state.turn == color ? FontWeight.bold : FontWeight.normal,
              color: state.turn == color ? Colors.blueAccent : Colors.white70,
            ),
          ),
          Row(
            children: captured.map((p) => Text(p.unicode, style: const TextStyle(fontSize: 20))).toList(),
          )
        ],
      ),
    );
  }

  void _showGameOverDialog(GameStatus status, PieceColor turn) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(status == GameStatus.checkmate ? 'Checkmate!' : 'Draw!'),
        content: Text(status == GameStatus.checkmate 
            ? '${turn == PieceColor.white ? "Black" : "White"} wins!' 
            : 'The game ended in a stalemate.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(); // Back to menu
            },
            child: const Text('Back to Menu'),
          ),
        ],
      ),
    );
  }
}
