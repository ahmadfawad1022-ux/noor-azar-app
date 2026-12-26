import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:eshop/core/error/failures.dart';
import '../../../domain/entities/product/pagination_meta_data.dart';
import '../../../domain/entities/product/product.dart';
import '../../../domain/usecases/get_product_usecase.dart';

part 'product_event.dart';
part 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetProductUseCase _getProductUseCase;

  ProductBloc(this._getProductUseCase)
      : super(ProductInitial(
            products: const [],
            params: const FilterProductParams(),
            metaData: PaginationMetaData(
              pageSize: 20,
              limit: 0,
              total: 0,
            ))) {
    on<GetProducts>(_onLoadProducts);
    on<GetMoreProducts>(_onLoadMoreProducts);
  }

  void _onLoadProducts(GetProducts event, Emitter<ProductState> emit) async {
    try {
      emit(ProductLoading(
        products: const [],
        metaData: state.metaData,
        params: event.params,
      ));
      final result = await _getProductUseCase(event.params);
      result.fold(
        (failure) => emit(ProductError(
          products: state.products,
          metaData: state.metaData,
          failure: failure,
          params: event.params,
        )),
        (productResponse) => emit(ProductLoaded(
          metaData: productResponse.paginationMetaData,
          products: productResponse.products,
          params: event.params,
        )),
      );
    } catch (e) {
      emit(ProductError(
        products: state.products,
        metaData: state.metaData,
        failure: ExceptionFailure(),
        params: event.params,
      ));
    }
  }

  void _onLoadMoreProducts(
      GetMoreProducts event, Emitter<ProductState> emit) async {
    final current = state;

    if (current is! ProductLoaded ||
        current.products.length >= current.metaData.total) {
      return;
    }

    try {
      emit(ProductLoading(
        products: current.products,
        metaData: current.metaData,
        params: current.params,
      ));

      final nextOffset =
          current.metaData.limit + current.metaData.pageSize;

      final nextParams = current.params.copyWith(skip: nextOffset);
      final result = await _getProductUseCase(nextParams);

      result.fold(
        (failure) => emit(ProductError(
          products: current.products,
          metaData: current.metaData,
          failure: failure,
          params: current.params,
        )),
        (response) {
          final products = [...current.products, ...response.products];
          emit(ProductLoaded(
            metaData: response.paginationMetaData,
            products: products,
            params: current.params,
          ));
        },
      );
    } catch (e) {
      emit(ProductError(
        products: current.products,
        metaData: current.metaData,
        failure: ExceptionFailure(),
        params: current.params,
      ));
    }
  }
}
