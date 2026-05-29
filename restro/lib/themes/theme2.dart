// @author Saksham Nirula
import 'package:flutter/material.dart';
import 'dart:math' as math;

// ============================================================================
// ANIMATED BACKGROUND WIDGET
// ============================================================================
class AnimatedGradientBackground extends StatefulWidget {
  final Widget child;
  
  const AnimatedGradientBackground({
    Key? key,
    required this.child,
  }) : super(key: key);

  @override
  State<AnimatedGradientBackground> createState() => _AnimatedGradientBackgroundState();
}

class _AnimatedGradientBackgroundState extends State<AnimatedGradientBackground>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _particleController;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat();
    
    _particleController = AnimationController(
      duration: const Duration(seconds: 25),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Animated bright gradient background
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.lerp(
                      const Color(0xFFFFF0F5),
                      const Color(0xFFFFE4EC),
                      (_controller.value * 2) % 1,
                    )!,
                    Color.lerp(
                      const Color(0xFFE8F8F5),
                      const Color(0xFFD5F4E6),
                      (_controller.value * 2.5) % 1,
                    )!,
                    Color.lerp(
                      const Color(0xFFFFFAE6),
                      const Color(0xFFFFF4D6),
                      (_controller.value * 3) % 1,
                    )!,
                  ],
                  stops: [
                    0.15 + math.sin(_controller.value * math.pi * 2) * 0.15,
                    0.5,
                    0.85 + math.cos(_controller.value * math.pi * 2) * 0.15,
                  ],
                ),
              ),
            );
          },
        ),
        // Floating particles
        AnimatedBuilder(
          animation: _particleController,
          builder: (context, child) {
            return CustomPaint(
              painter: ParticlePainter(_particleController.value),
              size: Size.infinite,
            );
          },
        ),
        // Radial overlay
        Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topRight,
              radius: 1.8,
              colors: [
                Colors.white.withOpacity(0.4),
                Colors.white.withOpacity(0.0),
              ],
            ),
          ),
        ),
        // Content
        widget.child,
      ],
    );
  }
}

class ParticlePainter extends CustomPainter {
  final double animation;
  
