import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import 'game.dart';

class Platform extends PositionComponent with CollisionCallbacks {
  Platform({super.position, super.size}) : super(anchor: Anchor.topLeft);

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox());
  }

  @override
  void render(Canvas canvas) {
    // Render blok bata simpel
    final paint = Paint()..color = const Color(0xFF8B4513); // SaddleBrown
    canvas.drawRect(size.toRect(), paint);

    // Top border rumput
    final grass = Paint()..color = const Color(0xFF228B22); // ForestGreen
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, 10), grass);
  }
}

class Coin extends PositionComponent with CollisionCallbacks {
  Coin({super.position}) : super(size: Vector2.all(24), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    add(CircleHitbox());
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint()..color = const Color(0xFFFFD700); // Gold
    canvas.drawCircle(Offset(size.x / 2, size.y / 2), size.x / 2, paint);

    // Inner shiny part
    final innerPaint = Paint()..color = const Color(0xFFFFA500); // Orange
    canvas.drawCircle(
      Offset(size.x / 2, size.y / 2),
      size.x / 2 - 4,
      innerPaint,
    );
  }
}

class RemotePlayer extends PositionComponent {
  RemotePlayer({super.position, required this.playerId})
    : super(size: Vector2.all(32), anchor: Anchor.center);

  final String playerId;
  int horizontalDirection = 0; // Data dari server

  @override
  void render(Canvas canvas) {
    // Remote player dengan warna berbeda (kuning transparan)
    final paint = Paint()..color = const Color(0xAAFFD700);
    canvas.drawCircle(Offset(size.x / 2, size.y / 2), size.x / 2, paint);

    // Mata bergantung arah
    final eyePaint = Paint()..color = const Color(0xFFFFFFFF);
    canvas.drawCircle(
      Offset(size.x / 2 + (horizontalDirection * 4) - 4, size.y / 2 - 4),
      3,
      eyePaint,
    );
    canvas.drawCircle(
      Offset(size.x / 2 + (horizontalDirection * 4) + 4, size.y / 2 - 4),
      3,
      eyePaint,
    );

    // Text label ID
    final textPainter = TextPainter(
      text: TextSpan(
        text: playerId.substring(0, 4),
        style: const TextStyle(color: Colors.black, fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, const Offset(0, -15));
  }
}

class Enemy extends PositionComponent with CollisionCallbacks {
  Enemy({super.position}) : super(size: Vector2.all(32), anchor: Anchor.center);

  final double moveSpeed = 50;
  int direction = 1; // 1 kanan, -1 kiri
  double startX = 0;
  final double patrolRange = 50.0;
  bool isDead = false;

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox(size: Vector2(28, 28), position: Vector2(2, 4)));
    startX = position.x;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isDead) return;

    // Radius deteksi player (sedang)
    final double detectionRadius = 250.0;

    // Cari referensi ke player lokal di dalam game
    final gameRef = (findParent<PlatformerGame>());
    if (gameRef != null) {
      final player = gameRef.player;

      // Jarak absolut antara monster dan player
      double distanceToPlayer = (player.position.x - position.x).abs();
      double yDistanceToPlayer = (player.position.y - position.y).abs();

      // Jika player berada dalam radius dan (opsional) berada di ketinggian yang mirip
      if (distanceToPlayer < detectionRadius && yDistanceToPlayer < 200) {
        // Kejar player
        if (player.position.x > position.x) {
          direction = 1;
        } else {
          direction = -1;
        }

        // Bergerak ke arah player
        position.x += direction * moveSpeed * dt;

        // Handle flip scale agar melihat ke arah yang benar
        if (direction == 1 && scale.x < 0) {
          flipHorizontallyAroundCenter();
        } else if (direction == -1 && scale.x > 0) {
          flipHorizontallyAroundCenter();
        }
      } else {
        // Jika tidak ada player, diam saja atau kembali patroli (sekarang dibiarkan diam)
      }
    }
  }

  @override
  void render(Canvas canvas) {
    if (isDead) return;
    // Gambar monster berupa kotak hijau mengerikan
    final paint = Paint()..color = const Color(0xFF00FF00); // Hijau Terang
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), paint);

    // Mata monster
    final eyePaint = Paint()..color = const Color(0xFF000000); // Hitam
    canvas.drawCircle(
      Offset(size.x / 2 + (direction * 6) - 6, size.y / 4),
      4,
      eyePaint,
    );
    canvas.drawCircle(
      Offset(size.x / 2 + (direction * 6) + 6, size.y / 4),
      4,
      eyePaint,
    );
  }

  void die() {
    isDead = true;
    removeFromParent();
  }
}

