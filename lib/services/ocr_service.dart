// File path: lib/services/ocr_service.dart
//
// OcrService = baca text dari gambar resit guna tesseract.js (web-only).
// File ni cuma "dispatch" — platform web guna implementasi web,
// platform lain guna stub (throw unsupported).
//
// Conditional import: bila app jalan sebagai web (dart.library.html = true),
// guna ocr_service_web.dart. Kalau tak, guna ocr_service_stub.dart.
// Ini elakkan error analyze sebab dart:js/dart:js_util tak wujud kat desktop.

export 'ocr_service_stub.dart'
    if (dart.library.html) 'ocr_service_web.dart';
