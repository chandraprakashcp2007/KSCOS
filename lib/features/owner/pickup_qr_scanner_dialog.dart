import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/models/pickup_qr_token.dart';

class PickupQrScannerDialog extends StatefulWidget {
  const PickupQrScannerDialog({super.key, this.allowStudentIdentity = false});

  final bool allowStudentIdentity;

  @override
  State<PickupQrScannerDialog> createState() => _PickupQrScannerDialogState();
}

class _PickupQrScannerDialogState extends State<PickupQrScannerDialog> {
  late final MobileScannerController _controller;
  bool _handled = false;
  bool _invalidCode = false;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController(
      facing: CameraFacing.back,
      detectionSpeed: DetectionSpeed.noDuplicates,
      formats: const [BarcodeFormat.qrCode],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    for (final barcode in capture.barcodes) {
      final rawValue = barcode.rawValue?.trim();
      if (rawValue == null || rawValue.isEmpty) continue;
      final parsed = PickupQrToken.tryParse(rawValue);
      if (parsed != null &&
          (widget.allowStudentIdentity ||
              parsed.kind != PickupQrTokenKind.studentClaim)) {
        _handled = true;
        Navigator.of(context).pop(rawValue);
        return;
      }
      setState(() => _invalidCode = true);
    }
  }

  Widget _cameraError(BuildContext context, MobileScannerException error) {
    final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;
    final unsupported = error.errorCode == MobileScannerErrorCode.unsupported;
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                denied
                    ? Icons.no_photography_outlined
                    : Icons.videocam_off_outlined,
                color: AppColors.goldChampagne,
                size: 42,
              ),
              const SizedBox(height: 12),
              Text(
                denied
                    ? 'Camera permission is off. Allow it in app settings or use manual entry.'
                    : unsupported
                    ? 'This device has no available camera. Use manual entry.'
                    : 'The camera could not start. Close other camera apps or use manual entry.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
              if (denied) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: openAppSettings,
                  child: const Text('Open app settings'),
                ),
              ],
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Use manual entry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.allowStudentIdentity
            ? 'Scan student identity QR'
            : 'Scan pickup QR',
      ),
      contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      content: SizedBox(
        width: 360,
        height: 390,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            fit: StackFit.expand,
            children: [
              MobileScanner(
                controller: _controller,
                onDetect: _onDetect,
                errorBuilder: _cameraError,
              ),
              IgnorePointer(
                child: Center(
                  child: Container(
                    width: 230,
                    height: 230,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColors.goldChampagne,
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 8,
                right: 64,
                bottom: 12,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      _invalidCode
                          ? 'That QR is not a KSCOS order or cash receipt.'
                          : 'Align the KSCOS QR inside the frame.',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 6,
                right: 6,
                child: ValueListenableBuilder<MobileScannerState>(
                  valueListenable: _controller,
                  builder: (context, state, _) => IconButton.filledTonal(
                    tooltip: 'Toggle torch',
                    onPressed: state.torchState == TorchState.unavailable
                        ? null
                        : () => _controller.toggleTorch(),
                    icon: Icon(
                      state.torchState == TorchState.on
                          ? Icons.flash_on_rounded
                          : Icons.flash_off_rounded,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Use manual entry'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close scanner'),
        ),
      ],
    );
  }
}
