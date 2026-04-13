import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/booking_entity.dart';
import '../providers/booking_notifiers.dart';
import '../providers/booking_state.dart';

class RatingPage extends ConsumerStatefulWidget {
  final BookingEntity booking;
  const RatingPage({super.key, required this.booking});

  @override
  ConsumerState<RatingPage> createState() => _RatingPageState();
}

class _RatingPageState extends ConsumerState<RatingPage> {
  int _rating = 0;
  final _reviewController = TextEditingController();

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih rating terlebih dahulu')),
      );
      return;
    }
    await ref.read(ratingProvider.notifier).submit(
      bookingId: widget.booking.id,
      rating:    _rating,
      review:    _reviewController.text.trim().isEmpty
          ? null
          : _reviewController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<RatingState>(ratingProvider, (_, state) {
      if (state is RatingSuccess) {
        context.go('/my-bookings');
      } else if (state is RatingFailure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.failure.message),
              backgroundColor: AppColors.error),
        );
      }
    });

    final state   = ref.watch(ratingProvider);
    final loading = state is RatingLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Rate Your Experience')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 16),
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.star_outline, size: 36, color: AppColors.primary),
            ),
            const SizedBox(height: 20),
            const Text('How was your experience?', style: AppTextStyles.displayMedium,
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              widget.booking.assignedDriver != null
                  ? 'Rate your driver ${widget.booking.assignedDriver!.name}'
                  : 'Rate your booking experience',
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            // Star rating
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                final star = i + 1;
                return GestureDetector(
                  onTap: () => setState(() => _rating = star),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      star <= _rating ? Icons.star : Icons.star_border,
                      size: 42,
                      color: star <= _rating
                          ? const Color(0xFFF59E0B)
                          : AppColors.border,
                    ),
                  ),
                );
              }),
            ),

            if (_rating > 0) ...[
              const SizedBox(height: 8),
              Text(
                ['', 'Buruk', 'Kurang Baik', 'Cukup', 'Baik', 'Sangat Baik'][_rating],
                style: AppTextStyles.labelLarge.copyWith(
                  color: const Color(0xFFF59E0B),
                ),
              ),
            ],

            const SizedBox(height: 28),
            // Review input
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Review (opsional)', style: AppTextStyles.labelMedium),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _reviewController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Ceritakan pengalaman kamu...',
              ),
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: loading ? null : _submit,
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Submit Rating'),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.go('/my-bookings'),
              child: const Text('Lewati'),
            ),
          ],
        ),
      ),
    );
  }
}