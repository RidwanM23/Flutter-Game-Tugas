import 'package:flame/components.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketManager {
  static final SocketManager _instance = SocketManager._internal();
  factory SocketManager() => _instance;
  SocketManager._internal();

  late IO.Socket socket;
  String? myId;

  // callbacks
  Function(Map<String, dynamic>)? onInit;
  Function(Map<String, dynamic>)? onPlayerJoined;
  Function(Map<String, dynamic>)? onPlayerMoved;
  Function(String)? onPlayerLeft;

  void connect() {
    // Sesuaikan ini dengan IP dari Mesin yang menjalankan Node.js
    // URL localhost di emulator Android biasanya 10.0.2.2
    // Di Desktop/Web bisa pakai localhost atau IP lokal
    String serverUrl = 'http://localhost:3000';

    socket = IO.io(
      serverUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .build(),
    );

    socket.connect();

    socket.onConnect((_) {
      print('Connected to server!');
    });

    socket.on('init_player', (data) {
      myId = data['myId'];
      if (onInit != null) onInit!(data);
    });

    socket.on('player_joined', (data) {
      if (onPlayerJoined != null) onPlayerJoined!(data);
    });

    socket.on('player_moved', (data) {
      if (onPlayerMoved != null) onPlayerMoved!(data);
    });

    socket.on('player_left', (id) {
      if (onPlayerLeft != null) onPlayerLeft!(id);
    });

    socket.on('server_full', (_) {
      print('Server is full! Cannot join.');
      socket.disconnect();
    });

    socket.onDisconnect((_) => print('Disconnected from server!'));
  }

  void movePlayer(Vector2 position, bool isJumping, int direction) {
    if (socket.connected) {
      socket.emit('player_move', {
        'x': position.x,
        'y': position.y,
        'isJumping': isJumping,
        'direction': direction,
      });
    }
  }

  void dispose() {
    socket.disconnect();
    socket.dispose();
  }
}
