import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';

import '../../core/app_theme.dart';

class QrCodeView extends StatelessWidget {
  const QrCodeView({required this.content, super.key});

  static const double _quietZone = AppSpacing.medium;

  final String content;

  @override
  Widget build(BuildContext context) => Container(
    color: AppColors.qrBackground,
    padding: const EdgeInsets.all(_quietZone),
    constraints: const BoxConstraints(
      maxWidth: AppSizes.qrCode,
      maxHeight: AppSizes.qrCode,
    ),
    child: AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(
        painter: _QrCodePainter(
          QrImage(QrCode(payload: QrPayload.fromString(content))),
        ),
      ),
    ),
  );
}

class _QrCodePainter extends CustomPainter {
  _QrCodePainter(this._image);

  final QrImage _image;

  @override
  void paint(Canvas canvas, Size size) {
    final moduleSize = size.shortestSide / _image.moduleCount;
    final paint = Paint()
      ..color = AppColors.qrForeground
      ..isAntiAlias = false;
    for (var row = 0; row < _image.moduleCount; row++) {
      for (var column = 0; column < _image.moduleCount; column++) {
        if (!_image.isDark(row, column)) continue;
        canvas.drawRect(
          Rect.fromLTWH(
            column * moduleSize,
            row * moduleSize,
            moduleSize,
            moduleSize,
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_QrCodePainter oldDelegate) =>
      oldDelegate._image != _image;
}
