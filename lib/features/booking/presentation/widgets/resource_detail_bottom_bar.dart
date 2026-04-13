import 'package:flutter/material.dart';

class ResourceDetailBottomBar extends StatelessWidget {
  final bool isAvailable;
  final VoidCallback? onBookNow;

  const ResourceDetailBottomBar({
    super.key,
    required this.isAvailable,
    this.onBookNow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton.icon(
          onPressed: isAvailable ? onBookNow : null,
          icon: const Icon(Icons.add_circle_outline, size: 18),
          label: Text(
            isAvailable ? 'Create Booking' : 'Tidak Tersedia',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
