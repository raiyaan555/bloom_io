import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../providers/settings_provider.dart';
import 'package:provider/provider.dart';

class AdsManager {
  // ✅ Singleton pattern
  AdsManager._privateConstructor();
  static final AdsManager instance = AdsManager._privateConstructor();

  RewardedAd? _rewardedAd;
  BannerAd? _bannerAd;
  int _calcCounter = 0;
  bool _isRewardedReady = false;

  Future<void> initialize() async {
    await _loadRewardedAd();
    await _loadBannerAd();
  }

  /// ✅ Load Rewarded Ad
  Future<void> _loadRewardedAd() async {
    await RewardedAd.load(
      adUnitId: 'ca-app-pub-3940256099942544/5224354917', // ⚠️ Replace with real ID before release
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isRewardedReady = true;
        },
        onAdFailedToLoad: (error) {
          debugPrint("⚠️ Failed to load rewarded ad: $error");
          _isRewardedReady = false;
        },
      ),
    );
  }

  /// ✅ Show Rewarded Ad (on open + after 2 calcs)
  void showRewardedAd(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context, listen: false);

    if (settings.isPremium) return; // 🚫 No ads for premium

    if (_isRewardedReady && _rewardedAd != null) {
      _rewardedAd!.show(
        onUserEarnedReward: (ad, reward) {
          debugPrint("🎉 User watched ad, reward: ${reward.amount}");
        },
      );
      _rewardedAd = null;
      _isRewardedReady = false;
      _loadRewardedAd(); // Reload for next time
    }
  }

  /// ✅ Increment calculation count
  void registerCalculation(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context, listen: false);

    if (settings.isPremium) return; // 🚫 Skip ads for premium

    _calcCounter++;
    if (_calcCounter >= 2) {
      showRewardedAd(context);
      _calcCounter = 0; // reset after showing
    }
  }

  /// ✅ Load Banner Ad
  Future<void> _loadBannerAd() async {
    _bannerAd = BannerAd(
      adUnitId: 'ca-app-pub-3940256099942544/6300978111', // ⚠️ Replace with real ID before release
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) => debugPrint("✅ Banner Ad loaded"),
        onAdFailedToLoad: (ad, error) {
          debugPrint("⚠️ Banner failed: $error");
          ad.dispose();
        },
      ),
    )..load();
  }

  /// ✅ Get Banner Widget
  Widget getBannerWidget(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);

    if (settings.isPremium || _bannerAd == null) {
      return const SizedBox.shrink(); // 🚫 Hide for premium users
    }

    return Container(
      alignment: Alignment.center,
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    );
  }
}
