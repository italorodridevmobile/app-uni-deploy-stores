import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/update-profile/controller/update_profile.controller.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/progress_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/text_app.component.dart';
import 'package:app_colabora_unimedjp/app/services/face_scanner.service.dart';
import 'package:camera/camera.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import '../../../../utils/components/button_app.component.dart';

class FaceScannerView extends StatefulWidget {
  UpdateProfileController ctrl;

  FaceScannerView({super.key, required this.ctrl});

  @override
  State<FaceScannerView> createState() => _FaceScannerViewState();
}

class _FaceScannerViewState extends State<FaceScannerView>
    with SingleTickerProviderStateMixin {
  CameraController? _cameraController;

  final FaceScannerService faceScannerService = Get.find<FaceScannerService>();

  ValueNotifier<List<Face>> facesEvent = ValueNotifier([]);
  ValueNotifier<String> statusMessage = ValueNotifier("Posicione seu rosto");

  bool _isProcessing = false;
  bool _isCapturing = false;
  bool _hasCaptured = false;
  bool _isFront = false;

  DateTime _lastProcessTime = DateTime.now();
  Timer? _captureTimer;

  late AnimationController _scannerController;

  @override
  void initState() {
    super.initState();
    _initializeCameraFront();

    _scannerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _captureTimer?.cancel();

    if (_cameraController != null) {
      if (_cameraController!.value.isStreamingImages) {
        _cameraController!.stopImageStream();
      }
      _cameraController!.dispose();
    }

    _scannerController.dispose();

    _isProcessing = false;
    _isCapturing = false;
    _hasCaptured = false;
    facesEvent.value = [];
    statusMessage.value = "Posicione seu rosto";

    super.dispose();
  }

  Future<void> _initializeCameraFront() async {
    final cameras = await availableCameras();

    final front = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
    );

    _cameraController = CameraController(
      front,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: Platform.isIOS
          ? ImageFormatGroup.bgra8888
          : ImageFormatGroup.yuv420,
    );

    await _cameraController!.initialize();
    _startStream(front);

    if (mounted) setState(() {});
  }

  Future<void> _initializeCameraBack() async {
    final cameras = await availableCameras();

    final back = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
    );

    _cameraController = CameraController(
      back,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: Platform.isIOS
          ? ImageFormatGroup.bgra8888
          : ImageFormatGroup.yuv420,
    );

    await _cameraController!.initialize();
    _startStream(back);

    if (mounted) setState(() {});
  }

  void _startStream(CameraDescription camera) {
    _cameraController?.startImageStream((CameraImage image) async {
      if (_isProcessing || _isCapturing || _hasCaptured) return;

      final now = DateTime.now();
      if (now.difference(_lastProcessTime).inMilliseconds < 300) {
        return;
      }

      _lastProcessTime = now;
      _isProcessing = true;

      try {
        statusMessage.value = "Posicione seu rosto";
        facesEvent.value = [];
        if (_captureTimer == null || !_captureTimer!.isActive) {
          _captureTimer = Timer(const Duration(seconds: 5), () {
            _capture();
          });
        }
      } catch (_) {
      } finally {
        _isProcessing = false;
      }
    });
  }

  void _handleFaceLogic() async {
    if (facesEvent.value.isEmpty) {
      statusMessage.value = "Posicione seu rosto";
      return;
    }

    if (facesEvent.value.length > 1) {
      statusMessage.value = "Apenas uma pessoa deve aparecer";
      return;
    }

    final face = facesEvent.value.first;

    if (!_isValidFace(face)) {
      statusMessage.value = "Centralize e olhe para frente";
      return;
    }

    statusMessage.value = "Rosto validado ✓";

    _hasCaptured = true;
  }

  bool _isValidFace(Face face) {
    final yaw = face.headEulerAngleY ?? 0;
    final pitch = face.headEulerAngleX ?? 0;
    final roll = face.headEulerAngleZ ?? 0;

    return yaw.abs() < 10 &&
        pitch.abs() < 10 &&
        roll.abs() < 10 &&
        face.boundingBox.width > 180;
  }

  Future<void> _capture() async {
    if (_cameraController == null) return;

    _isCapturing = true;

    try {
      final file = await _cameraController!.takePicture();

      final faces = await faceScannerService.detectFace(file);

      if (!mounted) return;

      if (faces.isEmpty) {
        facesEvent.value = [];
        statusMessage.value = "Nenhum rosto detectado";
        _isCapturing = false;
        return;
      }
      facesEvent.value = faces;
      _handleFaceLogic();
    } catch (e) {
      statusMessage.value = "Erro ao capturar";
    } finally {
      _isCapturing = false;
    }
  }

  Future<void> _capturePhoto() async {
    if (_cameraController == null) return;

    _isCapturing = true;

    try {
      final file = await _cameraController!.takePicture();

      final faces = await faceScannerService.detectFace(file);

      if (faces.isEmpty) {
        statusMessage.value = "Nenhum rosto detectado";
        _isCapturing = false;
        return;
      }

      if (!mounted) return;

      facesEvent.value = faces;

      _handleFaceLogic();

      widget.ctrl.getPhotoFromScanner(file);

      Navigator.of(Get.context!).pop();
    } catch (e) {
      statusMessage.value = "Erro ao capturar";
    } finally {
      _isCapturing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }

    final previewSize = _cameraController!.value.previewSize!;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: previewSize.height,
                  height: previewSize.width,
                  child: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(math.pi),
                    child: CameraPreview(_cameraController!),
                  ),
                ),
              ),
            ),
            CustomPaint(size: Size.infinite, painter: FaceOverlayPainter()),
            Center(
              child: AnimatedBuilder(
                animation: _scannerController,
                builder: (_, __) {
                  return Transform.translate(
                    offset: Offset(0, (_scannerController.value * 340) - 120),
                    child: Container(
                      width: 240,
                      height: 2,
                      color: AppColor.pantone382C,
                    ),
                  );
                },
              ),
            ),
            Positioned(
              top: 16,
              right: 0,
              left: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: EdgeInsetsGeometry.only(left: 8),
                    child: IconButton(
                      iconSize: 25,
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      icon: Icon(Icons.arrow_back_ios, color: Colors.white),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: TextComponent(
                        value: 'Biometria facial',
                        fontSize: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    iconSize: 25,
                    onPressed: () async {
                      _isFront = !_isFront;
                      _isFront == false
                          ? _initializeCameraFront()
                          : _initializeCameraBack();
                    },
                    icon: Icon(
                      CupertinoIcons.camera_rotate,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 33,
              left: 20,
              right: 20,
              child: Column(
                children: [
                  ValueListenableBuilder<String>(
                    valueListenable: statusMessage,
                    builder: (context, status, child) {
                      return TextAppComponent(
                        value: status,
                        textAlign: TextAlign.center,
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  ValueListenableBuilder(
                    valueListenable: facesEvent,
                    builder: (context, faces, child) {
                      if (faces.isNotEmpty) {
                        return Row(
                          children: [
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(left: 30, right: 30),
                                child: ButtonStylizedAppComponent(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 10,
                                  ),
                                  color: AppColor.pantone348C,
                                  label: TextAppComponent(
                                    value: 'Capturar foto',
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                  onPressed: () {
                                    _capturePhoto();
                                  },
                                ),
                              ),
                            ),
                          ],
                        );
                      }
                      return ProgressAppComponent();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FaceDetectorPainter extends CustomPainter {
  final List<Face> faces;

  FaceDetectorPainter(this.faces);

  @override
  void paint(Canvas canvas, Size size) {
    final boxPaint = Paint()
      ..color = Colors.green
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final pointPaint = Paint()
      ..color = Colors.red
      ..strokeWidth = 4
      ..style = PaintingStyle.fill;

    final contourPaint = Paint()
      ..color = Colors.yellow
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (final face in faces) {
      canvas.drawRect(face.boundingBox, boxPaint);

      void drawLandmark(FaceLandmarkType type) {
        final landmark = face.landmarks[type];
        if (landmark != null) {
          canvas.drawCircle(
            Offset(
              double.parse(landmark.position.x.toString()),
              double.parse(landmark.position.y.toString()),
            ),
            4,
            pointPaint,
          );
        }
      }

      drawLandmark(FaceLandmarkType.leftEye);
      drawLandmark(FaceLandmarkType.rightEye);
      drawLandmark(FaceLandmarkType.noseBase);
      drawLandmark(FaceLandmarkType.bottomMouth);
      drawLandmark(FaceLandmarkType.leftCheek);
      drawLandmark(FaceLandmarkType.rightCheek);

      void drawContour(FaceContourType type) {
        final contour = face.contours[type];
        if (contour == null) return;

        final points = contour.points;
        if (points.isEmpty) return;

        final path = Path();

        for (int i = 0; i < points.length; i++) {
          final p = points[i];
          if (i == 0) {
            path.moveTo(
              double.parse(p.x.toString()),
              double.parse(p.y.toString()),
            );
          } else {
            path.lineTo(
              double.parse(p.x.toString()),
              double.parse(p.y.toString()),
            );
          }
        }
        canvas.drawPath(path, contourPaint);
      }

      drawContour(FaceContourType.face);
      drawContour(FaceContourType.leftEye);
      drawContour(FaceContourType.rightEye);
      drawContour(FaceContourType.leftEyebrowTop);
      drawContour(FaceContourType.rightEyebrowTop);
      drawContour(FaceContourType.upperLipTop);
      drawContour(FaceContourType.lowerLipBottom);
      drawContour(FaceContourType.noseBridge);
      drawContour(FaceContourType.noseBottom);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class FaceOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withAlpha(150);

    final fullRect = Rect.fromLTWH(0, 0, size.width, size.height);

    final ovalRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: size.width * 0.75,
      height: size.height * 0.60,
    );

    final backgroundPath = Path()..addRect(fullRect);
    final ovalPath = Path()..addOval(ovalRect);

    final finalPath = Path.combine(
      PathOperation.difference,
      backgroundPath,
      ovalPath,
    );

    canvas.drawPath(finalPath, paint);

    final borderPaint = Paint()
      ..color = AppColor.pantone382C
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawOval(ovalRect, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
