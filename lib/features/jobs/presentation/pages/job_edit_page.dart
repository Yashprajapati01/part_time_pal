import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:part_time_pal_2/config/di/injection.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_state.dart';
import 'package:part_time_pal_2/features/jobs/domain/entities/job_entity.dart';
import 'package:part_time_pal_2/features/jobs/presentation/bloc/job_bloc.dart';
import 'package:part_time_pal_2/features/jobs/presentation/bloc/job_event.dart';
import 'package:part_time_pal_2/features/jobs/presentation/bloc/job_state.dart';
import 'package:part_time_pal_2/features/jobs/presentation/widgets/budget_input_field.dart';
import 'package:part_time_pal_2/features/jobs/presentation/widgets/job_category_selector.dart';
import 'package:part_time_pal_2/features/jobs/presentation/widgets/schedule_picker.dart';

/// Page for editing an existing job posting.
///
/// Pre-populates form with current job data and handles updates.
class JobEditPage extends StatefulWidget {
  final String jobId;

  const JobEditPage({super.key, required this.jobId});

  @override
  State<JobEditPage> createState() => _JobEditPageState();
}

class _JobEditPageState extends State<JobEditPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _budgetController = TextEditingController();

  String? _selectedCategory;
  bool _negotiable = false;
  String _schedule = '';
  JobEntity? _currentJob;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  void _populateForm(JobEntity job) {
    if (_currentJob != null) return; // Already populated

    _currentJob = job;
    _titleController.text = job.title;
    _descriptionController.text = job.description;
    _budgetController.text = job.budget.toStringAsFixed(0);
    _schedule = job.schedule;
    _selectedCategory = job.category;
    _negotiable = job.negotiable;
  }

  void _submitUpdate(BuildContext context) {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_schedule.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please set a schedule for the job')),
      );
      return;
    }

    if (_currentJob == null) {
      return;
    }

    final authState = context.read<AuthBloc>().state;
    if (authState is! Authenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must be logged in to edit a job')),
      );
      return;
    }

    // Create updated job with preserved immutable fields
    final updatedJob = JobEntity(
      id: _currentJob!.id,
      postedBy: _currentJob!.postedBy,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      budget: double.parse(_budgetController.text),
      negotiable: _negotiable,
      schedule: _schedule,
      category: _selectedCategory!,
      location: _currentJob!.location, // Preserve location
      applicants: _currentJob!.applicants, // Preserve applicants
      status: _currentJob!.status, // Preserve status
      createdAt: _currentJob!.createdAt, // Preserve createdAt
      updatedAt: DateTime.now(),
    );

    context.read<JobBloc>().add(UpdateJobRequested(updatedJob));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          getIt<JobBloc>()..add(LoadJobDetailsRequested(widget.jobId)),
      child: Scaffold(
        appBar: AppBar(title: const Text('Edit Job')),
        body: BlocConsumer<JobBloc, JobState>(
          listener: (context, state) {
            if (state is JobDetailsLoaded) {
              _populateForm(state.job);
            } else if (state is JobUpdated) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Job updated successfully!')),
              );
              context.go('/jobs/${widget.jobId}');
            } else if (state is JobError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            if (state is JobLoading && _currentJob == null) {
              return const Center(child: CircularProgressIndicator());
            }

            if (_currentJob == null) {
              return const Center(child: Text('Failed to load job details'));
            }

            final isLoading = state is JobLoading;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Title
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: 'Job Title',
                        hintText: 'e.g., Part-time Delivery Driver',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.work),
                      ),
                      maxLength: 100,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a job title';
                        }
                        if (value.length > 100) {
                          return 'Title must be less than 100 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Category
                    JobCategorySelector(
                      value: _selectedCategory,
                      onChanged: (value) {
                        setState(() {
                          _selectedCategory = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    // Description
                    TextFormField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        labelText: 'Description',
                        hintText: 'Describe the job requirements...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.description),
                        alignLabelWithHint: true,
                      ),
                      maxLines: 5,
                      maxLength: 1000,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a description';
                        }
                        if (value.length > 1000) {
                          return 'Description must be less than 1000 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Budget
                    BudgetInputField(controller: _budgetController),
                    const SizedBox(height: 8),

                    // Negotiable
                    CheckboxListTile(
                      title: const Text('Budget is negotiable'),
                      value: _negotiable,
                      onChanged: (value) {
                        setState(() {
                          _negotiable = value ?? false;
                        });
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                    ),
                    const SizedBox(height: 16),

                    // Schedule Picker
                    SchedulePicker(
                      initialSchedule: _currentJob?.schedule,
                      onScheduleChanged: (schedule) {
                        setState(() {
                          _schedule = schedule;
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    // Location Display (Read-only)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.location_on),
                        title: const Text('Job Location'),
                        subtitle: Text(
                          'Lat: ${_currentJob!.location.latitude.toStringAsFixed(4)}, '
                          'Lng: ${_currentJob!.location.longitude.toStringAsFixed(4)}',
                        ),
                        trailing: const Chip(
                          label: Text('Cannot be changed'),
                          labelStyle: TextStyle(fontSize: 10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Update Button
                    ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : () => _submitUpdate(context),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text(
                              'Update Job',
                              style: TextStyle(fontSize: 16),
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
