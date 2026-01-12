import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onjourney_mobile/features/home/presentation/controllers/home_controller.dart';
import 'package:onjourney_mobile/features/home/domain/entities/navigation_item.dart';

class NavigationIcons extends StatelessWidget {
  const NavigationIcons({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      builder: (controller) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Begin your journey',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[700],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                physics: const BouncingScrollPhysics(),
                itemCount: controller.navigationItems.length,
                itemBuilder: (context, index) {
                  final item = controller.navigationItems[index];
                  return _NavigationIconItem(
                    item: item,
                    onTap: () => controller.onNavigationItemTap(item),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _NavigationIconItem extends StatelessWidget {
  final NavigationItem item;
  final VoidCallback onTap;

  const _NavigationIconItem({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 70,
        margin: const EdgeInsets.only(right: 16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Icon(
                _getIconData(item.icon),
                color: Colors.blue[600],
                size: 24,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'calendar_today':
        return Icons.calendar_today;
      case 'luggage':
        return Icons.luggage;
      case 'explore':
        return Icons.explore;
      case 'directions_car':
        return Icons.directions_car;
      case 'scooter':
        return Icons.two_wheeler;
      default:
        return Icons.help_outline;
    }
  }
}
