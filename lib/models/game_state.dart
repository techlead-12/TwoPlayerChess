import 'package:flutter/foundation.dart';
import 'chess_board.dart';
import 'chess_piece.dart';
import 'move.dart';

enum GameStatus { playing, checkmate, stalemate, draw }

class GameState extends ChangeNotifier {
  ChessBoard board;
  PieceColor turn;
  
  // Castling rights: [whiteKingside, whiteQueenside, blackKingside, blackQueenside]
  List<bool> castlingRights;
  
  // Square for en passant target (row, col). Null if not available.
  int? enPassantCol;
  int? enPassantRow;

  List<Move> moveHistory = [];
  final List<GameState> _undoStack = [];
  final List<GameState> _redoStack = [];

  List<ChessPiece> whiteCaptured = [];
  List<ChessPiece> blackCaptured = [];

  GameState({
    required this.board,
    this.turn = PieceColor.white,
    List<bool>? castlingRights,
    this.enPassantRow,
    this.enPassantCol,
  }) : castlingRights = castlingRights ?? [true, true, true, true];

  factory GameState.initial() {
    return GameState(board: ChessBoard.initial());
  }

  GameStatus? _cachedStatus;
  List<Move>? _cachedMoves;

  GameStatus get status {
    if (_cachedStatus != null) return _cachedStatus!;
    final moves = generateLegalMoves(turn);
    if (moves.isEmpty) {
      if (isInCheck(turn)) {
        _cachedStatus = GameStatus.checkmate;
      } else {
        _cachedStatus = GameStatus.stalemate;
      }
    } else {
      _cachedStatus = GameStatus.playing;
    }
    return _cachedStatus!;
  }

  bool isInCheck(PieceColor color) {
    // Find king
    int kingRow = -1;
    int kingCol = -1;
    for (int r = 0; r < 8; r++) {
      for (int c = 0; c < 8; c++) {
        final p = board.getPiece(r, c);
        if (p?.type == PieceType.king && p?.color == color) {
          kingRow = r;
          kingCol = c;
          break;
        }
      }
    }

    if (kingRow == -1) {
      return false; // Should not happen in real game
    }

    // Check if any opponent piece can attack this square
    final opponentColor = color == PieceColor.white ? PieceColor.black : PieceColor.white;
    final pseudoMoves = generatePseudoLegalMoves(opponentColor, validateCheck: false);
    for (var move in pseudoMoves) {
      if (move.toRow == kingRow && move.toCol == kingCol) {
        return true;
      }
    }
    return false;
  }

  List<Move> generateLegalMoves(PieceColor color) {
    if (color == turn && _cachedMoves != null) return _cachedMoves!;
    
    final pseudoMoves = generatePseudoLegalMoves(color);
    final legalMoves = <Move>[];

    for (var move in pseudoMoves) {
      // Simulate move
      final prevState = copy();
      prevState.makeMove(move, validate: false);
      if (!prevState.isInCheck(color)) {
        legalMoves.add(move);
      }
    }
    
    if (color == turn) _cachedMoves = legalMoves;
    return legalMoves;
  }

