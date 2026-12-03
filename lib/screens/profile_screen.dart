import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/location_service.dart';
import '../services/seed_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  final _authService = AuthService();
  final _locationService = LocationService();
  final _seedService = SeedService();

  bool _isSaving = false;
  bool _isUpdatingLocation = false;
  bool _isSeedingUsers = false;
  bool _initialized = false;

  bool get _isBusy => _isSaving || _isUpdatingLocation || _isSeedingUsers;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // Save profile information.
  Future<void> _saveProfile(User user, String email) async {
    if (_formKey.currentState?.validate() != true) return;

    final String trimmedName = _nameController.text.trim();
    final String trimmedPhone = _phoneController.text.trim();

    setState(() => _isSaving = true);

    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'email': email,
        'name': trimmedName,
        'phone': trimmedPhone,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // Sync Firebase Authentication display name.
      try {
        await user.updateDisplayName(trimmedName);
        await user.reload();
      } catch (_) {
        // Firestore profile is already saved.
      }

      _showMessage('Profile updated successfully.');
    } catch (e) {
      _showMessage('Failed to update profile: $e');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  // Update user's current location.
  Future<void> _updateLocation(User user) async {
    setState(() => _isUpdatingLocation = true);

    try {
      final position = await _locationService.getCurrentLocation();

      await _authService.saveUserLocation(
        uid: user.uid,
        lat: position.latitude,
        lng: position.longitude,
      );

      _showMessage(
        'Location saved: '
        '${position.latitude.toStringAsFixed(6)}, '
        '${position.longitude.toStringAsFixed(6)}',
      );
    } catch (e) {
      _showMessage('Failed to update location: $e');
    } finally {
      if (mounted) {
        setState(() => _isUpdatingLocation = false);
      }
    }
  }

  // Create 20 dummy neighbor users for testing.
  Future<void> _seedDummyUsers(Map<String, dynamic> userData) async {
    setState(() => _isSeedingUsers = true);

    try {
      final rawLat = userData['lat'];
      final rawLng = userData['lng'];

      double? baseLat = rawLat is num ? rawLat.toDouble() : null;

      double? baseLng = rawLng is num ? rawLng.toDouble() : null;

      // Get current location if saved coordinates are unavailable.
      if (baseLat == null || baseLng == null) {
        final position = await _locationService.getCurrentLocation();

        baseLat = position.latitude;
        baseLng = position.longitude;
      }

      await _seedService.seedDummyUsers(baseLat: baseLat, baseLng: baseLng);

      _showMessage(
        'Seeded 20 dummy users '
        '(dummy_user_01 to dummy_user_20).',
      );
    } catch (e) {
      _showMessage('Failed to seed dummy users: $e');
    } finally {
      if (mounted) {
        setState(() => _isSeedingUsers = false);
      }
    }
  }

  // Logout current user.
  Future<void> _logout() async {
    try {
      await _authService.signOut();

      if (!mounted) return;

      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      _showMessage('Logout failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: Text('No user signed in.')));
    }

    final docRef = FirebaseFirestore.instance.collection('users').doc(user.uid);

    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _isBusy ? null : _logout,
          ),
        ],
      ),

      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: docRef.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Failed to load profile data.'));
          }

          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final Map<String, dynamic> data =
              snapshot.data?.data() ?? <String, dynamic>{};

          final String email = data['email'] is String
              ? data['email'] as String
              : (user.email ?? '');

          final rawLat = data['lat'];
          final rawLng = data['lng'];

          final double? savedLat = rawLat is num ? rawLat.toDouble() : null;

          final double? savedLng = rawLng is num ? rawLng.toDouble() : null;

          // Initialize controllers only once.
          if (!_initialized && snapshot.hasData) {
            _nameController.text = data['name'] is String
                ? data['name'] as String
                : (user.displayName ?? '');

            _phoneController.text = data['phone'] is String
                ? data['phone'] as String
                : '';

            _initialized = true;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: colorScheme.primaryContainer,
                      child: Icon(
                        Icons.person,
                        size: 40,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    email,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),

                  const SizedBox(height: 24),

                  // Full Name
                  TextFormField(
                    controller: _nameController,
                    enabled: !_isBusy,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your name.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 14),

                  // Phone Number
                  TextFormField(
                    controller: _phoneController,
                    enabled: !_isBusy,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      prefixIcon: Icon(Icons.phone_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().length < 6) {
                        return 'Please enter a valid phone number.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 24),

                  // Save Profile Button
                  FilledButton(
                    onPressed: _isBusy ? null : () => _saveProfile(user, email),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSaving
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: colorScheme.onPrimary,
                            ),
                          )
                        : const Text(
                            'Save Changes',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                  ),

                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 12),

                  // Location and Test Data Section
                  Text(
                    'Location & Test Data',
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    savedLat != null && savedLng != null
                        ? 'Saved Location: '
                              '${savedLat.toStringAsFixed(6)}, '
                              '${savedLng.toStringAsFixed(6)}'
                        : 'Saved Location: Not set yet',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),

                  const SizedBox(height: 12),

                  // Update Location Button
                  ElevatedButton.icon(
                    onPressed: _isBusy ? null : () => _updateLocation(user),
                    icon: const Icon(Icons.my_location),
                    label: Text(
                      _isUpdatingLocation
                          ? 'Saving Location...'
                          : 'Update Current Location',
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Seed Dummy Users Button
                  OutlinedButton.icon(
                    onPressed: _isBusy ? null : () => _seedDummyUsers(data),
                    icon: const Icon(Icons.group_add),
                    label: Text(
                      _isSeedingUsers
                          ? 'Seeding 20 Users...'
                          : 'Seed 20 Dummy Users',
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
