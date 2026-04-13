import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/resource_entity.dart';
import '../providers/booking_notifiers.dart';
import '../providers/booking_state.dart';

class CreateBookingPage extends ConsumerStatefulWidget {
  final int resourceId;
  final String resourceName;
  final String? resourceLocation;
  final ResourceType resourceType;

  const CreateBookingPage({
    super.key,
    required this.resourceId,
    required this.resourceName,
    this.resourceLocation,
    required this.resourceType,
  });

  @override
  ConsumerState<CreateBookingPage> createState() => _CreateBookingPageState();
}

class _CreateBookingPageState extends ConsumerState<CreateBookingPage> {
  DateTime? _startDate;
  DateTime? _endDate;
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime   = const TimeOfDay(hour: 11, minute: 0);
  final _purposeController = TextEditingController();
  bool _purposeTouched = false;
  DateTime _focusedMonth = DateTime.now();

  @override
  void dispose() {
    _purposeController.dispose();
    super.dispose();
  }

  DateTime _combine(DateTime date, TimeOfDay time) => DateTime(
        date.year, date.month, date.day, time.hour, time.minute);

  String _formatDate(DateTime dt) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun',
                    'Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${months[dt.month - 1]} ${dt.day}';
  }

  String _formatTime(TimeOfDay t) {
    final h  = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final m  = t.minute.toString().padLeft(2, '0');
    final ap = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $ap';
  }

  Duration? get _duration {
    if (_startDate == null || _endDate == null) return null;
    final start = _combine(_startDate!, _startTime);
    final end   = _combine(_endDate!, _endTime);
    return end.isAfter(start) ? end.difference(start) : null;
  }

  String get _durationLabel {
    final d = _duration;
    if (d == null) return '—';
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    if (m == 0) return '$h Hour${h > 1 ? 's' : ''}';
    return '$h.${(m / 60 * 10).round()} Hours';
  }

  Future<void> _pickTime(bool isStart) async {
    final t = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
    );
    if (t != null) {
      setState(() {
        if (isStart) _startTime = t;
        else _endTime = t;
      });
    }
  }

  void _onDayTapped(DateTime day) {
    if (day.isBefore(DateTime.now().subtract(const Duration(days: 1)))) return;
    setState(() {
      if (_startDate == null || (_startDate != null && _endDate != null)) {
        _startDate = day;
        _endDate   = null;
      } else {
        if (day.isBefore(_startDate!)) {
          _endDate   = _startDate;
          _startDate = day;
        } else {
          _endDate = day;
        }
      }
    });
  }

  bool _isInRange(DateTime day) {
    if (_startDate == null || _endDate == null) return false;
    return day.isAfter(_startDate!.subtract(const Duration(days: 1))) &&
        day.isBefore(_endDate!.add(const Duration(days: 1)));
  }

  Future<void> _submit() async {
    setState(() => _purposeTouched = true);
    if (_startDate == null || _endDate == null) {
      _showSnack('Pilih tanggal mulai dan selesai');
      return;
    }
    if (_purposeController.text.trim().isEmpty) return;

    await ref.read(createBookingProvider.notifier).submit(
      resourceId: widget.resourceId,
      startDate:  _combine(_startDate!, _startTime),
      endDate:    _combine(_endDate!, _endTime),
      purpose:    _purposeController.text,
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<CreateBookingState>(createBookingProvider, (_, state) {
      if (state is CreateBookingSuccess) {
        context.pushReplacement(
          '/booking/${state.booking.id}',
          extra: state.booking,
        );
      } else if (state is CreateBookingFailure) {
        _showSnack(state.failure.message);
      }
    });

    final state   = ref.watch(createBookingProvider);
    final loading = state is CreateBookingLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Create New Booking')),
      bottomNavigationBar: _BottomBar(
        durationLabel: _durationLabel,
        dateLabel: _startDate == null
            ? 'Select dates'
            : _endDate == null
                ? _formatDate(_startDate!)
                : '${_formatDate(_startDate!)} – ${_formatDate(_endDate!)}',
        isLoading: loading,
        onSubmit: _submit,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Selected resource card
            _SelectedResourceCard(
              name:     widget.resourceName,
              location: widget.resourceLocation ?? '',
              type:     widget.resourceType,
              onChange: () => context.pop(),
            ),
            const SizedBox(height: 24),

            // Calendar header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Select Dates', style: AppTextStyles.headingMedium),
                Row(
                  children: [
                    Container(
                      width: 8, height: 8,
                      margin: const EdgeInsets.only(right: 4),
                      decoration: const BoxDecoration(
                        color: AppColors.primary, shape: BoxShape.circle),
                    ),
                    const Text('Available', style: AppTextStyles.caption),
                    const SizedBox(width: 12),
                    Container(
                      width: 8, height: 8,
                      margin: const EdgeInsets.only(right: 4),
                      decoration: const BoxDecoration(
                        color: AppColors.border, shape: BoxShape.circle),
                    ),
                    const Text('Booked', style: AppTextStyles.caption),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Calendar
            _BookingCalendar(
              focusedMonth:  _focusedMonth,
              startDate:     _startDate,
              endDate:       _endDate,
              onDayTapped:   _onDayTapped,
              isInRange:     _isInRange,
              onMonthChange: (d) => setState(() => _focusedMonth = d),
            ),
            const SizedBox(height: 20),

            // Time pickers
            Row(
              children: [
                Expanded(
                  child: _TimePicker(
                    label: 'Start Time',
                    time: _formatTime(_startTime),
                    onTap: () => _pickTime(true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TimePicker(
                    label: 'End Time',
                    time: _formatTime(_endTime),
                    onTap: () => _pickTime(false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Purpose
            const Text('Purpose of Booking', style: AppTextStyles.labelMedium),
            const SizedBox(height: 6),
            TextFormField(
              controller: _purposeController,
              maxLines: 4,
              onChanged: (_) => setState(() => _purposeTouched = true),
              decoration: InputDecoration(
                hintText: 'Weekly project sync and resource planning...',
                errorText: _purposeTouched && _purposeController.text.trim().isEmpty
                    ? 'Tujuan tidak boleh kosong'
                    : null,
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}

class _SelectedResourceCard extends StatelessWidget {
  final String name;
  final String location;
  final ResourceType type;
  final VoidCallback onChange;

  const _SelectedResourceCard({
    required this.name,
    required this.location,
    required this.type,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              type == ResourceType.vehicle
                  ? Icons.directions_car_outlined
                  : Icons.meeting_room_outlined,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('SELECTED RESOURCE',
                    style: TextStyle(fontSize: 10, color: AppColors.primary,
                        fontWeight: FontWeight.w600, letterSpacing: 0.5)),
                Text(name, style: AppTextStyles.labelLarge),
                if (location.isNotEmpty)
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 12, color: AppColors.iconSecondary),
                      const SizedBox(width: 2),
                      Text(location, style: AppTextStyles.caption),
                    ],
                  ),
              ],
            ),
          ),
          TextButton(onPressed: onChange, child: const Text('Change')),
        ],
      ),
    );
  }
}

class _BookingCalendar extends StatelessWidget {
  final DateTime focusedMonth;
  final DateTime? startDate;
  final DateTime? endDate;
  final void Function(DateTime) onDayTapped;
  final bool Function(DateTime) isInRange;
  final void Function(DateTime) onMonthChange;

  const _BookingCalendar({
    required this.focusedMonth,
    required this.startDate,
    required this.endDate,
    required this.onDayTapped,
    required this.isInRange,
    required this.onMonthChange,
  });

  static const _months = ['January','February','March','April','May','June',
      'July','August','September','October','November','December'];
  static const _days = ['Su','Mo','Tu','We','Th','Fr','Sa'];

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(focusedMonth.year, focusedMonth.month, 1);
    final daysInMonth = DateTime(focusedMonth.year, focusedMonth.month + 1, 0).day;
    final startWeekday = firstDay.weekday % 7;
    final today = DateTime.now();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          // Month navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () => onMonthChange(
                  DateTime(focusedMonth.year, focusedMonth.month - 1),
                ),
              ),
              Text(
                '${_months[focusedMonth.month - 1]} ${focusedMonth.year}',
                style: AppTextStyles.labelLarge,
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () => onMonthChange(
                  DateTime(focusedMonth.year, focusedMonth.month + 1),
                ),
              ),
            ],
          ),
          // Day headers
          Row(
            children: _days.map((d) => Expanded(
              child: Center(
                child: Text(d,
                    style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600)),
              ),
            )).toList(),
          ),
          const SizedBox(height: 8),
          // Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              childAspectRatio: 1,
            ),
            itemCount: startWeekday + daysInMonth,
            itemBuilder: (_, index) {
              if (index < startWeekday) return const SizedBox();
              final day = DateTime(focusedMonth.year, focusedMonth.month,
                  index - startWeekday + 1);
              final isPast    = day.isBefore(DateTime(today.year, today.month, today.day));
              final isStart   = startDate != null && _isSameDay(day, startDate!);
              final isEnd     = endDate != null && _isSameDay(day, endDate!);
              final inRange   = isInRange(day);
              final isToday   = _isSameDay(day, today);

              return GestureDetector(
                onTap: isPast ? null : () => onDayTapped(day),
                child: Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isStart || isEnd
                        ? AppColors.primary
                        : inRange
                            ? AppColors.primaryLight
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Text(
                        '${day.day}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isStart || isEnd || isToday
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: isStart || isEnd
                              ? Colors.white
                              : isPast
                                  ? AppColors.textHint
                                  : AppColors.textPrimary,
                        ),
                      ),
                      if (isToday && !isStart && !isEnd)
                        Positioned(
                          bottom: 3,
                          child: Container(
                            width: 4, height: 4,
                            decoration: const BoxDecoration(
                              color: AppColors.primary, shape: BoxShape.circle),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _TimePicker extends StatelessWidget {
  final String label;
  final String time;
  final VoidCallback onTap;

  const _TimePicker({required this.label, required this.time, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelMedium),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(time, style: AppTextStyles.labelLarge),
                const Icon(Icons.access_time, size: 16, color: AppColors.iconSecondary),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  final String durationLabel;
  final String dateLabel;
  final bool isLoading;
  final VoidCallback onSubmit;

  const _BottomBar({
    required this.durationLabel,
    required this.dateLabel,
    required this.isLoading,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Total Duration', style: AppTextStyles.caption),
              Text(durationLabel, style: AppTextStyles.labelLarge),
              Text(dateLabel, style: AppTextStyles.caption),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : onSubmit,
                icon: isLoading
                    ? const SizedBox(
                        width: 16, height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.send, size: 16),
                label: const Text('Submit Booking'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}