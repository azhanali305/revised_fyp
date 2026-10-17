import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../models/memory_model.dart';

class FaceMatch {
  final MemoryModel memory;
  final double similarity; 
  const FaceMatch(this.memory, this.similarity);
}

class FaceRecognitionService {
  FaceRecognitionService._();

  static const int _inputSize = 112; 
  static const int _embeddingSize = 192;

  static const double matchThreshold = 0.60;

  static Interpreter? _interpreter;
  static FaceDetector? _detector;

  static bool get isReady => _interpreter != null && _detector != null;

  static Future<void> init() async {
    if (isReady) return;
    _interpreter = await Interpreter.fromAsset(
      'assets/models/mobilefacenet.tflite',
    );
    _detector = FaceDetector(
      options: FaceDetectorOptions(
        performanceMode: FaceDetectorMode.accurate,
        minFaceSize: 0.15,
      ),
    );
  }

  static void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _detector?.close();
    _detector = null;
  }

  static Future<List<double>?> generateEmbeddingFromFile(File imageFile) async {
    _assertReady();

    final inputImage = InputImage.fromFile(imageFile);
    final faces = await _detector!.processImage(inputImage);
    if (faces.isEmpty) return null;

    final bytes = await imageFile.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;

    final face = _largestFace(faces);
    final cropped = _cropToFace(decoded, face.boundingBox);
    return _embed(cropped);
  }


  static double cosineSimilarity(List<double> a, List<double> b) {
    double dot = 0, normA = 0, normB = 0;
    for (var i = 0; i < a.length && i < b.length; i++) {
      dot += a[i] * b[i];
      normA += a[i] * a[i];
      normB += b[i] * b[i];
    }
    if (normA == 0 || normB == 0) return 0;
    return dot / (math.sqrt(normA) * math.sqrt(normB));
  }

  static FaceMatch? findBestMatch(
    List<double> queryEmbedding,
    List<MemoryModel> memories,
  ) {
    FaceMatch? best;
    for (final memory in memories) {
      if (!memory.hasFaceEmbedding) continue;
      final similarity = cosineSimilarity(queryEmbedding, memory.faceEmbedding!);
      if (best == null || similarity > best.similarity) {
        best = FaceMatch(memory, similarity);
      }
    }
    if (best == null || best.similarity < matchThreshold) return null;
    return best;
  }


  static void _assertReady() {
    if (!isReady) {
      throw StateError(
        'FaceRecognitionService.init() must complete before use.',
      );
    }
  }

  static Face _largestFace(List<Face> faces) {
    final sorted = [...faces]
      ..sort((a, b) {
        final areaA = a.boundingBox.width * a.boundingBox.height;
        final areaB = b.boundingBox.width * b.boundingBox.height;
        return areaB.compareTo(areaA);
      });
    return sorted.first;
  }

  static img.Image _cropToFace(img.Image source, ui.Rect box) {
    final x = box.left.clamp(0, source.width - 1).toInt();
    final y = box.top.clamp(0, source.height - 1).toInt();
    final w = box.width.clamp(1, source.width - x).toInt();
    final h = box.height.clamp(1, source.height - y).toInt();
    final cropped = img.copyCrop(source, x: x, y: y, width: w, height: h);
    return img.copyResize(cropped, width: _inputSize, height: _inputSize);
  }

  static List<double> _embed(img.Image face) {
    final input = _toInputTensor(face);
    final output = [List.filled(_embeddingSize, 0.0)];
    _interpreter!.run(input, output);

    final raw = output[0];
    var norm = 0.0;
    for (final v in raw) {
      norm += v * v;
    }
    norm = math.sqrt(norm);
    if (norm == 0) return raw;
    return raw.map((v) => v / norm).toList();
  }

  
  static List<List<List<List<double>>>> _toInputTensor(img.Image face) {
    return [
      List.generate(_inputSize, (y) {
        return List.generate(_inputSize, (x) {
          final pixel = face.getPixel(x, y);
          return [
            (pixel.r - 127.5) / 128.0,
            (pixel.g - 127.5) / 128.0,
            (pixel.b - 127.5) / 128.0,
          ];
        });
      }),
    ];
  }


  static Future<List<double>?> generateEmbeddingFromCameraImage(
    CameraImage cameraImage,
    CameraDescription cameraDescription,
  ) async {
    _assertReady();

    final rotation = InputImageRotationValue.fromRawValue(
          cameraDescription.sensorOrientation,
        ) ??
        InputImageRotation.rotation0deg;
    final format = InputImageFormatValue.fromRawValue(cameraImage.format.raw);
    if (format == null) return null;

    final plane = cameraImage.planes.first;
    final inputImage = InputImage.fromBytes(
      bytes: plane.bytes,
      metadata: InputImageMetadata(
        size: ui.Size(cameraImage.width.toDouble(), cameraImage.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: plane.bytesPerRow,
      ),
    );

    final faces = await _detector!.processImage(inputImage);
    if (faces.isEmpty) return null;

    final rgb = _yuv420ToImage(cameraImage);
    if (rgb == null) return null;

    final face = _largestFace(faces);
    final cropped = _cropToFace(rgb, face.boundingBox);
    return _embed(cropped);
  }

  static img.Image? _yuv420ToImage(CameraImage cameraImage) {
    try {
      final width = cameraImage.width;
      final height = cameraImage.height;
      final yPlane = cameraImage.planes[0];
      final uPlane = cameraImage.planes[1];
      final vPlane = cameraImage.planes[2];
      final uvRowStride = uPlane.bytesPerRow;
      final uvPixelStride = uPlane.bytesPerPixel ?? 1;

      final out = img.Image(width: width, height: height);
      for (int y = 0; y < height; y++) {
        for (int x = 0; x < width; x++) {
          final uvIndex = uvPixelStride * (x ~/ 2) + uvRowStride * (y ~/ 2);
          final yIndex = y * yPlane.bytesPerRow + x;

          final yValue = yPlane.bytes[yIndex];
          final uValue = uPlane.bytes[uvIndex];
          final vValue = vPlane.bytes[uvIndex];

          final r = (yValue + 1.402 * (vValue - 128)).clamp(0, 255).toInt();
          final g = (yValue - 0.344136 * (uValue - 128) - 0.714136 * (vValue - 128))
              .clamp(0, 255)
              .toInt();
          final b = (yValue + 1.772 * (uValue - 128)).clamp(0, 255).toInt();

          out.setPixelRgb(x, y, r, g, b);
        }
      }
      return out;
    } catch (_) {
      return null;
    }
  }
}