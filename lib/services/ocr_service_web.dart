// File path: lib/services/ocr_service_web.dart
//
// Implementasi WEB untuk OcrService. Guna tesseract.js (client-side).
// File ni web-only — hanya di-import bila app jalan sebagai web
// (lihat ocr_service.dart conditional import).

import 'dart:async';
import 'dart:js' as js;
import 'dart:js_util' as jsutil;
import 'ocr_result.dart';

class OcrService {
  // Callback untuk report progress (0.0 - 1.0) semasa download language data.
  Future<OcrResult> recognize(
    String imagePath, {
    required void Function(double progress) onProgress,
  }) async {
    // Pastikan fungsi JS extractText wujud (dari web/index.html).
    if (!js.context.hasProperty('extractText')) {
      throw Exception(
          'OCR not available: web/index.html missing tesseract script.');
    }

    final completer = Completer<OcrResult>();

    // Sediakan argumen untuk tesseract.js (bahasa English, page seg mode 4).
    final args = jsutil.jsify({
      'language': 'eng',
      'args': {'psm': '4', 'preserve_interword_spaces': '1'},
    });

    // Panggil fungsi JavaScript dan tunggu promise selesai.
    jsutil.promiseToFuture<dynamic>(
      js.context.callMethod('extractText', [imagePath, args]),
    ).then((text) {
      final result = _parseText(text.toString());
      completer.complete(result);
    }).catchError((e) {
      completer.completeError(e);
    });

    onProgress(0.2);
    await completer.future;
    onProgress(1.0);
    return completer.future;
  }

  // Parse text mentah dari resit untuk cari amount + description + tarikh.
  OcrResult _parseText(String text) {
    // 1) Cari jumlah RM. Format: "RM 12.50", "RM12.50", "12.50", "TOTAL 45.00"
    double? amount;
    final rmMatch =
        RegExp(r'rm\s?(\d+[.,]\d{2})', caseSensitive: false).firstMatch(text);
    if (rmMatch != null) {
      amount = _toDouble(rmMatch.group(1)!);
    } else {
      final totalMatch = RegExp(
              r'(total|amount|jumlah|bayar|total\s*due)\D{0,15}(\d+[.,]\d{2})',
              caseSensitive: false)
          .firstMatch(text);
      if (totalMatch != null) {
        amount = _toDouble(totalMatch.group(2)!);
      } else {
        // Ambil nombor dua-decimal terbesar sebagai anggaran.
        final allNums = RegExp(r'(\d+[.,]\d{2})').allMatches(text).toList();
        double maxVal = 0;
        for (final m in allNums) {
          final v = _toDouble(m.group(1)!);
          if (v > maxVal) maxVal = v;
        }
        if (maxVal > 0) amount = maxVal;
      }
    }

    // 2) Cari tarikh (DD/MM/YYYY, DD-MM-YYYY).
    String? dateText;
    final dateMatch =
        RegExp(r'\b(\d{1,2}[/\-]\d{1,2}[/\-]\d{2,4})\b').firstMatch(text);
    if (dateMatch != null) dateText = dateMatch.group(1);

    // 3) Description = baris pertama yang ada makna (bukan angka/kosong).
    String description = '';
    for (final line in text.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.isNotEmpty &&
          !RegExp(r'^[\d\s.,/\-RM]+$').hasMatch(trimmed)) {
        description = trimmed;
        break;
      }
    }

    return OcrResult(
      rawText: text,
      amount: amount,
      dateText: dateText,
      description: description,
    );
  }

  double _toDouble(String s) => double.tryParse(s.replaceAll(',', '')) ?? 0.0;
}
