import 'package:flutter_test/flutter_test.dart';
import 'package:chess/models/game_state.dart';
import 'package:chess/models/chess_piece.dart';
import 'package:chess/models/move.dart';

void main() {
  group('GameState Tests', () {
    test('Initial state is white turn', () {
      final gameState = GameState.initial();
      expect(gameState.turn, PieceColor.white);
    });

    test('Initial board has 32 pieces', () {
      final gameState = GameState.initial();
      int pieceCount = 0;
      for (int r = 0; r < 8; r++) {
        for (int c = 0; c < 8; c++) {
          if (gameState.board.getPiece(r, c) != null) {
            pieceCount++;
          }
        }
      }
      expect(pieceCount, 32);
    });

    test('Pawn move toggles turn', () {
      final gameState = GameState.initial();
      // White pawn at (6, 4) to (4, 4) - e4
      const move = Move(fromRow: 6, fromCol: 4, toRow: 4, toCol: 4);
      gameState.makeMove(move);
      expect(gameState.turn, PieceColor.black);
    });

    test('Undo reverses move', () {
      final gameState = GameState.initial();
      gameState.saveUndoState();
      const move = Move(fromRow: 6, fromCol: 4, toRow: 4, toCol: 4);
      gameState.makeMove(move);
      
      expect(gameState.turn, PieceColor.black);
      gameState.undo();
      expect(gameState.turn, PieceColor.white);
      expect(gameState.board.getPiece(6, 4)?.type, PieceType.pawn);
      expect(gameState.board.getPiece(4, 4), null);
    });
  });
}
