import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../theme/app_colors.dart';
import '../../navigation/route_names.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _setupKey = 'setup_complete';

  static const List<String> _loadingStages = [
    'Loading application',
    'Checking permissions',
    'Checking storage',
    'Initializing workspace',
    'Checking available modules',
  ];

  int _currentStage = 0;
  Timer? _stageTimer;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _startLoadingSequence();
  }

  void _startLoadingSequence() {
    _stageTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_currentStage < _loadingStages.length - 1) {
        setState(() => _currentStage++);
      } else {
        timer.cancel();
        _navigateToNextScreen();
      }
    });
  }

  Future<void> _navigateToNextScreen() async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    final prefs = await SharedPreferences.getInstance();
    final setupComplete = prefs.getBool(_setupKey) ?? false;

    if (!mounted) return;

    final targetRoute =
        setupComplete ? RouteNames.dashboard : RouteNames.setup;

    Navigator.of(context).pushReplacementNamed(targetRoute);
  }

  @override
  void dispose() {
    _stageTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.voidBlack,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 3),
            _buildCenterContent(),
            const Spacer(flex: 2),
            _buildLoadingSection(),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterContent() {
    return Column(
      children: [
        Text(
          'OFFLINE LAB',
          style: TextStyle(
            color: AppColors.textWhite,
            fontSize: 36,
            fontWeight: FontWeight.w800,
            letterSpacing: 3.0,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'ANDROID GAME CONVERSION PLATFORM',
          style: TextStyle(
            color: AppColors.cyan,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 2.0,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          FadeTransition(
            opacity: _pulseAnimation,
            child: Text(
              'INITIALIZING SYSTEM...',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                letterSpacing: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: 200,
            child: LinearProgressIndicator(
              value: (_currentStage + 1) / _loadingStages.length,
              backgroundColor: AppColors.panelLight,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primaryBlue,
              ),
              minHeight: 3,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 20,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.3),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: Text(
                _loadingStages[_currentStage],
                key: ValueKey<int>(_currentStage),
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontFamily: 'JetBrainsMono',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}