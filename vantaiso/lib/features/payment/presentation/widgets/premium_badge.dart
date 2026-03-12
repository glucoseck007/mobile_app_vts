import 'package:flutter/material.dart';

/// Badge hiển thị Premium
class PremiumBadge extends StatelessWidget {
  final double size;
  final bool showText;

  const PremiumBadge({super.key, this.size = 20, this.showText = false});

  @override
  Widget build(BuildContext context) {
    if (showText) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.workspace_premium, size: size, color: Colors.white),
            const SizedBox(width: 4),
            const Text(
              'PREMIUM',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    return Icon(
      Icons.workspace_premium,
      size: size,
      color: const Color(0xFFFFD700),
    );
  }
}

/// Icon khóa cho tính năng Premium
class PremiumLockIcon extends StatelessWidget {
  final double size;
  final VoidCallback? onTap;

  const PremiumLockIcon({super.key, this.size = 20, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
          ),
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.lock, size: size, color: Colors.white),
      ),
    );
  }
}

/// Card wrapper cho tính năng Premium (có overlay nếu locked)
class PremiumFeatureCard extends StatelessWidget {
  final Widget child;
  final bool isLocked;
  final String? lockedMessage;
  final VoidCallback? onUnlock;

  const PremiumFeatureCard({
    super.key,
    required this.child,
    this.isLocked = false,
    this.lockedMessage,
    this.onUnlock,
  });

  @override
  Widget build(BuildContext context) {
    if (!isLocked) {
      return child;
    }

    return Stack(
      children: [
        // Original content (blurred/dimmed)
        Opacity(opacity: 0.4, child: child),

        // Lock overlay
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onUnlock,
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.lock, size: 48, color: Color(0xFFFFD700)),
                    const SizedBox(height: 8),
                    const PremiumBadge(showText: true),
                    if (lockedMessage != null) ...[
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          lockedMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: onUnlock,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFD700),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Nâng cấp Premium'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Chip hiển thị Free/Premium
class PricingTierChip extends StatelessWidget {
  final bool isPremium;

  const PricingTierChip({super.key, required this.isPremium});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        gradient: isPremium
            ? const LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
              )
            : null,
        color: isPremium ? null : Colors.grey[300],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPremium ? Icons.workspace_premium : Icons.account_circle,
            size: 16,
            color: isPremium ? Colors.white : Colors.grey[700],
          ),
          const SizedBox(width: 4),
          Text(
            isPremium ? 'PREMIUM' : 'FREE',
            style: TextStyle(
              color: isPremium ? Colors.white : Colors.grey[700],
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
