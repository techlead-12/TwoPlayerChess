import 'package:flutter/material.dart';
import '../models/move.dart';

class MoveHistoryWidget extends StatelessWidget {
  final List<Move> moves;

  const MoveHistoryWidget({super.key, required this.moves});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: (moves.length / 2).ceil(),
        separatorBuilder: (context, index) => const VerticalDivider(),
        itemBuilder: (context, index) {
          final moveNum = index + 1;
          final whiteMove = moves[index * 2];
          final blackMove = (index * 2 + 1) < moves.length ? moves[index * 2 + 1] : null;

          return Center(
            child: Row(
              children: [
                Text(
                  '$moveNum. ',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent),
                ),
                Text(whiteMove.algebraic),
                if (blackMove != null) ...[
                  const Text('  '),
                  Text(blackMove.algebraic),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
