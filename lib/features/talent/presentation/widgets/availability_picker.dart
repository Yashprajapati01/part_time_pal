import 'package:flutter/material.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/availability_entity.dart';

/// A widget for selecting availability schedule with day and time selection.
///
/// Provides interactive day selection and time pickers for weekdays and weekends.
class AvailabilityPicker extends StatefulWidget {
  final AvailabilityEntity? initialAvailability;
  final ValueChanged<AvailabilityEntity> onAvailabilityChanged;

  const AvailabilityPicker({
    super.key,
    this.initialAvailability,
    required this.onAvailabilityChanged,
  });

  @override
  State<AvailabilityPicker> createState() => _AvailabilityPickerState();
}

class _AvailabilityPickerState extends State<AvailabilityPicker> {
  // Selected days
  final Set<String> _selectedDays = {};

  // Time ranges
  TimeOfDay? _weekdayStartTime;
  TimeOfDay? _weekdayEndTime;
  TimeOfDay? _weekendStartTime;
  TimeOfDay? _weekendEndTime;

  final List<String> _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
  final List<String> _weekendDays = ['Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    _parseInitialAvailability();
  }

  void _parseInitialAvailability() {
    if (widget.initialAvailability != null) {
      // Parse the initial availability string
      // For now, just set default times if text exists
      if (widget.initialAvailability!.weekdays.isNotEmpty) {
        _selectedDays.addAll(_weekdays);
        _weekdayStartTime = const TimeOfDay(hour: 9, minute: 0);
        _weekdayEndTime = const TimeOfDay(hour: 17, minute: 0);
      }
      if (widget.initialAvailability!.weekends.isNotEmpty) {
        _selectedDays.addAll(_weekendDays);
        _weekendStartTime = const TimeOfDay(hour: 10, minute: 0);
        _weekendEndTime = const TimeOfDay(hour: 14, minute: 0);
      }
    }
  }

  void _notifyParent() {
    final hasWeekdays = _selectedDays.any(_weekdays.contains);
    final hasWeekends = _selectedDays.any(_weekendDays.contains);

    String weekdaysText = '';
    String weekendsText = '';

    if (hasWeekdays && _weekdayStartTime != null && _weekdayEndTime != null) {
      weekdaysText =
          '${_formatTime(_weekdayStartTime!)} - ${_formatTime(_weekdayEndTime!)}';
    }

    if (hasWeekends && _weekendStartTime != null && _weekendEndTime != null) {
      weekendsText =
          '${_formatTime(_weekendStartTime!)} - ${_formatTime(_weekendEndTime!)}';
    }

    if (weekdaysText.isNotEmpty || weekendsText.isNotEmpty) {
      widget.onAvailabilityChanged(
        AvailabilityEntity(
          weekdays: weekdaysText.isEmpty ? 'Not available' : weekdaysText,
          weekends: weekendsText.isEmpty ? 'Not available' : weekendsText,
        ),
      );
    }
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  Future<void> _selectTime(
    BuildContext context,
    bool isWeekday,
    bool isStart,
  ) async {
    final initialTime = isWeekday
        ? (isStart ? _weekdayStartTime : _weekdayEndTime)
        : (isStart ? _weekendStartTime : _weekendEndTime);

    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime ?? TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() {
        if (isWeekday) {
          if (isStart) {
            _weekdayStartTime = picked;
          } else {
            _weekdayEndTime = picked;
          }
        } else {
          if (isStart) {
            _weekendStartTime = picked;
          } else {
            _weekendEndTime = picked;
          }
        }
        _notifyParent();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasWeekdays = _selectedDays.any(_weekdays.contains);
    final hasWeekends = _selectedDays.any(_weekendDays.contains);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Your Availability',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        // Info card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue.shade200),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Select days and set your working hours',
                  style: TextStyle(color: Colors.blue.shade900, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Weekdays section
        Text(
          'Weekdays',
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),

        // Weekday chips
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _weekdays.map((day) {
            final isSelected = _selectedDays.contains(day);
            return FilterChip(
              label: Text(day),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedDays.add(day);
                  } else {
                    _selectedDays.remove(day);
                  }
                  _notifyParent();
                });
              },
              selectedColor: Colors.blue.shade100,
              checkmarkColor: Colors.blue.shade700,
            );
          }).toList(),
        ),

        // Weekday time pickers
        if (hasWeekdays) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _TimePickerButton(
                  label: 'Start Time',
                  time: _weekdayStartTime,
                  onTap: () => _selectTime(context, true, true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TimePickerButton(
                  label: 'End Time',
                  time: _weekdayEndTime,
                  onTap: () => _selectTime(context, true, false),
                ),
              ),
            ],
          ),
        ],

        const SizedBox(height: 24),

        // Weekends section
        Text(
          'Weekends',
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),

        // Weekend chips
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _weekendDays.map((day) {
            final isSelected = _selectedDays.contains(day);
            return FilterChip(
              label: Text(day),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedDays.add(day);
                  } else {
                    _selectedDays.remove(day);
                  }
                  _notifyParent();
                });
              },
              selectedColor: Colors.orange.shade100,
              checkmarkColor: Colors.orange.shade700,
            );
          }).toList(),
        ),

        // Weekend time pickers
        if (hasWeekends) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _TimePickerButton(
                  label: 'Start Time',
                  time: _weekendStartTime,
                  onTap: () => _selectTime(context, false, true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TimePickerButton(
                  label: 'End Time',
                  time: _weekendEndTime,
                  onTap: () => _selectTime(context, false, false),
                ),
              ),
            ],
          ),
        ],

        const SizedBox(height: 20),

        // Preview section
        if (_selectedDays.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: Colors.green.shade700,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Your Availability',
                      style: TextStyle(
                        color: Colors.green.shade900,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (hasWeekdays &&
                    _weekdayStartTime != null &&
                    _weekdayEndTime != null)
                  _AvailabilityRow(
                    icon: Icons.work_outline,
                    label: 'Weekdays',
                    days: _selectedDays.where(_weekdays.contains).join(', '),
                    time:
                        '${_formatTime(_weekdayStartTime!)} - ${_formatTime(_weekdayEndTime!)}',
                  ),
                if (hasWeekdays && hasWeekends) const SizedBox(height: 8),
                if (hasWeekends &&
                    _weekendStartTime != null &&
                    _weekendEndTime != null)
                  _AvailabilityRow(
                    icon: Icons.weekend_outlined,
                    label: 'Weekends',
                    days: _selectedDays.where(_weekendDays.contains).join(', '),
                    time:
                        '${_formatTime(_weekendStartTime!)} - ${_formatTime(_weekendEndTime!)}',
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TimePickerButton extends StatelessWidget {
  final String label;
  final TimeOfDay? time;
  final VoidCallback onTap;

  const _TimePickerButton({
    required this.label,
    required this.time,
    required this.onTap,
  });

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
          color: Colors.white,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.access_time, size: 18, color: Colors.grey.shade700),
                const SizedBox(width: 8),
                Text(
                  time != null ? _formatTime(time!) : 'Select',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: time != null ? Colors.black87 : Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AvailabilityRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String days;
  final String time;

  const _AvailabilityRow({
    required this.icon,
    required this.label,
    required this.days,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.green.shade700),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$label: $days',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.green.shade900,
                ),
              ),
              Text(
                time,
                style: TextStyle(fontSize: 13, color: Colors.green.shade800),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
