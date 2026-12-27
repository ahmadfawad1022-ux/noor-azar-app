import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';

import 'package:eshop/core/constant/colors.dart';
import 'package:eshop/core/constant/images.dart';
import 'package:eshop/core/error/failures.dart';
import 'package:eshop/core/router/app_router.dart';
import 'package:eshop/core/widgets/alert_card.dart';
import 'package:eshop/core/widgets/input_form_button.dart';
import 'package:eshop/features/auth/presentation/bloc/user/user_bloc.dart';
import 'package:eshop/features/products/domain/usecases/get_product_usecase.dart';
import 'package:eshop/features/products/presentation/bloc/filter/filter_cubit.dart';
import 'package:eshop/features/products/presentation/bloc/product/product_bloc.dart';
import 'package:eshop/features/products/presentation/widgets/product_card.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final ScrollController scrollController = ScrollController();

  void _scrollListener() {
    if (!scrollController.hasClients) return;

    final position = scrollController.position;
    if (position.maxScrollExtent <= 0) return;

    if (position.pixels >= position.maxScrollExtent * 0.7 &&
        context.read<ProductBloc>().state is ProductLoaded) {
      context.read<ProductBloc>().add(const GetMoreProducts());
    }
  }

  @override
  void initState() {
    super.initState();
    scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    scrollController
      ..removeListener(_scrollListener)
      ..dispose();
    super.dispose();
  }

  void _search(String value) {
    final filter = context.read<FilterCubit>();
    filter.update(keyword: value);
    context.read<ProductBloc>().add(
      GetProducts(FilterProductParams(keyword: value)),
    );
  }

  Widget _sectionHeading(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 25, 20, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: kLightTextColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 13,
              color: kLightTextColor.withOpacity(.65),
            ),
          ),
        ],
      ),
    );
  }

  Widget _marketplaceHeader() {
    return Container(
      color: kLightBackgroundColor,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BlocBuilder<UserBloc, UserState>(
            builder: (context, state) {
              if (state is UserLogged) {
                return Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'WELCOME BACK',
                            style: TextStyle(
                              color: kLightPrimaryColor,
                              fontSize: 10,
                              letterSpacing: 1.4,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${state.user.firstName} ${state.user.lastName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: kLightTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context)
                          .pushNamed(AppRouter.userProfile),
                      child: state.user.image != null
                          ? CachedNetworkImage(
                              imageUrl: state.user.image!,
                              imageBuilder: (context, image) => CircleAvatar(
                                radius: 23,
                                backgroundImage: image,
                              ),
                              placeholder: (_, __) => const CircleAvatar(
                                radius: 23,
                                backgroundImage: AssetImage(kUserAvatar),
                              ),
                              errorWidget: (_, __, ___) => const CircleAvatar(
                                radius: 23,
                                backgroundImage: AssetImage(kUserAvatar),
                              ),
                            )
                          : const CircleAvatar(
                              radius: 23,
                              backgroundImage: AssetImage(kUserAvatar),
                            ),
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'NOOR AZAR INTERNATIONAL GATEWAY',
                          style: TextStyle(
                            color: kLightPrimaryColor,
                            fontSize: 9,
                            letterSpacing: 1.15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 7),
                        Text(
                          'Discover products.',
                          style: TextStyle(
                            fontSize: 25,
                            height: 1.15,
                            fontWeight: FontWeight.w900,
                            color: kLightTextColor,
                          ),
                        ),
                        Text(
                          'Connect with trusted suppliers.',
                          style: TextStyle(
                            fontSize: 14,
                            color: kLightTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Sign in',
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AppRouter.signIn),
                    icon: const Icon(
                      Icons.account_circle_outlined,
                      size: 31,
                      color: kLightPrimaryColor,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 22),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE9DFD8)),
              boxShadow: [
                BoxShadow(
                  color: kLightPrimaryColor.withOpacity(.05),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                const SizedBox(width: 15),
                const Icon(Icons.search, color: kLightPrimaryColor),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: context.read<FilterCubit>().searchController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: _search,
                    decoration: const InputDecoration(
                      hintText: 'Search products, categories...',
                      border: InputBorder.none,
                      filled: false,
                      contentPadding: EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                BlocBuilder<FilterCubit, FilterProductParams>(
                  builder: (context, state) {
                    final count = context.read<FilterCubit>().getFiltersCount();
                    return Stack(
                      alignment: Alignment.topRight,
                      children: [
                        IconButton(
                          tooltip: 'Filter products',
                          onPressed: () =>
                              Navigator.of(context).pushNamed(AppRouter.filter),
                          icon: const Icon(
                            Icons.tune_rounded,
                            color: kLightPrimaryColor,
                          ),
                        ),
                        if (count > 0)
                          Positioned(
                            right: 7,
                            top: 5,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: kLightSecondaryColor,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '$count',
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(width: 5),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF641D32), Color(0xFF843A4D)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'A WORLD OF OPPORTUNITY',
                  style: TextStyle(
                    color: Color(0xFFE8C98F),
                    fontSize: 10,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Discover products from\ntrusted businesses.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Explore retail, wholesale and export opportunities.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _productResults(ProductState state) {
    if (state is ProductLoaded && state.products.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: AlertCard(
          image: kEmpty,
          message: 'No products found.',
        ),
      );
    }

    if (state is ProductError && state.products.isEmpty) {
      if (state.failure is NetworkFailure) {
        return SliverFillRemaining(
          hasScrollBody: false,
          child: AlertCard(
            image: kNoConnection,
            message: 'Network failure\nPlease try again.',
            onClick: () => _search(
              context.read<FilterCubit>().searchController.text,
            ),
          ),
        );
      }

      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                state.failure is ServerFailure
                    ? Icons.cloud_off_outlined
                    : Icons.inventory_2_outlined,
                size: 54,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 12),
              const Text('Products could not be loaded.'),
              TextButton.icon(
                onPressed: () => _search(
                  context.read<FilterCubit>().searchController.text,
                ),
                icon: const Icon(Icons.refresh),
                label: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    final products = state.products;
    final loadingMore = state is ProductLoading;

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: .57,
          crossAxisSpacing: 13,
          mainAxisSpacing: 17,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            if (index >= products.length) {
              return Shimmer.fromColors(
                baseColor: Colors.grey.shade200,
                highlightColor: Colors.white,
                child: const ProductCard(),
              );
            }
            return ProductCard(product: products[index]);
          },
          childCount: products.length + (loadingMore ? 6 : 0),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kLightBackgroundColor,
      body: RefreshIndicator(
        color: kLightPrimaryColor,
        onRefresh: () async {
          context.read<ProductBloc>().add(
            const GetProducts(FilterProductParams()),
          );
        },
        child: CustomScrollView(
          controller: scrollController,
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(
              child: _marketplaceHeader(),
            ),
            SliverToBoxAdapter(
              child: _sectionHeading(
                'Explore products',
                'Discover products available across the marketplace.',
              ),
            ),
            BlocBuilder<ProductBloc, ProductState>(
              builder: (context, state) => _productResults(state),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 85 + MediaQuery.of(context).padding.bottom,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
