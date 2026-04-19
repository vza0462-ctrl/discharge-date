import 'package:flutter/material.dart';

import '../../core/config/ad_config.dart';

class AdPlaceholder extends StatelessWidget {
  const AdPlaceholder({super.key, this.height = 72});

  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;

    // TODO: Replace this widget with a BannerAd widget from google_mobile_ads.
    return Container(
      height: height,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: onSurface.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.ads_click, color: theme.colorScheme.secondary, size: 20),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              AdConfig.adsEnabled
                  ? 'Banner ad area'
                  : 'Banner ad placeholder - ads off',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: onSurface.withValues(alpha: 0.72),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
