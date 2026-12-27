import '../../../domain/entities/product/product.dart';
import 'package:eshop/features/categories/data/models/category/category_model.dart';
import 'price_tag_model.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.name,
    required super.description,
    required List<PriceTagModel> super.priceTags,
    required List<CategoryModel> super.categories,
    required super.images,
    required super.createdAt,
    required super.updatedAt,
    super.currency = '',
    super.priceOnRequest = false,
    super.origin = '',
    super.packaging = '',
    super.minimumOrder = '',
    super.quantity = '',
    super.priceUnit = '',
    super.productType = '',
    super.availability = '',
    super.sectorId = '',
    super.sectorName = '',
    super.sectorCode = '',
    super.categoryId = '',
    super.categoryName = '',
    super.manufacturingCountryId = '',
    super.manufacturingCountry = '',
    super.forRetail = false,
    super.forWholesale = false,
    super.forExport = false,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? json['_id'] ?? '').toString();

    final rawPrice = json['price'];
    final price = _number(rawPrice);
    final isPriceOnRequest = _bool(json['price_on_request']);

    final rawTags = json['priceTags'];
    final List<PriceTagModel> tags;

    if (isPriceOnRequest) {
      tags = [];
    } else if (rawTags is List && rawTags.isNotEmpty) {
      tags = rawTags
          .whereType<Map>()
          .map((item) => PriceTagModel.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList();
    } else if (price > 0) {
      tags = [
        PriceTagModel(
          id: id,
          name: (json['currency'] ?? '').toString(),
          price: price,
        ),
      ];
    } else {
      tags = [];
    }

    final hasPositiveTag = tags.any((tag) => tag.price > 0);
    final inferredPriceOnRequest = price <= 0 && !hasPositiveTag;

    final priceOnRequest =
        _bool(json['price_on_request']) || inferredPriceOnRequest;

    final rawCategory = json['category'];
    final rawCategories = json['categories'];
    final List<CategoryModel> categories;

    if (rawCategories is List) {
      categories = rawCategories
          .whereType<Map>()
          .map((item) => CategoryModel.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList();
    } else if (rawCategory is Map) {
      categories = [
        CategoryModel(
          id: (rawCategory['id'] ?? rawCategory['_id'] ?? '').toString(),
          name: (rawCategory['name'] ?? '').toString(),
          image: '',
        ),
      ];
    } else {
      categories = [];
    }

    final sector = _map(json['sector']);
    final category = _map(rawCategory);
    final country = _map(json['manufacturing_country']);

    final image = (json['image_url'] ?? '').toString();
    final rawImages = json['images'];

    final images = rawImages is List
        ? rawImages
            .map((item) => item.toString())
            .where((item) => item.isNotEmpty)
            .toList()
        : image.isNotEmpty
            ? [image]
            : <String>[];

    return ProductModel(
      id: id,
      name: (json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      priceTags: tags,
      categories: categories,
      images: images,
      createdAt: _date(json['created_at'] ?? json['createdAt']),
      updatedAt: _date(json['updated_at'] ?? json['updatedAt']),

      currency: (json['currency'] ?? '').toString(),
      priceOnRequest: priceOnRequest,
      origin: (json['origin'] ?? '').toString(),
      packaging: (json['packaging'] ?? '').toString(),
      minimumOrder: (json['minimum_order'] ?? '').toString(),
      quantity: (json['quantity'] ?? '').toString(),
      priceUnit: (json['price_unit'] ?? '').toString(),
      productType: (json['product_type'] ?? '').toString(),
      availability: (json['availability'] ?? '').toString(),

      sectorId: (sector['id'] ?? '').toString(),
      sectorName: (sector['name'] ?? '').toString(),
      sectorCode: (sector['code'] ?? '').toString(),

      categoryId: (category['id'] ?? '').toString(),
      categoryName: (category['name'] ??
              (categories.isNotEmpty ? categories.first.name : ''))
          .toString(),

      manufacturingCountryId: (country['id'] ?? '').toString(),
      manufacturingCountry: (country['name'] ?? '').toString(),

      forRetail: _bool(json['for_retail']),
      forWholesale: _bool(json['for_wholesale']),
      forExport: _bool(json['for_export']),
    );
  }

  static Map<String, dynamic> _map(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return <String, dynamic>{};
  }

  static num _number(dynamic value) {
    if (value is num) return value;
    return num.tryParse(value?.toString() ?? '') ?? 0;
  }

  static bool _bool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    return value?.toString().toLowerCase() == 'true';
  }

  static DateTime _date(dynamic value) =>
      DateTime.tryParse(value?.toString() ?? '') ??
      DateTime.fromMillisecondsSinceEpoch(0);

  Map<String, dynamic> toJson() => {
        '_id': id,
        'name': name,
        'description': description,
        'priceTags':
            priceTags.map((x) => (x as PriceTagModel).toJson()).toList(),
        'categories':
            categories.map((x) => (x as CategoryModel).toJson()).toList(),
        'images': images,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),

        // Store optional B2B fields only when populated. This preserves
        // compatibility with existing template fixtures and cached products.
        if (currency.isNotEmpty) 'currency': currency,
        if (priceOnRequest) 'price_on_request': true,
        if (origin.isNotEmpty) 'origin': origin,
        if (packaging.isNotEmpty) 'packaging': packaging,
        if (minimumOrder.isNotEmpty) 'minimum_order': minimumOrder,
        if (quantity.isNotEmpty) 'quantity': quantity,
        if (priceUnit.isNotEmpty) 'price_unit': priceUnit,
        if (productType.isNotEmpty) 'product_type': productType,
        if (availability.isNotEmpty) 'availability': availability,
        if (sectorId.isNotEmpty || sectorName.isNotEmpty)
          'sector': {
            'id': sectorId,
            'name': sectorName,
            'code': sectorCode,
          },
        if (categoryId.isNotEmpty || categoryName.isNotEmpty)
          'category': {
            'id': categoryId,
            'name': categoryName,
          },
        if (manufacturingCountryId.isNotEmpty ||
            manufacturingCountry.isNotEmpty)
          'manufacturing_country': {
            'id': manufacturingCountryId,
            'name': manufacturingCountry,
          },
        if (forRetail) 'for_retail': true,
        if (forWholesale) 'for_wholesale': true,
        if (forExport) 'for_export': true,
      };

  factory ProductModel.fromEntity(Product entity) => ProductModel(
        id: entity.id,
        name: entity.name,
        description: entity.description,
        priceTags: entity.priceTags.map(PriceTagModel.fromEntity).toList(),
        categories: entity.categories.map(CategoryModel.fromEntity).toList(),
        images: entity.images,
        createdAt: entity.createdAt,
        updatedAt: entity.updatedAt,
        currency: entity.currency,
        priceOnRequest: entity.priceOnRequest,
        origin: entity.origin,
        packaging: entity.packaging,
        minimumOrder: entity.minimumOrder,
        quantity: entity.quantity,
        priceUnit: entity.priceUnit,
        productType: entity.productType,
        availability: entity.availability,
        sectorId: entity.sectorId,
        sectorName: entity.sectorName,
        sectorCode: entity.sectorCode,
        categoryId: entity.categoryId,
        categoryName: entity.categoryName,
        manufacturingCountryId: entity.manufacturingCountryId,
        manufacturingCountry: entity.manufacturingCountry,
        forRetail: entity.forRetail,
        forWholesale: entity.forWholesale,
        forExport: entity.forExport,
      );
}
