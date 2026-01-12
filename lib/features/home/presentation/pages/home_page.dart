import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onjourney_mobile/features/end_user_journey/presentation/pages/plan_your_trip_page.dart';
import 'package:onjourney_mobile/features/home/presentation/controllers/home_controller.dart';
import 'package:onjourney_mobile/features/home/presentation/widgets/search_bar.dart';
import 'package:onjourney_mobile/features/home/presentation/widgets/navigation_icons.dart';
import 'package:onjourney_mobile/features/home/presentation/widgets/popular_destinations.dart';
import 'package:onjourney_mobile/features/home/presentation/widgets/ongoing_promo.dart';
import 'package:onjourney_mobile/features/home/presentation/widgets/bottom_navigation.dart';
import 'package:onjourney_mobile/features/travel_agent_portfolio/presentation/pages/tes.dart';
import 'package:onjourney_mobile/features/travel_agent_portfolio/presentation/pages/travel_agent_list_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: GetBuilder<HomeController>(
        builder: (controller) {
          return SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
                        const CustomSearchBar(),
                        const SizedBox(height: 24),
                        const NavigationIcons(),
                        const SizedBox(height: 32),
                        const PopularDestinations(),
                        const SizedBox(height: 24),
                        const OngoingPromo(),
                        const SizedBox(height: 24),

                        // 🔽 Tombol masuk ke halaman Travel Agent Portfolio
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: ElevatedButton(
                            onPressed: () {
                              Get.to(() => const TravelAgentListPage());
                            },
                            child: const Text('Go to Agent Portfolio'),
                          ),
                        ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
                const CustomBottomNavigation(),
              ],
            ),
          );
        },
      ),
    );
  }
}
