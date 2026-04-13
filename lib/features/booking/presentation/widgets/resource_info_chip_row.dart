import 'package:flutter/material.dart';
import 'package:reservation_system_mobile/features/booking/presentation/widgets/resource_info_chip_data.dart';

class ResourceInfoChipRow extends StatelessWidget {
  final List<ResourceInfoChipData> chips;

  const ResourceInfoChipRow({super.key, required this.chips});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: chips.asMap().entries.map((entry) {
        final i    = entry.key;
        final chip = entry.value;
        return Expanded(
          child: Row(
            children: [
              Expanded(child: ResourceInfoChip(data: chip)),
              if (i < chips.length - 1) const SizedBox(width: 10),
            ],
          ),
        );
      }).toList(),
    );
  }
}
