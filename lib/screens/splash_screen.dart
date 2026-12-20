import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../widgets/common/samanatt_brand_logo.dart';
import 'app_entry_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    _scaleAnimation = Tween<double>(
      begin: AppSizes.splashScaleStart,
      end: AppSizes.splashScaleEnd,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
    _navigateToApp();
  }

  Future<void> _navigateToApp() async {
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    if (!mounted) {
      return;
    }

    await Navigator.of(context).pushReplacement<void, void>(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (context, animation, secondaryAnimation) =>
            const AppEntryScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.tealProfond,
        body: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: -AppSizes.paddingXXL,
              right: -AppSizes.paddingXXL,
              child: Container(
                width: AppSizes.authHeaderCircleLargeSize,
                height: AppSizes.authHeaderCircleLargeSize,
                decoration: BoxDecoration(
                  color: AppColors.white06,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.white18,
                    width: AppSizes.authHeaderCircleBorderWidth,
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -AppSizes.paddingXXL,
              left: -AppSizes.paddingXXL,
              child: Container(
                width: AppSizes.authHeaderCircleSmallSize,
                height: AppSizes.authHeaderCircleSmallSize,
                decoration: BoxDecoration(
                  color: AppColors.white06,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.authHeaderCircleBorder,
                    width: AppSizes.authHeaderCircleBorderWidth,
                  ),
                ),
              ),
            ),
            Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SamanattBrandLogo(
                        height: AppSizes.splashBrandLogoHeight,
                        lightText: true,
                      ),
                      const SizedBox(height: AppSizes.paddingM),
                      const Text(
                        'Vos tontines, en toute confiance',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.white70,
                          fontSize: AppSizes.fontBody,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: AppSizes.paddingXXL,
              left: 0,
              right: 0,
              child: Center(
                child: SizedBox(
                  width: AppSizes.splashIndicatorSize,
                  height: AppSizes.splashIndicatorSize,
                  child: const CircularProgressIndicator(
                    strokeWidth: AppSizes.splashIndicatorStrokeWidth,
                    color: AppColors.orSoleil,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
