import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

enum BrandLogoSize { sm, md }

/// Logo bulat + teks "Sleepy Ruben / Photobooth" (BrandLogo.vue, Bab 2.15).
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = BrandLogoSize.md});

  final BrandLogoSize size;

  @override
  Widget build(BuildContext context) {
    final small = size == BrandLogoSize.sm;
    final diameter = small ? 40.0 : 44.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipOval(
          child: Image.asset(
            'assets/images/logo.png',
            width: diameter,
            height: diameter,
            fit: BoxFit.cover,
            semanticLabel: 'Logo Sleepy Ruben',
          ),
        ),
        const SizedBox(width: 10),
        // Flexible: di layar sangat sempit teks terpotong, bukan meluap.
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sleepy Ruben',
                style: small ? AppTextStyles.brandNameSm : AppTextStyles.brandName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const Text('Photobooth', style: AppTextStyles.brandSub, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ],
    );
  }
}
