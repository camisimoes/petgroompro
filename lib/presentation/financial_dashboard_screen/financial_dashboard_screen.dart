import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../routes/app_routes.dart';

// This screen now redirects to the reports screen
class FinancialDashboardScreen extends StatelessWidget {
  const FinancialDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Redirect to reports screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.go(AppRoutes.reportsScreen);
    });
    return const SizedBox.shrink();
  }
}