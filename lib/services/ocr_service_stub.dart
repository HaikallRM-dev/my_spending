// File path: lib/services/ocr_service_stub.dart
//
// Implementasi "no-op" untuk platform BUKAN web (desktop/Android/iOS).
// OCR guna tesseract.js yang web-only, so kat platform lain kita throw
// exception jelas. File ni TAK import dart:js, so selamat di-analyze.

import 'ocr_result.dart';

class OcrService {
  Future<OcrResult> recognize(
    String imagePath, {
    required void Function(double progress) onProgress,
  }) async {
    throw UnsupportedError(
        'OCR (camera scan) hanya disokong pada platform web.');
  }
}
