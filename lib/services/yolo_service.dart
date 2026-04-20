import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class YoloService {
  Interpreter? _interpreter;
  List<String> _labels = [];

  static const int inputSize = 640;

  Future<void> loadModel() async {
    _interpreter ??= await Interpreter.fromAsset('assets/models/best_float16.tflite');

    final raw = await rootBundle.loadString('assets/models/labels.txt');
    _labels = raw
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (_labels.isEmpty) {
      throw Exception('labels.txt is empty');
    }
  }

  Future<Map<String, dynamic>> detect(String imagePath) async {
    if (_interpreter == null) {
      await loadModel();
    }

    final interpreter = _interpreter!;
    final inputTensor = interpreter.getInputTensor(0);
    final outputTensor = interpreter.getOutputTensor(0);

    final inputShape = inputTensor.shape;
    final outputShape = outputTensor.shape;

    if (inputShape.toString() != '[1, 640, 640, 3]') {
      throw Exception('Unexpected input shape: $inputShape');
    }

    if (outputShape.length != 3 || outputShape[1] != 8) {
      throw Exception('Unexpected output shape: $outputShape');
    }

    final bytes = await File(imagePath).readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw Exception('Could not decode image');
    }

    final resized = img.copyResize(
      decoded,
      width: inputSize,
      height: inputSize,
    );

    final input = [
      List.generate(inputSize, (y) {
        return List.generate(inputSize, (x) {
          final pixel = resized.getPixel(x, y);
          return [
            pixel.r / 255.0,
            pixel.g / 255.0,
            pixel.b / 255.0,
          ];
        });
      }),
    ];

    final output = List.generate(
      outputShape[0],
      (_) => List.generate(
        outputShape[1],
        (_) => List.filled(outputShape[2], 0.0),
      ),
    );

    interpreter.run(input, output);

    final numPredictions = outputShape[2];
    final classStart = 4; // x, y, w, h then classes
    final numClasses = _labels.length;

    if (outputShape[1] != classStart + numClasses) {
      throw Exception(
        'Output channels (${outputShape[1]}) do not match expected '
        'bbox(4) + labels($numClasses) = ${classStart + numClasses}.',
      );
    }

    double bestConfidence = 0.0;
    int bestClassIndex = -1;
    int bestPredictionIndex = -1;

    for (int i = 0; i < numPredictions; i++) {
      double maxClassScore = 0.0;
      int classIndex = -1;

      for (int c = 0; c < numClasses; c++) {
        final classScore = (output[0][classStart + c][i] as num).toDouble();

        if (classScore > maxClassScore) {
          maxClassScore = classScore;
          classIndex = c;
        }
      }

      if (maxClassScore > bestConfidence) {
        bestConfidence = maxClassScore;
        bestClassIndex = classIndex;
        bestPredictionIndex = i;
      }
    }

    if (bestClassIndex < 0 || bestPredictionIndex < 0) {
      return {
        'label': 'unknown',
        'confidence': 0.0,
        'box': null,
      };
    }

    final x = (output[0][0][bestPredictionIndex] as num).toDouble();
    final y = (output[0][1][bestPredictionIndex] as num).toDouble();
    final w = (output[0][2][bestPredictionIndex] as num).toDouble();
    final h = (output[0][3][bestPredictionIndex] as num).toDouble();

    return {
      'label': _labels[bestClassIndex],
      'confidence': bestConfidence,
      'box': {
        'x': x,
        'y': y,
        'w': w,
        'h': h,
      },
      'debug': {
        'inputShape': inputShape.toString(),
        'outputShape': outputShape.toString(),
        'bestPredictionIndex': bestPredictionIndex,
      },
    };
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }
}