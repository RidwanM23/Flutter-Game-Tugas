import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../network/socket_manager.dart';
import 'components.dart';
import 'game.dart';

enum PlayerState { idle, walking, jumping }

class LocalPlayer extends SpriteAnimationGroupComponent<PlayerState>
    with HasGameRef<PlatformerGame>, KeyboardHandler, CollisionCallbacks {
  LocalPlayer({super.position})
    : super(size: Vector2.all(32), anchor: Anchor.center);

  final double moveSpeed = 150;
  final double jumpForce =
      -420; // Diturunkan agar pas melompat 1 tingkat platform
  final double gravity = 900;

  Vector2 velocity = Vector2.zero();
  bool isOnGround = false;

  int horizontalDirection = 0; // -1 = lefft, 1 = right, 0 = idle

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Menambahkan Hitbox
    add(
      RectangleHitbox(
        size: Vector2(24, 28),
        position: Vector2(4, 4), // sedikit offset agar pas dengan sprite
      ),
    );

    // FIXME: Ganti ini dengan Sprite animations yang sesungguhnya nanti
    // Untuk purwarupa, kita akan menggunakan warna solid Rectangle (sementara)
    // Tapi karena kita mewarisi SpriteAnimationGroupComponent, kita perlu mock animasinya
    // Atau kita bisa menggambar secara manual.
    // Di file ini kita cukup mengatur fisika dasar dulu, visual diatur di render.
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    // Gambar slime pink sebagai tempat sementara jika sprite belum ada
    final paint = Paint()
      ..color = const Color(0xFFFF6666); // Merah muda/Pinkish
    canvas.drawCircle(Offset(size.x / 2, size.y / 2), size.x / 2, paint);

    // Mata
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

    // Tambahkan Label "Pemain Anda" agar Tidak Keliru dengan Monster
    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'Pemain 1',
        style: TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(size.x / 2 - textPainter.width / 2, -15));
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (horizontalDirection < 0 && scale.x > 0) {
      flipHorizontallyAroundCenter();
    } else if (horizontalDirection > 0 && scale.x < 0) {
      flipHorizontallyAroundCenter();
    }

    // Aplikasikan gravitasi
    velocity.y += gravity * dt;

    // Movement Horizontal
    velocity.x = horizontalDirection * moveSpeed;

    // Update posisi
    position += velocity * dt;

    // Kirim update posisi ke server jika bergerak
    SocketManager().movePlayer(position, false, horizontalDirection);

    // Fallback batas jatuh atau mati agar tidak tembus map selamanya
    if (position.y > 2500) {
      dieAndRespawn();
    } else {
      isOnGround = false;
    }
  }

  void dieAndRespawn() {
    print("Player mati dan respawn! Posisi terakhir: \${position.toString()}");
    position = Vector2(100, 300); // Kembali ke titik awal
    velocity = Vector2.zero();
    game.hpCounter.value = 100; // Reset HP
    SocketManager().movePlayer(
      position,
      false,
      0,
    ); // Sinkronisasi reset posisi ke server
  }

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    horizontalDirection = 0;
    horizontalDirection +=
        (keysPressed.contains(LogicalKeyboardKey.keyA) ||
            keysPressed.contains(LogicalKeyboardKey.arrowLeft))
        ? -1
        : 0;
    horizontalDirection +=
        (keysPressed.contains(LogicalKeyboardKey.keyD) ||
            keysPressed.contains(LogicalKeyboardKey.arrowRight))
        ? 1
        : 0;

    if (keysPressed.contains(LogicalKeyboardKey.space) ||
        keysPressed.contains(LogicalKeyboardKey.arrowUp) ||
        keysPressed.contains(LogicalKeyboardKey.keyW)) {
      if (isOnGround) {
        velocity.y = jumpForce;
        isOnGround = false;
      }
    }

    return super.onKeyEvent(event, keysPressed);
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);

    if (other is Platform) {
      // Deteksi tabrakan dari atas: posisi pusat karakter berada di atas tengah platform
      if (velocity.y > 0 && position.y < other.position.y + other.size.y / 2) {
        velocity.y = 0;
        isOnGround = true;
        // Snapping (penyesuaian agar posisi pas di atas platform)
        position.y = other.position.y - size.y / 2;
      }
    } else if (other is Coin) {
      other.removeFromParent();
      game.coinsCounter.value += 1;
    } else if (other is FinalBoss) {
      if (!other.isDead) {
        // Jika menginjak kepala boss
        if (velocity.y > 0 &&
            position.y < other.position.y - other.size.y / 2 + 10) {
          other.takeDamage();
          velocity.y = jumpForce; // Memantul tinggi dari boss
          // Knockback tambahan ke atas
          position.y -= 10;
        } else {
          // Terkena serangan boss dari samping
          velocity.y = -300;
          velocity.x = (position.x < other.position.x) ? -400 : 400;
          game.hpCounter.value -= 30; // Boss damage lebih besar
          if (game.hpCounter.value <= 0) {
            dieAndRespawn();
          }
        }
      }
    } else if (other is Enemy) {
      if (!other.isDead) {
        // Abaikan jika sudah mati
        // Jika Player jatuh dari atas menginjak enemy
        if (velocity.y > 0 &&
            position.y < other.position.y - other.size.y / 4) {
          other.die();
          velocity.y = jumpForce / 1.5; // Bounce up sedikit setelah menginjak
        } else {
          // Menyentuh dari samping, terkena Damage (cooldown/invincibility belum diterapkan untuk simplifikasi)
          // Beri knockback
          velocity.y = -200;
          velocity.x = (position.x < other.position.x) ? -300 : 300;
          game.hpCounter.value -= 10;
          if (game.hpCounter.value <= 0) {
            dieAndRespawn();
          }
        }
      }
    } else if (other is GoalFlag) {
      // Menyentuh gawang -> Lanjut Stage
      game.nextStage();
    }
  }
}
