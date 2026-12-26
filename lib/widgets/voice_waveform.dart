import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Animated audio waveform used by TTS Read-Aloud and Voice Command recording.
class VoiceWaveform extends StatefulWidget {
  const VoiceWaveform({
    super.key,
    required this.active,
    this.progress = 0.0,
    this.barCount = 24,
    this.height = 24,
    this.intensity = 0.65,
  });

  final bool active;
  final double progress;
  final int barCount;
  final double height;
  final double intensity;

  @override
  State<VoiceWaveform> createState() => _VoiceWaveformState();
}

class _VoiceWaveformState extends State<VoiceWaveform>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void initState() {
    super.initState();
    if (widget.active) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant VoiceWaveform oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.active && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(widget.barCount, (i) {
              final ratio = widget.barCount <= 1 ? 0.0 : i / (widget.barCount - 1);
              final wave = widget.active
                  ? (0.35 +
                      0.65 *
                          ((math.sin(
                                    (_controller.value * 2 * math.pi) +
                                        (i * 0.65),
                                  ) +
                                  1) /
                              2))
                  : (0.22 + 0.55 * (math.sin(i * 0.9).abs()));

              final barH = (widget.height *
                      wave *
                      (widget.active ? (0.55 + widget.intensity * 0.45) : 0.72))
                  .clamp(3.0, widget.height);

              final isPlayed = widget.progress > 0 && ratio <= widget.progress;
              final barColor = Color.lerp(
                const Color(0xFF6366F1),
                ratio > 0.6 ? const Color(0xFF2DD4BF) : const Color(0xFF8B5CF6),
                ratio,
              )!;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 100),
                width: 2.8,
                height: barH,
                decoration: BoxDecoration(
                  color: (widget.active || isPlayed)
                      ? barColor
                      : const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
