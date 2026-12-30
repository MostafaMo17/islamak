import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_colors.dart';
import 'package:sakina/core/theme/app_tokens.dart';

/// Continues the lapis launch screen of Android for a moment and fades into
/// whatever the app shows first. Once per launch.
class LaunchCurtain extends StatefulWidget {
  const LaunchCurtain({required this.child, super.key});

  final Widget child;

  @override
  State<LaunchCurtain> createState() => _LaunchCurtainState();
}

class _LaunchCurtainState extends State<LaunchCurtain>
    with SingleTickerProviderStateMixin {
  late final AnimationController _opacity = AnimationController(
    vsync: this,
    value: 1,
    duration: const Duration(milliseconds: 500),
  );
  late final CurvedAnimation _eased = CurvedAnimation(
    parent: _opacity,
    curve: AppMotion.curve,
  );
  bool _isOpen = false;

  @override
  void initState() {
    super.initState();
    _opacity.reverse().whenComplete(() {
      if (mounted) setState(() => _isOpen = true);
    });
  }

  @override
  void dispose() {
    _eased.dispose();
    _opacity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      textDirection: TextDirection.rtl,
      fit: StackFit.expand,
      children: [
        widget.child,
        if (!_isOpen)
          IgnorePointer(
            child: FadeTransition(
              opacity: _eased,
              child: const ColoredBox(color: AppColors.lightPrimary),
            ),
          ),
      ],
    );
  }
}
