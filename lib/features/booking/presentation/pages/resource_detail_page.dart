import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:reservation_system_mobile/features/booking/presentation/widgets/resource_detail_bottom_bar.dart';
import 'package:reservation_system_mobile/features/booking/presentation/widgets/resource_detail_section.dart';
import 'package:reservation_system_mobile/features/booking/presentation/widgets/resource_hero_image.dart';
import 'package:reservation_system_mobile/features/booking/presentation/widgets/resource_info_chip_data.dart';
import 'package:reservation_system_mobile/features/booking/presentation/widgets/resource_info_chip_row.dart';
import 'package:reservation_system_mobile/features/booking/presentation/widgets/spec_row.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/resource_entity.dart';
import '../providers/booking_notifiers.dart';
import '../providers/booking_state.dart';
import '../widgets/booking_widgets.dart';

class ResourceDetailPage extends ConsumerStatefulWidget {
  final int resourceId;
  final ResourceType resourceType;

  const ResourceDetailPage({
    super.key,
    required this.resourceId,
    required this.resourceType,
  });

  @override
  ConsumerState<ResourceDetailPage> createState() =>
      _ResourceDetailPageState();
}

class _ResourceDetailPageState extends ConsumerState<ResourceDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.resourceType == ResourceType.vehicle) {
        ref
            .read(resourceDetailProvider.notifier)
            .loadVehicle(widget.resourceId);
      } else {
        ref
            .read(resourceDetailProvider.notifier)
            .loadRoom(widget.resourceId);
      }
    });
  }

  void _goToCreateBooking({
    required int resourceId,
    required String name,
    required ResourceType type,
    String? location,
  }) {
    context.push(
      AppPaths.createBooking,
      extra: {
        'resourceId':       resourceId,
        'resourceName':     name,
        'resourceLocation': location,
        'resourceType':     type,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(resourceDetailProvider);

    return switch (state) {
      ResourceDetailLoading() => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),

      ResourceDetailFailure(:final failure) => Scaffold(
          appBar: AppBar(title: const Text('Resource Details')),
          body: EmptyState(
            icon: Icons.error_outline,
            title: 'Gagal memuat',
            subtitle: failure.message,
            actionLabel: 'Coba lagi',
            onAction: () {
              if (widget.resourceType == ResourceType.vehicle) {
                ref
                    .read(resourceDetailProvider.notifier)
                    .loadVehicle(widget.resourceId);
              } else {
                ref
                    .read(resourceDetailProvider.notifier)
                    .loadRoom(widget.resourceId);
              }
            },
          ),
        ),

      ResourceDetailVehicle(:final vehicle) => _VehicleDetailScaffold(
          vehicle: vehicle,
          onBookNow: () => _goToCreateBooking(
            resourceId: vehicle.resource.id,
            name:       vehicle.fullName,
            type:       ResourceType.vehicle,
          ),
        ),

      ResourceDetailRoom(:final room) => _RoomDetailScaffold(
          room:      room,
          onBookNow: () => _goToCreateBooking(
            resourceId: room.resource.id,
            name:       room.name,
            type:       ResourceType.room,
            location:   room.location,
          ),
        ),

      _ => const Scaffold(body: SizedBox.shrink()),
    };
  }
}

// ─── Vehicle Detail Scaffold ───────────────────────────────────────────────

class _VehicleDetailScaffold extends StatelessWidget {
  final VehicleEntity vehicle;
  final VoidCallback onBookNow;

