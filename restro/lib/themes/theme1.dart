// @author Saksham Nirula
import 'package:flutter/material.dart';
import 'dart:math' as math;

// ============================================================================
// UNIQUE ANIMATED BACKGROUND - Sunset Wave Pattern
// ============================================================================
class AnimatedSunsetBackground extends StatefulWidget {
  final Widget child;
  
  const AnimatedSunsetBackground({
    Key? key,
    required this.child,
  }) : super(key: key);

  @override
  State<AnimatedSunsetBackground> createState() => _AnimatedSunsetBackgroundState();
}

class _AnimatedSunsetBackgroundState extends State<AnimatedSunsetBackground>
    with TickerProviderStateMixin {
  late AnimationController _waveController;
  late AnimationController _sunController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();
    
    _sunController = AnimationController(
      duration: const Duration(seconds: 15),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _waveController.dispose();
    _sunController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base gradient
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFFFF5E6), // Light cream
                Color(0xFFFFEBD6), // Peachy
                Color(0xFFFFE0C2), // Warm orange
              ],
            ),
          ),
        ),
        // Animated waves
        AnimatedBuilder(
          animation: _waveController,
          builder: (context, child) {
            return CustomPaint(
              painter: WavePainter(_waveController.value),
              size: Size.infinite,
            );
          },
        ),
        // Animated sun rays
        AnimatedBuilder(
          animation: _sunController,
          builder: (context, child) {
            return CustomPaint(
              painter: SunRaysPainter(_sunController.value),
              size: Size.infinite,
            );
          },
        ),
        // Content
        widget.child,
      ],
    );
  }
}

class WavePainter extends CustomPainter {
  final double animation;
  
  WavePainter(this.animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill;

    // Wave 1 - Orange
    paint.color = const Color(0xFFFF8C42).withOpacity(0.15);
    _drawWave(canvas, size, animation, 0, 60, paint);

    // Wave 2 - Yellow
    paint.color = const Color(0xFFFFC857).withOpacity(0.12);
    _drawWave(canvas, size, animation, 0.3, 80, paint);

    // Wave 3 - Light orange
    paint.color = const Color(0xFFFFB366).withOpacity(0.1);
    _drawWave(canvas, size, animation, 0.6, 100, paint);
  }

  void _drawWave(Canvas canvas, Size size, double anim, double offset, double height, Paint paint) {
    final path = Path();
    final waveHeight = height;
    final waveLength = size.width / 2;

    path.moveTo(0, size.height);
    
    for (double i = 0; i <= size.width; i++) {
      final x = i;
      final y = size.height - waveHeight + 
          math.sin((i / waveLength * 2 * math.pi) + (anim + offset) * 2 * math.pi) * 30;
      path.lineTo(x, y);
    }
    
    path.lineTo(size.width, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(WavePainter oldDelegate) => true;
}

class SunRaysPainter extends CustomPainter {
  final double animation;
  
  SunRaysPainter(this.animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill;

    // Floating circles (sun sparkles)
    for (int i = 0; i < 12; i++) {
      final seed = i * 0.15;
      final x = size.width * ((seed * 1.3 + animation * 0.2) % 1);
      final y = size.height * ((seed * 0.8 + animation * 0.15) % 1);
      final radius = 20 + math.sin(animation * math.pi * 2 + seed) * 15;
      
      paint.color = [
        const Color(0xFFFF8C42).withOpacity(0.08),
        const Color(0xFFFFC857).withOpacity(0.06),
        const Color(0xFFFFB366).withOpacity(0.07),
      ][i % 3];
      
      canvas.drawCircle(Offset(x, y), radius, paint);
    }

    // Radial sun glow in top-right
    final sunGradient = RadialGradient(
      center: Alignment.topRight,
      radius: 0.8,
      colors: [
        const Color(0xFFFFC857).withOpacity(0.15),
        Colors.transparent,
      ],
    );

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    paint.shader = sunGradient.createShader(rect);
    canvas.drawRect(rect, paint);
  }

  @override
  bool shouldRepaint(SunRaysPainter oldDelegate) => true;
}

// ============================================================================
// THEME
// ============================================================================
final ThemeData appTheme1 = ThemeData(
  useMaterial3: true,

  colorScheme: const ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFFFF8C42),
    onPrimary: Colors.white,
    secondary: Color(0xFFFFC857),
    onSecondary: Colors.black,
    error: Color(0xFFE57373),
    onError: Colors.white,
    background: Colors.transparent,
    onBackground: Colors.black87,
    surface: Colors.white,
    onSurface: Colors.black87,
    surfaceVariant: Color(0xFFFFF8E7),
    onSurfaceVariant: Color.fromARGB(255, 96, 95, 95),
    surfaceContainerHighest: Color(0xFFFFF8E7),
    surfaceContainerHigh: Color(0xFFFFF8E7),
    surfaceContainer: Color(0xFFFFF8E7),
    surfaceContainerLow: Color(0xFFFFF8E7),
    surfaceContainerLowest: Color(0xFFFFF8E7),
    primaryContainer: Color(0xFFFFE3C2),
  ),

