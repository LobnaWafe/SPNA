import 'dart:io';

import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:tesseract_ocr/tesseract_ocr.dart';
import 'package:tesseract_ocr/ocr_engine_config.dart';

class OcrService {

  // Extract product ID from image
  Future<String?> extractProductId(File imageFile) async {

    // Read original image
    final imageBytes = await imageFile.readAsBytes();

    final decodedImage = img.decodeImage(imageBytes);

    if (decodedImage == null) {
      throw Exception('Unable to decode image');
    }

    final width = decodedImage.width;
    final height = decodedImage.height;

    // Crop product ID section
    final croppedImage = img.copyCrop(
      decodedImage,
      x: (width * 0.29).round(),
      y: (height * 0.067).round(),
      width: (width * 0.43).round(),
      height: (height * 0.035).round(),
    );

    // Upscale image
    final enlargedImage = img.copyResize(
      croppedImage,
      width: croppedImage.width * 4,
      interpolation: img.Interpolation.cubic,
    );

    // Convert to grayscale
    final grayscaleImage = img.grayscale(enlargedImage);

    // Enhance contrast
    final enhancedImage = img.contrast(
      grayscaleImage,
      contrast: 120,
    );

    // Save processed image
    final tempDir = await getTemporaryDirectory();

    final processedFile = File(
      '${tempDir.path}/product_id_${DateTime.now().microsecondsSinceEpoch}.png',
    );

    await processedFile.writeAsBytes(
      img.encodePng(enhancedImage),
    );

    // Extract text using Tesseract
    try {

      final result = await TesseractOcr.extractText(
        processedFile.path,
        config: OCRConfig(
          language: 'eng',
          engine: OCREngine.tesseract,
        ),
      );

      // Clean OCR result
      final cleanedText = result
          .toUpperCase()
          .replaceAll(RegExp(r'\s+'), '');

      // Extract ID using RegExp
      final idPattern = RegExp(
        r'[A-Z]{2,}[A-Z0-9]*-?[0-9][A-Z0-9-]*',
      );

      final match = idPattern.firstMatch(cleanedText);

      return match?.group(0);

    } catch (e) {
      throw Exception('OCR Error: $e');
    }
  }
}

// import 'dart:io';

// import 'package:image/image.dart' as img;
// import 'package:path_provider/path_provider.dart';
// import 'package:tesseract_ocr/tesseract_ocr.dart';
// import 'package:tesseract_ocr/ocr_engine_config.dart';

// class OcrService {


//   Future<File> cropDatesSection(File imageFile) async {
//   final bytes = await imageFile.readAsBytes();

//   final decodedImage = img.decodeImage(bytes);

//   if (decodedImage == null) {
//     throw Exception('Unable to decode image');
//   }

//   final width = decodedImage.width;
//   final height = decodedImage.height;

//   // Crop dates only
//   final dateImage = img.copyCrop(
//     decodedImage,
//     x: 0,
//     y: (height * 0.74).round(),
//     width: width,
//     height: (height * 0.24).round(),
//   );

//   final tempDir = await getTemporaryDirectory();

//   final file = File(
//     '${tempDir.path}/dates_only.png',
//   );

//   await file.writeAsBytes(
//     img.encodePng(dateImage),
//   );

//   return file;
// }

//   // Crop tracking section using relative coordinates
//   Future<File> cropTrackingSection(File imageFile) async {

//     final imageBytes = await imageFile.readAsBytes();

//     final decodedImage = img.decodeImage(imageBytes);

//     if (decodedImage == null) {
//       throw Exception('Unable to decode image');
//     }

//     final imageWidth = decodedImage.width;
//     final imageHeight = decodedImage.height;

//     // Relative coordinates
//     final left = (imageWidth * 0.03).round();
//     final top = (imageHeight * 0.455).round();

//     final cropWidth = (imageWidth * 0.94).round();
//     final cropHeight = (imageHeight * 0.115).round();

//     // Crop image
//     final croppedImage = img.copyCrop(
//       decodedImage,
//       x: left,
//       y: top,
//       width: cropWidth,
//       height: cropHeight,
//     );

//     // Save cropped image
//     final tempDir = await getTemporaryDirectory();

//     final croppedFile = File(
//       '${tempDir.path}/tracking_${DateTime.now().millisecondsSinceEpoch}.png',
//     );

//     await croppedFile.writeAsBytes(
//       img.encodePng(croppedImage),
//     );

//     return croppedFile;
//   }

//   // Image preprocessing
//   Future<File> preprocessImage(File imageFile) async {

//     final imageBytes = await imageFile.readAsBytes();

//     final decodedImage = img.decodeImage(imageBytes);

//     if (decodedImage == null) {
//       throw Exception('Unable to decode image');
//     }

//     // Convert to grayscale
//     final grayscaleImage = img.grayscale(decodedImage);

//     // Enhance contrast
//     final enhancedImage = img.contrast(
//       grayscaleImage,
//       contrast: 120,
//     );

//     final tempDir = await getTemporaryDirectory();

//     final processedFile = File(
//       '${tempDir.path}/processed_image.png',
//     );

//     await processedFile.writeAsBytes(
//       img.encodePng(enhancedImage),
//     );

//     return processedFile;
//   }

//   // Extract text using Tesseract
//  Future<String> extractText(
//   File imageFile, {
//   String language = 'eng+ara',
// }) async {
//   try {
//     final result = await TesseractOcr.extractText(
//       imageFile.path,
//       config: OCRConfig(
//         language: language,
//         engine: OCREngine.tesseract,
//       ),
//     );

//     return result;
//   } catch (e) {
//     throw Exception('OCR Error: $e');
//   }
// }
// }
