import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Routing/AppRoutes.dart';
import '../Utils/ThemeConstant.dart';
import 'AppTheme.dart';
import 'CustomNavigator.dart';


class InformationSubmitConfirmation extends StatefulWidget {
  const InformationSubmitConfirmation({super.key});

  @override
  State<InformationSubmitConfirmation> createState() => _InformationSubmitConfirmationState();
}

class _InformationSubmitConfirmationState extends State<InformationSubmitConfirmation> with TickerProviderStateMixin {

  late AnimationController _bounceController;
  late AnimationController _scaleController;
  late AnimationController _textController;

  late Animation<double> _bounceAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _textFadeAnimation;
  late Animation<Offset> _textSlideAnimation;

  @override
  void initState() {
    super.initState();

    // Bounce animation controller for the icon
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Scale animation controller for initial appearance
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    // Text animation controller
    _textController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Bounce animation with elastic curve
    _bounceAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _bounceController,
      curve: Curves.elasticOut,
    ));

    // Scale animation for smooth appearance
    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.bounceOut,
    ));

    // Text fade animation
    _textFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _textController,
      curve: Curves.easeInOut,
    ));

    // Text slide animation
    _textSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _textController,
      curve: Curves.easeOutCubic,
    ));

    // Start animations in sequence
    _startAnimations();

    // Navigate after delay
    WidgetsBinding.instance.addPostFrameCallback((_){
      Future.delayed(const Duration(milliseconds: 3000), () {
        CustomNavigator.pushReplace(Routes.HOME);
      });
    });
  }

  void _startAnimations() async {
    // Start scale animation first
    await _scaleController.forward();
    // Then start bounce animation and text animation simultaneously
    _bounceController.forward();
    await Future.delayed(const Duration(milliseconds: 300));
    _textController.forward();
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _scaleController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 54),

          // Animated Icon Container
          AnimatedBuilder(
            animation: Listenable.merge([_bounceAnimation, _scaleAnimation]),
            builder: (context, child) {
              return Transform.scale(
                scale: _scaleAnimation.value,
                child: Transform.translate(
                  offset: Offset(0, -20 * _bounceAnimation.value),
                  child: Container(
                    height: 84,
                    width: 84,
                    decoration: const BoxDecoration(
                      color: Color(0xFF45A049),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),
              );
            },
          ),

          // const SizedBox(height: 16),

          // Animated Text Section
          AnimatedBuilder(
            animation: Listenable.merge([_textFadeAnimation, _textSlideAnimation]),
            builder: (context, child) {
              return SlideTransition(
                position: _textSlideAnimation,
                child: FadeTransition(
                  opacity: _textFadeAnimation,
                  child: Column(
                    children: [
                      Text(
                        "Thank You!",
                        style: AppTheme.textThemeV2.titleMedium!.copyWith(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          height: 36/28,
                          color: ThemeConstant.COLOR_HEADING,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: Container(
                          width: Get.width * 0.8,
                          child: Text(
                            "Your information has been submitted successfully.",
                            textAlign: TextAlign.center,
                            style: AppTheme.textThemeV2.titleMedium!.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.w400,
                              height: 28/18,
                              color: ThemeConstant.COLOR_TEXT_BODY,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}