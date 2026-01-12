import 'package:get/get.dart';
import 'package:onjourney_mobile/features/home/presentation/pages/home_page.dart';

class AppRoutes {
  static const String home = '/home';
  
  static final routes = [
    GetPage(
      name: home,
      page: () => const HomePage(),
    ),
  ];
}
