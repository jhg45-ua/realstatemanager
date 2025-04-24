import 'package:flutter/material.dart';
import 'package:realstatemanager/presentation/widgets/widgets.dart';

class ProfileScreen extends StatelessWidget {
  static const String userTest = 'user123';
  static const String name = 'profile_screen';

  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(title: 'Perfil $userTest'),

      body: Placeholder(),

      bottomNavigationBar: CustomNavigationBar(),
    );
  }
}