  const _VehicleDetailScaffold({
    required this.vehicle,
    required this.onBookNow,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true,
      appBar: _TransparentAppBar(),
      bottomNavigationBar: ResourceDetailBottomBar(
        isAvailable: vehicle.isAvailable,
        onBookNow:   onBookNow,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero image
            ResourceHeroImage(
              placeholderIcon: Icons.directions_car_outlined,
              statusLabel:     vehicle.resource.status.label,
              isAvailable:     vehicle.isAvailable,
              height:          260,
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nama
                  Text(vehicle.fullName, style: AppTextStyles.displayMedium),
                  const SizedBox(height: 6),
                  // Plate number sebagai subtitle
                  Row(
                    children: [
                      const Icon(
                        Icons.pin_outlined,
                        size: 14,
                        color: AppColors.iconSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        vehicle.plateNumber,
                        style: AppTextStyles.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Info chips — 3 kolom sesuai desain
                  ResourceInfoChipRow(
                    chips: [
                      ResourceInfoChipData(
                        icon:     Icons.people_outline,
                        value:    '${vehicle.capacity} Seats',
                        sublabel: 'CAPACITY',
                      ),
                      ResourceInfoChipData(
                        icon:     Icons.category_outlined,
                        value:    vehicle.category.name,
                        sublabel: 'CATEGORY',
                      ),
                      ResourceInfoChipData(
                        icon:     Icons.calendar_today_outlined,
                        value:    '${vehicle.year}',
                        sublabel: 'YEAR',
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Spesifikasi
                  ResourceDetailSection(
                    title: 'Spesifikasi Kendaraan',
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color:        Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border:       Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          SpecRow(label: 'Brand',     value: vehicle.brand),
                          SpecRow(label: 'Model',     value: vehicle.model),
                          SpecRow(label: 'Tahun',     value: '${vehicle.year}'),
                          SpecRow(
                            label: 'Odometer',
                            value: '${vehicle.currentOdometer} km',
                          ),
                          SpecRow(
                            label:  'Kapasitas',
                            value:  '${vehicle.capacity} penumpang',
                            isLast: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Room Detail Scaffold ──────────────────────────────────────────────────

class _RoomDetailScaffold extends StatelessWidget {
  final RoomEntity room;
  final VoidCallback onBookNow;

  const _RoomDetailScaffold({
    required this.room,
    required this.onBookNow,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true,
      appBar: _TransparentAppBar(),
      bottomNavigationBar: ResourceDetailBottomBar(
        isAvailable: room.isAvailable,
        onBookNow:   onBookNow,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero image
            ResourceHeroImage(
              placeholderIcon: Icons.meeting_room_outlined,
              statusLabel:     room.resource.status.label,
              isAvailable:     room.isAvailable,
              height:          260,
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nama
                  Text(room.name, style: AppTextStyles.displayMedium),
                  const SizedBox(height: 6),
                  // Lokasi sebagai subtitle
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: AppColors.iconSecondary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          room.location,
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Info chips — 2 kolom karena data room lebih sedikit
                  ResourceInfoChipRow(
                    chips: [
                      ResourceInfoChipData(
                        icon:     Icons.people_outline,
                        value:    '${room.capacity} Seats',
                        sublabel: 'CAPACITY',
                      ),
                      ResourceInfoChipData(
                        icon:     Icons.meeting_room_outlined,
                        value:    'Room',
                        sublabel: 'TYPE',
                      ),
                      ResourceInfoChipData(
                        icon:     Icons.circle_outlined,
                        value:    room.resource.status.label,
                        sublabel: 'STATUS',
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Detail
                  ResourceDetailSection(
                    title: 'Detail Ruangan',
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color:        Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border:       Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          SpecRow(
                            label: 'Nama Ruangan',
                            value: room.name,
                          ),
                          SpecRow(
                            label: 'Lokasi',
                            value: room.location,
                          ),
                          SpecRow(
                            label:  'Kapasitas',
                            value:  '${room.capacity} orang',
                            isLast: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Transparent AppBar ────────────────────────────────────────────────────
// AppBar transparan yang overlay di atas hero image

class _TransparentAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: GestureDetector(
        onTap: () => context.pop(),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color:        Colors.white.withOpacity(0.9),
            shape:        BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color:      Colors.black.withOpacity(0.1),
                blurRadius: 6,
              ),
            ],
          ),
          child: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        ),
      ),
      actions: [
        // Share button
        Container(
          margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
          decoration: BoxDecoration(
            color:  Colors.white.withOpacity(0.9),
            shape:  BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color:      Colors.black.withOpacity(0.1),
                blurRadius: 6,
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(Icons.share_outlined,
                size: 18, color: AppColors.textPrimary),
            onPressed: () {},
          ),
        ),
        // More button
        Container(
          margin: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
          decoration: BoxDecoration(
            color:  Colors.white.withOpacity(0.9),
            shape:  BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color:      Colors.black.withOpacity(0.1),
                blurRadius: 6,
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(Icons.more_vert,
                size: 18, color: AppColors.textPrimary),
            onPressed: () {},
          ),
        ),
      ],
    );
  }
}