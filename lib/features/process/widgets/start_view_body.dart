import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:scan_products_noon_app/features/process/views/view_model/cubit/products_cubit.dart';
import 'package:scan_products_noon_app/features/process/views/view_model/cubit/products_state.dart';

import 'package:scan_products_noon_app/services/ocr_services.dart';


class StartViewBody extends StatelessWidget {
  const StartViewBody({super.key});

  // Future<void> pickImages(BuildContext context) async {
  //   final ImagePicker picker = ImagePicker();

  //   final images = await picker.pickMultiImage();

  //   if (images.isEmpty) return;

  //   if (!context.mounted) return;

  //   context.read<ProductsCubit>().processImages(images);
  // }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductsCubit(OcrService()),
      child: const ProductsView(),
    );
  }
}

class ProductsView extends StatelessWidget {
  const ProductsView({super.key});
Future<void> pickImages(BuildContext context) async {
  final ImagePicker picker = ImagePicker();

  final images = await picker.pickMultiImage();

  if (images.isEmpty) return;

  if (!context.mounted) return;

  context.read<ProductsCubit>().processImages(images);
}
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),

      child: Column(
        children: [
          ElevatedButton(
            onPressed: () => pickImages(context),
            child: const Text('Select Images'),
          ),

          const SizedBox(height: 20),

          Expanded(
            child: BlocBuilder<ProductsCubit, ProductsState>(
              builder: (context, state) {

                // Initial State
                if (state is ProductsInitial) {
                  return const Center(
                    child: Text('Select product images'),
                  );
                }

                // Loading State
                if (state is ProductsLoading) {
                  return Column(
                    children: [
                      LinearProgressIndicator(
                        value: state.totalCount == 0
                            ? 0
                            : state.processedCount /
                                state.totalCount,
                      ),

                      const SizedBox(height: 10),

                      Text(
                        '${state.processedCount} / ${state.totalCount}',
                      ),

                      const SizedBox(height: 20),

                      Expanded(
                        child: ListView.builder(
                          itemCount: state.productIds.length,
                          itemBuilder: (context, index) {
                            return ListTile(
                              leading: Text('${index + 1}'),
                              title: Text(state.productIds[index]),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                }

                // Success State
                if (state is ProductsSuccess) {
                  return Column(
                    children: [
                      Text(
                        'Extracted IDs: ${state.productIds.length}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      Text(
                        'Failed images: ${state.failedImages.length}',
                      ),

                      const SizedBox(height: 15),

                      Expanded(
                        child: ListView.builder(
                          itemCount: state.productIds.length,
                          itemBuilder: (context, index) {
                            return ListTile(
                              leading: Text('${index + 1}'),
                              title: Text(state.productIds[index]),
                            );
                          },
                        ),
                      ),

                      TextButton(
                        onPressed: () {
                          context.read<ProductsCubit>().reset();
                        },
                        child: const Text('Clear Results'),
                      ),
                    ],
                  );
                }

                // Failure State
                if (state is ProductsFailure) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          state.errorMessage,
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 15),

                        ElevatedButton(
                          onPressed: () {
                            context.read<ProductsCubit>().reset();
                          },
                          child: const Text('Try Again'),
                        ),
                      ],
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}

// import 'dart:io';
// import 'package:image/image.dart' as img;
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:path_provider/path_provider.dart';

// import 'package:scan_products_noon_app/services/ocr_services.dart';

// class StartViewBody extends StatefulWidget {
//   const StartViewBody({super.key});

//   @override
//   State<StartViewBody> createState() => _StartViewBodyState();
// }

// class _StartViewBodyState extends State<StartViewBody> {

//   File? croppedImage;

//   bool isLoading = false;
//   String? extractedText;
// Future<void> testOcr() async {
//   try {
//     setState(() {
//       isLoading = true;
//       extractedText = null;
//     });

//     // Load original image
//     final byteData = await rootBundle.load(
//       'assets/images/photo_5841690877808546770_y.jpg',
//     );

//     final tempDir = await getTemporaryDirectory();

//     final originalImage = File(
//       '${tempDir.path}/original_image.jpg',
//     );

//     await originalImage.writeAsBytes(
//       byteData.buffer.asUint8List(
//         byteData.offsetInBytes,
//         byteData.lengthInBytes,
//       ),
//     );

//     final ocrService = OcrService();

//     // Step 1: Crop tracking section
//     final croppedFile = await ocrService.cropTrackingSection(
//       originalImage,
//     );

//     debugPrint('STEP 1: CROPPING DONE');

//     // Step 2: Crop dates only
//     final datesFile = await ocrService.cropDatesSection(
//       croppedFile,
//     );

//     debugPrint('STEP 2: DATES CROPPED');

//     // Step 3: Upscale image
//     final bytes = await datesFile.readAsBytes();

//     final decoded = img.decodeImage(bytes);

//     if (decoded == null) {
//       throw Exception('Unable to decode dates image');
//     }

//     final enlarged = img.copyResize(
//       decoded,
//       width: decoded.width * 4,
//       interpolation: img.Interpolation.cubic,
//     );

//     final enlargedFile = File(
//       '${tempDir.path}/enlarged_dates.png',
//     );

//     await enlargedFile.writeAsBytes(
//       img.encodePng(enlarged),
//     );

//     debugPrint('STEP 3: UPSCALING DONE');

//     // Step 4: Preprocessing
//     final processedFile = await ocrService.preprocessImage(
//       enlargedFile,
//     );

//     debugPrint('STEP 4: PREPROCESSING DONE');

//     // Step 5: Extract text
//     final text = await ocrService.extractText(
//       language: 'ara',
//       processedFile,
//     );

//     debugPrint('STEP 5: OCR DONE');

//     debugPrint('OCR RESULT:');
//     debugPrint(text);

//     if (!mounted) return;

//     setState(() {
//       croppedImage = processedFile;
//       extractedText = text;
//     });

//   } catch (e) {
//     debugPrint('ERROR: $e');
//   } finally {
//     if (mounted) {
//       setState(() {
//         isLoading = false;
//       });
//     }
//   }
// }
    
  

//   @override
//   Widget build(BuildContext context) {

//     return Center(
//       child: SingleChildScrollView(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [

//             ElevatedButton(
//               onPressed: isLoading ? null : testOcr,
//               child: isLoading
//                   ? const CircularProgressIndicator()
//                   : const Text('Crop Image'),
//             ),

//             const SizedBox(height: 20),

//             if (croppedImage != null)
//               Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Image.file(
//                   croppedImage!,
//                   fit: BoxFit.contain,
//                 ),
//               ),

//           ],
//         ),
//       ),
//     );
//   }
// }
