import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction.dart';
import '../services/bluetooth_service.dart';
import '../services/storage_service.dart';
import '../services/auth_service.dart';
import 'package:audioplayers/audioplayers.dart';

class RecyclingProvider extends ChangeNotifier {
  final BluetoothService _bluetoothService = BluetoothService();
  final StorageService _storageService = StorageService();
  final Uuid _uuid = const Uuid();
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isDisposed = false;

  int _itemsCount = 0;
  int _balancePoints = 0; // Changed from double DZD to int Points
  bool _isConnected = false;
  String? _userName;
  String _lastLog = "Waiting for data...";
  List<Transaction> _transactions = [];

  int get itemsCount => _itemsCount;
  int get balancePoints => _balancePoints;
  double get balanceDZD => _balancePoints * 0.3; // 10 Pts = 3 DZD
  bool get isConnected => _isConnected;
  String? get userName => _userName;
  String get lastLog => _lastLog;
  List<Transaction> get transactions => _transactions;

  // Impact Stats
  double get co2Saved => _itemsCount * 0.05; // kg
  double get energySaved => _itemsCount * 0.1; // kWh
  double get plasticDiverted => _itemsCount * 0.02; // kg

  // Mock Bin Data
  final List<Map<String, dynamic>> binLocations = [
    {'name': 'ENSM Bin', 'lat': 36.7050, 'lng': 3.1739, 'status': 'FULL'},
    {'name': 'ESI Bin', 'lat': 36.7060, 'lng': 3.1750, 'status': 'AVAILABLE'},
    {
      'name': 'Polytech Bin',
      'lat': 36.7040,
      'lng': 3.1720,
      'status': 'AVAILABLE'
    },
  ];

  RecyclingProvider() {
    _init();
  }

  Future<void> _init() async {
    // 1. Request Permissions (Fastest possible check)
    await _bluetoothService.requestPermissions();

    // 2. Start Connection IMMEDIATELY (Don't wait for data)
    _bluetoothService.dataStream.listen(handleCommand);

    // 3. Load Data in Background
    final data = await _storageService.loadData();
    _itemsCount = (data['itemsCount'] as num).toInt();
    _balancePoints = (data['balance'] as num).toInt();

    _transactions = await _storageService.loadTransactions();

    // 4. Load User Name
    final auth = AuthService();
    _userName = await auth.getUserName();
    notifyListeners(); // Update UI with loaded data

    // 5. Listen to Connection State
    _bluetoothService.connectionState.listen((state) {
      _isConnected = state;
      notifyListeners();
      if (!state) {
        _lastLog = "Disconnected. Reconnecting...";
        notifyListeners();
      }
    });

    // 6. Start Auto-Connect Loop
    _startAutoConnect();
  }

  Future<void> connect() async {
    await _bluetoothService.connectToDevice("HC-05");
  }

  void _startAutoConnect() async {
    while (!_isDisposed) {
      if (!_isConnected) {
        print("🔄 Auto-reconnecting...");
        await _bluetoothService.connectToDevice("HC-05");
      }
      // Wait before next check/retry to avoid spamming
      await Future.delayed(const Duration(seconds: 3));
    }
  }

  void handleCommand(String command) {
    print("⚙️ Processing: $command");
    _lastLog = "Rx: $command (${DateTime.now().second}s)";
    notifyListeners();

    // Arduino Logic:
    // ADD_BAG -> 2 Points
    // ADD_SMALL -> 5 Points

    if (command == "ADD_BOTTLE") {
      // Legacy support or if code changes back
      _addItem(10, 'BOTTLE');
      HapticFeedback.mediumImpact();
      _audioPlayer.play(AssetSource('sounds/success.mp3'));
    } else if (command == "ADD_BAG") {
      _addItem(2, 'BAG'); // Updated to 2 Points
      HapticFeedback.lightImpact();
      _audioPlayer.play(AssetSource('sounds/success.mp3'));
    } else if (command == "ADD_SMALL") {
      _addItem(5, 'SMALL BOTTLE'); // New: 5 Points
      HapticFeedback.mediumImpact();
      _audioPlayer.play(AssetSource('sounds/success.mp3'));
    }
  }

  void _addItem(int points, String type) {
    _itemsCount++;
    _balancePoints += points;

    final transaction = Transaction(
      id: _uuid.v4(),
      date: DateTime.now(),
      type: type,
      amount: points
          .toDouble(), // Transaction model might still use double, keeping it compatible for now
    );

    _transactions.insert(0, transaction); // Add to top

    _saveData();
    notifyListeners();
  }

  Future<void> cashOut(int points) async {
    if (_balancePoints >= points) {
      _balancePoints -= points;

      final transaction = Transaction(
        id: _uuid.v4(),
        date: DateTime.now(),
        type: 'REDEEM',
        amount: -points.toDouble(),
      );
      _transactions.insert(0, transaction);

      _saveData();
      notifyListeners();
    }
  }

  Future<void> _saveData() async {
    await _storageService.saveData(
        _itemsCount,
        _balancePoints
            .toDouble()); // Save as double for compatibility if needed
    await _storageService.saveTransactions(_transactions);
  }

  @override
  void dispose() {
    _isDisposed = true;
    _bluetoothService.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }
}
