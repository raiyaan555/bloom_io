import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/sip_provider.dart';
import 'providers/lumpsum_provider.dart';
import 'providers/target_provider.dart';
import 'providers/swp_provider.dart';
import 'screens/home_screen.dart';
import 'utils/colors.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.cardBackground,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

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
      ],
      child: Builder(
        builder: (context) {
          final mq = MediaQuery.of(context);
          final scaleFactor = mq.textScaleFactor.clamp(1.0, 1.2); // ✅ Prevents text overflow on small/big screens

          return MaterialApp(
            title: 'Bloom',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              brightness: Brightness.dark,
              scaffoldBackgroundColor: AppColors.background,
              primarySwatch: Colors.blue,

              // ✅ Global Poppins text theme with media query scaling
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

              // ✅ AppBar also using Poppins
              appBarTheme: AppBarTheme(
                backgroundColor: AppColors.background,
                elevation: 0,
                centerTitle: true,
                iconTheme: const IconThemeData(color: AppColors.textPrimary),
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
