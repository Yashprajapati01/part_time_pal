import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_state.dart';
import 'package:part_time_pal_2/features/profile/data/models/profile_model.dart';
import 'package:part_time_pal_2/features/profile/data/models/user_availability_model.dart';
import 'package:part_time_pal_2/features/profile/data/models/user_rate_model.dart';
import 'package:part_time_pal_2/features/profile/data/models/user_social_links_model.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/profile_entity.dart';
import 'package:part_time_pal_2/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:part_time_pal_2/features/profile/presentation/bloc/profile_event.dart';
import 'package:part_time_pal_2/features/profile/presentation/bloc/profile_state.dart';

class ProfileEditPage extends StatefulWidget {
  final ProfileEntity profile;

  const ProfileEditPage({super.key, required this.profile});

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _bioController;
  late final TextEditingController _skillController;
  late final TextEditingController _weekdaysController;
  late final TextEditingController _weekendsController;
  late final TextEditingController _minRateController;
  late final TextEditingController _maxRateController;
  late final TextEditingController _instagramController;
  late final TextEditingController _youtubeController;
  late final TextEditingController _linkedinController;

  late List<String> _skills;
  late List<String> _categories;

  // Common skill suggestions
  final List<String> _skillSuggestions = [
    'Photography',
    'Videography',
    'Graphic Design',
    'Web Development',
    'Mobile App Development',
    'Content Writing',
    'Social Media Management',
    'Digital Marketing',
    'SEO',
    'Data Analysis',
    'Teaching',
    'Tutoring',
    'Music',
    'Dance',
    'Cooking',
    'Event Planning',
    'Customer Service',
    'Sales',
    'Accounting',
    'Translation',
  ];

  // Common category suggestions
  final List<String> _categorySuggestions = [
    'Technology',
    'Design',
    'Marketing',
    'Education',
    'Entertainment',
    'Business',
    'Creative',
    'Services',
    'Consulting',
    'Media',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name ?? '');
    _phoneController = TextEditingController(text: widget.profile.phone ?? '');
    _bioController = TextEditingController(text: widget.profile.bio ?? '');
    _skillController = TextEditingController();
    _weekdaysController = TextEditingController(
      text: widget.profile.availability.weekdays ?? '',
    );
    _weekendsController = TextEditingController(
      text: widget.profile.availability.weekends ?? '',
    );
    _minRateController = TextEditingController(
      text: widget.profile.rate.min?.toString() ?? '',
    );
    _maxRateController = TextEditingController(
      text: widget.profile.rate.max?.toString() ?? '',
    );
    _instagramController = TextEditingController(
      text: widget.profile.socialLinks.instagram ?? '',
    );
    _youtubeController = TextEditingController(
      text: widget.profile.socialLinks.youtube ?? '',
    );
    _linkedinController = TextEditingController(
      text: widget.profile.socialLinks.linkedin ?? '',
    );