  ParticlePainter(this.animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < 18; i++) {
      final seed = i * 0.1;
      final x = size.width * ((seed + animation * 0.25) % 1);
      final y = size.height * ((seed * 1.5 + animation * 0.15) % 1);
      final radius = 35 + math.sin(animation * math.pi * 2 + seed) * 25;
      
      paint.color = [
        const Color(0xFFFF6B6B).withOpacity(0.1),
        const Color(0xFF4ECDC4).withOpacity(0.1),
        const Color(0xFFFFBE0B).withOpacity(0.08),
      ][i % 3];
      
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(ParticlePainter oldDelegate) => true;
}

// ============================================================================
// THEME
// ============================================================================
final ThemeData appTheme2 = ThemeData(
  brightness: Brightness.light,
  useMaterial3: true,

  colorScheme: const ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFFFF6B6B),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFFFE5E5),
    onPrimaryContainer: Color(0xFFD72638),
    secondary: Color(0xFF4ECDC4),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFE0F7F6),
    onSecondaryContainer: Color(0xFF2E8B87),
    tertiary: Color(0xFFFFBE0B),
    onTertiary: Color(0xFF1A1A1A),
    tertiaryContainer: Color(0xFFFFF4D9),
    onTertiaryContainer: Color(0xFFFF8C00),
    error: Color(0xFFFF5252),
    onError: Colors.white,
    background: Colors.transparent,
    onBackground: Color(0xFF1A1A1A),
    surface: Colors.white,
    onSurface: Color.fromARGB(255, 0, 0, 0),
    surfaceVariant: Color(0xFFF5F5F5),
    onSurfaceVariant: Color(0xFF666666),
    outline: Color(0xFFE0E0E0),
    shadow: Color(0x1A000000),
  ),

  scaffoldBackgroundColor: Colors.transparent,

  appBarTheme: AppBarTheme(
    backgroundColor: Colors.white.withOpacity(0.9),
    foregroundColor: const Color(0xFF1A1A1A),
    elevation: 0,
    scrolledUnderElevation: 2,
    shadowColor: const Color(0x0F000000),
    titleTextStyle: const TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      color: Color(0xFF1A1A1A),
      letterSpacing: -0.5,
    ),
    iconTheme: const IconThemeData(
      color: Color(0xFF1A1A1A),
      size: 24,
    ),
  ),

  textTheme: const TextTheme(
    displayLarge: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w800,
      color: Color(0xFF1A1A1A),
      letterSpacing: -1,
    ),
    displayMedium: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      color: Color(0xFF1A1A1A),
      letterSpacing: -0.8,
    ),
    titleLarge: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: Color(0xFF1A1A1A),
      letterSpacing: -0.5,
    ),
    titleMedium: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: Color(0xFF1A1A1A),
      letterSpacing: -0.3,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      color: Color(0xFF2D2D2D),
      fontWeight: FontWeight.w500,
      letterSpacing: 0.15,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      color: Color(0xFF4A4A4A),
      fontWeight: FontWeight.w400,
      letterSpacing: 0.25,
    ),
    labelLarge: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: Color(0xFF1A1A1A),
      letterSpacing: 0.1,
    ),
  ),

  expansionTileTheme: ExpansionTileThemeData(
    backgroundColor: Colors.white.withOpacity(0.85),
    collapsedBackgroundColor: Colors.white.withOpacity(0.85),
    textColor: const Color(0xFF1A1A1A),
    collapsedTextColor: const Color(0xFF1A1A1A),
    iconColor: const Color(0xFFFF6B6B),
    collapsedIconColor: const Color(0xFF4ECDC4),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: Color(0xFFE8E8E8), width: 1),
    ),
    collapsedShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: Color(0xFFE8E8E8), width: 1),
    ),
  ),

  listTileTheme: ListTileThemeData(
    tileColor: Colors.white.withOpacity(0.8),
    textColor: const Color(0xFF1A1A1A),
    iconColor: const Color(0xFFFF6B6B),
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
  ),

  bottomNavigationBarTheme: BottomNavigationBarThemeData(
    backgroundColor: Colors.white.withOpacity(0.95),
    selectedItemColor: const Color(0xFFFF6B6B),
    unselectedItemColor: const Color(0xFF9E9E9E),
    type: BottomNavigationBarType.fixed,
    elevation: 8,
    selectedLabelStyle: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.4,
    ),
    unselectedLabelStyle: const TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.3,
    ),
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFFFF6B6B),
      foregroundColor: Colors.white,
      elevation: 4,
      shadowColor: const Color(0x40FF6B6B),
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      textStyle: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
  ),

  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: const Color(0xFFFF6B6B),
      side: const BorderSide(color: Color(0xFFFF6B6B), width: 2),
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      textStyle: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
  ),

  cardTheme: CardThemeData(
    color: Colors.white.withOpacity(0.9),
    shadowColor: const Color(0x12000000),
    elevation: 6,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
    ),
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  ),

  chipTheme: ChipThemeData(
    backgroundColor: const Color(0xFFFFE5E5),
    selectedColor: const Color(0xFFFF6B6B),
    labelStyle: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: Color(0xFFD72638),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  ),

  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: Color(0xFF4ECDC4),
    foregroundColor: Colors.white,
    elevation: 8,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
    ),
  ),

  dividerTheme: const DividerThemeData(
    color: Color(0xFFE8E8E8),
    thickness: 1,
    space: 24,
  ),

  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white.withOpacity(0.8),
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 1.5),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 1.5),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFFFF6B6B), width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFFFF5252), width: 1.5),
    ),
    labelStyle: const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: Color(0xFF666666),
    ),
  ),

  switchTheme: SwitchThemeData(
    thumbColor: MaterialStateProperty.resolveWith((states) {
      if (states.contains(MaterialState.selected)) {
        return Colors.white;
      }
      return const Color(0xFFBDBDBD);
    }),
    trackColor: MaterialStateProperty.resolveWith((states) {
      if (states.contains(MaterialState.selected)) {
        return const Color(0xFF4ECDC4);
      }
      return const Color(0xFFE0E0E0);
    }),
  ),

  progressIndicatorTheme: const ProgressIndicatorThemeData(
    color: Color(0xFFFF6B6B),
    linearTrackColor: Color(0xFFFFE5E5),
    circularTrackColor: Color(0xFFFFE5E5),
  ),

  snackBarTheme: SnackBarThemeData(
    backgroundColor: const Color(0xFF1A1A1A),
    contentTextStyle: const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: Colors.white,
    ),
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  ),
);