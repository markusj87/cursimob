import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/design/widgets/app_background.dart';
import 'package:cursimob/design/widgets/brand_mark.dart';
import 'package:flutter/material.dart';

/// Shown while session and profile state are still resolving.
class AppLoadingScreen extends StatelessWidget {
  const AppLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: AppBackground(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BrandMark(size: 72),
              SizedBox(height: AppTokens.spacingXl),
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
