import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/food_post_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import 'profile_screen.dart';

/// Presentation-only wrapper pairing a [FoodPostModel] with sample distance
/// metadata until GPS and backend distance calculation are implemented.
class _SampleFoodListing {
  final FoodPostModel post;
  final double sampleDistanceKm;

  const _SampleFoodListing({
    required this.post,
    required this.sampleDistanceKm,
  });
}

/// Initial Material 3 HomeScreen UI for FoodShare using sample data.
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

  /// Builds 5 sample leftover food posts (4 active, 1 expired) for UI preview.
  List<_SampleFoodListing> _buildSampleListings(DateTime now) {
    return [
      _SampleFoodListing(
        sampleDistanceKm: 0.4,
        post: FoodPostModel(
          postId: 'post_1',
          donorId: 'donor_1',
          donorName: _sampleDonors['donor_1']?.name ?? 'Community Donor',
          title: 'Rice and Chicken',
          quantity: '3 plates',
          expiryTime: now.add(const Duration(hours: 2, minutes: 45)),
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
          expiryTime: now.add(const Duration(hours: 4, minutes: 10)),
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
          expiryTime: now.add(const Duration(hours: 7, minutes: 20)),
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
          expiryTime: now.add(const Duration(minutes: 50)),
          lat: 23.7502,
          lng: 90.3790,
          status: 'available',
          createdAt: now.subtract(const Duration(hours: 1, minutes: 20)),
        ),
      ),
      _SampleFoodListing(
        sampleDistanceKm: 0.9,
        post: FoodPostModel(
          postId: 'post_5',
          donorId: 'donor_1',
          donorName: _sampleDonors['donor_1']?.name ?? 'Community Donor',
          title: 'Evening Vegetable Rolls',
          quantity: '5 pieces',
          expiryTime: now.subtract(const Duration(minutes: 45)),
          lat: 23.7461,
          lng: 90.3742,
          status: 'expired',
          createdAt: now.subtract(const Duration(hours: 5)),
        ),
      ),
    ];
  }

  /// Shows a UI-only confirmation SnackBar when a user taps "Accept / Request Food".
  void _handleRequestTap(BuildContext context, FoodPostModel post) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Demo: Your interest in ${post.title} has been recorded.',
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  /// Opens a Material 3 bottom sheet explaining the upcoming Share Food flow.
  void _showShareFoodSheet(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.volunteer_activism_rounded,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Share Extra Food',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Creating and publishing real food donations (including food details, expiry time, photo upload, and pickup area) will be implemented in a future phase.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Confirms and signs the current user out of Firebase Authentication.
  Future<void> _confirmAndSignOut(BuildContext context) async {
    final bool? shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Sign Out'),
          content: const Text(
            'Are you sure you want to sign out of FoodShare?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Sign Out'),
            ),
          ],
        );
      },
    );

    if (shouldSignOut != true) return;

    try {
      await AuthService().signOut();
    } on AuthFailureException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final DateTime now = DateTime.now();
    final List<_SampleFoodListing> sampleListings = _buildSampleListings(now);
    final User? currentUser = AuthService().currentUser;
    final String accountTitle =
        (currentUser?.displayName?.trim().isNotEmpty ?? false)
        ? currentUser!.displayName!.trim()
        : 'FoodShare Member';
    final String accountSubtitle = currentUser?.email ?? 'Signed in';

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
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'FoodShare',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 13,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          'Nearby Neighbors',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            tooltip: 'Notifications (preview only)',
            icon: const Icon(Icons.notifications_outlined),
          ),
          PopupMenuButton<String>(
            tooltip: 'Account',
            icon: const Icon(Icons.account_circle_outlined),
            onSelected: (String value) {
              if (value == 'profile') {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ProfileScreen(),
                  ),
                );
              } else if (value == 'sign_out') {
                _confirmAndSignOut(context);
              }
            },
            itemBuilder: (BuildContext menuContext) => [
              PopupMenuItem<String>(
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      accountTitle,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      accountSubtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person_outline, size: 18),
                    SizedBox(width: 8),
                    Text('My Profile'),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'sign_out',
                child: Row(
                  children: [
                    Icon(Icons.logout_outlined, size: 18),
                    SizedBox(width: 8),
                    Text('Sign Out'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showShareFoodSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Share Food'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              children: [
                _WelcomeBanner(colorScheme: colorScheme),
                const SizedBox(height: 16),
                _SectionHeader(
                  title: 'Available Food',
                  badgeLabel: 'Sample Data (${sampleListings.length})',
                  colorScheme: colorScheme,
                ),
                const SizedBox(height: 4),
                Text(
                  'Sample listings for UI preview — not connected to live Firebase data.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                for (final item in sampleListings) ...[
                  _FoodPostCard(
                    post: item.post,
                    donor: _sampleDonors[item.post.donorId],
                    sampleDistanceKm: item.sampleDistanceKm,
                    referenceTime: now,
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

/// Header row for the food listings section.
class _SectionHeader extends StatelessWidget {
  final String title;
  final String badgeLabel;
  final ColorScheme colorScheme;

  const _SectionHeader({
    required this.title,
    required this.badgeLabel,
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
            badgeLabel,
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

/// Reusable Material 3 card displaying a food post, donor info, expiry, and action.
class _FoodPostCard extends StatelessWidget {
  final FoodPostModel post;
  final UserModel? donor;
  final double sampleDistanceKm;
  final DateTime referenceTime;
  final VoidCallback onRequestTap;

  const _FoodPostCard({
    required this.post,
    required this.donor,
    required this.sampleDistanceKm,
    required this.referenceTime,
    required this.onRequestTap,
  });

  bool get _isExpired {
    return post.status.toLowerCase() == 'expired' ||
        post.expiryTime.isBefore(referenceTime);
  }

  String _formatExpiryLabel() {
    final Duration remaining = post.expiryTime.difference(referenceTime);
    if (_isExpired || remaining.isNegative) {
      return 'Expired';
    }
    final int hours = remaining.inHours;
    final int minutes = remaining.inMinutes.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes}m left';
    }
    return '${minutes > 0 ? minutes : 1}m left';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String resolvedDonorName = donor?.name ?? post.donorName;
    final bool expired = _isExpired;
    final String displayStatus = expired ? 'expired' : post.status;

    return Card(
      elevation: 0,
      color: expired
          ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.45)
          : colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: expired
              ? colorScheme.outlineVariant.withValues(alpha: 0.5)
              : colorScheme.outlineVariant.withValues(alpha: 0.75),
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
                      color: expired
                          ? colorScheme.onSurfaceVariant
                          : colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _StatusBadge(
                  status: displayStatus,
                  isExpired: expired,
                  colorScheme: colorScheme,
                ),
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
                  isMuted: expired,
                ),
                _InfoChip(
                  icon: Icons.person_outline,
                  label: 'Donor: $resolvedDonorName',
                  isMuted: expired,
                ),
                _InfoChip(
                  icon: Icons.near_me_outlined,
                  label: '${sampleDistanceKm.toStringAsFixed(1)} km (sample)',
                  isMuted: expired,
                ),
                _InfoChip(
                  icon: Icons.schedule_outlined,
                  label: _formatExpiryLabel(),
                  isMuted: expired,
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: expired ? null : onRequestTap,
                icon: Icon(
                  expired ? Icons.block_outlined : Icons.fastfood_outlined,
                  size: 18,
                ),
                label: Text(
                  expired ? 'Expired — Unavailable' : 'Accept / Request Food',
                ),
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

/// Pill badge showing whether a food post is available or expired.
class _StatusBadge extends StatelessWidget {
  final String status;
  final bool isExpired;
  final ColorScheme colorScheme;

  const _StatusBadge({
    required this.status,
    required this.isExpired,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    final String displayLabel = status.isEmpty
        ? 'Available'
        : '${status[0].toUpperCase()}${status.substring(1)}';

    final Color backgroundColor = isExpired
        ? colorScheme.errorContainer
        : colorScheme.primaryContainer;
    final Color foregroundColor = isExpired
        ? colorScheme.onErrorContainer
        : colorScheme.onPrimaryContainer;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        displayLabel,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: foregroundColor, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Compact icon + text metadata chip used inside [_FoodPostCard].
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isMuted;

  const _InfoChip({
    required this.icon,
    required this.label,
    this.isMuted = false,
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
          color: isMuted ? colorScheme.onSurfaceVariant : colorScheme.primary,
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
