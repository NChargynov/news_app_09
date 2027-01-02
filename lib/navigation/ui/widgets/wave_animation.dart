import 'dart:ui' as ui;

import 'package:flutter/material.dart';

class WaveAnimation extends StatefulWidget {
  const WaveAnimation({super.key, required this.raised});

  final bool raised;

  @override
  State<WaveAnimation> createState() => _WaveAnimationState();
}

class _WaveAnimationState extends State<WaveAnimation> {
  ui.FragmentShader? _shader;

  @override
  void initState() {
    super.initState();
    ui.FragmentProgram.fromAsset('shaders/wave.frag').then((program) {
      if (mounted) setState(() => _shader = program.fragmentShader());
    });
  }

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shader = _shader;
    if (shader == null) return const SizedBox(height: 80);

    return TweenAnimationBuilder<double>(
      tween: Tween(end: widget.raised ? 1.0 : 0.0),
      duration: const Duration(milliseconds: 800),
      builder: (context, progress, child) => ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (bounds) => shader
          ..setFloat(0, bounds.width) // uSize.x
          ..setFloat(1, bounds.height) // uSize.y
          ..setFloat(2, progress), // uProgress
        child: child,
      ),
      child: Container(
        width: 280,
        height: 80,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}
