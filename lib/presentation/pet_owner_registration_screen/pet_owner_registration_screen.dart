import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../routes/app_routes.dart';

// Legacy screen - redirects to new tutors/pets screens
class PetOwnerRegistrationScreen extends StatelessWidget {
  const PetOwnerRegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.go(AppRoutes.tutorsScreen);
    });
    return const SizedBox.shrink();
  }
}
