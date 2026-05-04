import 'package:batak/domain/models/player.dart';
import 'package:flutter/material.dart';

/// Shows player name and trick count below/above their hand.
class PlayerLabel extends StatelessWidget {
  final String name;
  final int tricksWon;
  final bool isActive;
  final bool isPartner;

  const PlayerLabel({
    super.key,
    required this.name,
    this.tricksWon = 0,
    this.isActive = false,
    this.isPartner = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isActive
            ? const Color(0xFFFFD700).withValues(alpha: 0.3)
            : Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: isActive
            ? Border.all(color: const Color(0xFFFFD700), width: 1.5)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPartner ? Icons.handshake : Icons.person,
            color: Colors.white,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$tricksWon',
            style: TextStyle(
              color: isActive ? const Color(0xFFFFD700) : Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
