import 'chess_piece.dart';

enum MoveFlag {
  normal,
  capture,
  castleKingside,
  castleQueenside,
  enPassant,
  promotion,
}

class Move {
  final int fromRow;
  final int fromCol;
  final int toRow;
  final int toCol;
  final MoveFlag flag;
  final PieceType? promotionPiece;

  const Move({
    required this.fromRow,
    required this.fromCol,
    required this.toRow,
    required this.toCol,
    this.flag = MoveFlag.normal,
    this.promotionPiece,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Move &&
          runtimeType == other.runtimeType &&
          fromRow == other.fromRow &&
          fromCol == other.fromCol &&
          toRow == other.toRow &&
          toCol == other.toCol &&
          flag == other.flag &&
          promotionPiece == other.promotionPiece;

  @override
  int get hashCode =>
      fromRow.hashCode ^
      fromCol.hashCode ^
      toRow.hashCode ^
      toCol.hashCode ^
      flag.hashCode ^
      promotionPiece.hashCode;

  String get algebraic {
    const cols = ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'];
    final rows = ['8', '7', '6', '5', '4', '3', '2', '1'];
    return '${cols[fromCol]}${rows[fromRow]}${cols[toCol]}${rows[toRow]}';
  }
}