class GoalFlag extends PositionComponent with CollisionCallbacks {
  GoalFlag({super.position})
    : super(size: Vector2(40, 150), anchor: Anchor.bottomCenter);

  @override
  Future<void> onLoad() async {
    // Memperluas hitbox untuk memastikan mudah disentuh
    add(RectangleHitbox(size: Vector2(60, 160), position: Vector2(-10, -5)));
  }

  @override
  void render(Canvas canvas) {
    // Tiang bendera warna putih keperakan
    final polePaint = Paint()..color = const Color(0xFFDDDDDD);
    canvas.drawRect(Rect.fromLTWH(18, 0, 4, size.y), polePaint);

    // Bendera warna biru
    final flagPaint = Paint()..color = const Color(0xFF0000FF);
    canvas.drawRect(Rect.fromLTWH(4, 0, 14, 20), flagPaint);

    // Text GOAL!
    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'GOAL!',
        style: TextStyle(
          color: Colors.yellowAccent,
          fontSize: 16,
          fontWeight: FontWeight.w900,
          shadows: [
            Shadow(color: Colors.black, blurRadius: 4, offset: Offset(2, 2)),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, const Offset(-5, -25));
  }
}

class FinalBoss extends Enemy {
  FinalBoss({super.position});
  int bossHp = 3; // Butuh 3 injakan untuk mati

  @override
  Future<void> onLoad() async {
    size = Vector2.all(64); // Lebih besar
    // Bersihkan hitbox bawaan Enemy
    removeAll(children.whereType<RectangleHitbox>());
    add(RectangleHitbox(size: Vector2(60, 60), position: Vector2(2, 2)));
    startX = position.x;
  }

  @override
  void update(double dt) {
    if (isDead) return;

    // Radius deteksi boss lebih jauh (satu arena)
    final double detectionRadius = 400.0;

    final gameRef = (findParent<PlatformerGame>());
    if (gameRef != null) {
      final player = gameRef.player;
      double distanceToPlayer = (player.position.x - position.x).abs();

      // Kejar player jika dekat
      if (distanceToPlayer < detectionRadius) {
        if (player.position.x > position.x) {
          direction = 1;
        } else {
          direction = -1;
        }

        // Bergerak ke arah player (Boss agak lebih lambat tapi darah tebal)
        position.x += direction * moveSpeed * 0.8 * dt;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    if (isDead) return;
    // Gambar boss berupa kotak ungu raksasa
    final paint = Paint()..color = const Color(0xFF800080); // Purple
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), paint);

    // Mata monster
    final eyePaint = Paint()..color = const Color(0xFFFFFF00); // Kuning menyala
    canvas.drawCircle(
      Offset(size.x / 2 + (direction * 10) - 10, size.y / 4),
      6,
      eyePaint,
    );
    canvas.drawCircle(
      Offset(size.x / 2 + (direction * 10) + 10, size.y / 4),
      6,
      eyePaint,
    );

    // Text HP
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'HP: $bossHp',
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, const Offset(15, -15));
  }

  void takeDamage() {
    bossHp--;
    if (bossHp <= 0) {
      die();
    }
  }
}
