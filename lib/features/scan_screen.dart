import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:polashi_session/polashi_session.dart';

import '../design/theme.dart';
import '../l10n/l10n.dart';

/// Reads the QR code on the host's screen and pops with its [JoinCode].
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _camera = MobileScannerController(formats: [BarcodeFormat.qrCode]);
  bool _found = false;
  bool _wrongCode = false;

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  void _read(BarcodeCapture capture) {
    // The camera keeps reporting the same code until the screen has closed.
    if (_found || capture.barcodes.isEmpty) return;
    for (final barcode in capture.barcodes) {
      final code = JoinCode.tryParse(barcode.rawValue ?? '');
      if (code == null) continue;
      _found = true;
      Navigator.pop(context, code);
      return;
    }
    if (!_wrongCode) setState(() => _wrongCode = true);
  }

  @override
  Widget build(BuildContext context) => PolashiPage(
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Align(alignment: Alignment.centerLeft, child: BackButton()),
          const SizedBox(height: 8),
          Text(context.t.scanTitle, style: Type.display(36)),
          const SizedBox(height: 6),
          Text(_wrongCode ? context.t.scanWrong : context.t.scanHint,
              style: Type.body(17, color: Palette.muted)),
          const SizedBox(height: 20),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: MobileScanner(
                controller: _camera,
                onDetect: _read,
                placeholderBuilder: (_) => const ColoredBox(
                    color: Palette.panel, child: SizedBox.expand()),
                errorBuilder: (context, error) => ColoredBox(
                  color: Palette.panel,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                          error.errorCode ==
                                  MobileScannerErrorCode.permissionDenied
                              ? context.t.cameraDenied
                              : context.t.cameraMissing,
                          textAlign: TextAlign.center,
                          style: Type.body(17)),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.t.typeInstead)),
          const SizedBox(height: 16),
        ]),
      );
}
