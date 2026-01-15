import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ims/utils/colors.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  String _scanResult = 'No result yet';
  bool _isScanning = true; // Changed: mobile_scanner continuously scans
  bool _flashOn = false;
  bool _hasCameraPermission = false;
  MobileScannerController cameraController = MobileScannerController(
    formats: [BarcodeFormat.all],
    returnImage: false,
    autoStart: false, // We'll start manually after permission check
  );
  Timer? _debounceTimer; // For debouncing multiple scans

  @override
  void initState() {
    super.initState();
    _checkCameraPermission();
  }

  @override
  void dispose() {
    cameraController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  Future<void> _checkCameraPermission() async {
    final status = await Permission.camera.status;
    setState(() {
      _hasCameraPermission = status.isGranted;
    });
    
    if (_hasCameraPermission) {
      _startScanner();
    }
  }

  Future<void> _requestCameraPermission() async {
    final status = await Permission.camera.request();
    setState(() {
      _hasCameraPermission = status.isGranted;
    });
    
    if (_hasCameraPermission) {
      _startScanner();
    }
  }

  void _startScanner() {
    if (_hasCameraPermission) {
      cameraController.start();
      setState(() {
        _isScanning = true;
      });
    }
  }

  void _stopScanner() {
    cameraController.stop();
    setState(() {
      _isScanning = false;
    });
  }

  void _handleBarcodeDetect(BarcodeCapture capture) {
    final List<Barcode> barcodes = capture.barcodes;
    
    if (barcodes.isNotEmpty) {
      final String rawValue = barcodes.first.rawValue ?? '';
      
      // Debounce to prevent multiple rapid scans
      if (_debounceTimer?.isActive ?? false) return;
      
      _debounceTimer = Timer(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() {
            _scanResult = rawValue;
          });
          
          // Stop scanning when we have a valid result
          _stopScanner();
          
          // Show the result and use button
          // Don't auto-return, let user confirm
        }
      });
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Camera Permission Required'),
        content: const Text(
          'This app needs camera permission to scan barcodes. '
          'Please grant camera permission in settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
            ),
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _toggleFlash() {
    cameraController.toggleTorch();
    setState(() {
      _flashOn = !_flashOn;
    });
  }

  void _useManualEntry() {
    showDialog(
      context: context,
      builder: (context) {
        final textController = TextEditingController();
        return AlertDialog(
          title: const Text('Enter Barcode Manually'),
          content: TextField(
            controller: textController,
            decoration: const InputDecoration(
              hintText: 'Enter barcode number',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.confirmation_number),
            ),
            keyboardType: TextInputType.number,
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (textController.text.trim().isNotEmpty) {
                  Navigator.pop(context, textController.text.trim());
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
              ),
              child: const Text('OK'),
            ),
          ],
        );
      },
    ).then((value) {
      if (value != null && value is String) {
        setState(() {
          _scanResult = value;
          _isScanning = false;
        });
        // Don't auto-return, let user confirm with "Use This Barcode" button
      }
    });
  }

  void _resumeScanning() {
    setState(() {
      _scanResult = 'No result yet';
      _isScanning = true;
    });
    _startScanner();
  }

  Widget _buildScannerIcon() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: _isScanning ? 200 : 150,
      height: _isScanning ? 200 : 150,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.black.withOpacity(0.7),
        border: Border.all(
          color: AppColors.primaryGreen,
          width: _isScanning ? 3 : 2,
        ),
        boxShadow: _isScanning
            ? [
                BoxShadow(
                  color: AppColors.primaryGreen.withOpacity(0.5),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ]
            : [],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.qr_code_scanner,
            color: _isScanning ? AppColors.accentGreen : AppColors.primaryGreen,
            size: _isScanning ? 80 : 60,
          ),
          if (_isScanning)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                'Scanning...',
                style: TextStyle(
                  color: AppColors.accentGreen,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Barcode'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      backgroundColor: Colors.black,
      body: Column(
        children: [
          // Scanner Area with MobileScanner
          Expanded(
            child: Stack(
              children: [
                // Mobile Scanner Camera Preview
                if (_hasCameraPermission && _isScanning)
                  MobileScanner(
                    controller: cameraController,
                    onDetect: _handleBarcodeDetect,
                  )
                else
                  Container(
                    color: Colors.black,
                    child: Center(
                      child: _buildScannerIcon(),
                    ),
                  ),

                // Custom Scanner Overlay
                if (_isScanning)
                  Center(
                    child: Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.primaryGreen,
                          width: 3,
                        ),
                      ),
                      child: CustomPaint(
                        painter: ScannerOverlay(
                          lineColor: Color(AppColors.primaryGreen.value),
                        ),
                      ),
                    ),
                  ),

                // Scan Result Display
                if (_scanResult.isNotEmpty && _scanResult != 'No result yet')
                  Positioned(
                    bottom: 100,
                    left: 20,
                    right: 20,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.primaryGreen),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Scanned Code:',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _scanResult,
                            style: const TextStyle(
                              color: AppColors.accentGreen,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          if (_scanResult != 'Scan cancelled' && 
                              _scanResult != 'No result yet' &&
                              !_scanResult.contains('Failed') &&
                              !_scanResult.contains('Unknown error'))
                            Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.pop(context, _scanResult);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.accentGreen,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text('Use This Barcode'),
                                  ),
                                  OutlinedButton(
                                    onPressed: _resumeScanning,
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      side: const BorderSide(color: Colors.white),
                                    ),
                                    child: const Text('Scan Again'),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Controls
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 10,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              children: [
                // Flash Control with state from MobileScanner
                ValueListenableBuilder(
                  valueListenable: cameraController.torchState,
                  builder: (context, state, child) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          state == TorchState.on ? Icons.flash_on : Icons.flash_off,
                          color: Colors.white,
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Flash: ${state == TorchState.on ? 'ON' : 'OFF'}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                        IconButton(
                          onPressed: _toggleFlash,
                          icon: Icon(
                            state == TorchState.on ? Icons.toggle_on : Icons.toggle_off,
                            color: state == TorchState.on ? AppColors.accentGreen : Colors.grey,
                            size: 40,
                          ),
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 16),

                // Main Scan Button
                ElevatedButton.icon(
                  onPressed: () {
                    if (_isScanning) {
                      _stopScanner();
                    } else {
                      _resumeScanning();
                    }
                  },
                  icon: Icon(
                    _isScanning ? Icons.stop : Icons.qr_code_scanner,
                    size: 24,
                  ),
                  label: Text(
                    _isScanning ? 'Stop Scanning' : 'Start Scanning',
                    style: const TextStyle(fontSize: 18),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isScanning 
                        ? Colors.red 
                        : AppColors.primaryGreen,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 5,
                  ),
                ),

                const SizedBox(height: 12),

                // Manual Entry Button
                OutlinedButton.icon(
                  onPressed: _useManualEntry,
                  icon: const Icon(Icons.keyboard),
                  label: const Text('Enter Barcode Manually'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white),
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),

                // Permission Warning
                if (!_hasCameraPermission)
                  Container(
                    margin: const EdgeInsets.only(top: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.warning),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.warning,
                          color: Colors.orange,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: const Text(
                            'Camera permission required for scanning',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _requestCameraPermission,
                          child: const Text(
                            'Grant',
                            style: TextStyle(color: Colors.orange),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Custom Scanner Overlay with scanning line
class ScannerOverlay extends CustomPainter {
  final Color lineColor;
  
  ScannerOverlay({required this.lineColor});
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    
    // Draw scanning line that animates
    final lineY = (DateTime.now().millisecond / 1000) * size.height;
    canvas.drawLine(
      Offset(0, lineY),
      Offset(size.width, lineY),
      paint,
    );
    
    // Draw corner markers
    final cornerPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;
    
    const cornerLength = 20.0;
    
    // Top-left corner
    canvas.drawLine(Offset(0, 0), Offset(cornerLength, 0), cornerPaint);
    canvas.drawLine(Offset(0, 0), Offset(0, cornerLength), cornerPaint);
    
    // Top-right corner
    canvas.drawLine(Offset(size.width, 0), Offset(size.width - cornerLength, 0), cornerPaint);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width, cornerLength), cornerPaint);
    
    // Bottom-left corner
    canvas.drawLine(Offset(0, size.height), Offset(cornerLength, size.height), cornerPaint);
    canvas.drawLine(Offset(0, size.height), Offset(0, size.height - cornerLength), cornerPaint);
    
    // Bottom-right corner
    canvas.drawLine(Offset(size.width, size.height), Offset(size.width - cornerLength, size.height), cornerPaint);
    canvas.drawLine(Offset(size.width, size.height), Offset(size.width, size.height - cornerLength), cornerPaint);
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}