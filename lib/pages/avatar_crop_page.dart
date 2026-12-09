import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../widgets/primary_button.dart';

/// Move and zoom a photo under a square frame. Pops the chosen part as
/// fractions of the photo's width and height.
class AvatarCropPage extends StatefulWidget {
  const AvatarCropPage({super.key, required this.image});

  final ui.Image image;

  @override
  State<AvatarCropPage> createState() => _AvatarCropPageState();
}

class _AvatarCropPageState extends State<AvatarCropPage> {
  final _controller = TransformationController();
  double _frame = 300;

  // The photo is laid out just big enough to cover the frame.
  double get _scale =>
      _frame / math.min(widget.image.width, widget.image.height);
  double get _width => widget.image.width * _scale;
  double get _height => widget.image.height * _scale;

  void _center() => _controller.value = Matrix4.translationValues(
    -(_width - _frame) / 2,
    -(_height - _frame) / 2,
    0,
  );

  Rect _crop() {
    final inverse = Matrix4.inverted(_controller.value);
    final topLeft = MatrixUtils.transformPoint(inverse, Offset.zero);
    final size = _frame / _controller.value.getMaxScaleOnAxis();
    return Rect.fromLTWH(
      (topLeft.dx / _width).clamp(0, 1),
      (topLeft.dy / _height).clamp(0, 1),
      size / _width,
      size / _height,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('เลือกส่วนของรูป')),
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final frame = math.min(constraints.maxWidth - 32, 320.0);
          if (frame != _frame) {
            _frame = frame;
            _center();
          }
          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('ลากเพื่อเลื่อน ใช้สองนิ้วเพื่อซูม'),
              ),
              Container(
                width: _frame,
                height: _frame,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: ClipRect(
                  child: Stack(
                    children: [
                      InteractiveViewer(
                        transformationController: _controller,
                        constrained: false,
                        minScale: 1,
                        maxScale: 4,
                        boundaryMargin: EdgeInsets.zero,
                        child: SizedBox(
                          width: _width,
                          height: _height,
                          child: RawImage(
                            image: widget.image,
                            fit: BoxFit.fill,
                            filterQuality: FilterQuality.medium,
                          ),
                        ),
                      ),
                      // Shows how the picture will look as a circle.
                      IgnorePointer(
                        child: CustomPaint(
                          size: Size.square(_frame),
                          painter: _CirclePainter(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.all(16),
                child: PrimaryButton(
                  label: 'ใช้รูปนี้',
                  onPressed: () => Navigator.of(context).pop(_crop()),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _CirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRect(Offset.zero & size)
      ..addOval(
        Rect.fromCircle(
          center: size.center(Offset.zero),
          radius: size.width / 2,
        ),
      )
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(path, Paint()..color = Colors.black54);
  }

  @override
  bool shouldRepaint(_CirclePainter old) => false;
}
