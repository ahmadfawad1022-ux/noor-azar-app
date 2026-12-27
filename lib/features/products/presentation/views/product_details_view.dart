import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:eshop/core/constant/app_sizes.dart';
import 'package:eshop/core/constant/colors.dart';
import 'package:eshop/core/router/app_router.dart';
import 'package:eshop/core/widgets/input_form_button.dart';
import 'package:eshop/features/cart/domain/entities/cart/cart_item.dart';
import 'package:eshop/features/cart/presentation/bloc/cart/cart_bloc.dart';
import 'package:eshop/features/products/domain/entities/product/product.dart';
import 'package:eshop/features/products/domain/entities/product/price_tag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class ProductDetailsView extends StatefulWidget {
  final Product product;

  const ProductDetailsView({super.key, required this.product});

  @override
  State<ProductDetailsView> createState() => _ProductDetailsViewState();
}

class _ProductDetailsViewState extends State<ProductDetailsView> {
  int _currentIndex = 0;
  PriceTag? _selectedPriceTag;

  bool get _canPurchase {
    final product = widget.product;

    final hasB2BAvailability =
        product.forRetail ||
        product.forWholesale ||
        product.forExport ||
        product.origin.isNotEmpty ||
        product.packaging.isNotEmpty ||
        product.minimumOrder.isNotEmpty ||
        product.quantity.isNotEmpty ||
        product.priceUnit.isNotEmpty ||
        product.productType.isNotEmpty ||
        product.availability.isNotEmpty ||
        product.sectorId.isNotEmpty ||
        product.sectorName.isNotEmpty ||
        product.sectorCode.isNotEmpty ||
        product.categoryId.isNotEmpty ||
        product.categoryName.isNotEmpty ||
        product.manufacturingCountryId.isNotEmpty ||
        product.manufacturingCountry.isNotEmpty;

    return product.hasPurchasablePrice &&
        (!hasB2BAvailability || product.forRetail);
  }

  @override
  void initState() {
    super.initState();
    if (_canPurchase) {
      _selectedPriceTag = widget.product.priceTags.firstWhere(
        (tag) => tag.price > 0,
      );
    }
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    if (value.trim().isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 135,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _availabilityChip(String label, bool enabled) {
    return Chip(
      label: Text(label),
      avatar: Icon(
        enabled ? Icons.check_circle_outline : Icons.remove_circle_outline,
        size: 17,
      ),
      backgroundColor:
          enabled ? Colors.green.shade50 : Colors.grey.shade100,
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      backgroundColor: kLightBackgroundColor,
      appBar: AppBar(
        title: const Text('Product details'),
        foregroundColor: kLightTextColor,
        backgroundColor: kLightBackgroundColor,
        elevation: 0,
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: kPaddingMedium),
            child: product.images.isEmpty
                ? Container(
                    height: MediaQuery.sizeOf(context).width,
                    color: Colors.grey.shade100,
                    child: const Center(
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        size: 64,
                        color: Colors.grey,
                      ),
                    ),
                  )
                : Column(
                    children: [
                      CarouselSlider(
                        options: CarouselOptions(
                          height: MediaQuery.sizeOf(context).width,
                          enlargeCenterPage: true,
                          viewportFraction: 1,
                          onPageChanged: (index, reason) {
                            setState(() => _currentIndex = index);
                          },
                        ),
                        items: product.images.asMap().entries.map((entry) {
                          final index = entry.key;
                          final image = entry.value;

                          final imageWidget = CachedNetworkImage(
                            imageUrl: image,
                            width: double.infinity,
                            fit: BoxFit.contain,
                            placeholder: (context, url) => Container(
                              color: Colors.grey.shade100,
                            ),
                            errorWidget: (context, url, error) =>
                                const Icon(
                              Icons.image_not_supported_outlined,
                              color: Colors.grey,
                              size: 48,
                            ),
                          );

                          // Match the product-card Hero only once.
                          return index == 0
                              ? Hero(
                                  tag: product.id,
                                  child: imageWidget,
                                )
                              : imageWidget;
                        }).toList(),
                      ),
                      const SizedBox(height: 10),
                      AnimatedSmoothIndicator(
                        activeIndex: _currentIndex,
                        count: product.images.length,
                        effect: ScrollingDotsEffect(
                          dotColor: Colors.grey.shade300,
                          activeDotColor: kLightPrimaryColor,
                          dotHeight: 6,
                          dotWidth: 6,
                          spacing: 6,
                        ),
                      ),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Text(
              product.name,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              _canPurchase
                  ? '${product.currency.isNotEmpty ? product.currency : _selectedPriceTag!.name} ${_selectedPriceTag!.price}'
                  : 'Price on Request',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _canPurchase ? kLightPrimaryColor : const Color(0xFF9A6B28),
              ),
            ),
          ),
          if (_canPurchase && product.priceTags.length > 1)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Wrap(
                spacing: 8,
                children: product.priceTags
                    .where((tag) => tag.price > 0)
                    .map(
                      (tag) => ChoiceChip(
                        label: Text('${tag.name} ${tag.price}'),
                        selected: _selectedPriceTag?.id == tag.id,
                        onSelected: (_) {
                          setState(() => _selectedPriceTag = tag);
                        },
                      ),
                    )
                    .toList(),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Text(
              product.description,
              style: const TextStyle(fontSize: 14, height: 1.5),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Card(
              elevation: 0,
              color: Colors.grey.shade50,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('Product Information'),
                    _infoRow('Origin', product.origin),
                    _infoRow(
                      'Manufacturing Country',
                      product.manufacturingCountry,
                    ),
                    _infoRow('Sector', product.sectorName),
                    _infoRow('Category', product.categoryName),
                    _infoRow('Packaging', product.packaging),
                    _infoRow('Minimum Order', product.minimumOrder),
                    _infoRow('Quantity', product.quantity),
                    _infoRow('Price Unit', product.priceUnit),
                    _infoRow('Product Type', product.productType),
                    _infoRow('Availability', product.availability),
                  ],
                ),
              ),
            ),
          ),
          if (product.forRetail ||
              product.forWholesale ||
              product.forExport)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Available For'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      if (product.forRetail)
                        _availabilityChip('Retail', true),
                      if (product.forWholesale)
                        _availabilityChip('Wholesale', true),
                      if (product.forExport)
                        _availabilityChip('Export', true),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        color: kLightPrimaryColor,
        height: 80 + MediaQuery.of(context).padding.bottom,
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).padding.bottom + 10,
          top: 10,
          left: 20,
          right: 20,
        ),
        child: _canPurchase
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        '${product.currency.isNotEmpty ? product.currency : _selectedPriceTag!.name} ${_selectedPriceTag!.price}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  SizedBox(
                    width: 120,
                    child: InputFormButton(
                      onClick: () {
                        context.read<CartBloc>().add(
                              AddProduct(
                                cartItem: CartItem(
                                  product: product,
                                  priceTag: _selectedPriceTag!,
                                ),
                              ),
                            );
                        Navigator.pop(context);
                      },
                      titleText: 'Add to Cart',
                    ),
                  ),
                  const SizedBox(width: 6),
                  SizedBox(
                    width: 90,
                    child: InputFormButton(
                      onClick: () {
                        Navigator.of(context).pushNamed(
                          AppRouter.orderCheckout,
                          arguments: [
                            CartItem(
                              product: product,
                              priceTag: _selectedPriceTag!,
                            ),
                          ],
                        );
                      },
                      titleText: 'Buy',
                    ),
                  ),
                ],
              )
            : const Center(
                child: Text(
                  'Price on Request',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
      ),
    );
  }
}
