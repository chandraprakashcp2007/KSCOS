import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/models/cart_item.dart';
import '../../shared/models/shop.dart';

/// 1. Bluetooth 58mm & 80mm Thermal ESC/POS Printer Service Architecture
class ThermalPrinterService {
  bool _isConnected = false;
  String? _connectedDeviceName;

  bool get isConnected => _isConnected;
  String? get connectedDeviceName => _connectedDeviceName;

  /// Simulates connecting to a Bluetooth Thermal Printer (e.g., POS-5802, MPT-II)
  Future<bool> connectPrinter(
    String deviceAddress, {
    String name = 'POS-58mm-Thermal',
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
    _isConnected = true;
    _connectedDeviceName = name;
    return true;
  }

  /// Generates standard ESC/POS bytes for 58mm / 80mm paper roll
  Uint8List generateEscPosReceiptBytes({
    required Shop shop,
    required List<CartItem> items,
    required double grandTotal,
    required String referenceId,
  }) {
    final List<int> bytes = [];

    // ESC @ Initialize Printer
    bytes.addAll([0x1B, 0x40]);

    // ESC a 1 Center Alignment
    bytes.addAll([0x1B, 0x61, 0x01]);

    // Double-height bold header
    bytes.addAll([0x1B, 0x21, 0x20]);
    bytes.addAll('${shop.name}\n'.codeUnits);

    // Normal text alignment
    bytes.addAll([0x1B, 0x21, 0x00]);
    bytes.addAll('KIOT CAMPUS COUNTER POS\n'.codeUnits);
    bytes.addAll('--------------------------------\n'.codeUnits);

    // ESC a 0 Left Alignment
    bytes.addAll([0x1B, 0x61, 0x00]);
    bytes.addAll('REF: $referenceId\n'.codeUnits);
    bytes.addAll(
      'DATE: ${DateTime.now().toString().substring(0, 16)}\n'.codeUnits,
    );
    bytes.addAll('--------------------------------\n'.codeUnits);

    // Items List
    for (final ci in items) {
      final line =
          '${ci.quantity}x ${ci.item.name}  ₹${ci.totalPrice.toStringAsFixed(0)}\n';
      bytes.addAll(line.codeUnits);
    }

    bytes.addAll('--------------------------------\n'.codeUnits);
    bytes.addAll(
      'TOTAL PAYABLE: ₹${grandTotal.toStringAsFixed(0)}\n'.codeUnits,
    );
    bytes.addAll('================================\n\n'.codeUnits);

    // GS V 66 0 Paper Cut Command
    bytes.addAll([0x1D, 0x56, 0x42, 0x00]);

    return Uint8List.fromList(bytes);
  }

  void disconnect() {
    _isConnected = false;
    _connectedDeviceName = null;
  }
}

/// 2. Camera Stream QR Scanner Service Architecture
class CameraQrScannerService {
  final StreamController<String> _scanStreamController =
      StreamController<String>.broadcast();

  Stream<String> get qrScanStream => _scanStreamController.stream;

  /// Simulates camera QR detection at stall counter
  void simulateQrCodeDetected(String qrPayload) {
    _scanStreamController.add(qrPayload);
  }

  void dispose() {
    _scanStreamController.close();
  }
}

/// 3. Push Notifications & Order Status Updates Dispatcher
class PushNotificationService {
  final StreamController<String> _notificationStreamController =
      StreamController<String>.broadcast();

  Stream<String> get notificationStream => _notificationStreamController.stream;

  void sendLocalOrderNotification({
    required String title,
    required String body,
  }) {
    _notificationStreamController.add('$title: $body');
  }

  void dispose() {
    _notificationStreamController.close();
  }
}

/// Global Hardware Service Providers
final thermalPrinterServiceProvider = Provider<ThermalPrinterService>((ref) {
  return ThermalPrinterService();
});

final cameraQrScannerServiceProvider = Provider<CameraQrScannerService>((ref) {
  final service = CameraQrScannerService();
  ref.onDispose(service.dispose);
  return service;
});

final pushNotificationServiceProvider = Provider<PushNotificationService>((
  ref,
) {
  final service = PushNotificationService();
  ref.onDispose(service.dispose);
  return service;
});
