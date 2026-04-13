import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:reservation_system_mobile/core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/resource_entity.dart';
import '../providers/booking_notifiers.dart';
import '../providers/booking_state.dart';
import '../widgets/booking_widgets.dart';

class ResourceListPage extends ConsumerStatefulWidget {
  const ResourceListPage({super.key});

  @override
  ConsumerState<ResourceListPage> createState() => _ResourceListPageState();
}

class _ResourceListPageState extends ConsumerState<ResourceListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  int? _selectedCategoryId;
  int _tabIndex = 0; // 0=All, 1=Vehicles, 2=Rooms

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController
        .addListener(() => setState(() => _tabIndex = _tabController.index));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(resourceListProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    if (_tabIndex == 1) {
      ref.read(resourceListProvider.notifier).filterVehicles(search: query);
    } else if (_tabIndex == 2) {
      ref.read(resourceListProvider.notifier).filterRooms(search: query);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(resourceListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Resources'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              // Search bar
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearch,
                  decoration: InputDecoration(
                    hintText: 'Search assets, IDs, or locations...',
                    prefixIcon: const Icon(Icons.search,
                        size: 18, color: AppColors.iconSecondary),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    filled: true,
                    fillColor: AppColors.surfaceVariant,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              // Tabs
              TabBar(
                controller: _tabController,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textSecondary,
                indicatorColor: AppColors.primary,
                indicatorSize: TabBarIndicatorSize.tab,
                tabs: const [
                  Tab(text: 'All'),
                  Tab(text: 'Vehicles'),
                  Tab(text: 'Rooms'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: switch (state) {
        ResourceListLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
        ResourceListFailure(:final failure) => EmptyState(
            icon: Icons.wifi_off_outlined,
            title: 'Gagal memuat data',
            subtitle: failure.message,
            actionLabel: 'Coba lagi',
            onAction: () => ref.read(resourceListProvider.notifier).load(),
          ),
        ResourceListSuccess(:final vehicles, :final rooms, :final categories) =>
          TabBarView(
            controller: _tabController,
            children: [
              // All
              _AllResourcesTab(vehicles: vehicles, rooms: rooms),
              // Vehicles
              _VehiclesTab(
                vehicles: vehicles,
                categories: categories,
                selectedCategoryId: _selectedCategoryId,
                onCategorySelected: (id) {
                  setState(() => _selectedCategoryId = id);
                  ref
                      .read(resourceListProvider.notifier)
                      .filterVehicles(categoryId: id);
                },
              ),
              // Rooms
              _RoomsTab(rooms: rooms),
            ],
          ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

class _AllResourcesTab extends StatelessWidget {
  final List<VehicleEntity> vehicles;
  final List<RoomEntity> rooms;

  const _AllResourcesTab({required this.vehicles, required this.rooms});

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      if (vehicles.isNotEmpty) ...[
        const _SectionLabel('Vehicles'),
        ...vehicles.map((v) => _ResourceCard.vehicle(v, context)),
      ],
      if (rooms.isNotEmpty) ...[
        const _SectionLabel('Rooms'),
        ...rooms.map((r) => _ResourceCard.room(r, context)),
      ],
    ];

    if (items.isEmpty) {
      return const EmptyState(
        icon: Icons.inbox_outlined,
        title: 'Tidak ada resource',
        subtitle: 'Belum ada resource yang tersedia saat ini.',
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: items,
    );
  }
}

class _VehiclesTab extends StatelessWidget {
  final List<VehicleEntity> vehicles;
  final List<VehicleCategoryEntity> categories;
  final int? selectedCategoryId;
  final void Function(int?) onCategorySelected;

  const _VehiclesTab({
    required this.vehicles,
    required this.categories,
    required this.selectedCategoryId,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Category filter chips
        if (categories.isNotEmpty)
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                _FilterChip(
                  label: 'All',
                  isSelected: selectedCategoryId == null,
                  onTap: () => onCategorySelected(null),
                ),
                ...categories.map((c) => _FilterChip(
                      label: c.name,
                      isSelected: selectedCategoryId == c.id,
                      onTap: () => onCategorySelected(c.id),
                    )),
              ],
            ),
          ),
        Expanded(
          child: vehicles.isEmpty
              ? const EmptyState(
                  icon: Icons.directions_car_outlined,
                  title: 'Tidak ada kendaraan',
                  subtitle: 'Tidak ada kendaraan yang sesuai filter.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: vehicles.length,
                  itemBuilder: (_, i) =>
                      _ResourceCard.vehicle(vehicles[i], context),
                ),
        ),
      ],
    );
  }
}

class _RoomsTab extends StatelessWidget {
  final List<RoomEntity> rooms;
  const _RoomsTab({required this.rooms});

  @override
  Widget build(BuildContext context) {
    if (rooms.isEmpty) {
      return const EmptyState(
        icon: Icons.meeting_room_outlined,
        title: 'Tidak ada ruangan',
        subtitle: 'Tidak ada ruangan yang tersedia saat ini.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: rooms.length,
      itemBuilder: (_, i) => _ResourceCard.room(rooms[i], context),
    );
  }
}

// ─── Resource Card ─────────────────────────────────────────────────────────

class _ResourceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String id;
  final bool isAvailable;
  final IconData icon;
  final VoidCallback? onBookNow;
  final VoidCallback? onDetail;

  const _ResourceCard({
    required this.title,
    required this.subtitle,
    required this.id,
    required this.isAvailable,
    required this.icon,
    this.onBookNow,
    this.onDetail,
  });

  factory _ResourceCard.vehicle(VehicleEntity v, BuildContext context) {
    return _ResourceCard(
      title: v.fullName,
      subtitle: '${v.category.name} • ${v.capacity} Seats',
      id: '#VH-${v.id.toString().padLeft(3, '0')}',
      isAvailable: v.isAvailable,
      icon: Icons.directions_car_outlined,

      // ✅ Langsung ke form booking
      onBookNow: () => context.push(
        AppPaths.createBooking,
        extra: {
          'resourceId': v.resource.id,
          'resourceName': v.fullName,
          'resourceLocation': null,
          'resourceType': ResourceType.vehicle,
        },
      ),
      onDetail: () => context.push('/vehicle/${v.id}'), // ← ke detail page
    );
  }

  factory _ResourceCard.room(RoomEntity r, BuildContext context) {
    return _ResourceCard(
      title: r.name,
      subtitle: '${r.location} • Seats ${r.capacity}',
      id: '#RM-${r.id.toString().padLeft(3, '0')}',
      isAvailable: r.isAvailable,
      icon: Icons.meeting_room_outlined,

      // ✅ Langsung ke form booking
      onBookNow: () => context.push(
        AppPaths.createBooking,
        extra: {
          'resourceId': r.resource.id,
          'resourceName': r.name,
          'resourceLocation': r.location,
          'resourceType': ResourceType.room,
        },
      ),
      onDetail: () => context.push('/room/${r.id}'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onDetail, // ← tap card keseluruhan → detail
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image area
            Stack(
              children: [
                Container(
                  height: 160,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(14),
                    ),
                  ),
                  child: Icon(icon, size: 56, color: AppColors.border),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: ResourceStatusChip(
                    label: isAvailable ? 'Available' : 'In Use',
                    isAvailable: isAvailable,
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: AppTextStyles.labelLarge,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(id, style: AppTextStyles.caption),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(subtitle, style: AppTextStyles.bodyMedium),
                  const SizedBox(height: 12),

                  // ✅ Tombol punya onTap sendiri
                  // GestureDetector.onTap di atas tidak akan terpicu
                  // karena tombol sudah consume event-nya
                  if (isAvailable)
                    SizedBox(
                      width: double.infinity,
                      height: 42,
                      child: ElevatedButton(
                        onPressed: onBookNow, // ← langsung ke create booking
                        child: const Text('Book Now'),
                      ),
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      height: 42,
                      child: OutlinedButton(
                        onPressed: onDetail, // ← sama dengan tap card
                        child: const Text('See Details'),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 4),
      child: Text(label, style: AppTextStyles.headingMedium),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
