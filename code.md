import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(const MaterialApp(
    title: "محيطي+", 
    home: RecyclingHomePage(),
    debugShowCheckedModeBanner: false,
  ));
}

class RecyclingHomePage extends StatefulWidget {
  const RecyclingHomePage({super.key});

  @override
  State<RecyclingHomePage> createState() => _RecyclingHomePageState();
}

class _RecyclingHomePageState extends State<RecyclingHomePage> {
  // --- SYSTEM STATE ---
  BluetoothConnection? connection;
  bool isConnected = false;
  String _buffer = ''; 

  // --- RECYCLING DATA ---
  int itemsCount = 0;
  double balanceDZD = 0.0;
  final double cashOutThreshold = 100.0; 

  // --- THEME COLORS (Plastic & Environment) ---
  final Color kDarkText = const Color(0xFF1B5E20); // Deep Forest Green
  final Color kBackground = const Color(0xFFF1F8E9); // Very Light Mint
  final Color kCardBg = const Color(0xFFFFFFFF);
  
  // "Plastic Blue" Gradient
  final Color kPlasticBlueStart = const Color(0xFF00B4D8);
  final Color kPlasticBlueEnd = const Color(0xFF0077B6);
  // "Eco Green"
  final Color kEcoGreen = const Color(0xFF43A047); 

  @override
  void initState() {
    super.initState();
    _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();
  }

