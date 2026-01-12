import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onjourney_mobile/routes/app_routes.dart';
import 'package:onjourney_mobile/bindings/home_binding.dart';
import 'package:onjourney_mobile/core/config/environment_config.dart';
import 'package:onjourney_mobile/core/services/api_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize environment configuration
  //await EnvironmentConfig.instance.initialize();
  
  // Initialize API service
  //ApiService.instance.initialize();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: EnvironmentConfig.instance.appName,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.home,
      getPages: AppRoutes.routes,
      initialBinding: HomeBinding(),
      debugShowCheckedModeBanner: EnvironmentConfig.instance.debugMode,
    );
  }
}
