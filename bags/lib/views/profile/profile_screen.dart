import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../config/routes.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  @override
  void initState() {
    super.initState();
    final authVM = context.read<AuthViewModel>();
    if (authVM.user != null) {
      context.read<ProfileViewModel>().loadUserProfile(authVM.user!.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PROFILE')),
      body: Consumer2<AuthViewModel, ProfileViewModel>(
        builder: (context, authVM, profileVM, _) {

          final user = authVM.user;

          if (user == null) {
            return const Center(child: Text('Not signed in'));
          }

          /// SAFE INITIAL FIX
          String initial = 'U';

          if (user.displayName != null && user.displayName!.isNotEmpty) {
            initial = user.displayName![0];
          } else if (user.email != null && user.email!.isNotEmpty) {
            initial = user.email![0];
          }

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 24),
            children: [

              /// Avatar + Name
              Center(
                child: Column(
                  children: [

                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      backgroundImage: user.photoURL != null
                          ? NetworkImage(user.photoURL!)
                          : null,

                      child: user.photoURL == null
                          ? Text(
                              initial.toUpperCase(),
                              style: GoogleFonts.cormorantGaramond(
                                fontSize: 32,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onPrimary,
                              ),
                            )
                          : null,
                    ),

                    const SizedBox(height: 16),

                    Text(
                      (user.displayName != null &&
                              user.displayName!.isNotEmpty)
                          ? user.displayName!
                          : 'User',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),

                    const SizedBox(height: 4),

                    Text(
                      user.email ?? '',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),
              const Divider(),

              _buildMenuItem(
                context,
                icon: Icons.receipt_long_outlined,
                title: 'MY ORDERS',
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.orderHistory),
              ),

              _buildMenuItem(
                context,
                icon: Icons.person_outline,
                title: 'EDIT PROFILE',
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.editProfile),
              ),

              _buildMenuItem(
                context,
                icon: Icons.settings_outlined,
                title: 'SETTINGS',
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.settings),
              ),

              _buildMenuItem(
                context,
                icon: Icons.info_outline,
                title: 'ABOUT',
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: 'BAGS',
                    applicationVersion: '1.0.0',
                    applicationIcon: const Icon(
                      Icons.shopping_bag_outlined,
                      size: 48,
                    ),
                  );
                },
              ),

              const Divider(),

              _buildMenuItem(
                context,
                icon: Icons.logout,
                title: 'SIGN OUT',
                isDestructive: true,
                onTap: () async {
                  await authVM.signOut();

                  if (context.mounted) {
                    Navigator.of(context)
                        .pushReplacementNamed(AppRoutes.login);
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive
            ? Theme.of(context).colorScheme.error
            : null,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w500,
          color: isDestructive
              ? Theme.of(context).colorScheme.error
              : null,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
    );
  }
}