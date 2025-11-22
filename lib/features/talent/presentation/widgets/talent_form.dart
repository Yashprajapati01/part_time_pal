import 'package:flutter/material.dart';
import 'package:part_time_pal_2/features/location/domain/entities/location_entity.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/availability_entity.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/price_range_entity.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/talent_entity.dart';
import 'package:part_time_pal_2/features/talent/presentation/widgets/availability_picker.dart';

/// A form widget for creating or editing talent profiles.
///
/// Provides input fields for all talent attributes including category,
/// subcategory, description, availability, price range, and media URLs.
class TalentForm extends StatefulWidget {
  final TalentEntity? initialTalent;
  final LocationEntity userLocation;
  final String userId;
  final ValueChanged<TalentEntity> onSubmit;

  const TalentForm({
    super.key,
    this.initialTalent,
    required this.userLocation,
    required this.userId,
    required this.onSubmit,
  });

  @override
  State<TalentForm> createState() => _TalentFormState();
}

class _TalentFormState extends State<TalentForm> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _descriptionController;
  late TextEditingController _minPriceController;
  late TextEditingController _maxPriceController;
  late TextEditingController _mediaUrlController;

  String? _selectedCategory;
  String? _selectedSubCategory;
  AvailabilityEntity? _availability;
  final List<String> _mediaUrls = [];

  // Sample categories and subcategories
  final Map<String, List<String>> _categories = {
    'Home Services': ['Plumbing', 'Electrical', 'Cleaning', 'Gardening'],
    'Education': ['Tutoring', 'Music Lessons', 'Language Teaching', 'Coaching'],
    'Technology': [
      'Web Development',
      'App Development',
      'IT Support',
      'Design',
    ],
    'Personal Care': ['Hair Styling', 'Makeup', 'Fitness Training', 'Massage'],
    'Events': ['Photography', 'Catering', 'DJ Services', 'Event Planning'],
  };

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController(
      text: widget.initialTalent?.description ?? '',
    );
    _minPriceController = TextEditingController(
      text: widget.initialTalent?.priceRange.min.toString() ?? '',
    );
    _maxPriceController = TextEditingController(
      text: widget.initialTalent?.priceRange.max.toString() ?? '',
    );
    _mediaUrlController = TextEditingController();

    if (widget.initialTalent != null) {
      _selectedCategory = widget.initialTalent!.category;
      _selectedSubCategory = widget.initialTalent!.subCategory;
      _availability = widget.initialTalent!.availability;
      _mediaUrls.addAll(widget.initialTalent!.mediaUrls);
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _minPriceController.dispose();
    _maxPriceController.dispose();
    _mediaUrlController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (_formKey.currentState!.validate() && _availability != null) {
      final talent = TalentEntity(
        id: widget.initialTalent?.id ?? '',
        userId: widget.userId,
        category: _selectedCategory!,
        subCategory: _selectedSubCategory!,
        description: _descriptionController.text.trim(),
        availability: _availability!,
        priceRange: PriceRangeEntity(
          min: double.parse(_minPriceController.text),
          max: double.parse(_maxPriceController.text),
        ),
        location: widget.userLocation,
        mediaUrls: _mediaUrls,
        hirers: widget.initialTalent?.hirers ?? [],
        status: widget.initialTalent?.status ?? 'active',
        createdAt: widget.initialTalent?.createdAt ?? DateTime.now(),
      );

      widget.onSubmit(talent);
    } else if (_availability == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please set your availability'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Category dropdown
          DropdownButtonFormField<String>(
            value: _selectedCategory,
            decoration: InputDecoration(
              labelText: 'Category *',
              prefixIcon: const Icon(Icons.category),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: _categories.keys.map((category) {
              return DropdownMenuItem(value: category, child: Text(category));
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedCategory = value;
                _selectedSubCategory = null; // Reset subcategory
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please select a category';
              }
              if (value.length > 50) {
                return 'Category must be 50 characters or less';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Subcategory dropdown
          DropdownButtonFormField<String>(
            value: _selectedSubCategory,
            decoration: InputDecoration(
              labelText: 'Sub-Category *',
              prefixIcon: const Icon(Icons.subdirectory_arrow_right),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: _selectedCategory != null
                ? _categories[_selectedCategory]!.map((subCategory) {
                    return DropdownMenuItem(
                      value: subCategory,
                      child: Text(subCategory),
                    );
                  }).toList()
                : [],
            onChanged: _selectedCategory != null
                ? (value) {
                    setState(() {
                      _selectedSubCategory = value;
                    });
                  }
                : null,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please select a sub-category';
              }
              if (value.length > 50) {
                return 'Sub-category must be 50 characters or less';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Description field
          TextFormField(
            controller: _descriptionController,
            maxLines: 4,
            maxLength: 500,
            decoration: InputDecoration(
              labelText: 'Description *',
              hintText: 'Describe your service in detail...',
              prefixIcon: const Icon(Icons.description),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a description';
              }
              if (value.trim().length < 10) {
                return 'Description must be at least 10 characters';
              }
              if (value.trim().length > 500) {
                return 'Description must be 500 characters or less';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),

          // Availability picker
          AvailabilityPicker(
            initialAvailability: _availability,
            onAvailabilityChanged: (availability) {
              setState(() {
                _availability = availability;
              });
            },
          ),
          const SizedBox(height: 24),

          // Price range section
          Text(
            'Price Range',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _minPriceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Min Price *',
                    prefixText: '\$ ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Required';
                    }
                    final price = double.tryParse(value);
                    if (price == null || price < 0) {
                      return 'Invalid price';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _maxPriceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Max Price *',
                    prefixText: '\$ ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Required';
                    }
                    final maxPrice = double.tryParse(value);
                    final minPrice = double.tryParse(_minPriceController.text);
                    if (maxPrice == null || maxPrice < 0) {
                      return 'Invalid price';
                    }
                    if (minPrice != null && maxPrice < minPrice) {
                      return 'Max < Min';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Media URLs section
          Text(
            'Media URLs (Optional)',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Add image URLs to showcase your work',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _mediaUrlController,
                  decoration: InputDecoration(
                    hintText: 'https://example.com/image.jpg',
                    prefixIcon: const Icon(Icons.link),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () {
                  if (_mediaUrlController.text.isNotEmpty) {
                    setState(() {
                      _mediaUrls.add(_mediaUrlController.text);
                      _mediaUrlController.clear();
                    });
                  }
                },
                icon: const Icon(Icons.add_circle),
                color: Colors.blue,
              ),
            ],
          ),
          if (_mediaUrls.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _mediaUrls.map((url) {
                return Chip(
                  label: Text(
                    url.length > 30 ? '${url.substring(0, 30)}...' : url,
                    style: const TextStyle(fontSize: 11),
                  ),
                  deleteIcon: const Icon(Icons.close, size: 16),
                  onDeleted: () {
                    setState(() {
                      _mediaUrls.remove(url);
                    });
                  },
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 32),

          // Submit button
          ElevatedButton(
            onPressed: _handleSubmit,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              widget.initialTalent != null ? 'Update Talent' : 'Create Talent',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
