import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../utils/validators.dart';
import '../../utils/snackbar_helper.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final authVM = context.read<AuthViewModel>();
    final profileVM = context.read<ProfileViewModel>();

    if (authVM.user != null) {
      await profileVM.loadUserProfile(authVM.user!.uid);
      if (mounted && profileVM.userModel != null) {
        setState(() {
          _nameController.text = profileVM.userModel!.displayName;
          _phoneController.text = profileVM.userModel?.phone ?? '';
          _initialized = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final uid = context.read<AuthViewModel>().user?.uid;
    if (uid == null) return;

    await context.read<ProfileViewModel>().updateProfile(
          uid,
          displayName: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
        );
    if (mounted) {
      SnackBarHelper.showSuccess(context, 'Profile updated');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('EDIT PROFILE')),
      body: Consumer<ProfileViewModel>(
        builder: (context, profileVM, _) {
          if (profileVM.isLoading && !_initialized) {
            return const Center(child: CircularProgressIndicator());
          }

          return Padding(
            padding: const EdgeInsets.all(32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'FULL NAME'),
                    validator: Validators.validateName,
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'PHONE'),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: profileVM.isLoading ? null : _save,
                    child: profileVM.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('SAVE CHANGES'),
                  ),
                  if (profileVM.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(
                        profileVM.errorMessage!,
                        style: TextStyle(color: Theme.of(context).colorScheme.error),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
