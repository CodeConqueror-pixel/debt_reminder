import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';

/// Clean Material 3 business card with consistent directional padding and
/// optional tap interaction.
class AppCard extends StatelessWidget {
  /// Creates an [AppCard].
  const AppCard({
    super.key,
    required this.child,
    this.padding = AppSpacing.cardPadding,
    this.onTap,
    this.backgroundColor,
  });

  /// Content displayed inside the card.
  final Widget child;

  /// Directional inner padding; defaults to [AppSpacing.cardPadding].
  final EdgeInsetsGeometry padding;

  /// Optional tap callback wrapping the card in an accessible [InkWell].
  final VoidCallback? onTap;

  /// Optional background color override.
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);

    return Card(
      color: backgroundColor,
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}
