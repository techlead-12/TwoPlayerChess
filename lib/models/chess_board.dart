import 'chess_piece.dart';

class ChessBoard {
  final List<List<ChessPiece?>> grid;

  ChessBoard(this.grid);

  // Create an empty board
  factory ChessBoard.empty() {
    return ChessBoard(List.generate(8, (_) => List<ChessPiece?>.filled(8, null)));
  }

  // Initial chess setup
  factory ChessBoard.initial() {
    final grid = List.generate(8, (_) => List<ChessPiece?>.filled(8, null));

    // Rooks
    grid[0][0] = const ChessPiece(type: PieceType.rook, color: PieceColor.black, imagePath: 'assets/images/black_rook.png');
    grid[0][7] = const ChessPiece(type: PieceType.rook, color: PieceColor.black, imagePath: 'assets/images/black_rook.png');
    grid[7][0] = const ChessPiece(type: PieceType.rook, color: PieceColor.white, imagePath: 'assets/images/white_rook.png');
    grid[7][7] = const ChessPiece(type: PieceType.rook, color: PieceColor.white, imagePath: 'assets/images/white_rook.png');

    // Knights
    grid[0][1] = const ChessPiece(type: PieceType.knight, color: PieceColor.black, imagePath: 'assets/images/black_knight.png');
    grid[0][6] = const ChessPiece(type: PieceType.knight, color: PieceColor.black, imagePath: 'assets/images/black_knight.png');
    grid[7][1] = const ChessPiece(type: PieceType.knight, color: PieceColor.white, imagePath: 'assets/images/white_knight.png');
    grid[7][6] = const ChessPiece(type: PieceType.knight, color: PieceColor.white, imagePath: 'assets/images/white_knight.png');

    // Bishops
    grid[0][2] = const ChessPiece(type: PieceType.bishop, color: PieceColor.black, imagePath: 'assets/images/black_bishop.png');
    grid[0][5] = const ChessPiece(type: PieceType.bishop, color: PieceColor.black, imagePath: 'assets/images/black_bishop.png');
    grid[7][2] = const ChessPiece(type: PieceType.bishop, color: PieceColor.white, imagePath: 'assets/images/white_bishop.png');
    grid[7][5] = const ChessPiece(type: PieceType.bishop, color: PieceColor.white, imagePath: 'assets/images/white_bishop.png');

    // Queens
    grid[0][3] = const ChessPiece(type: PieceType.queen, color: PieceColor.black, imagePath: 'assets/images/black_queen.png');
    grid[7][3] = const ChessPiece(type: PieceType.queen, color: PieceColor.white, imagePath: 'assets/images/white_queen.png');

    // Kings
    grid[0][4] = const ChessPiece(type: PieceType.king, color: PieceColor.black, imagePath: 'assets/images/black_king.png');
    grid[7][4] = const ChessPiece(type: PieceType.king, color: PieceColor.white, imagePath: 'assets/images/white_king.png');

    // Pawns
    for (int i = 0; i < 8; i++) {
      grid[1][i] = const ChessPiece(type: PieceType.pawn, color: PieceColor.black, imagePath: 'assets/images/black_pawn.png');
      grid[6][i] = const ChessPiece(type: PieceType.pawn, color: PieceColor.white, imagePath: 'assets/images/white_pawn.png');
    }

    return ChessBoard(grid);
  }

  ChessPiece? getPiece(int row, int col) {
    if (row < 0 || row >= 8 || col < 0 || col >= 8) {
      return null;
    }
    return grid[row][col];
  }

  // Deep copy
  ChessBoard copy() {
    return ChessBoard(grid.map((row) => List<ChessPiece?>.from(row)).toList());
  }
}
