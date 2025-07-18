import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:realstatemanager/presentation/widgets/widgets.dart';
import 'package:realstatemanager/presentation/controllers/controllers.dart';

// Edit profile screen that allows users to edit their profile
// Provides a form-based interface for editing the profile
class EditProfileScreen extends ConsumerStatefulWidget {
  static const String name = 'edit_profile_screen';

  // Constructor for the edit profile screen
  const EditProfileScreen({super.key});

  // Create the state for the edit profile screen
  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  // Initialize the state
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(editProfileControllerProvider).initializeForm();
    });
  }

  // Build the screen
  @override
  Widget build(BuildContext context) {
    final editController = ref.watch(editProfileControllerProvider);
    final profileController = ref.watch(profileControllerProvider);

    // Initialize the form if it is not initialized and there are data available
    if (!editController.isInitialized && profileController.userData != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        editController.initializeForm();
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Perfil'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Theme.of(context).colorScheme.primary,
        centerTitle: true,
        actions: [
          if (editController.isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: UnfocusOnTap(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header con información del usuario
                _buildUserHeader(editController),
                
                const SizedBox(height: 32),
                
                // Información básica
                _buildBasicInfoSection(),
                
                const SizedBox(height: 24),
                
                // Información específica según tipo de usuario
                if (editController.getCurrentUserType() != null)
                  _buildSpecificInfoSection(editController),
                
                const SizedBox(height: 40),
                
                // Botones de acción
                _buildActionButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Build the user header
  Widget _buildUserHeader(EditProfileController editController) {
    final headerData = editController.getUserHeaderData();
    final avatarInfo = editController.getAvatarInfo();
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: avatarInfo['backgroundColor'],
              shape: BoxShape.circle,
            ),
            child: Icon(
              avatarInfo['icon'],
              size: 30,
              color: avatarInfo['iconColor'],
            ),
          ),
          
          const SizedBox(width: 16),
          
          // Información
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  headerData['name']!,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  headerData['userType']!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Build the basic info section
  Widget _buildBasicInfoSection() {
    final editController = ref.read(editProfileControllerProvider);
    
    return _buildSection(
      title: 'Información Básica',
      icon: Icons.person_outline,
      children: [
        TextFormField(
          controller: editController.nameController,
          decoration: InputDecoration(
            labelText: 'Nombre completo',
            prefixIcon: const Icon(Icons.person),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
          validator: editController.validateName,
        ),
        
        const SizedBox(height: 16),
        
        TextFormField(
          controller: editController.emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: 'Email',
            prefixIcon: const Icon(Icons.email),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
          validator: editController.validateEmail,
        ),
      ],
    );
  }

  // Build the specific info section
  Widget _buildSpecificInfoSection(EditProfileController editController) {
    final userType = editController.getCurrentUserType();
    
    switch (userType) {
      case 'owner':
        return _buildOwnerSection(editController);
      case 'company':
        return _buildCompanySection(editController);
      case 'operator':
        return _buildOperatorSection(editController);
      default:
        return const SizedBox.shrink();
    }
  }

  // Build the owner section
  Widget _buildOwnerSection(EditProfileController editController) {
    return _buildSection(
      title: 'Información del Propietario',
      icon: Icons.home,
      children: [
        TextFormField(
          controller: editController.addressController,
          maxLines: 2,
          decoration: InputDecoration(
            labelText: 'Dirección',
            prefixIcon: const Icon(Icons.location_on),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
          validator: editController.validateAddress,
        ),

        const SizedBox(height: 16),

        TextFormField(
          controller: editController.phoneController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: 'Teléfono',
            prefixIcon: const Icon(Icons.phone),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
          validator: editController.validatePhone,
        ),
      ],
    );
  }

  // Build the company section
  Widget _buildCompanySection(EditProfileController editController) {
    return _buildSection(
      title: 'Información de la Empresa',
      icon: Icons.business,
      children: [
        TextFormField(
          controller: editController.companyNameController,
          decoration: InputDecoration(
            labelText: 'Nombre de la empresa',
            prefixIcon: const Icon(Icons.business),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
          validator: editController.validateCompanyName,
        ),
        
        const SizedBox(height: 16),
        
        TextFormField(
          controller: editController.phoneController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: 'Teléfono',
            prefixIcon: const Icon(Icons.phone),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
          validator: editController.validatePhone,
        ),
        
        const SizedBox(height: 16),
        
        TextFormField(
          controller: editController.addressController,
          maxLines: 2,
          decoration: InputDecoration(
            labelText: 'Dirección',
            prefixIcon: const Icon(Icons.location_on),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
          validator: editController.validateAddress,
        ),
      ],
    );
  }

  // Build the operator section
  Widget _buildOperatorSection(EditProfileController editController) {
    return _buildSection(
      title: 'Información del Operario',
      icon: Icons.build,
      children: [
        TextFormField(
          controller: editController.phoneController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: 'Teléfono',
            prefixIcon: const Icon(Icons.phone),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
          validator: editController.validatePhone,
        ),
      ],
    );
  }

  // Build the section
  Widget _buildSection({required String title, required IconData icon, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          ...children,
        ],
      ),
    );
  }

  // Build the action buttons
  Widget _buildActionButtons() {
    final editController = ref.watch(editProfileControllerProvider);
    
    return Column(
      children: [
        // Botón guardar
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: editController.isLoading ? null : () => _saveProfile(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
            ),
            child: editController.isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text(
                    'Guardar Cambios',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
        
        const SizedBox(height: 12),
        
        // Botón cancelar
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: editController.isLoading ? null : () => context.pop(),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.primary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Cancelar',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Save the profile
  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final editController = ref.read(editProfileControllerProvider);
    
    final success = await editController.saveProfile();
    
    if (mounted && success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Perfil actualizado correctamente'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      
      // Go back to the previous screen
      context.pop();
    } else if (mounted && editController.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(editController.errorMessage!),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }
}
