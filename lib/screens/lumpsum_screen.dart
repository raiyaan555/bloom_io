import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/lumpsum_provider.dart';
import '../providers/settings_provider.dart'; // ✅ for premium flag
import '../utils/colors.dart';
import '../utils/formatter.dart'; // ✅ this has IndianFormatter
import '../widgets/custom_input.dart';
import '../widgets/custom_button.dart';
import '../widgets/result_card.dart';

class LumpsumScreen extends StatefulWidget {
  const LumpsumScreen({super.key});

  @override
  State<LumpsumScreen> createState() => _LumpsumScreenState();
}

class _LumpsumScreenState extends State<LumpsumScreen>
    with AutomaticKeepAliveClientMixin {
  final _formKey = GlobalKey<FormState>();
  final _principalController = TextEditingController(text: '100000');
  final _returnController = TextEditingController(text: '12');
  final _yearsController = TextEditingController(text: '10');
  final _scrollController = ScrollController();

  int _calculationCount = 0; // ✅ counter for non-premium ads

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _principalController.dispose();
    _returnController.dispose();
    _yearsController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

    // scale values dynamically
    double wp(double percent) => width * percent / 100;
    double hp(double percent) => height * percent / 100;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(wp(2.5)), // responsive padding
              decoration: BoxDecoration(
                gradient: AppColors.successGradient,
                borderRadius: BorderRadius.circular(wp(2)),
              ),
              child: Icon(
                Icons.account_balance_wallet,
                color: Colors.white,
                size: wp(5), // responsive icon
              ),
            ),
            SizedBox(width: wp(3)),
            Text(
              'Lumpsum Calculator',
              style: TextStyle(fontSize: wp(4.2)), // responsive font
            ),
          ],
        ),
      ),
      body: Consumer2<LumpsumProvider, SettingsProvider>(
        builder: (context, provider, settings, child) {
          return SingleChildScrollView(
            controller: _scrollController,
            padding: EdgeInsets.all(wp(5)),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Container(
                    padding: EdgeInsets.all(wp(5)),
                    decoration: BoxDecoration(
                      gradient: AppColors.successGradient,
                      borderRadius: BorderRadius.circular(wp(4)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Lumpsum Investment',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: wp(4.5),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: hp(0.5)),
                              Text(
                                'One-time investment with compound returns',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: wp(3.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.all(wp(4)),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(wp(3)),
                          ),
                          child: Icon(
                            Icons.monetization_on,
                            color: Colors.white,
                            size: wp(8),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: hp(3)),

                  // Input Card
                  Container(
                    padding: EdgeInsets.all(wp(6)),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(wp(5)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: wp(5),
                          offset: Offset(0, hp(1)),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Investment Details',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: wp(5),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: hp(3)),

                        CustomInput(
                          label: 'Investment Amount',
                          controller: _principalController,
                          prefix: '₹',
                          keyboardType: TextInputType.number,
                          isCurrency: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter investment amount';
                            }
                            final amount =
                            IndianFormatter.parseCurrency(value); // ✅ fixed
                            if (amount <= 0) {
                              return 'Amount must be greater than 0';
                            }
                            if (amount > 100000000000) {
                              return 'Amount too large (max ₹1000 crore)';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: hp(2.5)),

                        CustomInput(
                          label: 'Expected Annual Return Rate',
                          controller: _returnController,
                          suffix: '%',
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter return rate';
                            }
                            final rate = double.tryParse(value);
                            if (rate == null || rate <= 0) {
                              return 'Return rate must be greater than 0';
                            }
                            if (rate > 50) {
                              return 'Return rate too high (max 50%)';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: hp(2.5)),

                        CustomInput(
                          label: 'Investment Time Period',
                          controller: _yearsController,
                          suffix: 'Years',
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter time period';
                            }
                            final years = int.tryParse(value);
                            if (years == null || years <= 0) {
                              return 'Time period must be greater than 0';
                            }
                            if (years > 50) {
                              return 'Time period too long (max 50 years)';
                            }
                            return null;
                          },
                        ),

                        SizedBox(height: hp(3)),

                        CustomButton(
                          text: 'Calculate Returns',
                          onPressed: () => _calculateLumpsum(provider, settings),
                          isLoading: provider.isLoading,
                          icon: Icons.calculate_outlined,
                          width: double.infinity,
                        ),
                      ],
                    ),
                  ),

                  // Results Section
                  if (provider.result != null) ...[
                    SizedBox(height: hp(3)),

                    // Format Toggle
                    Container(
                      padding: EdgeInsets.all(wp(5)),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(wp(4)),
                        border: Border.all(
                          color: AppColors.secondary.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(wp(2)),
                            decoration: BoxDecoration(
                              color: AppColors.secondary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(wp(2)),
                            ),
                            child: Icon(
                              Icons.format_quote,
                              color: AppColors.secondary,
                              size: wp(5),
                            ),
                          ),
                          SizedBox(width: wp(3)),
                          Expanded(
                            child: Text(
                              'Show Amount in Words',
                              style: TextStyle(
                                fontSize: wp(4),
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Switch(
                            value: provider.showWords,
                            onChanged: (_) => provider.toggleWords(),
                            activeColor: AppColors.secondary,
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: hp(2.5)),

                    ResultCard(
                      title: 'Investment Results',
                      showWords: provider.showWords,
                      items: [
                        ResultItem(
                          label: 'Maturity Amount',
                          value: provider.result!.finalAmount,
                          icon: Icons.account_balance_wallet_outlined,
                        ),
                        ResultItem(
                          label: 'Principal Amount',
                          value: provider.result!.principal,
                          icon: Icons.payments_outlined,
                        ),
                        ResultItem(
                          label: 'Wealth Gained',
                          value: provider.result!.wealthGained,
                          icon: Icons.trending_up_outlined,
                        ),
                      ],
                    ),
                  ],

                  SizedBox(height: hp(12)), // Bottom padding
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _calculateLumpsum(
      LumpsumProvider provider, SettingsProvider settings) {
    if (_formKey.currentState!.validate()) {
      final principal =
      IndianFormatter.parseCurrency(_principalController.text); // ✅ fixed
      final returnRate = double.tryParse(_returnController.text) ?? 12;
      final years = int.tryParse(_yearsController.text) ?? 10;

      provider.updateModel(
        principal: principal,
        annualReturn: returnRate,
        years: years,
      );

      provider.calculateLumpsum();

      // ✅ Show ad for non-premium users after every 2 calculations
      if (!settings.isPremium) {
        _calculationCount++;
        if (_calculationCount >= 2) {
          _showInterstitialAd();
          _calculationCount = 0; // reset counter
        }
      }

      // Scroll to results
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        }
      });
    }
  }

  void _showInterstitialAd() {
    // TODO: integrate your AdMob/Facebook/Unity interstitial ad here
    debugPrint("Interstitial Ad Shown ✅");
  }
}
