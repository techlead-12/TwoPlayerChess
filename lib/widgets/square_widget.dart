import 'package:flutter/material.dart';
import '../models/chess_piece.dart';

class SquareWidget extends StatelessWidget {
  final int row;
  final int col;
  final ChessPiece? piece;
  final bool isSelected;
  final bool isValidMove;
  final bool isLastMove;
  final bool isCheck;
  final VoidCallback onTap;

  const SquareWidget({
    super.key,
    required this.row,
    required this.col,
    this.piece,
    required this.isSelected,
    required this.isValidMove,
    this.isLastMove = false,
    this.isCheck = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = (row + col) % 2 != 0;
    
    // Premium Midnight Blue & Silver/Slate Palette
    final baseColor = isDark ? const Color(0xFF2E3440) : const Color(0xFFD8DEE9);
    final highlightColor = isLastMove ? Colors.blueAccent.withValues(alpha: 0.3) : null;
    final checkColor = isCheck ? Colors.redAccent.withValues(alpha: 0.6) : null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? Colors.amber.withValues(alpha: 0.5) : baseColor,
          border: isCheck ? Border.all(color: Colors.red, width: 2) : 
                  (isLastMove ? Border.all(color: Colors.blueAccent, width: 2) : null),
        ),
        child: Stack(
          children: [
            if (checkColor != null)
              Container(color: checkColor),
            if (highlightColor != null && !isCheck)
              Container(color: highlightColor),
            if (piece != null)
              Center(
                child: Text(
                  piece!.unicode,
                  style: TextStyle(
                    fontSize: 44,
                    color: piece!.color == PieceColor.white ? Colors.white : Colors.black,
                    shadows: [
                      Shadow(
                        blurRadius: 4,
                        color: piece!.color == PieceColor.white ? Colors.black54 : Colors.white24,
                        offset: const Offset(2, 2),
                      )
                    ],
                  ),
                ),
              ),
            if (isValidMove)
              Center(
                child: Container(
                  width: 15,
                  height: 15,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
