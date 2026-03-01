import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../network/socket_manager.dart';
import 'components.dart';
import 'level.dart';
import 'player.dart';

class PlatformerGame extends FlameGame
    with HasCollisionDetection, HasKeyboardHandlerComponents {
  late LocalPlayer player;
  late Level level;
  Map<String, RemotePlayer> remotePlayers = {};

  final ValueNotifier<int> coinsCounter = ValueNotifier<int>(0);
  final ValueNotifier<int> hpCounter = ValueNotifier<int>(100);
  final ValueNotifier<int> stageCounter = ValueNotifier<int>(1);

  bool isTransitioning = false;

  final SocketManager _socketManager = SocketManager();

  @override
  Color backgroundColor() => const Color(0xFFADD8E6); // Light blue sky

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Inisialisasi Level
    level = Level(difficultyStage: stageCounter.value);
    world.add(level);

    // Inisialisasi Pemain Utama
    player = LocalPlayer(position: Vector2(100, 300));
    world.add(player);

    // Atur supaya kamera membidik player secara bebas tanpa batas map
    camera.viewfinder.anchor = const Anchor(0.5, 0.7);
    camera.follow(player);

    _setupMultiplayer();
  }

  void _setupMultiplayer() {
    _socketManager.onInit = (data) {
      Map<String, dynamic> players = data['players'];
      players.forEach((id, pData) {
        if (id != _socketManager.myId) {
          _spawnRemotePlayer(id, pData);
        }
      });
    };

    _socketManager.onPlayerJoined = (pData) {
      _spawnRemotePlayer(pData['id'], pData);
    };

    _socketManager.onPlayerMoved = (pData) {
      String id = pData['id'];
      if (remotePlayers.containsKey(id)) {
        remotePlayers[id]!.position = Vector2(
          pData['x'].toDouble(),
          pData['y'].toDouble(),
        );
        remotePlayers[id]!.horizontalDirection = pData['direction'];
        // Animasi lompatan untuk remote player bisa ditambahkan nanti
      }
    };

    _socketManager.onPlayerLeft = (id) {
      if (remotePlayers.containsKey(id)) {
        remotePlayers[id]!.removeFromParent();
        remotePlayers.remove(id);
      }
    };

    _socketManager.connect();
  }

  void _spawnRemotePlayer(String id, Map<String, dynamic> data) {
    var rp = RemotePlayer(
      playerId: id,
      position: Vector2(data['x'].toDouble(), data['y'].toDouble()),
    );
    rp.horizontalDirection = data['direction'];
    remotePlayers[id] = rp;
    world.add(rp);
  }

  @override
  void onRemove() {
    _socketManager.dispose();
    super.onRemove();
  }

  void nextStage() async {
    if (isTransitioning) return;
    isTransitioning = true;

    stageCounter.value += 1; // Naikkan tingkat kesulitan

    // Hapus level dan pemain lama
    level.removeFromParent();
    player.removeFromParent();

    // Buat ulang dengan difficulty baru
    level = Level(difficultyStage: stageCounter.value);
    await world.add(level);

    // Kembalikan pemain ke titik awal awal dengan full HP (sebagai hadiah)
    hpCounter.value = 100;
    player = LocalPlayer(position: Vector2(100, 300));
    await world.add(player);

    // Update kamera untuk follow player baru tanpa batas
    camera.follow(player);

    // Berikan jeda sebentar sebelum membuka kunci transisi
    await Future.delayed(const Duration(milliseconds: 500));
    isTransitioning = false;
  }
}