    _skills = List.from(widget.profile.skills);
    _categories = List.from(widget.profile.categories);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    _skillController.dispose();
    _weekdaysController.dispose();
    _weekendsController.dispose();
    _minRateController.dispose();
    _maxRateController.dispose();
    _instagramController.dispose();
    _youtubeController.dispose();
    _linkedinController.dispose();
    super.dispose();
  }

  void _addSkill(String skill) {
    if (skill.trim().isNotEmpty && !_skills.contains(skill.trim())) {
      setState(() {
        _skills.add(skill.trim());
        _skillController.clear();
      });
    }
  }

  void _removeSkill(String skill) {
    setState(() {
      _skills.remove(skill);
    });
  }

  void _addCategory(String category) {
    if (category.trim().isNotEmpty && !_categories.contains(category.trim())) {
      setState(() {
        _categories.add(category.trim());
      });
    }
  }

  void _removeCategory(String category) {
    setState(() {
      _categories.remove(category);
    });
  }

  void _saveProfile() {
    final authState = context.read<AuthBloc>().state;
    if (authState is! Authenticated) return;

    final updatedProfile = (widget.profile as ProfileModel).copyWith(
      name: _nameController.text.trim().isEmpty
          ? null
          : _nameController.text.trim(),
      phone: _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      bio: _bioController.text.trim().isEmpty
          ? null
          : _bioController.text.trim(),
      skills: _skills,
      categories: _categories,
      availability: UserAvailabilityModel(
        weekdays: _weekdaysController.text.trim().isEmpty
            ? null
            : _weekdaysController.text.trim(),
        weekends: _weekendsController.text.trim().isEmpty
            ? null
            : _weekendsController.text.trim(),
        calendarEnabled: widget.profile.availability.calendarEnabled,
      ),
      rate: UserRateModel(
        min: _minRateController.text.trim().isEmpty
            ? null
            : double.tryParse(_minRateController.text.trim()),
        max: _maxRateController.text.trim().isEmpty
            ? null
            : double.tryParse(_maxRateController.text.trim()),
        currency: widget.profile.rate.currency,
      ),
      socialLinks: UserSocialLinksModel(
        instagram: _instagramController.text.trim().isEmpty
            ? null
            : _instagramController.text.trim(),
        youtube: _youtubeController.text.trim().isEmpty
            ? null
            : _youtubeController.text.trim(),
        linkedin: _linkedinController.text.trim().isEmpty
            ? null
            : _linkedinController.text.trim(),
      ),
      updatedAt: DateTime.now(),
    );

    context.read<ProfileBloc>().add(
          UpdateProfileRequested(authState.user.id, updatedProfile),
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Edit Profile',
          style: TextStyle(
            fontFamily: GoogleFonts.poppins().fontFamily,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
      ),
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileSaved) {
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Profile updated successfully')),
            );
          } else if (state is ProfileFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: colorScheme.error,
              ),
            );
          }
        },
        builder: (context, state) {
          final isSaving = state is ProfileSaving;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Name
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Name',
                    hintText: 'Enter your name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 16),

                // Phone
                TextField(
                  controller: _phoneController,
                  decoration: InputDecoration(
                    labelText: 'Phone',
                    hintText: 'Enter your phone number',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.phone),
                  ),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),

                // Bio
                TextField(
                  controller: _bioController,
                  decoration: InputDecoration(
                    labelText: 'Bio',
                    hintText: 'Tell us about yourself',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.description),
                  ),
                  maxLines: 4,
                  maxLength: 500,
                ),
                const SizedBox(height: 24),

                // Skills Section
                _buildSection(
                  'Skills',
                  [
                    // Skill input
                    TextField(
                      controller: _skillController,
                      decoration: InputDecoration(
                        labelText: 'Add Skill',
                        hintText: 'Type a skill and press Enter',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.add_circle_outline),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () => _addSkill(_skillController.text),
                        ),
                      ),
                      onSubmitted: _addSkill,
                    ),
                    const SizedBox(height: 8),
                    // Skill suggestions
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _skillSuggestions
                          .where((skill) => !_skills.contains(skill))
                          .take(10)
                          .map((skill) {
                        return ActionChip(
                          label: Text(skill),
                          onPressed: () => _addSkill(skill),
                          avatar: const Icon(Icons.add, size: 16),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    // Current skills
                    if (_skills.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'No skills added yet',
                          style: TextStyle(color: colorScheme.onSurfaceVariant),
                        ),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _skills.map((skill) {
                          return Chip(
                            label: Text(skill),
                            onDeleted: () => _removeSkill(skill),
                            backgroundColor: colorScheme.primaryContainer,
                          );
                        }).toList(),
                      ),
                  ],
                  colorScheme,
                ),
                const SizedBox(height: 24),

                // Categories Section
                _buildSection(
                  'Categories',
                  [
                    // Category selector
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _categorySuggestions
                          .where((cat) => !_categories.contains(cat))
                          .map((category) {
                        return ActionChip(
                          label: Text(category),
                          onPressed: () => _addCategory(category),
                          avatar: const Icon(Icons.add, size: 16),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    // Current categories
                    if (_categories.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'No categories selected',
                          style: TextStyle(color: colorScheme.onSurfaceVariant),
                        ),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _categories.map((category) {
                          return Chip(
                            label: Text(category),
                            onDeleted: () => _removeCategory(category),
                            backgroundColor: colorScheme.secondaryContainer,
                          );
                        }).toList(),
                      ),
                  ],
                  colorScheme,
                ),
                const SizedBox(height: 24),

                // Availability Section
                _buildSection(
                  'Availability',
                  [
                    TextField(
                      controller: _weekdaysController,
                      decoration: InputDecoration(
                        labelText: 'Weekdays',
                        hintText: 'e.g., 9 AM - 5 PM',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.calendar_today),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _weekendsController,
                      decoration: InputDecoration(
                        labelText: 'Weekends',
                        hintText: 'e.g., 10 AM - 2 PM',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.weekend),
                      ),
                    ),
                  ],
                  colorScheme,
                ),
                const SizedBox(height: 24),

                // Rate Section
                _buildSection(
                  'Rate',
                  [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _minRateController,
                            decoration: InputDecoration(
                              labelText: 'Min Rate',
                              hintText: 'Min',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              prefixIcon: const Icon(Icons.currency_rupee),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            controller: _maxRateController,
                            decoration: InputDecoration(
                              labelText: 'Max Rate',
                              hintText: 'Max',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              prefixIcon: const Icon(Icons.currency_rupee),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                  ],
                  colorScheme,
                ),
                const SizedBox(height: 24),

                // Social Links Section
                _buildSection(
                  'Social Links',
                  [
                    TextField(
                      controller: _instagramController,
                      decoration: InputDecoration(
                        labelText: 'Instagram',
                        hintText: '@username or URL',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.camera_alt),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _youtubeController,
                      decoration: InputDecoration(
                        labelText: 'YouTube',
                        hintText: 'Channel URL',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.video_library),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _linkedinController,
                      decoration: InputDecoration(
                        labelText: 'LinkedIn',
                        hintText: 'Profile URL',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.business),
                      ),
                    ),
                  ],
                  colorScheme,
                ),
                const SizedBox(height: 32),

                // Save Button
                ElevatedButton(
                  onPressed: isSaving ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(
                          'Save Profile',
                          style: TextStyle(fontSize: 16),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children, ColorScheme colorScheme) {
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
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: children),
          ),
        ),
      ],
    );
  }
}

