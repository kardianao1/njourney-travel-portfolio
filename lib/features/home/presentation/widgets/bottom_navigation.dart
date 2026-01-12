import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onjourney_mobile/features/home/presentation/controllers/home_controller.dart';

class CustomBottomNavigation extends StatelessWidget {
  const CustomBottomNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      builder: (controller) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.2),
                spreadRadius: 1,
                blurRadius: 4,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _BottomNavItem(
                    icon: Icons.home,
                    label: 'Home',
                    isSelected: controller.selectedBottomNavIndex == 0,
                    onTap: () => controller.onBottomNavTap(0),
                  ),
                  _BottomNavItem(
                    icon: Icons.calendar_today,
                    label: 'My Trip',
                    isSelected: controller.selectedBottomNavIndex == 1,
                    onTap: () => controller.onBottomNavTap(1),
                  ),
                  _BottomNavItem(
                    icon: Icons.bookmark,
                    label: 'Saved',
                    isSelected: controller.selectedBottomNavIndex == 2,
                    onTap: () => controller.onBottomNavTap(2),
                  ),
                  _BottomNavItem(
                    icon: Icons.chat_bubble_outline,
                    label: 'Messages',
                    isSelected: controller.selectedBottomNavIndex == 3,
                    onTap: () => controller.onBottomNavTap(3),
                  ),
                  _BottomNavItem(
                    icon: Icons.person_outline,
                    label: 'Account',
                    isSelected: controller.selectedBottomNavIndex == 4,
                    onTap: () => controller.onBottomNavTap(4),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.blue[600] : Colors.grey[600],
              size: 22,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.blue[600] : Colors.grey[600],
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
