import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class FacePainter extends CustomPainter {
  final List<Face> faces;
  final Size imageSize;
  final InputImageRotation rotation;

  FacePainter(this.faces, this.imageSize, this.rotation);

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = Colors.greenAccent;

    for (Face face in faces) {
      // Desenha o retângulo do rosto
      canvas.drawRect(
        _scaleRect(face.boundingBox, size, imageSize, rotation),
        paint,
      );

      face.landmarks.forEach((type, landmark) {
        if (landmark != null) {
          final Offset pos = _scalePoint(
            landmark.position,
            size,
            imageSize,
            rotation,
          );
          canvas.drawCircle(pos, 3, Paint()..color = Colors.red);
        }
      });
    }
  }

  Offset _scalePoint(
    Point<int> point,
    Size size,
    Size imageSize,
    InputImageRotation rotation,
  ) {
    return Offset(
      point.x * size.width / imageSize.width,
      point.y * size.height / imageSize.height,
    );
  }

  Rect _scaleRect(
    Rect rect,
    Size size,
    Size imageSize,
    InputImageRotation rotation,
  ) {
    return Rect.fromLTRB(
      rect.left * size.width / imageSize.width,
      rect.top * size.height / imageSize.height,
      rect.right * size.width / imageSize.width,
      rect.bottom * size.height / imageSize.height,
    );
  }

  @override
  bool shouldRepaint(FacePainter oldDelegate) => true;
}

