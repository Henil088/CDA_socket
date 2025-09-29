import 'dart:io';
import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

enum Role { server, client }

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Socket Server/Client App',
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  ServerSocket? _serverSocket;
  List<String> _connectedClients = [];
  List<Socket> _clientSockets = [];

  Socket? _clientSocket;
  String _clientStatus = "Not Connected";

  final int _port = 4567;

  void _startServer() async {
    try {
      _serverSocket = await ServerSocket.bind(InternetAddress.anyIPv4, _port);
      print('Server started on port $_port');
      _serverSocket!.listen((client) {
        final clientAddress = "${client.remoteAddress.address}:${client.remotePort}";
        print("Client connected: $clientAddress");

        setState(() {
          _connectedClients.add(clientAddress);
          _clientSockets.add(client);
        });

        // Optionally, handle incoming messages from clients
        client.listen((data) {
          print("Received from $clientAddress: ${String.fromCharCodes(data)}");
        });
      });
    } catch (e) {
      print('Server start error: $e');
    }
  }

  void _startClient() async {
    try {
      final socket = await Socket.connect('127.0.0.1', _port);
      setState(() {
        _clientSocket = socket;
        _clientStatus = "Connected to ${socket.remoteAddress.address}:${socket.remotePort}";
      });

      print("Client connected to: ${socket.remoteAddress.address}:${socket.remotePort}");

      // Example: send a message
      socket.write("Hello from client at ${socket.address.address}:${socket.port}");

      // Listen for server response
      socket.listen((data) {
        print("Server says: ${String.fromCharCodes(data)}");
      });
    } catch (e) {
      print('Client connection error: $e');
      setState(() {
        _clientStatus = "Connection Failed";
      });
    }
  }

  @override
  void dispose() {
    _serverSocket?.close();
    _clientSocket?.close();
    for (var socket in _clientSockets) {
      socket.destroy();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Socket Server/Client'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: _serverSocket == null ? _startServer : null,
              child: Text('Start Server'),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: _startClient,
              child: Text('Start Client'),
            ),
            SizedBox(height: 30),
            Text(
              'Client Status: $_clientStatus',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Divider(),
            Text(
              'Connected Clients (Server Side):',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _connectedClients.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    leading: Icon(Icons.person),
                    title: Text(_connectedClients[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
