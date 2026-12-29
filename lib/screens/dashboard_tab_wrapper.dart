import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../widgets/verification_banner.dart';
import '../widgets/wave_painters.dart';
import 'dashboard_screen.dart';

class DashboardTabWrapper extends StatelessWidget {
  DashboardTabWrapper({super.key});

  final FirestoreService _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    // White status bar icons on top of the green header.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
      backgroundColor: const Color(0xFFF3F9F5),
      body: Stack(
        children: [
          // Soft wave at the bottom of the page
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 250,
            child: IgnorePointer(
              child: CustomPaint(
                painter: PageWavePainter(color: const Color(0xFFB7E4C7)),
              ),
            ),
          ),
          Column(
            children: [
              _DashboardHeader(
                shopNameFuture: _firestoreService.getShopName(),
              ),
              const EmailVerificationBanner(),
              Expanded(child: DashboardScreen()),
            ],
          ),
        ],
      ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  final Future<String> shopNameFuture;

  const _DashboardHeader({required this.shopNameFuture});

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return ClipPath(
      clipper: HeaderCurveClipper(),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.only(top: topPadding + 14, bottom: 52, left: 16, right: 16),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF123F36), AppColors.primary],
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  'assets/images/app_icon4.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  FutureBuilder<String>(
                    future: shopNameFuture,
                    builder: (context, snapshot) {
                      final shopName = snapshot.data ?? 'Dokandar';
                      return Text(
                        shopName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Manage your shop smartly',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