  List<Move> generatePseudoLegalMoves(PieceColor color, {bool validateCheck = true}) {
    final moves = <Move>[];
    for (int r = 0; r < 8; r++) {
      for (int c = 0; c < 8; c++) {
        final p = board.getPiece(r, c);
        if (p?.color == color) {
          moves.addAll(_generatePieceMoves(r, c, p!));
        }
      }
    }

    if (validateCheck) {
      // Castling logic (needs special check: king not in check, squares not attacked)
      if (color == PieceColor.white) {
        if (castlingRights[0]) { // White Kingside
          if (board.getPiece(7, 5) == null && board.getPiece(7, 6) == null) {
            if (!isInCheck(PieceColor.white) && !_isSquareAttacked(7, 5, PieceColor.white) && !_isSquareAttacked(7, 6, PieceColor.white)) {
              moves.add(const Move(fromRow: 7, fromCol: 4, toRow: 7, toCol: 6, flag: MoveFlag.castleKingside));
            }
          }
        }
        if (castlingRights[1]) { // White Queenside
          if (board.getPiece(7, 1) == null && board.getPiece(7, 2) == null && board.getPiece(7, 3) == null) {
            if (!isInCheck(PieceColor.white) && !_isSquareAttacked(7, 3, PieceColor.white) && !_isSquareAttacked(7, 2, PieceColor.white)) {
              moves.add(const Move(fromRow: 7, fromCol: 4, toRow: 7, toCol: 2, flag: MoveFlag.castleQueenside));
            }
          }
        }
      } else {
        if (castlingRights[2]) { // Black Kingside
          if (board.getPiece(0, 5) == null && board.getPiece(0, 6) == null) {
            if (!isInCheck(PieceColor.black) && !_isSquareAttacked(0, 5, PieceColor.black) && !_isSquareAttacked(0, 6, PieceColor.black)) {
              moves.add(const Move(fromRow: 0, fromCol: 4, toRow: 0, toCol: 6, flag: MoveFlag.castleKingside));
            }
          }
        }
        if (castlingRights[3]) { // Black Queenside
          if (board.getPiece(0, 1) == null && board.getPiece(0, 2) == null && board.getPiece(0, 3) == null) {
            if (!isInCheck(PieceColor.black) && !_isSquareAttacked(0, 3, PieceColor.black) && !_isSquareAttacked(0, 2, PieceColor.black)) {
              moves.add(const Move(fromRow: 0, fromCol: 4, toRow: 0, toCol: 2, flag: MoveFlag.castleQueenside));
            }
          }
        }
      }
    }

    return moves;
  }

  bool _isSquareAttacked(int row, int col, PieceColor colorIAmSafe) {
    final opponentColor = colorIAmSafe == PieceColor.white ? PieceColor.black : PieceColor.white;
    
    // Check for pawn attacks specifically (they don't attack like they move)
    final pawnDir = opponentColor == PieceColor.white ? 1 : -1;
    for (int dc in [-1, 1]) {
      final pr = row + pawnDir, pc = col + dc;
      if (pr >= 0 && pr < 8 && pc >= 0 && pc < 8) {
        final p = board.getPiece(pr, pc);
        if (p?.type == PieceType.pawn && p?.color == opponentColor) return true;
      }
    }

    // Check for other pieces
    final pseudoMoves = generatePseudoLegalMoves(opponentColor, validateCheck: false);
    for (var move in pseudoMoves) {
      if (move.toRow == row && move.toCol == col) {
        return true;
      }
    }
    return false;
  }

