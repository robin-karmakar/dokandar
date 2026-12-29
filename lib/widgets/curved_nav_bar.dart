import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'nav_bar_item.dart';

// White bottom bar with rounded corners, a curved notch and a docked "New Sale" button.
class CurvedNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onNewSale;

  const CurvedNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onNewSale,
  });

  static const double _barHeight = 68;
  static const double _buttonSize = 72;
  // How far the button rises above the top edge of the bar.
  static const double _buttonRise = 16;
  static const double _notchGap = 5;

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.of(context).padding.bottom;

    return SizedBox(
      height: _buttonRise + _barHeight + safeBottom,
      child: Stack(
        children: [
          // Bar background with the notch
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            top: _buttonRise,
            child: const CustomPaint(
              painter: _NavBarPainter(
                notchCenterY: _buttonSize / 2 - _buttonRise,
                notchRadius: _buttonSize / 2 + _notchGap,
              ),
            ),
          ),
          // Tab items
          Positioned(
            left: 0,
            right: 0,
            top: _buttonRise,
            height: _barHeight,
            child: Material(
              type: MaterialType.transparency,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  NavBarItem(
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home_rounded,
                    label: 'Home',
                    isActive: currentIndex == 0,
                    onTap: () => onTap(0),
                  ),
                  NavBarItem(
                    icon: Icons.inventory_2_outlined,
                    activeIcon: Icons.inventory_2_rounded,
                    label: 'Products',
                    isActive: currentIndex == 1,
                    onTap: () => onTap(1),
                  ),
                  const SizedBox(width: _buttonSize + 8),
                  NavBarItem(
                    icon: Icons.history_outlined,
                    activeIcon: Icons.history_rounded,
                    label: 'History',
                    isActive: currentIndex == 2,
                    onTap: () => onTap(2),
                  ),
                  NavBarItem(
                    icon: Icons.person_outline_rounded,
                    activeIcon: Icons.person_rounded,
                    label: 'Profile',
                    isActive: currentIndex == 3,
                    onTap: () => onTap(3),
                  ),
                ],
              ),
            ),
          ),
          // Center "New Sale" button
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: _buttonSize,
                height: _buttonSize,
                child: Material(
                  color: AppColors.primary,
                  elevation: 4,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onNewSale,
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_shopping_cart_rounded, color: Colors.white, size: 25),
                        SizedBox(height: 3),
                        Text(
                          'New Sale',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavBarPainter extends CustomPainter {
  final double notchCenterY;
  final double notchRadius;

  const _NavBarPainter({required this.notchCenterY, required this.notchRadius});

  @override
  void paint(Canvas canvas, Size size) {
    final host = Offset.zero & size;

    final notched = const CircularNotchedRectangle().getOuterPath(
      host,
      Rect.fromCircle(center: Offset(size.width / 2, notchCenterY), radius: notchRadius),
    );
    final rounded = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          host,
          topLeft: const Radius.circular(26),
          topRight: const Radius.circular(26),
        ),
      );
    final path = Path.combine(PathOperation.intersect, notched, rounded);

    // Soft shadow above the bar
    canvas.drawPath(
      path.shift(const Offset(0, -2)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.10)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawPath(path, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _NavBarPainter oldDelegate) =>
      oldDelegate.notchCenterY != notchCenterY || oldDelegate.notchRadius != notchRadius;
}