  void _connectToBluetooth() async {
    // Feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("Scanning for HC-05...", style: TextStyle(color: Colors.white)),
        backgroundColor: kPlasticBlueEnd,
        duration: const Duration(seconds: 1),
      )
    );

    List<BluetoothDevice> devices = await FlutterBluetoothSerial.instance.getBondedDevices();
    
    BluetoothDevice? arduinoDevice;
    try {
      arduinoDevice = devices.firstWhere((d) => d.name == "HC-05");
    } catch (e) {
      _showError("HC-05 not found. Please pair in Android Bluetooth settings first.");
      return;
    }

    try {
      BluetoothConnection newConnection = await BluetoothConnection.toAddress(arduinoDevice.address);
      setState(() {
        connection = newConnection;
        isConnected = true;
      });
      
      _showSuccess("Connected to Bin");

      connection!.input!.listen(_onDataReceived).onDone(() {
        setState(() { isConnected = false; });
      });

    } catch (e) {
      _showError("Connection Failed");
    }
  }

  void _onDataReceived(Uint8List data) {
    String chunk = utf8.decode(data);
    _buffer += chunk;

    if (_buffer.contains('\n')) {
      List<String> lines = _buffer.split('\n');
      _buffer = lines.last;

      for (int i = 0; i < lines.length - 1; i++) {
        _handleCommand(lines[i].trim());
      }
    }
  }

  void _handleCommand(String command) {
    setState(() {
      // SCENARIO 1: Bottle Detected (Long Duration > 150ms)
      if (command == "ADD_BOTTLE") {
        itemsCount++;
        balanceDZD += 5.0; // Price for Bottle
        HapticFeedback.mediumImpact(); 
        _showSuccess("Bottle Recycled! +5 DZD");
      } 
      // SCENARIO 2: Bag Detected (Short Duration < 150ms)
      else if (command == "ADD_BAG") {
        itemsCount++;
        balanceDZD += 2.0; // Price for Bag
        HapticFeedback.lightImpact();
        _showSuccess("Bag Recycled! +2 DZD");
      }
    });
  }

  void _cashOut() {
    setState(() {
      balanceDZD -= cashOutThreshold;
    });
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: 350,
        decoration: BoxDecoration(
          color: kCardBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        padding: const EdgeInsets.all(30),
        child: Column(
          children: [
            Container(
              height: 70, width: 70,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [kPlasticBlueStart, kPlasticBlueEnd]),
                shape: BoxShape.circle
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 35),
            ),
            const SizedBox(height: 20),
            Text("Transfer Complete", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kDarkText)),
            const SizedBox(height: 10),
            Text("100 DZD sent to your wallet.", style: TextStyle(color: Colors.grey[600], fontSize: 16)),
            const Spacer(),
            Container(
              width: double.infinity,
              height: 55,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [kPlasticBlueStart, kPlasticBlueEnd]),
                borderRadius: BorderRadius.circular(50),
              ),
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: const StadiumBorder(),
                ),
                child: const Text("Awesome", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      )
    );
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(color: Colors.white)), 
        backgroundColor: kEcoGreen, 
        behavior: SnackBarBehavior.floating, 
        margin: const EdgeInsets.all(20),
        duration: const Duration(milliseconds: 1500),
      )
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.redAccent, behavior: SnackBarBehavior.floating, margin: const EdgeInsets.all(20))
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. TOP BAR
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: kCardBg,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                        ),
                        child: Icon(Icons.eco, color: kDarkText),
                      ),
                      const SizedBox(width: 12),
                      Text("محيطي+", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: kDarkText)),
                    ],
                  ),
                  _buildConnectionPill(),
                ],
              ),
              
              const SizedBox(height: 40),
              
              // 2. HERO SECTION
              Text("Total Earnings", style: TextStyle(color: kPlasticBlueEnd, fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 1.0)),
              const SizedBox(height: 5),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) => LinearGradient(
                      colors: [kPlasticBlueEnd, kPlasticBlueStart],
                      begin: Alignment.bottomLeft,
                      end: Alignment.topRight,
                    ).createShader(bounds),
                    child: Text(
                      balanceDZD.toStringAsFixed(0),
                      style: const TextStyle(
                        color: Colors.white, 
                        fontSize: 80, 
                        fontWeight: FontWeight.w900, 
                        height: 1.0,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12.0, left: 10),
                    child: Text("DZD", style: TextStyle(color: kDarkText.withOpacity(0.6), fontSize: 24, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              
              const SizedBox(height: 40),

              // 3. DATA CARDS
              Row(
                children: [
                  Expanded(
                    child: _buildInfoCard(
                      label: "Total Items",
                      value: "$itemsCount",
                      unit: "Recycled",
                      icon: Icons.refresh,
                      color: kPlasticBlueEnd,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _buildInfoCard(
                      label: "Status",
                      value: isConnected ? "On" : "Off",
                      unit: "System",
                      icon: isConnected ? Icons.wifi : Icons.wifi_off,
                      color: isConnected ? kEcoGreen : Colors.grey,
                    ),
                  ),
                ],
              ),

              const Spacer(),

              // 4. REDEEM BUTTON
              _buildRedeemButton(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConnectionPill() {
    return GestureDetector(
      onTap: isConnected ? null : _connectToBluetooth,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isConnected ? kEcoGreen.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(color: isConnected ? kEcoGreen : Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Container(
              width: 8, height: 8,
              decoration: BoxDecoration(
                color: isConnected ? kEcoGreen : Colors.grey,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              isConnected ? "Online" : "Connect Bin",
              style: TextStyle(
                color: isConnected ? kEcoGreen : Colors.grey,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({required String label, required String value, required String unit, required IconData icon, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: color.withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 20),
          Text(value, style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: kDarkText)),
          Text(unit, style: TextStyle(fontSize: 14, color: Colors.grey[500], fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildRedeemButton() {
    bool canRedeem = balanceDZD >= cashOutThreshold;
    return GestureDetector(
      onTap: canRedeem ? _cashOut : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: double.infinity,
        height: 75,
        decoration: BoxDecoration(
          gradient: canRedeem 
            ? LinearGradient(colors: [kPlasticBlueStart, kPlasticBlueEnd]) 
            : LinearGradient(colors: [Colors.grey.shade300, Colors.grey.shade400]),
          borderRadius: BorderRadius.circular(100),
          boxShadow: canRedeem 
            ? [BoxShadow(color: kPlasticBlueEnd.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 8))]
            : [],
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Redeem 100 DZD",
              style: TextStyle(
                color: canRedeem ? Colors.white : Colors.grey[600],
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (canRedeem) ...[
              const SizedBox(width: 10),
              const Icon(Icons.arrow_forward_rounded, color: Colors.white)
            ]
          ],
        ),
      ),
    );
  }
}