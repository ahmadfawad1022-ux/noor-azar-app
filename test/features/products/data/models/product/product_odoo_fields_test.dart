import 'package:flutter_test/flutter_test.dart';
import 'package:eshop/features/products/data/models/product/product_model.dart';

void main() {
  group('Noor Azar Odoo product fields', () {
    test('parses B2B fields from Odoo product response', () {
      final product = ProductModel.fromJson({
        'id': 8,
        'name': 'Green Raisin',
        'description': 'Afghan green raisins',
        'price': 0,
        'currency': 'USD',
        'price_on_request': true,
        'image_url': 'https://example.com/product.jpg',
        'origin': 'Kandahar',
        'packaging': '250g / 500g / 1kg',
        'minimum_order': 'As specified',
        'quantity': 'Available on request',
        'price_unit': 'kg',
        'product_type': 'consu',
        'availability': 'In Stock',
        'for_retail': false,
        'for_wholesale': true,
        'for_export': true,
        'sector': {
          'id': 2,
          'name': 'Agriculture',
          'code': 'AGR',
        },
        'category': {
          'id': 12,
          'name': 'Dried Fruits',
          'complete_name': 'Food / Dried Fruits',
        },
        'manufacturing_country': {
          'id': 3,
          'name': 'Afghanistan',
        },
      });

      expect(product.id, '8');
      expect(product.currency, 'USD');
      expect(product.priceOnRequest, isTrue);
      expect(product.priceTags, isEmpty);
      expect(product.hasPurchasablePrice, isFalse);

      expect(product.origin, 'Kandahar');
      expect(product.packaging, '250g / 500g / 1kg');
      expect(product.minimumOrder, 'As specified');
      expect(product.quantity, 'Available on request');
      expect(product.priceUnit, 'kg');
      expect(product.availability, 'In Stock');

      expect(product.sectorName, 'Agriculture');
      expect(product.sectorCode, 'AGR');
      expect(product.categoryName, 'Dried Fruits');
      expect(product.manufacturingCountry, 'Afghanistan');

      expect(product.forRetail, isFalse);
      expect(product.forWholesale, isTrue);
      expect(product.forExport, isTrue);
    });

    test('infers price on request when API says false but price is missing', () {
      final product = ProductModel.fromJson({
        'id': 21,
        'name': 'Product without a price',
        'description': '',
        'price': 0,
        'price_on_request': false,
      });

      expect(product.priceOnRequest, isTrue);
      expect(product.priceTags, isEmpty);
      expect(product.hasPurchasablePrice, isFalse);
    });

    test('keeps positive-price products eligible for retail checkout', () {
      final product = ProductModel.fromJson({
        'id': 13,
        'name': 'Almond',
        'description': 'Afghan almonds',
        'price': 12.5,
        'currency': 'USD',
        'price_on_request': false,
        'image_url': 'https://example.com/almond.jpg',
      });

      expect(product.priceOnRequest, isFalse);
      expect(product.priceTags, hasLength(1));
      expect(product.priceTags.first.price, 12.5);
      expect(product.hasPurchasablePrice, isTrue);
    });

    test('does not create a fake zero-price tag when price is missing', () {
      final product = ProductModel.fromJson({
        'id': 20,
        'name': 'Unpriced product',
        'description': '',
      });

      expect(product.priceTags, isEmpty);
      expect(product.hasPurchasablePrice, isFalse);
      expect(product.priceOnRequest, isTrue);
    });

    test('preserves B2B fields through local JSON serialization', () {
      final original = ProductModel.fromJson({
        'id': 8,
        'name': 'Green Raisin',
        'description': 'Afghan green raisins',
        'price': 0,
        'currency': 'USD',
        'price_on_request': true,
        'origin': 'Kandahar',
        'packaging': '1kg',
        'minimum_order': '100kg',
        'for_wholesale': true,
        'manufacturing_country': {
          'id': 3,
          'name': 'Afghanistan',
        },
      });

      final restored = ProductModel.fromJson(original.toJson());

      expect(restored.priceOnRequest, isTrue);
      expect(restored.origin, 'Kandahar');
      expect(restored.packaging, '1kg');
      expect(restored.minimumOrder, '100kg');
      expect(restored.forWholesale, isTrue);
      expect(restored.manufacturingCountry, 'Afghanistan');
    });
  });
}
