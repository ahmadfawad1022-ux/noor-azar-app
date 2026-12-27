import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eshop/core/constant/colors.dart';
import 'package:eshop/features/categories/presentation/bloc/category/category_bloc.dart';
import 'package:eshop/features/categories/presentation/widgets/category_card.dart';

class CategoryView extends StatefulWidget {
  const CategoryView({super.key});

  @override
  State<CategoryView> createState() => _CategoryViewState();
}

class _CategoryViewState extends State<CategoryView> {
  final TextEditingController _textEditingController = TextEditingController();

  @override
  void dispose() {
    _textEditingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kLightBackgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 5),
              child: Text(
                'Explore categories',
                style: TextStyle(
                  color: kLightTextColor,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 5, 20, 16),
              child: Text(
                'Browse products by industry and category.',
                style: TextStyle(
                  color: kLightTextColor.withOpacity(.65),
                  fontSize: 13,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _textEditingController,
                onChanged: (value) {
                  context.read<CategoryBloc>().add(FilterCategories(value));
                },
                onSubmitted: (value) {
                  context.read<CategoryBloc>().add(FilterCategories(value));
                },
                decoration: InputDecoration(
                  hintText: 'Search categories',
                  prefixIcon: const Icon(
                    Icons.search,
                    color: kLightPrimaryColor,
                  ),
                  suffixIcon: _textEditingController.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _textEditingController.clear();
                            context
                                .read<CategoryBloc>()
                                .add(const FilterCategories(''));
                            setState(() {});
                          },
                          icon: const Icon(Icons.close),
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: BlocBuilder<CategoryBloc, CategoryState>(
                builder: (context, state) {
                  if (state is CategoryLoading) {
                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                      itemCount: 6,
                      itemBuilder: (_, __) => const CategoryCard(),
                    );
                  }

                  if (state.categories.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.category_outlined,
                            size: 48,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 10),
                          const Text('No categories found.'),
                        ],
                      ),
                    );
                  }

                  return GridView.builder(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      8,
                      20,
                      100 + MediaQuery.of(context).padding.bottom,
                    ),
                    itemCount: state.categories.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.12,
                    ),
                    itemBuilder: (context, index) => CategoryCard(
                      category: state.categories[index],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
