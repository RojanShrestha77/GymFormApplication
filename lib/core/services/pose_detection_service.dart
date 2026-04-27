import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:flutter/foundation.dart';
import 'dart:math' show atan2, pi;

class PoseDetectionService {
  final PoseDetector _poseDetector = PoseDetector(
    options: PoseDetectorOptions(
      mode: PoseDetectionMode.stream,
      model: PoseDetectionModel.accurate,
    ),
  );

  bool _isProcessing = false;

  Future<List<double>?> detectPose(CameraImage image) async {
    if (_isProcessing) return null;
    _isProcessing = true;

    try {
      final inputImage = _convertCameraImage(image);
      if (inputImage == null) {
        _isProcessing = false;
        return null;
      }

      final poses = await _poseDetector.processImage(inputImage);
      _isProcessing = false;

      if (poses.isEmpty) return null;

      // Extract landmarks and convert to feature vector (135 features)
      return _extractFeatures(poses.first);
    } catch (e) {
      debugPrint('Pose detection error: $e');
      _isProcessing = false;
      return null;
    }
  }

  List<double> _extractFeatures(Pose pose) {
    final landmarks = pose.landmarks;
    final features = <double>[];

    // Calculate angles (3 features)
    final leftShoulder = landmarks[PoseLandmarkType.leftShoulder];
    final leftElbow = landmarks[PoseLandmarkType.leftElbow];
    final leftWrist = landmarks[PoseLandmarkType.leftWrist];
    final rightShoulder = landmarks[PoseLandmarkType.rightShoulder];
    final rightElbow = landmarks[PoseLandmarkType.rightElbow];
    final rightWrist = landmarks[PoseLandmarkType.rightWrist];

    if (leftShoulder != null &&
        leftElbow != null &&
        leftWrist != null &&
        rightShoulder != null &&
        rightElbow != null &&
        rightWrist != null) {
      final leftShoulderAngle = _calculateAngle(
        leftShoulder.x,
        leftShoulder.y,
        leftElbow.x,
        leftElbow.y,
        leftWrist.x,
        leftWrist.y,
      );
      final rightShoulderAngle = _calculateAngle(
        rightShoulder.x,
        rightShoulder.y,
        rightElbow.x,
        rightElbow.y,
        rightWrist.x,
        rightWrist.y,
      );
      final avgShoulderAngle = (leftShoulderAngle + rightShoulderAngle) / 2;
      final symmetry = (leftShoulderAngle - rightShoulderAngle).abs();

      features.addAll([avgShoulderAngle, avgShoulderAngle, symmetry]);
    } else {
      features.addAll([0.0, 0.0, 0.0]);
    }

    // Add all 33 landmarks (132 features: x, y, z, visibility)
    for (var type in PoseLandmarkType.values) {
      final landmark = landmarks[type];
      if (landmark != null) {
        features.addAll([
          landmark.x,
          landmark.y,
          landmark.z,
          landmark.likelihood,
        ]);
      } else {
        features.addAll([0.0, 0.0, 0.0, 0.0]);
      }
    }

    return features;
  }

  double _calculateAngle(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) {
    final radians = atan2(y3 - y2, x3 - x2) - atan2(y1 - y2, x1 - x2);
    var angle = radians * 180 / pi;
    if (angle < 0) angle += 360;
    return angle;
  }

  InputImage? _convertCameraImage(CameraImage image) {
    try {
      final WriteBuffer allBytes = WriteBuffer();
      for (final Plane plane in image.planes) {
        allBytes.putUint8List(plane.bytes);
      }
      final bytes = allBytes.done().buffer.asUint8List();

      final Size imageSize = Size(
        image.width.toDouble(),
        image.height.toDouble(),
      );

      final InputImageRotation imageRotation = InputImageRotation.rotation0deg;

      final InputImageFormat inputImageFormat = InputImageFormat.yuv420;

      final planeData = image.planes.map((Plane plane) {
        return InputImageMetadata(
          size: imageSize,
          rotation: imageRotation,
          format: inputImageFormat,
          bytesPerRow: plane.bytesPerRow,
        );
      }).toList();

      final inputImageMetadata = InputImageMetadata(
        size: imageSize,
        rotation: imageRotation,
        format: inputImageFormat,
        bytesPerRow: image.planes[0].bytesPerRow,
      );

      return InputImage.fromBytes(bytes: bytes, metadata: inputImageMetadata);
    } catch (e) {
      debugPrint('Error converting camera image: $e');
      return null;
    }
  }

  void dispose() {
    _poseDetector.close();
  }
}
