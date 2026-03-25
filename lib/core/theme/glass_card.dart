import 'dart:ui';
import 'package:flutter/material.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final double blur;
  final double opacity;
  final EdgeInsetsGeometry? padding;

  const GlassCard({
    Key? key,
    required this.child,
    this.width,
    this.height,
    this.blur = 15.0, // درجة الضبابية
    this.opacity = 0.1, // درجة شفافية اللون الأساسي
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      // حواف ناعمة جداً ومريحة للعين
      borderRadius: BorderRadius.circular(24.0),
      child: BackdropFilter(
        // تأثير التغبيش (Blur) على اللي ورا الكارت
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          width: width,
          height: height,
          padding: padding ?? const EdgeInsets.all(20.0),
          decoration: BoxDecoration(
            // لون أبيض شفاف جداً يدي إحساس الزجاج
            color: Colors.white.withOpacity(opacity),
            borderRadius: BorderRadius.circular(24.0),
            // إطار خفيف جداً (Neon/Glass edge)
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 1.5,
            ),
            // ظل ناعم عشان يفصل الكارت عن الخلفية
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                spreadRadius: -5,
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}