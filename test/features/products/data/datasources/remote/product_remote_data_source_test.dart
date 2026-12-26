import 'package:eshop/core/constant/strings.dart';
import 'package:eshop/core/error/exceptions.dart';
import 'package:eshop/features/products/data/data_sources/remote/product_remote_data_source.dart';
import 'package:eshop/features/products/data/models/product/product_response_model.dart';
import 'package:eshop/features/products/domain/usecases/get_product_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';

import '../../../../../fixtures/fixture_reader.dart';

class MockHttpClient extends Mock implements http.Client {}

void main() {
  late ProductRemoteDataSourceImpl dataSource;
  late MockHttpClient mockHttpClient;

  setUp(() {
    mockHttpClient = MockHttpClient();
    dataSource = ProductRemoteDataSourceImpl(client: mockHttpClient);
  });

  group('getProducts', () {
    final expectedUrl = Uri.parse(odooBaseUrl).replace(
      path: '/api/v1/products',
      queryParameters: {
        'page': '1',
        'page_size': '10',
      },
    );

    test('should perform a GET request to the correct Odoo URL', () async {
      const fakeParams = FilterProductParams();
      final fakeResponse = fixture('product/product_remote_response.json');

      when(() => mockHttpClient.get(
            expectedUrl,
            headers: any(named: 'headers'),
          )).thenAnswer((_) async => http.Response(fakeResponse, 200));

      final result = await dataSource.getProducts(fakeParams);

      verify(() => mockHttpClient.get(
            expectedUrl,
            headers: any(named: 'headers'),
          )).called(1);

      expect(result, isA<ProductResponseModel>());
    });

    test('should throw a ServerException on non-200 status code', () async {
      const fakeParams = FilterProductParams();

      when(() => mockHttpClient.get(
            expectedUrl,
            headers: any(named: 'headers'),
          )).thenAnswer((_) async => http.Response('Error message', 404));

      await expectLater(
        dataSource.getProducts(fakeParams),
        throwsA(isA<ServerException>()),
      );
    });
  });
}
