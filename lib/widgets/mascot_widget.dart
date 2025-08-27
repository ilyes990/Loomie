import 'package:flutter/material.dart';

class MascotWidget extends StatelessWidget {
  final MascotMood mood;
  final double size;

  const MascotWidget({
    super.key,
    this.mood = MascotMood.happy,
    this.size = 120,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
      ),
      child: Center(
        child: Icon(
          _getIconForMood(mood),
          size: size * 0.6,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  IconData _getIconForMood(MascotMood mood) {
    switch (mood) {
      case MascotMood.sleeping:
        return Icons.bedtime;
      case MascotMood.happy:
        return Icons.wb_sunny;
      case MascotMood.motivator:
        return Icons.star;
      case MascotMood.night:
        return Icons.nights_stay;
    }
  }
}

enum MascotMood {
  sleeping,
  happy,
  motivator,
  night,
}