  List<Move> _generatePieceMoves(int r, int c, ChessPiece p) {
    final moves = <Move>[];
    switch (p.type) {
      case PieceType.pawn:
        final dir = p.color == PieceColor.white ? -1 : 1;
        // Forward 1
        if (board.getPiece(r + dir, c) == null) {
          if (r + dir == 0 || r + dir == 7) {
            for (var pt in [PieceType.queen, PieceType.knight, PieceType.rook, PieceType.bishop]) {
              moves.add(Move(fromRow: r, fromCol: c, toRow: r + dir, toCol: c, flag: MoveFlag.promotion, promotionPiece: pt));
            }
          } else {
            moves.add(Move(fromRow: r, fromCol: c, toRow: r + dir, toCol: c));
            // Forward 2
            if ((p.color == PieceColor.white && r == 6) || (p.color == PieceColor.black && r == 1)) {
              if (board.getPiece(r + 2 * dir, c) == null) {
                moves.add(Move(fromRow: r, fromCol: c, toRow: r + 2 * dir, toCol: c));
              }
            }
          }
        }
        // Captures
        for (int dc in [-1, 1]) {
          final tr = r + dir, tc = c + dc;
          if (tr < 0 || tr >= 8 || tc < 0 || tc >= 8) continue;
          
          final target = board.getPiece(tr, tc);
          if (target != null && target.color != p.color) {
            if (tr == 0 || tr == 7) {
              for (var pt in [PieceType.queen, PieceType.knight, PieceType.rook, PieceType.bishop]) {
                moves.add(Move(fromRow: r, fromCol: c, toRow: tr, toCol: tc, flag: MoveFlag.promotion, promotionPiece: pt));
              }
            } else {
              moves.add(Move(fromRow: r, fromCol: c, toRow: tr, toCol: tc, flag: MoveFlag.capture));
            }
          } else if (tr == enPassantRow && tc == enPassantCol) {
            moves.add(Move(fromRow: r, fromCol: c, toRow: tr, toCol: tc, flag: MoveFlag.enPassant));
          }
        }
        break;

      case PieceType.knight:
        final deltas = [[2,1],[2,-1],[-2,1],[-2,-1],[1,2],[1,-2],[-1,2],[-1,-2]];
        for (var d in deltas) {
          final nr = r + d[0], nc = c + d[1];
          if (nr >= 0 && nr < 8 && nc >= 0 && nc < 8) {
            final target = board.getPiece(nr, nc);
            if (target == null) {
              moves.add(Move(fromRow: r, fromCol: c, toRow: nr, toCol: nc));
            } else if (target.color != p.color) {
              moves.add(Move(fromRow: r, fromCol: c, toRow: nr, toCol: nc, flag: MoveFlag.capture));
            }
          }
        }
        break;

      case PieceType.bishop:
        moves.addAll(_slidingMoves(r, c, p, [[1,1],[1,-1],[-1,1],[-1,-1]]));
        break;
      case PieceType.rook:
        moves.addAll(_slidingMoves(r, c, p, [[1,0],[-1,0],[0,1],[0,-1]]));
        break;
      case PieceType.queen:
        moves.addAll(_slidingMoves(r, c, p, [[1,1],[1,-1],[-1,1],[-1,-1],[1,0],[-1,0],[0,1],[0,-1]]));
        break;

      case PieceType.king:
        for (int dr = -1; dr <= 1; dr++) {
          for (int dc = -1; dc <= 1; dc++) {
            if (dr == 0 && dc == 0) continue;
            final nr = r + dr, nc = c + dc;
            if (nr >= 0 && nr < 8 && nc >= 0 && nc < 8) {
              final target = board.getPiece(nr, nc);
              if (target == null) {
                moves.add(Move(fromRow: r, fromCol: c, toRow: nr, toCol: nc));
              } else if (target.color != p.color) {
                moves.add(Move(fromRow: r, fromCol: c, toRow: nr, toCol: nc, flag: MoveFlag.capture));
              }
            }
          }
        }
        break;
    }
    return moves;
  }

  List<Move> _slidingMoves(int r, int c, ChessPiece p, List<List<int>> dirs) {
    final moves = <Move>[];
    for (var d in dirs) {
      int nr = r + d[0], nc = c + d[1];
      while (nr >= 0 && nr < 8 && nc >= 0 && nc < 8) {
        final target = board.getPiece(nr, nc);
        if (target == null) {
          moves.add(Move(fromRow: r, fromCol: c, toRow: nr, toCol: nc));
        } else {
          if (target.color != p.color) {
            moves.add(Move(fromRow: r, fromCol: c, toRow: nr, toCol: nc, flag: MoveFlag.capture));
          }
          break;
        }
        nr += d[0]; nc += d[1];
      }
    }
    return moves;
  }