  scaffoldBackgroundColor: Colors.transparent,

  appBarTheme: AppBarTheme(
    backgroundColor: const Color(0xFFFF8C42).withOpacity(0.95),
    foregroundColor: Colors.white,
    elevation: 0,
    scrolledUnderElevation: 4,
    centerTitle: true,
    titleTextStyle: const TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.bold,
      color: Colors.white,
      letterSpacing: 0.5,
    ),
  ),

  textTheme: const TextTheme(
    bodyLarge: TextStyle(
      fontSize: 18,
      color: Colors.black87,
      fontWeight: FontWeight.w500,
    ),
    bodyMedium: TextStyle(
      fontSize: 16,
      color: Colors.black87,
    ),
    titleLarge: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: Color(0xFFFF8C42),
      letterSpacing: -0.5,
    ),
    titleMedium: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: Color(0xFFFF8C42),
      letterSpacing: -0.3,
    ),
    labelLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
      color: Color(0xFFFF8C42),
    ),
  ),

  cardTheme: CardThemeData(
    color: Colors.white.withOpacity(0.92),
    surfaceTintColor: Colors.transparent,
    elevation: 6,
    shadowColor: const Color(0x15FF8C42),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(20)),
    ),
    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  ),

  bottomNavigationBarTheme: BottomNavigationBarThemeData(
    backgroundColor: Colors.white.withOpacity(0.95),
    selectedItemColor: const Color(0xFFFF8C42),
    unselectedItemColor: Colors.grey,
    type: BottomNavigationBarType.fixed,
    showUnselectedLabels: true,
    elevation: 12,
    selectedLabelStyle: const TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 12,
    ),
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFFFF8C42),
      foregroundColor: Colors.white,
      elevation: 4,
      shadowColor: const Color(0x40FF8C42),
      textStyle: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.5,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      minimumSize: const Size(double.infinity, 54),
    ),
  ),

  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: Color(0xFFFFC857),
    foregroundColor: Colors.black,
    elevation: 8,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(18)),
    ),
  ),

  listTileTheme: ListTileThemeData(
    textColor: Colors.black,
    iconColor: Colors.black87,
    tileColor: Colors.white.withOpacity(0.85),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  ),

  expansionTileTheme: ExpansionTileThemeData(
    backgroundColor: Colors.white.withOpacity(0.85),
    collapsedBackgroundColor: Colors.white.withOpacity(0.85),
    textColor: Colors.black,
    collapsedTextColor: Colors.black,
    iconColor: const Color(0xFFFF8C42),
    collapsedIconColor: const Color(0xFFFF8C42),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
    collapsedShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
  ),

  iconTheme: const IconThemeData(
    color: Color(0xFFFF8C42),
    size: 24,
  ),

  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white.withOpacity(0.9),
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFFFFE3C2), width: 2),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFFFFE3C2), width: 2),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFFFF8C42), width: 2.5),
    ),
  ),

  dividerTheme: const DividerThemeData(
    color: Color(0xFFFFE3C2),
    thickness: 1,
    space: 20,
  ),
);