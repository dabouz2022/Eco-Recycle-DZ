import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

class AnimatedBackground extends StatefulWidget {
  final Widget child;
  const AnimatedBackground({super.key, required this.child});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Color?> _color1;
  late Animation<Color?> _color2;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    // Define gradients based on theme
    final Color color1Start =
        isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF5F5F5);
    final Color color1End =
        isDark ? const Color(0xFF121212) : const Color(0xFFE8F5E9);

    final Color color2Start =
        isDark ? const Color(0xFF2C3E50) : const Color(0xFFFFFFFF);
    final Color color2End =
        isDark ? const Color(0xFF000000) : const Color(0xFFE0F2F1);

    _color1 =
        ColorTween(begin: color1Start, end: color1End).animate(_controller);
    _color2 =
        ColorTween(begin: color2Start, end: color2End).animate(_controller);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _color1.value ?? color1Start,
                _color2.value ?? color2Start,
              ],
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}
