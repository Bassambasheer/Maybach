import 'dart:io';
import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:maybach/features/profile/data/models/user_model.dart';
import 'package:maybach/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:maybach/features/profile/presentation/bloc/profile_event.dart';
import 'package:maybach/features/profile/presentation/bloc/profile_state.dart';
import 'package:maybach/features/nearby/presentation/bloc/nearby_bloc.dart';
import 'package:maybach/features/nearby/presentation/bloc/nearby_event.dart';
import 'package:maybach/features/nearby/presentation/bloc/nearby_state.dart';
import 'package:maybach/features/nearby/domain/entities/nearby_user.dart';
import 'package:maybach/features/nearby/presentation/widgets/active_button.dart';
import 'package:maybach/features/nearby/presentation/widgets/nearby_user_card.dart';
import 'package:maybach/features/nearby/presentation/widgets/empty_state_illustration.dart';
import 'package:maybach/features/nearby/presentation/widgets/animated_active_badge.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  int _currentTab = 0;

  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(LoadProfile());
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, profileState) {
        final user = profileState is ProfileLoaded ? profileState.user : null;

        if (user != null) {
          context.read<NearbyBloc>().setCurrentUser(user);
        }

        return Scaffold(
          appBar: AppBar(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.diamond_outlined, size: 24, color: Color(0xFFD4AF37)),
                const SizedBox(width: 12),
                Text(
                  'MAYBACH',
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w400,
                    letterSpacing: 4,
                  ),
                ),
              ],
            ),
            actions: [
              BlocBuilder<NearbyBloc, NearbyState>(
                builder: (context, nearbyState) {
                  final isActive = nearbyState is NearbyActive && nearbyState.isDiscovering;
                  final requestCount = nearbyState is NearbyActive
                      ? nearbyState.incomingRequests.where((r) => r.isPending).length
                      : 0;

                  return Row(
                    children: [
                      if (isActive) const AnimatedActiveBadge(),
                      if (requestCount > 0)
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: IconButton(
                            icon: Badge(
                              label: Text('$requestCount'),
                              child: const Icon(Icons.notifications_rounded),
                            ),
                            onPressed: () => Navigator.pushNamed(context, '/requests'),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
          body: BlocListener<NearbyBloc, NearbyState>(
            listener: (context, state) {
              if (state is NearbyError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Theme.of(context).colorScheme.error,
                  ),
                );
              }
            },
            child: IndexedStack(
              index: _currentTab,
              children: [
                _DashboardTab(user: user),
                _ConnectionsTab(user: user),
                _ProfileTab(user: user),
              ],
            ),
          ),
          extendBody: true,
          bottomNavigationBar: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: NavigationBar(
                selectedIndex: _currentTab,
                onDestinationSelected: (i) => setState(() => _currentTab = i),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.explore_outlined),
                    selectedIcon: Icon(Icons.explore_rounded),
                    label: 'Discover',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.people_outline_rounded),
                    selectedIcon: Icon(Icons.people_rounded),
                    label: 'Connections',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.person_outline_rounded),
                    selectedIcon: Icon(Icons.person_rounded),
                    label: 'Profile',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─── CONNECTIONS TAB ─────────────────────────────────────────────────
class _ConnectionsTab extends StatelessWidget {
  final UserModel? user;
  const _ConnectionsTab({this.user});

  @override
  Widget build(BuildContext context) {
    if (user == null) return const SizedBox.shrink();

    return BlocBuilder<NearbyBloc, NearbyState>(
      builder: (context, state) {
        if (state is! NearbyActive) {
          return Center(
            child: Text(
              'Go Active to see your connections',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          );
        }

        final connectedRequests = [
          ...state.incomingRequests.where((r) => r.isAccepted && r.fromUserName != 'Unknown' && r.toUserName != 'Unknown'),
          ...state.sentRequests.where((r) => r.isAccepted && r.fromUserName != 'Unknown' && r.toUserName != 'Unknown'),
        ];

        connectedRequests.sort((a, b) => b.timestamp.compareTo(a.timestamp));

        if (connectedRequests.isEmpty) {
          return Center(
            child: Text(
              'No connections yet',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: connectedRequests.length,
          itemBuilder: (context, index) {
            final req = connectedRequests[index];
            final isIncoming = req.toUserId == user!.id;
            
            final connectedUser = NearbyUser(
              id: isIncoming ? req.fromUserId : req.toUserId,
              name: isIncoming ? req.fromUserName : req.toUserName,
              phone: isIncoming ? req.fromUserPhone : req.toUserPhone,
              gender: isIncoming ? req.fromUserGender : req.toUserGender,
              photoPath: isIncoming ? req.fromUserPhotoPath : req.toUserPhotoPath,
              instagramId: isIncoming ? req.fromUserInstagramId : req.toUserInstagramId,
              distance: 0,
              latitude: 0,
              longitude: 0,
              lastSeen: req.timestamp,
              isActive: true,
            );

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: NearbyUserCard(
                user: connectedUser,
                currentUserGender: user!.gender,
                requestStatus: 'accepted',
                onSendRequest: () {}, // Already connected
              ),
            );
          },
        );
      },
    );
  }
}

// ─── DASHBOARD TAB ─────────────────────────────────────────────────
class _DashboardTab extends StatelessWidget {
  final UserModel? user;
  const _DashboardTab({this.user});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocBuilder<NearbyBloc, NearbyState>(
      builder: (context, nearbyState) {
        final isActive = nearbyState is NearbyActive && nearbyState.isDiscovering;
        final isLoading = nearbyState is NearbyLoading;
        final nearbyUsers = nearbyState is NearbyActive ? nearbyState.nearbyUsers : <NearbyUser>[];
        final sentRequests = nearbyState is NearbyActive ? nearbyState.sentRequests : [];

        return RefreshIndicator(
          onRefresh: () async {
            context.read<NearbyBloc>().add(RefreshNearby());
            await Future.delayed(const Duration(seconds: 1));
          },
          child: CustomScrollView(
            slivers: [
              // Status Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: _StatusCard(isActive: isActive, userCount: nearbyUsers.length),
                ),
              ),

              // Active Button
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: ActiveButton(
                    isActive: isActive,
                    isLoading: isLoading,
                    onPressed: () {
                      if (isLoading) return;
                      if (isActive) {
                        context.read<NearbyBloc>().add(StopDiscovery());
                      } else {
                        context.read<NearbyBloc>().add(StartDiscovery());
                      }
                    },
                  ),
                ),
              ),

              // Section Header
              if (isActive)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Row(
                      children: [
                        Text(
                          'Nearby People',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${nearbyUsers.length}',
                            style: TextStyle(
                              color: colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '2km radius',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withOpacity(0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Nearby Users List or Empty State
              if (!isActive)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyStateIllustration(
                    title: 'Go Active to Discover',
                    subtitle: 'Press the button above to start\nfinding people near you',
                    icon: Icons.location_searching_rounded,
                  ),
                )
              else if (nearbyUsers.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyStateIllustration(
                    title: 'Scanning Nearby...',
                    subtitle: 'Looking for active users\nwithin 2 kilometers',
                    icon: Icons.radar_rounded,
                    showPulse: true,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final nearbyUser = nearbyUsers[index];
                        final currentUserGender = user?.gender ?? 'male';

                        // Determine request status
                        String? requestStatus;
                        if (currentUserGender == 'male' && nearbyUser.gender == 'female') {
                          final sent = sentRequests.cast<dynamic>().firstWhere(
                            (r) => r.toUserId == nearbyUser.id,
                            orElse: () => null,
                          );
                          requestStatus = sent?.status;
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: NearbyUserCard(
                            user: nearbyUser,
                            currentUserGender: currentUserGender,
                            requestStatus: requestStatus,
                            onSendRequest: () {
                              context.read<NearbyBloc>().add(SendConnectionRequest(nearbyUser));
                            },
                          ),
                        );
                      },
                      childCount: nearbyUsers.length,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ─── STATUS CARD ─────────────────────────────────────────────────
class _StatusCard extends StatelessWidget {
  final bool isActive;
  final int userCount;

  const _StatusCard({required this.isActive, required this.userCount});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isActive
              ? [const Color(0xFF00C853), const Color(0xFF00E676)]
              : [colorScheme.surfaceContainerHighest, colorScheme.surfaceContainerHigh],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: isActive
            ? [BoxShadow(color: const Color(0xFF00C853).withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 6))]
            : [],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(isActive ? 0.25 : 0.5),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              isActive ? Icons.wifi_tethering_rounded : Icons.wifi_tethering_off_rounded,
              color: isActive ? Colors.white : colorScheme.onSurface.withOpacity(0.5),
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isActive ? 'You\'re Active' : 'You\'re Offline',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isActive ? Colors.white : colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isActive ? 'Searching • $userCount nearby' : 'Press Go Active to start',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    color: isActive ? Colors.white.withOpacity(0.85) : colorScheme.onSurface.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
          if (isActive)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, size: 8, color: Colors.white),
                  SizedBox(width: 6),
                  Text('LIVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ─── PROFILE TAB ─────────────────────────────────────────────────
class _ProfileTab extends StatelessWidget {
  final UserModel? user;
  const _ProfileTab({this.user});

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final colorScheme = Theme.of(context).colorScheme;
    final u = user!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 20),
          // Avatar
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [colorScheme.primary, colorScheme.tertiary]),
              boxShadow: [
                BoxShadow(color: colorScheme.primary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8)),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: CircleAvatar(
                radius: 58,
                backgroundColor: colorScheme.surface,
                backgroundImage: u.photoPath != null 
                    ? (u.photoPath!.startsWith('http') 
                        ? CachedNetworkImageProvider(u.photoPath!) as ImageProvider
                        : FileImage(File(u.photoPath!))) 
                    : null,
                child: u.photoPath == null
                    ? Text(
                        u.name.isNotEmpty ? u.name[0].toUpperCase() : '?',
                        style: TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: colorScheme.primary),
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(u.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(u.phone, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface.withOpacity(0.6))),
          if (u.instagramId != null && u.instagramId!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.camera_alt_rounded, color: Color(0xFFE1306C), size: 18),
                const SizedBox(width: 6),
                Text(
                  '@${u.instagramId}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFFE1306C),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: u.gender == 'male' ? const Color(0xFF4A90D9).withOpacity(0.12) : const Color(0xFFE91E8C).withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  u.gender == 'male' ? Icons.male_rounded : Icons.female_rounded,
                  size: 18,
                  color: u.gender == 'male' ? const Color(0xFF4A90D9) : const Color(0xFFE91E8C),
                ),
                const SizedBox(width: 6),
                Text(
                  u.gender == 'male' ? 'Male' : 'Female',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: u.gender == 'male' ? const Color(0xFF4A90D9) : const Color(0xFFE91E8C),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Edit Profile Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/profile'),
              icon: const Icon(Icons.edit_rounded),
              label: const Text('Edit Profile'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
