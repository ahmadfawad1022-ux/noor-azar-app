import 'package:http/http.dart' as http;

import 'package:eshop/core/error/exceptions.dart';
import 'package:eshop/core/constant/strings.dart';
import '../../../domain/usecases/get_product_usecase.dart';
import '../../models/product/product_response_model.dart';

abstract class ProductRemoteDataSource {
  Future<ProductResponseModel> getProducts(FilterProductParams params);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final http.Client client;

  ProductRemoteDataSourceImpl({required this.client});

  @override
  Future<ProductResponseModel> getProducts(FilterProductParams params) async {
    final size = (params.pageSize ?? 10) > 0 ? params.pageSize! : 10;
    final offset = params.limit ?? 0;
    final page = (offset ~/ size) + 1;

    final query = <String, String>{
      'page': page.toString(),
      'page_size': size.toString(),
    };

    final keyword = params.keyword?.trim() ?? '';
    if (keyword.isNotEmpty) query['keyword'] = keyword;

    if (params.categories.isNotEmpty) {
      query['category_id'] = params.categories.first.id;
    }

    final uri = Uri.parse(odooBaseUrl).replace(
      path: '/api/v1/products',
      queryParameters: query,
    );

    final response = await client.get(uri, headers: const {
      'Accept': 'application/json',
    });

    if (response.statusCode == 200) {
      return productResponseModelFromJson(response.body);
    }

    throw ServerException();
  }
}
