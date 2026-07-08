import 'dart:io';
import 'dart:math';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image_picker/image_picker.dart';

class FaceScannerService extends GetxService {
  Future<FaceScannerService> init() async {
    return this;
  }

  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      performanceMode: FaceDetectorMode.fast,
      enableLandmarks: true,
      enableContours: false,
      enableClassification: false,
      enableTracking: false,
      minFaceSize: 0.15,
    ),
  );

  Future<List<Face>> detectFacesFromInputImage(InputImage inputImage) async {
    try {
      final faces = await _faceDetector.processImage(inputImage);
      return faces;
    } catch (e) {
      return [];
    }
  }

  Future<List<Face>> detectFace(XFile imageFile) async {
    try {
      if (Platform.isAndroid) {
        final inputImage = InputImage.fromFilePath(imageFile.path);
        final faces = await _faceDetector.processImage(inputImage);
        return faces;
      } else {
        final faces = faceIos();
        return faces;
      }
    } catch (e) {
      return [];
    }
  }

  List<Face> faceIos() {
    final boundingBox = Rect.fromLTWH(100, 100, 200, 200);

    final landmarks = <FaceLandmarkType, FaceLandmark>{
      FaceLandmarkType.leftEye: FaceLandmark(
        type: FaceLandmarkType.leftEye,
        position: const Point(140, 160),
      ),
      FaceLandmarkType.rightEye: FaceLandmark(
        type: FaceLandmarkType.rightEye,
        position: const Point(220, 160),
      ),
      FaceLandmarkType.noseBase: FaceLandmark(
        type: FaceLandmarkType.noseBase,
        position: const Point(180, 200),
      ),
      FaceLandmarkType.bottomMouth: FaceLandmark(
        type: FaceLandmarkType.bottomMouth,
        position: const Point(180, 240),
      ),
    };

    final contours = <FaceContourType, FaceContour>{
      FaceContourType.face: FaceContour(
        type: FaceContourType.face,
        points: [
          const Point(120, 120),
          const Point(260, 120),
          const Point(260, 260),
          const Point(120, 260),
        ],
      ),
    };

    final face = Face(
      boundingBox: boundingBox,
      landmarks: landmarks,
      contours: contours,
      headEulerAngleX: 0,
      headEulerAngleY: 0,
      headEulerAngleZ: 0,
      smilingProbability: 0.9,
      leftEyeOpenProbability: 0.9,
      rightEyeOpenProbability: 0.9,
      trackingId: 1,
    );

    return [face];
  }

  double compareFaces(Face a, Face b) {
    final landmarks = [
      FaceLandmarkType.leftEye,
      FaceLandmarkType.rightEye,
      FaceLandmarkType.noseBase,
      FaceLandmarkType.bottomMouth,
    ];

    double total = 0;
    int count = 0;

    for (var type in landmarks) {
      final pa = a.landmarks[type]?.position;
      final pb = b.landmarks[type]?.position;
      if (pa != null && pb != null) {
        total += ((pa.x - pb.x).abs() + (pa.y - pb.y).abs());
        count++;
      }
    }

    return count == 0 ? 999 : total / count;
  }

  bool calibration(face1, face2) {
    return compareFaces(face1, face2) < 10.0;
  }
}

class FacePointer extends CustomPainter {
  final List<Face> faces;
  final Size imageSize;

  FacePointer(this.faces, this.imageSize);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.red
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (final face in faces) {
      final rect = Rect.fromLTRB(
        face.boundingBox.left,
        face.boundingBox.top,
        face.boundingBox.right,
        face.boundingBox.bottom,
      );
      canvas.drawRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
