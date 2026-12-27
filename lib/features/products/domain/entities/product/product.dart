import 'package:equatable/equatable.dart';
import 'package:eshop/features/categories/domain/entities/category/category.dart';
import 'package:eshop/features/products/domain/entities/product/price_tag.dart';

class Product extends Equatable {
  final String id;
  final String name;
  final String description;
  final List<PriceTag> priceTags;
  final List<Category> categories;
  final List<String> images;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Noor Azar B2B marketplace fields.
  final String currency;
  final bool priceOnRequest;
  final String origin;
  final String packaging;
  final String minimumOrder;
  final String quantity;
  final String priceUnit;
  final String productType;
  final String availability;

  final String sectorId;
  final String sectorName;
  final String sectorCode;

  final String categoryId;
  final String categoryName;

  final String manufacturingCountryId;
  final String manufacturingCountry;

  final bool forRetail;
  final bool forWholesale;
  final bool forExport;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.priceTags,
    required this.categories,
    required this.images,
    required this.createdAt,
    required this.updatedAt,
    this.currency = '',
    this.priceOnRequest = false,
    this.origin = '',
    this.packaging = '',
    this.minimumOrder = '',
    this.quantity = '',
    this.priceUnit = '',
    this.productType = '',
    this.availability = '',
    this.sectorId = '',
    this.sectorName = '',
    this.sectorCode = '',
    this.categoryId = '',
    this.categoryName = '',
    this.manufacturingCountryId = '',
    this.manufacturingCountry = '',
    this.forRetail = false,
    this.forWholesale = false,
    this.forExport = false,
  });

  /// A product can enter the existing retail cart only when it has
  /// a real positive price and is not marked as price-on-request.
  bool get hasPurchasablePrice =>
      !priceOnRequest && priceTags.any((tag) => tag.price > 0);

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        priceTags,
        categories,
        images,
        createdAt,
        updatedAt,
        currency,
        priceOnRequest,
        origin,
        packaging,
        minimumOrder,
        quantity,
        priceUnit,
        productType,
        availability,
        sectorId,
        sectorName,
        sectorCode,
        categoryId,
        categoryName,
        manufacturingCountryId,
        manufacturingCountry,
        forRetail,
        forWholesale,
        forExport,
      ];
}
