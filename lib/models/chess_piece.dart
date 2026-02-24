enum PieceType { pawn, knight, bishop, rook, queen, king }

enum PieceColor { white, black }

class ChessPiece {
  final PieceType type;
  final PieceColor color;
  final String imagePath; // Path to SVG or image representing the piece

  const ChessPiece({
    required this.type,
    required this.color,
    required this.imagePath,
  });

  // Unicode representations for early dev/testing
  String get unicode {
    // Using the "White" set of Unicode characters for both colors to ensure
    // consistent structural representation, as requested by the user.
    switch (type) {
      case PieceType.pawn: return '♙';
      case PieceType.knight: return '♘';
      case PieceType.bishop: return '♗';
      case PieceType.rook: return '♖';
      case PieceType.queen: return '♕';
      case PieceType.king: return '♔';
    }
  }

  int get value {
    switch (type) {
      case PieceType.pawn: return 1;
      case PieceType.knight: return 3;
      case PieceType.bishop: return 3;
      case PieceType.rook: return 5;
      case PieceType.queen: return 9;
      case PieceType.king: return 0;
    }
  }
}
