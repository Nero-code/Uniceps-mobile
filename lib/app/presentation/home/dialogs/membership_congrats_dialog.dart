import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:uniceps/app/domain/classes/account_entities/membership.dart';
import 'package:uniceps/l10n/app_localizations.dart';

class MembershipCongratsDialog extends StatefulWidget {
  const MembershipCongratsDialog({super.key, required this.membership});
  final Membership membership;

  @override
  State<MembershipCongratsDialog> createState() => _MembershipCongratsDialogState();
}

class _MembershipCongratsDialogState extends State<MembershipCongratsDialog> with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final AnimationController _pulseController;

  // Badge Animations
  late final Animation<double> _badgeScale;
  late final Animation<double> _badgeRotation;
  late final Animation<double> _pulseAnimation;

  // Content Animations
  late final Animation<double> _contentFade;
  late final Animation<Offset> _contentSlide;

  // Button Animation
  late final Animation<double> _buttonScale;

  @override
  void initState() {
    super.initState();

    // Entrance Controller
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

    // Continuous Pulse Controller
    _pulseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));

    // 1. Energetic badge pop-in with snappy overshoot
    _badgeScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
    );

    // 2. Playful icon rotation wobble (-15 deg to 0 deg)
    _badgeRotation = Tween<double>(begin: -0.12, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.65, curve: Curves.elasticOut),
      ),
    );

    // 3. Repeating pulse effect (scaling between 1.0x and 1.08x)
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.08,
    ).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));

    // 4. Content slide up & fade
    _contentFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.3, 0.75, curve: Curves.easeOut),
    );

    _contentSlide = Tween<Offset>(begin: const Offset(0, 0.25), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 0.8, curve: Curves.easeOutBack),
      ),
    );

    // 5. Bouncy pop-in for the primary button
    _buttonScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.55, 1.0, curve: Curves.elasticOut),
    );

    // Start entrance animation, then start continuous pulse
    _controller.forward().then((_) {
      if (mounted) {
        _pulseController.repeat(reverse: true);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = AppLocalizations.of(context)!;
    final membership = widget.membership;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 12,
      clipBehavior: Clip.antiAlias,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 380),
        decoration: BoxDecoration(color: theme.dialogTheme.backgroundColor, borderRadius: BorderRadius.circular(24)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header Banner with Animated FontAwesome Badge
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 32),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.amber.shade700, Colors.amber.shade400, Colors.amber.shade600],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: AnimatedBuilder(
                animation: Listenable.merge([_controller, _pulseController]),
                builder: (context, child) {
                  final combinedScale = _badgeScale.value * _pulseAnimation.value;
                  return Transform.scale(
                    scale: combinedScale,
                    child: Transform.rotate(angle: _badgeRotation.value, child: child),
                  );
                },
                child: Center(
                  child: Container(
                    width: 92,
                    height: 92,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 20,
                          spreadRadius: 3,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: FaIcon(
                      membership.isGift ? FontAwesomeIcons.gift : FontAwesomeIcons.crown,
                      color: Colors.amber.shade800,
                      size: 46,
                    ),
                  ),
                ),
              ),
            ),

            // Animated Dialog Body
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: SlideTransition(
                position: _contentSlide,
                child: FadeTransition(
                  opacity: _contentFade,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        locale.congrats,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.bodyLarge?.color,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),

                      // Plan Name Chip
                      if (membership.planName.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.amber.shade400.withValues(alpha: 0.6)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FaIcon(FontAwesomeIcons.solidStar, size: 14, color: Colors.amber.shade800),
                              const SizedBox(width: 8),
                              Text(
                                membership.planName.toUpperCase(),
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: Colors.amber.shade900,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ],
                          ),
                        ),

                      Text(
                        locale.congratsContent,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.8),
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Energetic Bouncy Button
                      ScaleTransition(
                        scale: _buttonScale,
                        child: SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber.shade700,
                              foregroundColor: Colors.white,
                              elevation: 3,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              locale.great,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                            ),
                          ),
                        ),
                      ),
                    ],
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
