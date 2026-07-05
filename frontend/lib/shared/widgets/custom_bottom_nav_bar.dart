import 'package:flutter/material.dart';
import 'dart:ui';
import '../../core/theme/colors.dart';

class CustomBottomNavBar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onTap;
  final VoidCallback onAddTap;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onAddTap,
  });

  @override
  State<CustomBottomNavBar> createState() => _CustomBottomNavBarState();
}

class _CustomBottomNavBarState extends State<CustomBottomNavBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
  double _lastIndex = 0.0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideAnimation = Tween<double>(
      begin: widget.currentIndex.toDouble(),
      end: widget.currentIndex.toDouble(),
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutBack,
    ));
  }

  @override
  void didUpdateWidget(covariant CustomBottomNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _slideAnimation = Tween<double>(
        begin: _lastIndex,
        end: widget.currentIndex.toDouble(),
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOutCubic,
      ));
      _animationController.forward(from: 0.0);
      _lastIndex = widget.currentIndex.toDouble();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 90,
      width: size.width,
      color: Colors.transparent,
      child: Stack(
        children: [
          // Background custom painted bar
          Positioned(
            left: 20,
            right: 20,
            bottom: 15,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: CustomPaint(
                  size: Size(size.width - 40, 65),
                  painter: NavBarBackgroundPainter(
                    backgroundColor: isDark
                        ? AppColors.darkCard.withOpacity(0.8)
                        : Colors.white.withOpacity(0.85),
                    borderColor: isDark
                        ? AppColors.darkBorder.withOpacity(0.5)
                        : AppColors.lightBorder.withOpacity(0.5),
                  ),
                ),
              ),
            ),
          ),

          // Sliding indicator highlight
          Positioned(
            left: 20,
            right: 20,
            bottom: 15,
            child: AnimatedBuilder(
              animation: _slideAnimation,
              builder: (context, child) {
                return CustomPaint(
                  size: Size(size.width - 40, 65),
                  painter: NavBarIndicatorPainter(
                    activeIndex: _slideAnimation.value,
                    indicatorColor: AppColors.primary,
                  ),
                );
              },
            ),
          ),

          // Navigation items and floating button
          Positioned(
            left: 20,
            right: 20,
            bottom: 15,
            child: SizedBox(
              height: 65,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(0, Icons.grid_view_rounded, "Dashboard"),
                  _buildNavItem(1, Icons.account_balance_wallet_rounded, "Finances"),
                  // Center empty space for the floating action button
                  const SizedBox(width: 50),
                  _buildNavItem(2, Icons.analytics_rounded, "Budgets"),
                  _buildNavItem(3, Icons.person_rounded, "Profil"),
                ],
              ),
            ),
          ),

          // Central Floating action button "+"
          Positioned(
            top: 0,
            left: size.width / 2 - 28,
            child: GestureDetector(
              onTap: widget.onAddTap,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                  size: 32,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = widget.currentIndex == index;
    final activeColor = AppColors.primary;
    final inactiveColor = Theme.of(context).brightness == Brightness.dark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => widget.onTap(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.2 : 1.0,
              duration: const Duration(milliseconds: 200),
              child: Icon(
                icon,
                color: isSelected ? activeColor : inactiveColor,
                size: 26,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? activeColor : inactiveColor,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}

// Background painter that draws the notched shape for the central button
class NavBarBackgroundPainter extends CustomPainter {
  final Color backgroundColor;
  final Color borderColor;

  NavBarBackgroundPainter({
    required this.backgroundColor,
    required this.borderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final path = Path();
    final w = size.width;
    final h = size.height;

    // Radius for the outer capsule
    const r = 30.0;
    // Notch dimensions
    const notchW = 75.0;
    const notchH = 32.0;

    // Start painting from top left corner (after the rounded radius)
    path.moveTo(r, 0);
    
    // Smooth notch in the center
    final mid = w / 2;
    path.lineTo(mid - notchW / 2 - 10, 0);
    path.cubicTo(
      mid - notchW / 2, 0,
      mid - notchW / 2 + 5, notchH,
      mid, notchH,
    );
    path.cubicTo(
      mid + notchW / 2 - 5, notchH,
      mid + notchW / 2, 0,
      mid + notchW / 2 + 10, 0,
    );

    // Right straight line to corner
    path.lineTo(w - r, 0);
    
    // Top right corner
    path.arcToPoint(Offset(w, r), radius: const Radius.circular(r), rotation: 90);
    
    // Right side line
    path.lineTo(w, h - r);
    
    // Bottom right corner
    path.arcToPoint(Offset(w - r, h), radius: const Radius.circular(r), rotation: 90);
    
    // Bottom line
    path.lineTo(r, h);
    
    // Bottom left corner
    path.arcToPoint(Offset(0, h - r), radius: const Radius.circular(r), rotation: 90);
    
    // Left side line
    path.lineTo(0, r);
    
    // Top left corner
    path.arcToPoint(Offset(r, 0), radius: const Radius.circular(r), rotation: 90);

    path.close();

    canvas.drawPath(path, paint);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Indicator painter that paints a sliding capsule background indicator or dot under the selected tab
class NavBarIndicatorPainter extends CustomPainter {
  final double activeIndex;
  final Color indicatorColor;

  NavBarIndicatorPainter({
    required this.activeIndex,
    required this.indicatorColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 5 positions including the empty center space
    // Tab indices map as: 0, 1, (2 is center empty space), 3, 4
    double targetPosIndex = activeIndex;
    if (activeIndex >= 2) {
      targetPosIndex = activeIndex + 1; // skip center space
    }

    final paint = Paint()
      ..color = indicatorColor.withOpacity(0.12)
      ..style = PaintingStyle.fill;

    final glowPaint = Paint()
      ..color = indicatorColor.withOpacity(0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final w = size.width;
    final itemWidth = w / 5;
    
    // Calculate central X for active tab position
    final centerX = (itemWidth * targetPosIndex) + (itemWidth / 2);
    const indicatorW = 55.0;
    const indicatorH = 45.0;
    final startY = (size.height - indicatorH) / 2;

    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(centerX - indicatorW / 2, startY, indicatorW, indicatorH),
      const Radius.circular(16),
    );

    // Draw background highlight
    canvas.drawRRect(rect, paint);

    // Draw active bottom bar underline glow
    final glowRect = Rect.fromLTWH(centerX - 15, size.height - 4, 30, 3);
    canvas.drawRect(glowRect, glowPaint);
    
    final accentPaint = Paint()
      ..color = indicatorColor
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(glowRect, const Radius.circular(1.5)),
      accentPaint,
    );
  }

  @override
  bool shouldRepaint(covariant NavBarIndicatorPainter oldDelegate) {
    return oldDelegate.activeIndex != activeIndex ||
        oldDelegate.indicatorColor != indicatorColor;
  }
}
