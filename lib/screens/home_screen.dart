import 'package:material_ui/material_ui.dart';

import '../models/food_post_model.dart';
import '../models/user_model.dart';

/// Presentation-only wrapper combining a [FoodPostModel] with sample
/// distance text for UI preview until GPS/backend integration is added.
class _SampleFoodListing {
  final FoodPostModel post;
  final double sampleDistanceKm;

  const _SampleFoodListing({
    required this.post,
    required this.sampleDistanceKm,
  });
}

/// Initial HomeScreen UI wireframe for FoodShare using sample data.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// Sample donors indexed by `uid` so each food post matches its donor via `donorId`.
  static const Map<String, UserModel> _sampleDonors = {
    'donor_1': UserModel(
      uid: 'donor_1',
      name: 'Ayesha Rahman',
      phone: '01700-000001',
      email: 'ayesha.demo@example.com',
      lat: 23.7461,
      lng: 90.3742,
      receivedCount: 1,
    ),
    'donor_2': UserModel(
      uid: 'donor_2',
      name: 'Karim Uddin',
      phone: '01700-000002',
      email: 'karim.demo@example.com',
      lat: 23.7485,
      lng: 90.3760,
      receivedCount: 0,
    ),
    'donor_3': UserModel(
      uid: 'donor_3',
      name: 'Nusrat Jahan',
      phone: '01700-000003',
      email: 'nusrat.demo@example.com',
      lat: 23.7440,
      lng: 90.3715,
      receivedCount: 2,
    ),
    'donor_4': UserModel(
      uid: 'donor_4',
      name: 'Tariq Hasan',
      phone: '01700-000004',
      email: 'tariq.demo@example.com',
      lat: 23.7502,
      lng: 90.3790,
      receivedCount: 0,
    ),
  };

  /// Builds sample leftover food posts for the initial UI preview.
  List<_SampleFoodListing> _buildSampleListings() {
    final DateTime now = DateTime.now();

    return [
      _SampleFoodListing(
        sampleDistanceKm: 0.4,
        post: FoodPostModel(
          postId: 'post_1',
          donorId: 'donor_1',
          donorName: _sampleDonors['donor_1']?.name ?? 'Community Donor',
          title: 'Rice and Chicken',
          quantity: '3 plates',
          expiryTime: now.add(const Duration(hours: 3)),
          lat: 23.7461,
          lng: 90.3742,
          status: 'available',
          createdAt: now.subtract(const Duration(minutes: 25)),
        ),
      ),
      _SampleFoodListing(
        sampleDistanceKm: 0.7,
        post: FoodPostModel(
          postId: 'post_2',
          donorId: 'donor_2',
          donorName: _sampleDonors['donor_2']?.name ?? 'Community Donor',
          title: 'Vegetable Khichuri',
          quantity: '4 boxes',
          expiryTime: now.add(const Duration(hours: 4)),
          lat: 23.7485,
          lng: 90.3760,
          status: 'available',
          createdAt: now.subtract(const Duration(minutes: 40)),
        ),
      ),
      _SampleFoodListing(
        sampleDistanceKm: 1.1,
        post: FoodPostModel(
          postId: 'post_3',
          donorId: 'donor_3',
          donorName: _sampleDonors['donor_3']?.name ?? 'Community Donor',
          title: 'Fresh Seasonal Fruits',
          quantity: '2 kg basket',
          expiryTime: now.add(const Duration(hours: 8)),
          lat: 23.7440,
          lng: 90.3715,
          status: 'available',
          createdAt: now.subtract(const Duration(hours: 1)),
        ),
      ),
      _SampleFoodListing(
        sampleDistanceKm: 1.5,
        post: FoodPostModel(
          postId: 'post_4',
          donorId: 'donor_4',
          donorName: _sampleDonors['donor_4']?.name ?? 'Community Donor',
          title: 'Homemade Bread',
          quantity: '6 pieces',
          expiryTime: now.add(const Duration(hours: 6)),
          lat: 23.7502,
          lng: 90.3790,
          status: 'available',
          createdAt: now.subtract(const Duration(hours: 1, minutes: 20)),
        ),
      ),
    ];
  }

  /// Shows a preview SnackBar when the user taps "Request Food".
  void _handleRequestTap(BuildContext context, FoodPostModel post) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Request action selected for ${post.title}!'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final List<_SampleFoodListing> sampleListings = _buildSampleListings();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.volunteer_activism_rounded,
                color: colorScheme.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'FoodShare',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
        actions: [
          // Visual-only notification and profile icons for the initial wireframe.
          IconButton(
            onPressed: () {},
            tooltip: 'Notifications (preview)',
            icon: const Icon(Icons.notifications_outlined),
          ),
          IconButton(
            onPressed: () {},
            tooltip: 'Profile (preview)',
            icon: const Icon(Icons.account_circle_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                _WelcomeBanner(colorScheme: colorScheme),
                const SizedBox(height: 14),
                _SampleLocationCard(colorScheme: colorScheme),
                const SizedBox(height: 20),
                _SectionHeader(
                  title: 'Available Food',
                  countLabel: '${sampleListings.length} sample posts',
                  colorScheme: colorScheme,
                ),
                const SizedBox(height: 12),
                for (final item in sampleListings) ...[
                  _FoodPostCard(
                    post: item.post,
                    donor: _sampleDonors[item.post.donorId],
                    sampleDistanceKm: item.sampleDistanceKm,
                    onRequestTap: () => _handleRequestTap(context, item.post),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Welcome banner introducing the FoodShare community mission.
class _WelcomeBanner extends StatelessWidget {
  final ColorScheme colorScheme;

  const _WelcomeBanner({required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primary,
            colorScheme.primary.withValues(alpha: 0.84),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Share More, Waste Less',
            style: textTheme.titleLarge?.copyWith(
              color: colorScheme.onPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Discover extra food shared by your nearby community.',
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onPrimary.withValues(alpha: 0.92),
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

/// Displays a clearly labeled sample/demo location without requesting GPS.
class _SampleLocationCard extends StatelessWidget {
  final ColorScheme colorScheme;

  const _SampleLocationCard({required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.location_on_outlined,
            color: colorScheme.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sample Location (Demo)',
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Dhanmondi, Dhaka • Demo area only (GPS not enabled)',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Header row for the available food posts list.
class _SectionHeader extends StatelessWidget {
  final String title;
  final String countLabel;
  final ColorScheme colorScheme;

  const _SectionHeader({
    required this.title,
    required this.countLabel,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: colorScheme.onSurface,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            countLabel,
            style: textTheme.labelSmall?.copyWith(
              color: colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// Reusable card widget displaying a single food post and its donor details.
class _FoodPostCard extends StatelessWidget {
  final FoodPostModel post;
  final UserModel? donor;
  final double sampleDistanceKm;
  final VoidCallback onRequestTap;

  const _FoodPostCard({
    required this.post,
    required this.donor,
    required this.sampleDistanceKm,
    required this.onRequestTap,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String resolvedDonorName = donor?.name ?? post.donorName;

    return Card(
      elevation: 0,
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    post.title,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _StatusBadge(status: post.status, colorScheme: colorScheme),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _InfoChip(
                  icon: Icons.restaurant_menu_outlined,
                  label: 'Qty: ${post.quantity}',
                ),
                _InfoChip(
                  icon: Icons.person_outline,
                  label: 'Donor: $resolvedDonorName',
                ),
                _InfoChip(
                  icon: Icons.near_me_outlined,
                  label: '${sampleDistanceKm.toStringAsFixed(1)} km (sample)',
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onRequestTap,
                icon: const Icon(Icons.fastfood_outlined, size: 18),
                label: const Text('Request Food'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small pill badge displaying the availability status of a food post.
class _StatusBadge extends StatelessWidget {
  final String status;
  final ColorScheme colorScheme;

  const _StatusBadge({
    required this.status,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    final String displayLabel = status.isEmpty
        ? 'Available'
        : '${status[0].toUpperCase()}${status.substring(1)}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        displayLabel,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Compact icon + text label used inside each [_FoodPostCard].
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: colorScheme.primary,
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
