import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import 'components.dart';
import 'game.dart';

class Level extends Component with HasGameRef<PlatformerGame> {
  final int difficultyStage;

  Level({this.difficultyStage = 1});

  @override
  Future<void> onLoad() async {
    // Panjang peta: kita persingkat agar Flag dan Boss cepat ketemu untuk testing!
    // Semula 15 + (difficultyStage * 5), sekarang diubah menjadi 6 saja untuk Level 1
    int totalPillars = 5 + (difficultyStage * 2);

    final random = Random();

    // Posisi platform pertama
    double currentX = 150;
    double currentY = 460;
    double lastPlatformWidth = 100;

    // Generate awan secara acak (gunakan perkiraan panjang peta 200 * pillars)
    for (int i = 0; i < totalPillars; i++) {
      add(
        Cloud(
          position: Vector2(
            -200.0 + random.nextDouble() * (totalPillars * 200.0),
            50.0 + random.nextDouble() * 150,
          ),
        ),
      );
    }

    // Procedural generation untuk platform melayang
    for (int i = 0; i < totalPillars; i++) {
      // Jarak minimum gap makin jauh di level tinggi
      double baseGap = 100 + (difficultyStage * 10);
      double gapX = baseGap + random.nextDouble() * 60;

      double jumpY = -80 + random.nextDouble() * 160;

      currentX += lastPlatformWidth + gapX;
      currentY += jumpY;

      currentY = currentY.clamp(200.0, 480.0);

      // Lebar platform makin sempit di level tinggi
      double maxPlatformWidth = max(40.0, 80.0 - (difficultyStage * 5));
      double platformWidth = 40 + random.nextDouble() * maxPlatformWidth;
      lastPlatformWidth = platformWidth;

      add(
        Platform(
          position: Vector2(currentX, currentY),
          size: Vector2(platformWidth, 20),
        ),
      );

      // Tambahkan koin (makin jarang di level tinggi)
      if (random.nextDouble() > (0.2 + (difficultyStage * 0.05))) {
        add(
          Coin(position: Vector2(currentX + platformWidth / 2, currentY - 30)),
        );
      }
    }

    // Koin sporadis di lantai
    for (int i = 0; i < totalPillars ~/ 2; i++) {
      add(Coin(position: Vector2(500.0 + random.nextDouble() * currentX, 520)));
    }

    // Rintangan / Monster (jumlah menyesuaikan difficulty)
    double lastEnemyX = 600.0;
    int enemyCount = 3 + difficultyStage;
    for (int i = 0; i < enemyCount; i++) {
      double enemyX = lastEnemyX + 400.0 + random.nextDouble() * 300;
      if (enemyX < currentX - 500) {
        // Jangan dekat gawang terakhir
        add(Enemy(position: Vector2(enemyX, 534)));
        lastEnemyX = enemyX;
      }
    }

    // FINAL BOSS DAN GOAL FLAG
    double goalX =
        currentX +
        600; // Pasang gawang setelah platform terakhir, jarak jauh agar boss leluasa

    print(
      "Mebangun Level Stage $difficultyStage - Menaruh GoalFlag di koordinat $goalX",
    );

    add(GoalFlag(position: Vector2(goalX, 550)));

    // Final Boss menjaga gawang
    add(FinalBoss(position: Vector2(goalX - 250, 518)));

    // RENDERING LANTAI (Sebarkan sebagai ubin-ubin Platform kecil 500px agar sistem deteksi tabrakan Flame tidak jebol)
    double exactFloorEnd = goalX + 2500;
    double currentFloorX = -1500;

    while (currentFloorX < exactFloorEnd) {
      add(
        Platform(
          position: Vector2(currentFloorX, 550),
          size: Vector2(500, 150),
        ),
      );
      currentFloorX += 499; // sedikit overlap 1px agar tidak jatuh di sela-selu
    }
  }
}

class Cloud extends PositionComponent {
  Cloud({super.position}) : super(size: Vector2(80, 40));

  @override
  void render(Canvas canvas) {
    final paint = Paint()..color = const Color(0xFFFFFFFF);
    canvas.drawCircle(const Offset(20, 20), 20, paint);
    canvas.drawCircle(const Offset(40, 10), 25, paint);
    canvas.drawCircle(const Offset(60, 20), 20, paint);
  }
}
