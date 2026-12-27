import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eshop/features/account/presentation/views/other/other_view.dart';
import 'package:eshop/features/cart/presentation/views/cart_view.dart';
import 'package:eshop/features/categories/presentation/views/category_view.dart';
import 'package:eshop/features/home/presentation/bloc/navbar_cubit.dart';
import 'package:eshop/features/home/presentation/views/home_view.dart';
import 'package:eshop/features/hub/messages_view.dart';
import 'package:eshop/core/constant/colors.dart';

class MainView extends StatelessWidget {
  const MainView({super.key});

  static const destinations = <NavigationDestination>[
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home_rounded),
      label: 'Home',
    ),
    NavigationDestination(
      icon: Icon(Icons.grid_view_outlined),
      selectedIcon: Icon(Icons.grid_view_rounded),
      label: 'Categories',
    ),
    NavigationDestination(
      icon: Icon(Icons.shopping_bag_outlined),
      selectedIcon: Icon(Icons.shopping_bag_rounded),
      label: 'Cart',
    ),
    NavigationDestination(
      icon: Icon(Icons.forum_outlined),
      selectedIcon: Icon(Icons.forum_rounded),
      label: 'Messages',
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline_rounded),
      selectedIcon: Icon(Icons.person_rounded),
      label: 'Account',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final navbar = context.read<NavbarCubit>();

    return BlocBuilder<NavbarCubit, int>(
      builder: (context, state) {
        final selectedIndex = state.clamp(0, 4).toInt();

        return Scaffold(
          body: PageView(
            physics: const NeverScrollableScrollPhysics(),
            controller: navbar.controller,
            children: const <Widget>[
              HomeView(),
              CategoryView(),
              CartView(),
              MessagesView(),
              OtherView(),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) {
              navbar.controller.animateToPage(
                index,
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
              );
              navbar.update(index);
            },
            backgroundColor: Colors.white,
            indicatorColor: kLightPrimaryColor.withOpacity(0.12),
            elevation: 8,
            destinations: destinations,
          ),
        );
      },
    );
  }
}
