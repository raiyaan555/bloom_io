import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'providers/sip_provider.dart';
import 'providers/lumpsum_provider.dart';
import 'providers/target_provider.dart';
import 'providers/swp_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/home_screen.dart';
import 'utils/colors.dart';
import 'utils/ads_manager.dart';
import 'utils/purchase_manager.dart';
import 'utils/notifications_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.cardBackground,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  await MobileAds.instance.initialize();
  await AdsManager.instance.initialize();
  await PurchaseManager.instance.init();

  // Notifications (safe)
  await NotificationService().init();
  try {
    await NotificationService().scheduleDailyNotifications();
    await NotificationService().scheduleTestNotificationIn5Seconds(); // remove later
  } catch (e) {
    debugPrint("⚠️ Notification scheduling failed: $e");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SIPProvider()),
        ChangeNotifierProvider(create: (_) => LumpsumProvider()),
        ChangeNotifierProvider(create: (_) => TargetProvider()),
        ChangeNotifierProvider(create: (_) => SWPProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: Builder(
        builder: (context) {
          final mq = MediaQuery.of(context);
          final scaleFactor = mq.textScaleFactor.clamp(1.0, 1.2);

          return MaterialApp(
            title: 'Bloom',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              brightness: Brightness.dark,
              scaffoldBackgroundColor: AppColors.background,
              primarySwatch: Colors.blue,
              textTheme: GoogleFonts.poppinsTextTheme(
                Theme.of(context).textTheme,
              ).apply(
                bodyColor: AppColors.textPrimary,
                displayColor: AppColors.textPrimary,
              ).copyWith(
                bodyMedium: GoogleFonts.poppins(
                  fontSize: 14 * scaleFactor,
                  color: AppColors.textPrimary,
                ),
                bodyLarge: GoogleFonts.poppins(
                  fontSize: 16 * scaleFactor,
                  color: AppColors.textPrimary,
                ),
              ),
              appBarTheme: AppBarTheme(
                backgroundColor: AppColors.background,
                elevation: 0,
                centerTitle: true,
                iconTheme:
                const IconThemeData(color: AppColors.textPrimary),
                titleTextStyle: GoogleFonts.poppins(
                  color: AppColors.textPrimary,
                  fontSize: 20 * scaleFactor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
