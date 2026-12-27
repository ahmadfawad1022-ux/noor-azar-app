import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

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
    return product == null
        ? Shimmer.fromColors(
            baseColor: Colors.grey.shade100,
            highlightColor: Colors.white,
            child: buildBody(context),
          )
        : buildBody(context);
  }

  Widget buildBody(BuildContext context) {
    final currentProduct = product;

    return GestureDetector(
      onTap: () {
        if (currentProduct != null) {
          Navigator.of(context).pushNamed(
            AppRouter.productDetails,
            arguments: currentProduct,
          );
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).shadowColor.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 8,
                    offset: const Offset(0, 1),
                  ),
                ],
                border: Border.all(
                  color: Theme.of(context).shadowColor.withOpacity(0.15),
                ),
              ),
              child: currentProduct == null
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Container(color: Colors.grey.shade300),
                    )
                  : Hero(
                      tag: currentProduct.id,
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: currentProduct.images.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: currentProduct.images.first,
                                fit: BoxFit.contain,
                                placeholder: (context, url) =>
                                    const Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                                errorWidget: (context, url, error) =>
                                    const Center(
                                  child: Icon(
                                    Icons.image_not_supported_outlined,
                                    color: Colors.grey,
                                  ),
                                ),
                              )
                            : const Center(
                                child: Icon(
                                  Icons.image_not_supported_outlined,
                                  size: 40,
                                  color: Colors.grey,
                                ),
                              ),
                      ),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
            child: SizedBox(
              height: 36,
              child: currentProduct == null
                  ? Container(
                      width: 120,
                      decoration: BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    )
                  : Text(
                      currentProduct.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
            child: SizedBox(
              height: 22,
              child: currentProduct == null
                  ? Container(
                      width: 100,
                      decoration: BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    )
                  : Text(
                      currentProduct.hasPurchasablePrice
                          ? '${currentProduct.currency.isNotEmpty ? currentProduct.currency : (currentProduct.priceTags.first.name.isNotEmpty ? currentProduct.priceTags.first.name : 'Price') } ${currentProduct.priceTags.first.price}'
                          : 'Price on Request',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
