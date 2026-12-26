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
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? json['_id'] ?? '').toString();
    final rawPrice = json['price'];
    final price = rawPrice is num
        ? rawPrice
        : num.tryParse(rawPrice?.toString() ?? '') ?? 0;

    final rawTags = json['priceTags'];
    final tags = rawTags is List
        ? rawTags.whereType<Map>().map((item) =>
            PriceTagModel.fromJson(Map<String, dynamic>.from(item))).toList()
        : [
            PriceTagModel(
              id: id,
              name: (json['currency'] ?? '').toString(),
              price: price,
            )
          ];

    final rawCategory = json['category'];
    final rawCategories = json['categories'];
    final List<CategoryModel> categories;

    if (rawCategories is List) {
      categories = rawCategories.whereType<Map>().map((item) =>
          CategoryModel.fromJson(Map<String, dynamic>.from(item))).toList();
    } else if (rawCategory is Map) {
      categories = [
        CategoryModel(
          id: (rawCategory['id'] ?? '').toString(),
          name: (rawCategory['name'] ?? '').toString(),
          image: '',
        )
      ];
    } else {
      categories = [];
    }

    final image = (json['image_url'] ?? '').toString();
    final rawImages = json['images'];
    final images = rawImages is List
        ? rawImages.map((item) => item.toString()).toList()
        : image.isNotEmpty ? [image] : <String>[];

    return ProductModel(
      id: id,
      name: (json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      priceTags: tags,
      categories: categories,
      images: images,
      createdAt: _date(json['created_at'] ?? json['createdAt']),
      updatedAt: _date(json['updated_at'] ?? json['updatedAt']),
    );
  }

  static DateTime _date(dynamic value) =>
      DateTime.tryParse(value?.toString() ?? '') ??
      DateTime.fromMillisecondsSinceEpoch(0);

  Map<String, dynamic> toJson() => {
    '_id': id,
    'name': name,
    'description': description,
    'priceTags': priceTags.map((x) => (x as PriceTagModel).toJson()).toList(),
    'categories': categories.map((x) => (x as CategoryModel).toJson()).toList(),
    'images': images,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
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
  );
}