  void makeMove(Move move, {bool validate = true}) {
    final piece = board.getPiece(move.fromRow, move.fromCol);
      if (piece == null) {
        return;
      }

      final targetPiece = board.getPiece(move.toRow, move.toCol);
      if (targetPiece != null) {
        if (targetPiece.color == PieceColor.white) {
          blackCaptured.add(targetPiece);
        } else {
          whiteCaptured.add(targetPiece);
        }
      }

    // Apply move
    board.grid[move.toRow][move.toCol] = piece;
    board.grid[move.fromRow][move.fromCol] = null;

    // Special moves
    if (move.flag == MoveFlag.enPassant) {
      final capturedRow = turn == PieceColor.white ? move.toRow + 1 : move.toRow - 1;
      final capturedPiece = board.getPiece(capturedRow, move.toCol);
      if (capturedPiece != null) {
        if (capturedPiece.color == PieceColor.white) {
          blackCaptured.add(capturedPiece);
        } else {
          whiteCaptured.add(capturedPiece);
        }
      }
      board.grid[capturedRow][move.toCol] = null;
    } else if (move.flag == MoveFlag.castleKingside) {
      final rook = board.getPiece(move.toRow, 7);
      board.grid[move.toRow][5] = rook;
      board.grid[move.toRow][7] = null;
    } else if (move.flag == MoveFlag.castleQueenside) {
      final rook = board.getPiece(move.toRow, 0);
      board.grid[move.toRow][3] = rook;
      board.grid[move.toRow][0] = null;
    } else if (move.flag == MoveFlag.promotion) {
      board.grid[move.toRow][move.toCol] = ChessPiece(
        type: move.promotionPiece ?? PieceType.queen,
        color: piece.color,
        imagePath: 'assets/images/${piece.color == PieceColor.white ? "white" : "black"}_${(move.promotionPiece ?? PieceType.queen).name}.png',
      );
    }

    // Update state
    if (validate) {
      // Save state for undo before applying final changes (like turn toggle)
      // Actually, we should save the state *before* any change occurred.
      // But it's easier to just push a copy of the CURRENT state to the undo stack.
      
      // Update en passant target
      if (piece.type == PieceType.pawn && (move.toRow - move.fromRow).abs() == 2) {
        enPassantRow = (move.fromRow + move.toRow) ~/ 2;
        enPassantCol = move.fromCol;
      } else {
        enPassantRow = null;
        enPassantCol = null;
      }

      // Update castling rights
      if (piece.type == PieceType.king) {
        if (piece.color == PieceColor.white) {
          castlingRights[0] = false; castlingRights[1] = false;
        } else {
          castlingRights[2] = false; castlingRights[3] = false;
        }
      } else if (piece.type == PieceType.rook) {
        if (piece.color == PieceColor.white) {
          if (move.fromRow == 7 && move.fromCol == 0) castlingRights[1] = false;
          if (move.fromRow == 7 && move.fromCol == 7) castlingRights[0] = false;
        } else {
          if (move.fromRow == 0 && move.fromCol == 0) castlingRights[3] = false;
          if (move.fromRow == 0 && move.fromCol == 7) castlingRights[2] = false;
        }
      }

      moveHistory.add(move);
      turn = turn == PieceColor.white ? PieceColor.black : PieceColor.white;
      _redoStack.clear(); // Clear redo stack on new move
      _cachedStatus = null;
      _cachedMoves = null;
      notifyListeners();
    }
  }

  void undo() {
    if (_undoStack.isEmpty) return;
    _redoStack.add(copy());
    final previousState = _undoStack.removeLast();
    _applyState(previousState);
    notifyListeners();
  }

  void redo() {
    if (_redoStack.isEmpty) return;
    _undoStack.add(copy());
    final nextState = _redoStack.removeLast();
    _applyState(nextState);
    notifyListeners();
  }

  void _applyState(GameState state) {
    board = state.board;
    turn = state.turn;
    castlingRights = List.from(state.castlingRights);
    enPassantRow = state.enPassantRow;
    enPassantCol = state.enPassantCol;
    moveHistory = List.from(state.moveHistory);
    whiteCaptured = List.from(state.whiteCaptured);
    blackCaptured = List.from(state.blackCaptured);
    _cachedStatus = null;
    _cachedMoves = null;
  }

  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;

  void saveUndoState() {
    _undoStack.add(copy());
  }

  GameState copy() {
    final state = GameState(
      board: board.copy(),
      turn: turn,
      castlingRights: List.from(castlingRights),
      enPassantRow: enPassantRow,
      enPassantCol: enPassantCol,
    );
    state.moveHistory = List.from(moveHistory);
    state.whiteCaptured = List.from(whiteCaptured);
    state.blackCaptured = List.from(blackCaptured);
    return state;
  }
}
