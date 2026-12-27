import 'package:cached_network_image/cached_network_image.dart';
import 'package:eshop/core/constant/colors.dart';
import 'package:eshop/features/products/presentation/bloc/filter/filter_cubit.dart';
import 'package:eshop/features/products/presentation/bloc/product/product_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';

import 'package:eshop/features/home/presentation/bloc/navbar_cubit.dart';
import '../../domain/entities/category/category.dart';

class CategoryCard extends StatelessWidget {
  final Category? category;

  const CategoryCard({super.key, this.category});

  @override
  Widget build(BuildContext context) {
    if (category == null) {
      return Shimmer.fromColors(
        baseColor: Colors.grey.shade200,
        highlightColor: Colors.white,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        context.read<NavbarCubit>().controller.animateToPage(
          0,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
        context.read<NavbarCubit>().update(0);
        context.read<FilterCubit>().update(category: category);
        context.read<ProductBloc>().add(
          GetProducts(context.read<FilterCubit>().state),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFFECE5DF)),
          boxShadow: [
            BoxShadow(
              color: kLightPrimaryColor.withOpacity(.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: category!.id,
              child: CachedNetworkImage(
                imageUrl: category!.image,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  color: const Color(0xFFF0EAE4),
                ),
                errorWidget: (_, __, ___) => Container(
                  color: const Color(0xFFF0EAE4),
                  child: const Icon(
                    Icons.category_outlined,
                    size: 36,
                    color: kLightPrimaryColor,
                  ),
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(.68),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Text(
                category!.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  shadows: [
                    Shadow(
                      color: Colors.black45,
                      blurRadius: 5,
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
}
