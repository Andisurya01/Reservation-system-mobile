import 'package:flutter/material.dart';
import 'package:reservation_system_mobile/core/theme/app_text_styles.dart';

class ResourceDetailSection extends StatelessWidget {
  final String title;
  final Widget child;

  const ResourceDetailSection({
    super.key,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.headingMedium),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}