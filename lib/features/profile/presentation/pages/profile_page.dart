import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_event.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_state.dart';
import 'package:part_time_pal_2/features/home/presentation/widgets/bottom_nav_bar.dart';
import 'package:part_time_pal_2/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:part_time_pal_2/features/profile/presentation/bloc/profile_event.dart';
import 'package:part_time_pal_2/features/profile/presentation/bloc/profile_state.dart';
import 'package:part_time_pal_2/features/profile/presentation/pages/profile_edit_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  void _loadProfile() {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      context.read<ProfileBloc>().add(LoadProfileRequested(authState.user.id));
    }
  }

  Future<void> _pickAndUploadImage() async {
    final authState = context.read<AuthBloc>().state;
    if (authState is! Authenticated) return;

    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        context.read<ProfileBloc>().add(
          UploadPortfolioImageRequested(authState.user.id, image.path),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to pick image: $e')));
    }
  }

  void _toggleRole(bool isProvider, bool isTalent) {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      context.read<ProfileBloc>().add(
        ToggleRoleRequested(authState.user.id, isProvider, isTalent),
      );
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Logout',
          style: TextStyle(fontFamily: GoogleFonts.poppins().fontFamily),
        ),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<AuthBloc>().add(const SignOutRequested());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        if (authState is! Authenticated) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              'Profile',
              style: TextStyle(
                fontFamily: GoogleFonts.poppins().fontFamily,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: colorScheme.surface,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () {
                  final profileBloc = context.read<ProfileBloc>();
                  final currentState = profileBloc.state;
                  if (currentState is ProfileLoaded) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (newContext) => BlocProvider.value(
                          value: profileBloc,
                          child: ProfileEditPage(profile: currentState.profile),
                        ),
                      ),
                    );
                  }
                },
              ),
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () {
                  _showLogoutDialog(context);
                },
              ),
            ],
          ),
          body: BlocConsumer<ProfileBloc, ProfileState>(
            listener: (context, state) {
              if (state is ProfileFailure) {
                // Only show snackbar for failures, don't replace the view
                // Profile loading failures will be handled in the builder
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: colorScheme.error,
                    duration: const Duration(seconds: 4),
                  ),
                );
              } else if (state is ProfileSaved) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Profile updated successfully'),
                    duration: Duration(seconds: 2),
                  ),
                );
                // Reload profile
                _loadProfile();
              }
            },
            builder: (context, state) {
              if (state is ProfileLoading || state is ProfileInitial) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is ProfileFailure) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: colorScheme.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Error loading profile',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        state.message,
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadProfile,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              final profile = state is ProfileLoaded
                  ? state.profile
                  : (state is ProfileSaved
                        ? state.profile
                        : (state is ProfileSaving ? state.profile : null));

              if (profile == null) {
                return const Center(child: Text('No profile data'));
              }

              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Profile Header
                      _buildProfileHeader(context, profile, colorScheme),
                      const SizedBox(height: 24),

                      // Role Toggle
                      _buildRoleToggle(context, profile, colorScheme),
                      const SizedBox(height: 24),

                      // Basic Info
                      _buildSection(context, 'Basic Information', [
                        if (profile.name != null)
                          _buildInfoTile(
                            context,
                            Icons.person,
                            'Name',
                            profile.name!,
                            colorScheme,
                          ),
                        _buildInfoTile(
                          context,
                          Icons.email,
                          'Email',
                          profile.email,
                          colorScheme,
                        ),
                        if (profile.phone != null)
                          _buildInfoTile(
                            context,
                            Icons.phone,
                            'Phone',
                            profile.phone!,
                            colorScheme,
                          ),
                        if (profile.bio != null)
                          _buildInfoTile(
                            context,
                            Icons.description,
                            'Bio',
                            profile.bio!,
                            colorScheme,
                          ),
                      ], colorScheme),

                      // Location
                      if (profile.location != null) ...[
                        const SizedBox(height: 24),
                        _buildSection(context, 'Location', [
                          _buildInfoTile(
                            context,
                            Icons.location_on,
                            'Coordinates',
                            '${profile.location!.latitude.toStringAsFixed(4)}, ${profile.location!.longitude.toStringAsFixed(4)}',
                            colorScheme,
                          ),
                          if (profile.location!.timestamp != null)
                            _buildInfoTile(
                              context,
                              Icons.access_time,
                              'Last Updated',
                              profile.location!.timestamp.toString().split(
                                '.',
                              )[0],
                              colorScheme,
                            ),
                        ], colorScheme),
                      ],

                      // Skills & Categories
                      if (profile.skills.isNotEmpty ||
                          profile.categories.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        _buildSection(context, 'Skills & Categories', [
                          if (profile.skills.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: profile.skills.map((skill) {
                                  return Chip(
                                    label: Text(skill),
                                    backgroundColor:
                                        colorScheme.primaryContainer,
                                  );
                                }).toList(),
                              ),
                            ),
                          if (profile.categories.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: profile.categories.map((category) {
                                  return Chip(
                                    label: Text(category),
                                    backgroundColor:
                                        colorScheme.secondaryContainer,
                                  );
                                }).toList(),
                              ),
                            ),
                        ], colorScheme),
                      ],

                      // Portfolio
                      const SizedBox(height: 24),
                      _buildPortfolioSection(context, profile, colorScheme),

                      // Availability
                      if (profile.availability.weekdays != null ||
                          profile.availability.weekends != null) ...[
                        const SizedBox(height: 24),
                        _buildSection(context, 'Availability', [
                          if (profile.availability.weekdays != null)
                            _buildInfoTile(
                              context,
                              Icons.calendar_today,
                              'Weekdays',
                              profile.availability.weekdays!,
                              colorScheme,
                            ),
                          if (profile.availability.weekends != null)
                            _buildInfoTile(
                              context,
                              Icons.weekend,
                              'Weekends',
                              profile.availability.weekends!,
                              colorScheme,
                            ),
                        ], colorScheme),
                      ],

                      // Rate
                      if (profile.rate.min != null ||
                          profile.rate.max != null) ...[
                        const SizedBox(height: 24),
                        _buildSection(context, 'Rate', [
                          _buildInfoTile(
                            context,
                            Icons.currency_rupee,
                            'Range',
                            '${profile.rate.min ?? 'N/A'} - ${profile.rate.max ?? 'N/A'} ${profile.rate.currency}',
                            colorScheme,
                          ),
                        ], colorScheme),
                      ],

                      // Rating
                      const SizedBox(height: 24),
                      _buildSection(context, 'Rating', [
                        _buildInfoTile(
                          context,
                          Icons.star,
                          'Average Rating',
                          profile.rating.total > 0
                              ? '${profile.rating.average.toStringAsFixed(1)} ⭐'
                              : 'No ratings yet',
                          colorScheme,
                        ),
                        _buildInfoTile(
                          context,
                          Icons.reviews,
                          'Total Reviews',
                          profile.rating.total > 0
                              ? profile.rating.total.toString()
                              : '0',
                          colorScheme,
                        ),
                      ], colorScheme),

                      // Verification
                      const SizedBox(height: 24),
                      _buildVerificationSection(context, profile, colorScheme),

                      // Security
                      const SizedBox(height: 24),
                      _buildSecuritySection(
                        context,
                        authState.user.id,
                        colorScheme,
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              );
            },
          ),
          bottomNavigationBar: const BottomNavBar(currentIndex: 2),
        );
      },
    );
  }

  Widget _buildProfileHeader(
    BuildContext context,
    dynamic profile,
    ColorScheme colorScheme,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: colorScheme.primaryContainer,
                  backgroundImage: profile.avatarUrl != null
                      ? NetworkImage(profile.avatarUrl!)
                      : null,
                  child: profile.avatarUrl == null
                      ? Icon(
                          Icons.person,
                          size: 50,
                          color: colorScheme.onPrimaryContainer,
                        )
                      : null,
                ),
                if (profile.verified.idVerified)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.verified,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              profile.name ?? profile.email.split('@')[0],
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                fontFamily: GoogleFonts.poppins().fontFamily,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (profile.roles.isProvider)
                  Chip(
                    label: const Text('Provider'),
                    backgroundColor: colorScheme.primaryContainer,
                    avatar: const Icon(Icons.business, size: 16),
                  ),
                if (profile.roles.isProvider && profile.roles.isTalent)
                  const SizedBox(width: 8),
                if (profile.roles.isTalent)
                  Chip(
                    label: const Text('Talent'),
                    backgroundColor: colorScheme.secondaryContainer,
                    avatar: const Icon(Icons.person, size: 16),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleToggle(
    BuildContext context,
    dynamic profile,
    ColorScheme colorScheme,
  ) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Expanded(
              child: ChoiceChip(
                label: const Text('Provider'),
                selected: profile.roles.isProvider,
                onSelected: (selected) {
                  _toggleRole(selected, profile.roles.isTalent);
                },
                avatar: const Icon(Icons.business, size: 18),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ChoiceChip(
                label: const Text('Talent'),
                selected: profile.roles.isTalent,
                onSelected: (selected) {
                  _toggleRole(profile.roles.isProvider, selected);
                },
                avatar: const Icon(Icons.person, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    List<Widget> children,
    ColorScheme colorScheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: GoogleFonts.poppins().fontFamily,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildInfoTile(
    BuildContext context,
    IconData icon,
    String label,
    String value,
    ColorScheme colorScheme,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: colorScheme.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                    fontFamily: GoogleFonts.poppins().fontFamily,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    fontFamily: GoogleFonts.poppins().fontFamily,
                    color: colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPortfolioSection(
    BuildContext context,
    dynamic profile,
    ColorScheme colorScheme,
  ) {
    return _buildSection(context, 'Portfolio', [
      if (profile.portfolioUrls.isEmpty)
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'No portfolio images yet',
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
        )
      else
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(16),
            itemCount: profile.portfolioUrls.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    profile.portfolioUrls[index],
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 120,
                        height: 120,
                        color: colorScheme.errorContainer,
                        child: Icon(
                          Icons.broken_image,
                          color: colorScheme.onErrorContainer,
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton.icon(
          onPressed: _pickAndUploadImage,
          icon: const Icon(Icons.add_photo_alternate),
          label: const Text('Add Portfolio Image'),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 48),
          ),
        ),
      ),
    ], colorScheme);
  }

  Widget _buildVerificationSection(
    BuildContext context,
    dynamic profile,
    ColorScheme colorScheme,
  ) {
    return _buildSection(context, 'Verification', [
      _buildInfoTile(
        context,
        profile.verified.idVerified ? Icons.verified : Icons.pending,
        'Status',
        profile.verified.idVerified ? 'Verified' : 'Not Verified',
        colorScheme,
      ),
      if (profile.verified.docs.isNotEmpty)
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            '${profile.verified.docs.length} document(s) uploaded',
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
        ),
      Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton.icon(
          onPressed: () {
            // TODO: Navigate to verification page
          },
          icon: const Icon(Icons.upload_file),
          label: const Text('Upload Verification Documents'),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 48),
          ),
        ),
      ),
    ], colorScheme);
  }

  Widget _buildSecuritySection(
    BuildContext context,
    String userId,
    ColorScheme colorScheme,
  ) {
    return _buildSection(context, 'Security', [
      ListTile(
        leading: Icon(Icons.lock, color: colorScheme.primary),
        title: Text(
          'Setup PIN',
          style: TextStyle(
            fontFamily: GoogleFonts.poppins().fontFamily,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          'Secure your earnings with a PIN',
          style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: colorScheme.onSurfaceVariant,
        ),
        onTap: () {
          _showPinSetupDialog(context, userId);
        },
      ),
    ], colorScheme);
  }

  void _showPinSetupDialog(BuildContext context, String userId) {
    final pinController = TextEditingController();
    final confirmPinController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Setup PIN',
          style: TextStyle(fontFamily: GoogleFonts.poppins().fontFamily),
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: pinController,
                decoration: const InputDecoration(
                  labelText: 'Enter 4-digit PIN',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                maxLength: 4,
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a PIN';
                  }
                  if (value.length != 4) {
                    return 'PIN must be 4 digits';
                  }
                  if (!RegExp(r'^\d+$').hasMatch(value)) {
                    return 'PIN must contain only numbers';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: confirmPinController,
                decoration: const InputDecoration(
                  labelText: 'Confirm PIN',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                maxLength: 4,
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please confirm your PIN';
                  }
                  if (value != pinController.text) {
                    return 'PINs do not match';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                try {
                  // Save PIN to Firestore
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(userId)
                      .update({'pin': pinController.text});

                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('PIN setup successful!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (dialogContext.mounted) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      SnackBar(
                        content: Text('Failed to setup PIN: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
