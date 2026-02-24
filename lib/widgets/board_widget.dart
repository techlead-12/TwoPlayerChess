import 'package:flutter/material.dart';
import '../models/game_state.dart';
import '../models/move.dart';
import '../models/chess_piece.dart';
import 'square_widget.dart';

class BoardWidget extends StatelessWidget {
  final GameState gameState;
  final int? selectedRow;
  final int? selectedCol;
  final List<Move> validMoves;
  final Function(int, int) onSquareTap;

  const BoardWidget({
    super.key,
    required this.gameState,
    required this.selectedRow,
    required this.selectedCol,
    required this.validMoves,
    required this.onSquareTap,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 8,
      ),
      itemCount: 64,
      itemBuilder: (context, index) {
        final row = index ~/ 8;
        final col = index % 8;
        
        final isSelected = selectedRow == row && selectedCol == col;
        final isValidMove = validMoves.any((m) => m.toRow == row && m.toCol == col);
        final piece = gameState.board.getPiece(row, col);

        // Check if this square was part of the last move
        bool isLastMove = false;
        if (gameState.moveHistory.isNotEmpty) {
          final lastMove = gameState.moveHistory.last;
          isLastMove = (lastMove.fromRow == row && lastMove.fromCol == col) ||
                       (lastMove.toRow == row && lastMove.toCol == col);
        }

        // Check if this square contains a king in check
        bool isCheck = false;
        if (piece?.type == PieceType.king) {
          isCheck = gameState.isInCheck(piece!.color);
        }

        return SquareWidget(
          row: row,
          col: col,
          piece: piece,
          isSelected: isSelected,
          isValidMove: isValidMove,
          isLastMove: isLastMove,
          isCheck: isCheck,
          onTap: () => onSquareTap(row, col),
        );
      },
    );
  }
}
