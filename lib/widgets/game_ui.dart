import 'package:flutter/material.dart';

import '../game/game.dart';

class GameUI extends StatelessWidget {
  final PlatformerGame game;

  const GameUI({Key? key, required this.game}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Health Bar (Kiri Atas)
        Positioned(
          top: 20,
          left: 20,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF8DA3D3), // Biru keabuan seperti di gambar
              border: Border.all(color: Colors.black, width: 2),
            ),
            width: 200,
            child: ValueListenableBuilder<int>(
              valueListenable: game.hpCounter,
              builder: (context, hp, _) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'HP',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text('$hp/100', style: const TextStyle(fontSize: 14)),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Stack(
                      children: [
                        Container(
                          height: 20,
                          width: double.infinity,
                          color: Colors.grey,
                        ),
                        FractionallySizedBox(
                          widthFactor: (hp / 100).clamp(0.0, 1.0),
                          child: Container(height: 20, color: Colors.red),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),

        // Indikator Stage (Tengah Atas)
        Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 20),
            child: ValueListenableBuilder<int>(
              valueListenable: game.stageCounter,
              builder: (context, stage, _) {
                return Text(
                  'STAGE $stage',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 2.0,
                    shadows: [
                      Shadow(
                        blurRadius: 4.0,
                        color: Colors.black87,
                        offset: Offset(2, 2),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),

        // Coin Counter (Kanan Atas)
        Positioned(
          top: 20,
          right: 20,
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  color: Colors.yellow,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: Colors.amber,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 5),
              ValueListenableBuilder<int>(
                valueListenable: game.coinsCounter,
                builder: (context, coins, _) {
                  return Text(
                    '$coins',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          blurRadius: 2.0,
                          color: Colors.black54,
                          offset: Offset(1, 1),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
