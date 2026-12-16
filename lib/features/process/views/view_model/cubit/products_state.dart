abstract class ProductsState {
  const ProductsState();
}

// Initial State
class ProductsInitial extends ProductsState {
  const ProductsInitial();
}

// Loading State
class ProductsLoading extends ProductsState {
  final int processedCount;
  final int totalCount;

  final List<String> productIds;
  final List<String> failedImages;

  const ProductsLoading({
    required this.processedCount,
    required this.totalCount,
    required this.productIds,
    required this.failedImages,
  });
}

// Success State
class ProductsSuccess extends ProductsState {
  final List<String> productIds;
  final List<String> failedImages;

  const ProductsSuccess({
    required this.productIds,
    required this.failedImages,
  });
}

// Failure State
class ProductsFailure extends ProductsState {
  final String errorMessage;

  const ProductsFailure({
    required this.errorMessage,
  });
}