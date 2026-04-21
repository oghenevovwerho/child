import 'package:child/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class LoadingView extends StatelessWidget {
  final String comment;

  const LoadingView({super.key, required this.comment});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 46,
            height: 46,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            comment,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(color: AppColors.textSecLight),
          ),
        ],
      ),
    );
  }
}
