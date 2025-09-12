import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/colors.dart';
import '../widgets/bottom_nav.dart';
import '../utils/ads_manager.dart';
import '../utils/purchase_manager.dart';
import '../providers/settings_provider.dart';

import 'sip_screen.dart';
import 'lumpsum_screen.dart';
import 'target_screen.dart';
import 'swp_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _pageAnimationController;
  late Animation<Offset> _slideAnimation;

  final List<Widget> _screens = [
    const SIPScreen(),
    const LumpsumScreen(),
    const TargetScreen(),
    const SWPScreen(),
  ];

  @override
  void initState() {
    super.initState();

    _pageAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _pageAnimationController,
        curve: Curves.easeInOut,
      ),
    );
    _pageAnimationController.forward();

    // ✅ Initialize AdsManager
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final isPremium =
          Provider
              .of<SettingsProvider>(context, listen: false)
              .isPremium;
      if (!isPremium) {
        await AdsManager.instance.initialize();
        setState(() {}); // Refresh to show banner if loaded
      }
    });
  }

  @override
  void dispose() {
    _pageAnimationController.dispose();
    super.dispose();
  }

  void _onTabChanged(int index) {
    if (index != _currentIndex) {
      _pageAnimationController.reset();
      setState(() {
        _currentIndex = index;
      });
      _pageAnimationController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = Provider.of<SettingsProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // ✅ Main content with animation
          Expanded(
            child: SlideTransition(
              position: _slideAnimation,
              child: IndexedStack(
                index: _currentIndex,
                children: _screens,
              ),
            ),
          ),

          // ✅ Banner ad + Remove Ads mini-banner
          if (!settingsProvider.isPremium)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    // Banner Ad
                    AdsManager.instance.getBannerWidget(context),

                    // Small Remove Ads button
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: GestureDetector(
                          onTap: () async {
                            await PurchaseManager.instance.buyRemoveAds();
                          },
                          child: const Text(
                            "Remove Ads for ₹199",
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
      bottomNavigationBar: BottomNav(
        currentIndex: _currentIndex,
        onTap: _onTabChanged,
      ),
    );
  }
}
