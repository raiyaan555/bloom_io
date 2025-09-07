import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../utils/formatter.dart';

class ResultCard extends StatelessWidget {
  final String title;
  final List<ResultItem> items;
  final bool showWords;

  const ResultCard({
    super.key,
    required this.title,
    required this.items,
    this.showWords = false,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: EdgeInsets.only(top: screenHeight * 0.02),
      padding: EdgeInsets.all(screenWidth * 0.05),
      decoration: BoxDecoration(
        gradient: AppColors.successGradient,
        borderRadius: BorderRadius.circular(screenWidth * 0.04),
        boxShadow: [
          BoxShadow(
            color: AppColors.success.withOpacity(0.3),
            blurRadius: 12,
            offset:  Offset(0, screenHeight * 0.01),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(screenWidth * 0.02),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(screenWidth * 0.02),
                ),
                child: Icon(
                  Icons.bar_chart,
                  color: AppColors.textPrimary,
                  size: screenWidth * 0.05,
                ),
              ),
              SizedBox(width: screenWidth * 0.03),
              Text(
                title,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: screenWidth * 0.05,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.025),
          ...items.map((item) => _buildResultItem(context, item)).toList(),
        ],
      ),
    );
  }

  Widget _buildResultItem(BuildContext context, ResultItem item) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.02),
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                item.icon,
                color: AppColors.textPrimary,
                size: screenWidth * 0.045,
              ),
              SizedBox(width: screenWidth * 0.02),
              Text(
                item.label,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: screenWidth * 0.035,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.01),
          Text(
            item.isAmount
                ? IndianFormatter.formatCurrency(item.value)
                : item.value.toString(),
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: screenWidth * 0.06,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (showWords && item.isAmount) ...[
            SizedBox(height: screenHeight * 0.005),
            Text(
              IndianFormatter.amountToWords(item.value),
              style: TextStyle(
                color: AppColors.textSecondary.withOpacity(0.8),
                fontSize: screenWidth * 0.03,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class ResultItem {
  final String label;
  final double value;
  final IconData icon;
  final bool isAmount;

  ResultItem({
    required this.label,
    required this.value,
    required this.icon,
    this.isAmount = true,
  });
}
