import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/auth/view_models/profile_view_model.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/skeletons/profile_skeleton.dart';
import 'package:provider/provider.dart';

class ProfileForm extends StatelessWidget {
  const ProfileForm({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ProfileViewModel>(
      create: (context) =>
          ProfileViewModel(authService: context.read<AuthService>())
            ..loadProfile(),
      child: const _ProfileFormView(),
    );
  }
}

class _ProfileFormView extends StatelessWidget {
  const _ProfileFormView();

  Future<void> _updateProfile(
    BuildContext context,
    ProfileViewModel viewModel,
  ) async {
    final ok = await viewModel.updateProfile();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Profile updated successfully'
              : 'Failed to update profile. Please try again.',
        ),
      ),
    );
  }

  Future<void> _updatePassword(
    BuildContext context,
    ProfileViewModel viewModel,
  ) async {
    final ok = await viewModel.updatePassword();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Password updated successfully'
              : 'Failed to update password. Please try again.',
        ),
      ),
    );
  }

  Future<void> _logout(
    BuildContext context,
    ProfileViewModel viewModel,
  ) async {
    final ok = await viewModel.logout();
    if (!context.mounted) return;
    if (ok) {
      Navigator.pushReplacementNamed(context, '/login');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Logout failed. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ProfileViewModel>();

    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: viewModel.isLoading
          ? ProfileSkeleton()
          : Center(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Container(
                    width: 400,
                    padding: const EdgeInsets.all(30.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15.0),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Profile Information',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        if (viewModel.profileError != null)
                          Text('Error: ${viewModel.profileError}')
                        else if (viewModel.profile != null)
                          Center(
                            child: Column(
                              children: [
                                const CircleAvatar(
                                  radius: 50,
                                  child: Icon(Icons.person, size: 50),
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  '${viewModel.profile!['firstname']} ${viewModel.profile!['lastname']}',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  viewModel.profile!['email']?.toString() ?? '',
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ],
                            ),
                          )
                        else
                          const Text('No user found.'),
                        const SizedBox(height: 30),
                        const Divider(),
                        const SizedBox(height: 20),
                        const Text(
                          'Edit Profile',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildEditProfileForm(context, viewModel),
                        const SizedBox(height: 30),
                        const Divider(),
                        const SizedBox(height: 20),
                        const Text(
                          'Change Password',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildEditPasswordForm(context, viewModel),
                        const SizedBox(height: 30),
                        ElevatedButton(
                          onPressed:
                              viewModel.isLoggingOut ||
                                  viewModel.isUpdatingProfile ||
                                  viewModel.isUpdatingPassword
                              ? null
                              : () => _logout(context, viewModel),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                          ),
                          child: viewModel.isLoggingOut
                              ? const SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'Logout',
                                  style: TextStyle(color: Colors.white),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildEditProfileForm(
    BuildContext context,
    ProfileViewModel viewModel,
  ) {
    return Form(
      key: viewModel.formKey,
      child: Column(
        children: [
          TextFormField(
            controller: viewModel.firstnameController,
            enabled: !viewModel.isUpdatingProfile && !viewModel.isLoggingOut,
            decoration: InputDecoration(
              hintText: 'First Name',
              filled: true,
              fillColor: Colors.grey[200],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.0),
                borderSide: BorderSide.none,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your first name';
              }
              return null;
            },
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: viewModel.lastnameController,
            enabled: !viewModel.isUpdatingProfile && !viewModel.isLoggingOut,
            decoration: InputDecoration(
              hintText: 'Last Name',
              filled: true,
              fillColor: Colors.grey[200],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.0),
                borderSide: BorderSide.none,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your last name';
              }
              return null;
            },
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: viewModel.emailController,
            enabled: !viewModel.isUpdatingProfile && !viewModel.isLoggingOut,
            decoration: InputDecoration(
              hintText: 'Email',
              filled: true,
              fillColor: Colors.grey[200],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.0),
                borderSide: BorderSide.none,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your email';
              }
              return null;
            },
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed:
                viewModel.isUpdatingProfile ||
                    viewModel.isLoggingOut ||
                    viewModel.isUpdatingPassword
                ? null
                : () => _updateProfile(context, viewModel),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
              ),
            ),
            child: viewModel.isUpdatingProfile
                ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'Update Profile',
                    style: TextStyle(color: Colors.white),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditPasswordForm(
    BuildContext context,
    ProfileViewModel viewModel,
  ) {
    return Form(
      key: viewModel.passwordFormKey,
      child: Column(
        children: [
          TextFormField(
            controller: viewModel.passwordController,
            enabled: !viewModel.isUpdatingPassword && !viewModel.isLoggingOut,
            obscureText: true,
            decoration: InputDecoration(
              hintText: 'Current Password',
              filled: true,
              fillColor: Colors.grey[200],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.0),
                borderSide: BorderSide.none,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your current password';
              }
              return null;
            },
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: viewModel.newPasswordController,
            enabled: !viewModel.isUpdatingPassword && !viewModel.isLoggingOut,
            obscureText: true,
            decoration: InputDecoration(
              hintText: 'New Password',
              filled: true,
              fillColor: Colors.grey[200],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.0),
                borderSide: BorderSide.none,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your new password';
              }
              return null;
            },
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: viewModel.confirmPasswordController,
            enabled: !viewModel.isUpdatingPassword && !viewModel.isLoggingOut,
            obscureText: true,
            decoration: InputDecoration(
              hintText: 'Confirm New Password',
              filled: true,
              fillColor: Colors.grey[200],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.0),
                borderSide: BorderSide.none,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please confirm your new password';
              }
              if (value != viewModel.newPasswordController.text) {
                return 'Passwords do not match';
              }
              return null;
            },
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed:
                viewModel.isUpdatingPassword ||
                    viewModel.isLoggingOut ||
                    viewModel.isUpdatingProfile
                ? null
                : () => _updatePassword(context, viewModel),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
              ),
            ),
            child: viewModel.isUpdatingPassword
                ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'Update Password',
                    style: TextStyle(color: Colors.white),
                  ),
          ),
        ],
      ),
    );
  }
}
