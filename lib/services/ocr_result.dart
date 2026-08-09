// File path: lib/services/ocr_result.dart
//
// Hasil dari OCR: text mentah + field yang berjaya dikesan (amount, tarikh,
// description). File ni takde dependency web, so selamat di-import mana-mana.

class OcrResult {
  final String rawText; // semua text yang tesseract baca
  final double? amount; // jumlah yang berjaya dikesan (RM)
  final String? dateText; // tarikh yang berjaya dikesan (jika ada)
  final String description; // cadangan description (baris pertama bermakna)

  OcrResult({
    required this.rawText,
    this.amount,
    this.dateText,
    required this.description,
  });
}
