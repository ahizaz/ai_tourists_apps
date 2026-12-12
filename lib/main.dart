import 'package:ai_powered_tourists_app/app.dart';
import 'package:ai_powered_tourists_app/core/services/storage_service.dart';
import 'package:ai_powered_tourists_app/features/ai/controller/ai_controller.dart';
import 'package:ai_powered_tourists_app/features/booking/controller/booking_controller.dart';
import 'package:ai_powered_tourists_app/features/bottom_navbar/controller/bottom_navcontroller.dart';
import 'package:ai_powered_tourists_app/features/home/controller/home_controller.dart';
import 'package:ai_powered_tourists_app/features/map/controller/map_controller.dart';
import 'package:ai_powered_tourists_app/features/profile/controller/profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AppBootstrap());
}

class AppBootstrap extends StatefulWidget {
  const AppBootstrap({super.key});

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  bool _isReady = false;
  Object? _startupError;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      try {
        await dotenv
            .load(fileName: '.env', isOptional: true)
            .timeout(const Duration(seconds: 15));
      } catch (error) {
        debugPrint('Environment file could not be loaded: $error');
      }

      await Get.putAsync(
        () => StorageService().init(),
      ).timeout(const Duration(seconds: 15));
      Get.lazyPut(() => BottomNavcontroller(), fenix: true);
      Get.lazyPut(() => HomeController(), fenix: true);
      Get.lazyPut(() => MapController(), fenix: true);
      Get.lazyPut(() => AiController(), fenix: true);
      Get.lazyPut(() => BookingController(), fenix: true);
      Get.lazyPut(() => ProfileController(), fenix: true);

      if (mounted) {
        setState(() => _isReady = true);
      }
    } catch (error, stackTrace) {
      debugPrint('Application startup failed: $error\n$stackTrace');
      if (mounted) {
        setState(() => _startupError = error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isReady) {
      return const AITourists();
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: _startupError == null
              ? const CircularProgressIndicator()
              : const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Unable to start the app. Please close and reopen it.',
                    textAlign: TextAlign.center,
                  ),
                ),
        ),
      ),
    );
  }
}
