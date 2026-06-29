import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:permission_handler/permission_handler.dart';

class BluetoothService {
  BluetoothConnection? _connection;
  bool get isConnected => _connection != null && _connection!.isConnected;

  final StreamController<String> _dataStreamController =
      StreamController<String>.broadcast();
  Stream<String> get dataStream => _dataStreamController.stream;

  final StreamController<bool> _connectionStateController =
      StreamController<bool>.broadcast();
  Stream<bool> get connectionState => _connectionStateController.stream;

  String _buffer = '';

  Future<void> requestPermissions() async {
    await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();
  }

  bool _isConnecting = false;

  Future<bool> connectToDevice(String deviceName,
      {int retries = 5, Duration timeout = const Duration(seconds: 10)}) async {
    if (_isConnecting || isConnected) return true;
    _isConnecting = true;

    for (int attempt = 0; attempt < retries; attempt++) {
      try {
        if (attempt > 0) {
          print("♻️ Retry attempt ${attempt + 1}/$retries...");
          await Future.delayed(
              const Duration(milliseconds: 1000)); // Slower, more stable retry
        }

        List<BluetoothDevice> devices =
            await FlutterBluetoothSerial.instance.getBondedDevices();
        BluetoothDevice? device;
        try {
          device = devices.firstWhere((d) => d.name == deviceName);
        } catch (e) {
          print("❌ Device '$deviceName' not found in bonded devices.");
          _isConnecting = false;
          return false;
        }

        print("♻️ Connecting to ${device.address}...");
        _connection = await BluetoothConnection.toAddress(device.address)
            .timeout(timeout);

        print("✅ Connected to $deviceName");
        _connectionStateController.add(true); // Notify connected
        _isConnecting = false;

        _connection!.input!.listen(_onDataReceived).onDone(() {
          _connection = null;
          _connectionStateController.add(false); // Notify disconnected
          print("❌ Disconnected from $deviceName");
        });

        return true;
      } catch (e) {
        print("⚠️ Connection failed (Attempt ${attempt + 1}): $e");
        _connection?.dispose();
        _connection = null;
      }
    }
    _isConnecting = false;
    return false;
  }

  void _onDataReceived(Uint8List data) {
    try {
      String chunk = const Utf8Decoder(allowMalformed: true).convert(data);
      print("📡 Raw Chunk: '$chunk'");
      _buffer += chunk;

      if (_buffer.contains('\n')) {
        List<String> lines = _buffer.split('\n');
        _buffer = lines.last;

        for (int i = 0; i < lines.length - 1; i++) {
          String command = lines[i].trim();
          if (command.isNotEmpty) {
            print("📥 Received Command: '$command'");
            _dataStreamController.add(command);
          }
        }
      }
    } catch (e) {
      print("⚠️ Error parsing data: $e");
    }
  }

  void disconnect() {
    _connection?.dispose();
    _connection = null;
  }

  void dispose() {
    disconnect();
    _dataStreamController.close();
    _connectionStateController.close();
  }
}
