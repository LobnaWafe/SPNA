import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'package:scan_products_noon_app/services/ocr_services.dart';

import 'products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  final OcrService ocrService;

  ProductsCubit(this.ocrService)
      : super(const ProductsInitial());

  Future<void> processImages(List<XFile> images) async {
    final productIds = <String>[];
    final failedImages = <String>[];

    try {
      // Loading State
      emit(
        ProductsLoading(
          processedCount: 0,
          totalCount: images.length,
          productIds: [],
          failedImages: [],
        ),
      );

      for (int i = 0; i < images.length; i++) {
        try {
          final imageFile = File(images[i].path);

          final productId = await ocrService.extractProductId(
            imageFile,
          );

          if (productId != null) {
            productIds.add(productId);
          } else {
            failedImages.add(images[i].name);
          }
        } catch (e) {
          failedImages.add(images[i].name);
        }

        // Update Loading State
        emit(
          ProductsLoading(
            processedCount: i + 1,
            totalCount: images.length,
            productIds: List.unmodifiable(productIds),
            failedImages: List.unmodifiable(failedImages),
          ),
        );
      }

      // Success State
      emit(
        ProductsSuccess(
          productIds: List.unmodifiable(productIds),
          failedImages: List.unmodifiable(failedImages),
        ),
      );
    } catch (e) {
      // Failure State
      emit(
        ProductsFailure(
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void reset() {
    emit(const ProductsInitial());
  }
}