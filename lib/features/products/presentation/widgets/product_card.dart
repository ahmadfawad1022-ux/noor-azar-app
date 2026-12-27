import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:eshop/core/constant/colors.dart';
import 'package:eshop/core/router/app_router.dart';
import 'package:eshop/features/products/domain/entities/product/product.dart';

class ProductCard extends StatelessWidget {
  final Product? product;
  final Function? onFavoriteToggle;
  final Function? onClick;

  const ProductCard({
    super.key,
    this.product,
    this.onFavoriteToggle,
    this.onClick,
  });

  @override
  Widget build(BuildContext context) {
    final current = product;

    return GestureDetector(
      onTap: current == null
          ? null
          : () => Navigator.of(context).pushNamed(
                AppRouter.productDetails,
                arguments: current,
              ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFECE5DF)),
          boxShadow: [
            BoxShadow(
              color: kLightPrimaryColor.withOpacity(.055),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: current == null
            ? _placeholder()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 6,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(
                          color: const Color(0xFFFAF8F5),
                          padding: const EdgeInsets.all(12),
                          child: current.images.isNotEmpty
                              ? Hero(
                                  tag: current.id,
                                  child: CachedNetworkImage(
                                    imageUrl: current.images.first,
                                    fit: BoxFit.contain,
                                    placeholder: (_, __) => const Center(
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: kLightPrimaryColor,
                                      ),
                                    ),
                                    errorWidget: (_, __, ___) => const Icon(
                                      Icons.image_not_supported_outlined,
                                      size: 38,
                                      color: Colors.grey,
                                    ),
                                  ),
                                )
                              : const Icon(
                                  Icons.image_not_supported_outlined,
                                  size: 38,
                                  color: Colors.grey,
                                ),
                        ),
                        Positioned(
                          top: 9,
                          left: 9,
                          child: _badge(
                            current.hasPurchasablePrice &&
                                    current.forRetail
                                ? 'RETAIL'
                                : 'B2B',
                            current.hasPurchasablePrice && current.forRetail
                                ? const Color(0xFF386B50)
                                : kLightPrimaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(11, 9, 11, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            current.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: kLightTextColor,
                              fontSize: 13,
                              height: 1.25,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          if (current.sectorName.isNotEmpty ||
                              current.categoryName.isNotEmpty)
                            Text(
                              current.categoryName.isNotEmpty
                                  ? current.categoryName
                                  : current.sectorName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          const SizedBox(height: 5),
                          Text(
                            _priceLabel(current),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: current.hasPurchasablePrice
                                  ? kLightPrimaryColor
                                  : const Color(0xFF9A6B28),
                            ),
                          ),
                          const SizedBox(height: 7),
                          Wrap(
                            spacing: 4,
                            runSpacing: 3,
                            children: [
                              if (current.forWholesale)
                                _miniTag('Wholesale'),
                              if (current.forExport)
                                _miniTag('Export'),
                              if (current.forRetail)
                                _miniTag('Retail'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  String _priceLabel(Product value) {
    if (!value.hasPurchasablePrice) return 'Price on Request';

    final tag = value.priceTags.firstWhere((item) => item.price > 0);
    final currency = value.currency.isNotEmpty
        ? value.currency
        : (tag.name.isNotEmpty ? tag.name : '');

    return '$currency ${tag.price}'.trim();
  }

  Widget _badge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: .5,
        ),
      ),
    );
  }

  Widget _miniTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFF5EEE8),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: kLightPrimaryColor,
          fontSize: 8,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 12,
            width: 110,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 11,
            width: 75,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        ],
      ),
    );
  }
}
