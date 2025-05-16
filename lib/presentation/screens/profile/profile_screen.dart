import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:realstatemanager/presentation/widgets/widgets.dart';
import 'package:realstatemanager/presentation/providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  static const String name = 'profile_screen';

  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final getCurrentUser = ref.watch(getCurrentUserProvider);

    return Scaffold(
      appBar: CustomAppbar(title: getCurrentUser.when(
        data: (data) => 'Perfil ${data['name']}',
        error: (error, stackTrace) => 'Error',
        loading: () => 'Cargando...',
      )),

      body: UnfocusOnTap(
        child: Placeholder(),
      ),

      bottomNavigationBar: CustomNavigationBar(),
    );
  }
}