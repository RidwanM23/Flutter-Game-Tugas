const express = require('express');
const http = require('http');
const { Server } = require('socket.io');

const app = express();
const server = http.createServer(app);
const io = new Server(server, {
  cors: {
    origin: '*',
  },
});

const PORT = process.env.PORT || 3000;

// State penyimpan data player yang terhubung
const players = {};
// Limit maksimal pemain di satu room/server
const MAX_PLAYERS = 4;

io.on('connection', (socket) => {
  console.log(`[+] Player connected: ${socket.id}`);

  // Cek jumlah pemain
  if (Object.keys(players).length >= MAX_PLAYERS) {
    socket.emit('server_full');
    socket.disconnect();
    console.log(`[-] Player rejected (server full): ${socket.id}`);
    return;
  }

  // Tambahkan player ke state (posisi awal x:0, y:0)
  players[socket.id] = {
    id: socket.id,
    x: 0,
    y: 0,
    isJumping: false,
    direction: 1, // 1: kanan, -1: kiri
  };

  // Kirim data player baru ke dirinya sendiri, plus info player yang sudah ada
  socket.emit('init_player', {
    myId: socket.id,
    players: players,
  });

  // Broadcast ke pemain lain bahwa ada pemain baru masuk
  socket.broadcast.emit('player_joined', players[socket.id]);

  // Listener saat menerima update posisi dari player
  socket.on('player_move', (data) => {
    if (players[socket.id]) {
      players[socket.id].x = data.x;
      players[socket.id].y = data.y;
      players[socket.id].isJumping = data.isJumping;
      players[socket.id].direction = data.direction;

      // Teruskan update ke pemain lain
      socket.broadcast.emit('player_moved', players[socket.id]);
    }
  });

  // Listener disconnect
  socket.on('disconnect', () => {
    console.log(`[-] Player disconnected: ${socket.id}`);
    delete players[socket.id];
    // Beri tahu pemain lain untuk menghapus player ini dari layar
    socket.broadcast.emit('player_left', socket.id);
  });
});

server.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
