import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:maybach/core/constants/app_strings.dart';
import 'package:maybach/core/theme/app_colors.dart';
import 'package:maybach/features/nearby/domain/entities/nearby_user.dart';
import 'package:maybach/features/nearby/presentation/bloc/nearby_bloc.dart';
import 'package:maybach/features/nearby/presentation/bloc/nearby_event.dart';
import 'package:maybach/features/nearby/presentation/bloc/nearby_state.dart';
import 'package:maybach/features/nearby/presentation/widgets/active_button.dart';
import 'package:maybach/features/nearby/presentation/widgets/animated_active_badge.dart';
import 'package:maybach/features/nearby/presentation/widgets/empty_state_illustration.dart';
import 'package:maybach/features/nearby/presentation/widgets/nearby_user_card.dart';
import 'package:maybach/features/profile/data/models/user_model.dart';
import 'package:maybach/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:maybach/features/profile/presentation/bloc/profile_event.dart';
import 'package:maybach/features/profile/presentation/bloc/profile_state.dart';
import 'package:maybach/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:maybach/features/settings/presentation/bloc/settings_state.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late PageController _pageController;
  int _currentTab = 0;
  late AnimationController _titleController;
  late Animation<double> _titleAnimation;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentTab);
    _titleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _titleAnimation = Tween<double>(begin: -4.0, end: 4.0).animate(
      CurvedAnimation(parent: _titleController, curve: Curves.easeInOutSine),
    );
    context.read<ProfileBloc>().add(LoadProfile());
  }

  @override
  void dispose() {
    _pageController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileBloc, ProfileState>(
      listener: (context, profileState) {
        if (profileState is ProfileNotFound) {
          final settingsState = context.read<SettingsBloc>().state;
          final hasSeenOnboarding =
              settingsState is SettingsLoaded &&
              settingsState.settings.hasSeenOnboarding;

          if (hasSeenOnboarding) {
            Navigator.pushReplacementNamed(context, '/setup');
          } else {
            Navigator.pushReplacementNamed(context, '/onboarding');
          }
        }
      },
      builder: (context, profileState) {
        if (profileState is ProfileInitial ||
            profileState is ProfileLoading ||
            profileState is ProfileNotFound) {
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          );
        }

        final user = profileState is ProfileLoaded ? profileState.user : null;
        if (user == null) {
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          );
        }

        context.read<NearbyBloc>().setCurrentUser(user);

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: Stack(
            children: [
              // Subtle Animated Mesh Background
              Positioned.fill(
                child: Opacity(
                  opacity: 0.15,
                  child: Image.network(
                    'https://www.transparenttextures.com/patterns/black-linen-2.png',
                    repeat: ImageRepeat.repeat,
                    color: Theme.of(context).colorScheme.primary,
                    colorBlendMode: BlendMode.srcATop,
                  ),
                ),
              ),
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(-0.8, -0.6),
                      radius: 1.5,
                      colors: [
                        Theme.of(context).scaffoldBackgroundColor,
                        Theme.of(context).scaffoldBackgroundColor,
                      ],
                    ),
                  ),
                ),
              ),
              BlocListener<NearbyBloc, NearbyState>(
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
                child: PageView(
                  controller: _pageController,
                  physics:
                      const NeverScrollableScrollPhysics(), // Disable swiping
                  onPageChanged: (index) {
                    setState(() {
                      _currentTab = index;
                    });
                  },
                  children: [
                    _DashboardTab(user: user),
                    _ConnectionsTab(user: user),
                    _ProfileTab(user: user),
                  ],
                ),
              ),

              // Floating Glass Header (No Navigation)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: ClipRRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      padding: EdgeInsets.only(
                        top: MediaQuery.of(context).padding.top + 12,
                        bottom: 16,
                        left: 24,
                        right: 24,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).scaffoldBackgroundColor.withValues(alpha: 0.7),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Floating Animated Title
                          AnimatedBuilder(
                            animation: _titleAnimation,
                            builder: (context, child) {
                              return Transform.translate(
                                offset: Offset(0, _titleAnimation.value),
                                child: child,
                              );
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.diamond_outlined,
                                  size: 24,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  AppStrings.appName.toUpperCase(),
                                  style: GoogleFonts.outfit(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w300,
                                    letterSpacing: 6,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Notifications on right
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const SizedBox(width: 24), // Left placeholder
                              // Notification Badge
                              BlocBuilder<NearbyBloc, NearbyState>(
                                builder: (context, nearbyState) {
                                  final isActive =
                                      nearbyState is NearbyActive &&
                                      nearbyState.isDiscovering;
                                  final requestCount =
                                      nearbyState is NearbyActive
                                      ? nearbyState.incomingRequests
                                            .where((r) => r.isPending)
                                            .length
                                      : 0;

                                  return Row(
                                    children: [
                                      if (isActive) const AnimatedActiveBadge(),
                                      if (requestCount > 0)
                                        GestureDetector(
                                          onTap: () => Navigator.pushNamed(
                                            context,
                                            '/requests',
                                          ),
                                          child: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primary
                                                  .withValues(alpha: 0.1),
                                              border: Border.all(
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .primary
                                                    .withValues(alpha: 0.3),
                                              ),
                                            ),
                                            child: Badge(
                                              label: Text(
                                                '$requestCount',
                                                style: const TextStyle(
                                                  color: Colors.black,
                                                ),
                                              ),
                                              backgroundColor: Theme.of(
                                                context,
                                              ).colorScheme.primary,
                                              child: Icon(
                                                Icons.notifications_rounded,
                                                color: Theme.of(
                                                  context,
                                                ).colorScheme.primary,
                                                size: 20,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Zero UI Page Indicator
              // Custom Bottom Navigation Bar
              Positioned(
                bottom: 32,
                left: 24,
                right: 24,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.surface.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.1),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildNavItem(
                        0,
                        Icons.radar_rounded,
                        AppStrings.discovery,
                      ),
                      _buildNavItem(
                        1,
                        Icons.people_rounded,
                        AppStrings.connections,
                      ),
                      _buildNavItem(2, Icons.person_rounded, 'Profile'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentTab == index;
    return GestureDetector(
      onTap: () {
        _pageController.animateToPage(
          index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.5),
              size: 24,
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.inter(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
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
        final List<dynamic> incomingReqs;
        final List<dynamic> sentReqs;
        if (state is NearbyActive) {
          incomingReqs = state.incomingRequests;
          sentReqs = state.sentRequests;
        } else if (state is NearbyInactive) {
          incomingReqs = state.incomingRequests;
          sentReqs = state.sentRequests;
        } else {
          incomingReqs = [];
          sentReqs = [];
        }

        final connectedRequests = [
          ...incomingReqs.where(
            (r) =>
                r.isAccepted &&
                r.fromUserName != 'Unknown' &&
                r.toUserName != 'Unknown',
          ),
          ...sentReqs.where(
            (r) =>
                r.isAccepted &&
                r.fromUserName != 'Unknown' &&
                r.toUserName != 'Unknown',
          ),
        ];

        connectedRequests.sort((a, b) => b.timestamp.compareTo(a.timestamp));

        if (connectedRequests.isEmpty) {
          return Center(
            child: Text(
              'No connections yet',
              style: GoogleFonts.inter(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.54),
                fontSize: 14,
              ),
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.only(
            top:
                MediaQuery.of(context).padding.top +
                80, // Account for floating header
            left: 16,
            right: 16,
            bottom: 120, // Account for bottom nav
          ),
          itemCount: connectedRequests.length,
          itemBuilder: (context, index) {
            final req = connectedRequests[index];
            final isIncoming = req.toUserId == user!.id;

            final connectedUser = NearbyUser(
              id: isIncoming ? req.fromUserId : req.toUserId,
              name: isIncoming ? req.fromUserName : req.toUserName,
              phone: isIncoming ? req.fromUserPhone : req.toUserPhone,
              gender: isIncoming ? req.fromUserGender : req.toUserGender,
              photoPath: isIncoming
                  ? req.fromUserPhotoPath
                  : req.toUserPhotoPath,
              instagramId: isIncoming
                  ? req.fromUserInstagramId
                  : req.toUserInstagramId,
              distance: 0,
              latitude: 0,
              longitude: 0,
              lastSeen: req.timestamp,
              isActive: true,
            );

            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: Duration(milliseconds: 400 + (index * 100)),
              curve: Curves.easeOutQuart,
              builder: (context, value, child) {
                return Transform.translate(
                  offset: Offset(0, 20 * (1 - value)),
                  child: Opacity(opacity: value, child: child),
                );
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.surface.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.05),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    // Squarcle Avatar
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: Theme.of(context).scaffoldBackgroundColor,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: connectedUser.photoPath != null
                            ? connectedUser.photoPath!.startsWith('http')
                                  ? CachedNetworkImage(
                                      imageUrl: connectedUser.photoPath!,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => Icon(
                                        Icons.person,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withValues(alpha: 0.24),
                                      ),
                                      errorWidget: (context, url, error) =>
                                          Icon(
                                            Icons.person_off,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface
                                                .withValues(alpha: 0.24),
                                          ),
                                    )
                                  : (!kIsWeb)
                                  ? Image.file(
                                      File(connectedUser.photoPath!),
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) => Icon(
                                            Icons.person_off,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface
                                                .withValues(alpha: 0.24),
                                          ),
                                    )
                                  : Icon(
                                      Icons.person_off,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.24),
                                    )
                            : Icon(
                                connectedUser.gender == 'male'
                                    ? Icons.male_rounded
                                    : Icons.female_rounded,
                                color: Theme.of(
                                  context,
                                ).colorScheme.primary.withValues(alpha: 0.5),
                              ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            connectedUser.name,
                            style: GoogleFonts.outfit(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (connectedUser.phone.isNotEmpty)
                            Row(
                              children: [
                                Icon(
                                  Icons.phone_rounded,
                                  size: 12,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  connectedUser.phone,
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.7),
                                  ),
                                ),
                              ],
                            ),
                          if (connectedUser.instagramId != null &&
                              connectedUser.instagramId!.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.camera_alt_rounded,
                                  size: 12,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '@${connectedUser.instagramId}',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.7),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.chat_bubble_outline_rounded,
                        color: Theme.of(context).colorScheme.primary,
                        size: 18,
                      ),
                    ),
                  ],
                ),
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
    return BlocBuilder<NearbyBloc, NearbyState>(
      builder: (context, nearbyState) {
        final isActive =
            nearbyState is NearbyActive && nearbyState.isDiscovering;
        final isLoading = nearbyState is NearbyLoading;
        final nearbyUsers = nearbyState is NearbyActive
            ? nearbyState.nearbyUsers
            : <NearbyUser>[];
        final sentRequests = nearbyState is NearbyActive
            ? nearbyState.sentRequests
            : [];

        final double screenHeight = MediaQuery.of(context).size.height;

        return Stack(
          children: [
            // Sonar Radar Scope & Central Button
            AnimatedPositioned(
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeInOutCubic,
              top: isActive ? screenHeight * 0.06 : screenHeight * 0.28,
              left: 0,
              right: 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      // Pulsing radar scope behind active button
                      AnimatedOpacity(
                        opacity: isActive ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 500),
                        child: SizedBox(
                          width: 260,
                          height: 260,
                          child: isActive
                              ? _RadarScope(nearbyUsers: nearbyUsers)
                              : const SizedBox.shrink(),
                        ),
                      ),
                      // Core active toggle button
                      ActiveButton(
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
                    ],
                  ),
                  const SizedBox(height: 12),
                  AnimatedOpacity(
                    opacity: isActive ? 1.0 : 0.4,
                    duration: const Duration(milliseconds: 400),
                    child: Text(
                      isActive ? 'SCANNING VICINITY' : 'DISCOVERY STANDBY',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        letterSpacing: 4,
                        color: isActive
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Horizontal Carousel / Stacked Invite Cards for Discovered Users
            AnimatedPositioned(
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeInOutCubic,
              bottom: isActive ? 90 : -600,
              left: 0,
              right: 0,
              height: 440,
              child: AnimatedOpacity(
                opacity: isActive ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 500),
                child: nearbyUsers.isEmpty
                    ? const EmptyStateIllustration(
                        title: 'Locating Elite Members',
                        subtitle: 'Please hold while we scan the vicinity.',
                        icon: Icons.radar_rounded,
                        showPulse: true,
                      )
                    : _StackedUserDeck(
                        nearbyUsers: nearbyUsers,
                        currentUser: user,
                        sentRequests: sentRequests,
                        onConnect: (topUser) {
                          context.read<NearbyBloc>().add(
                            SendConnectionRequest(topUser),
                          );
                        },
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StackedUserDeck extends StatefulWidget {
  final List<NearbyUser> nearbyUsers;
  final UserModel? currentUser;
  final List<dynamic> sentRequests;
  final Function(NearbyUser) onConnect;

  const _StackedUserDeck({
    required this.nearbyUsers,
    required this.currentUser,
    required this.sentRequests,
    required this.onConnect,
  });

  @override
  State<_StackedUserDeck> createState() => _StackedUserDeckState();
}

class _StackedUserDeckState extends State<_StackedUserDeck>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _slideAnimation;
  int _currentIndex = 0;
  bool _slideRight = true; // True = Connect, False = Dismiss

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _slideAnimation =
        Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeOutQuart),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            setState(() {
              _currentIndex++;
              _controller.reset();
            });
          }
        });
  }

  @override
  void didUpdateWidget(covariant _StackedUserDeck oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.nearbyUsers.length != oldWidget.nearbyUsers.length) {
      if (_currentIndex >= widget.nearbyUsers.length) {
        setState(() {
          _currentIndex = 0;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _swipe(bool right) {
    if (_controller.isAnimating) return;
    setState(() {
      _slideRight = right;
    });
    _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    if (_currentIndex >= widget.nearbyUsers.length) {
      return const EmptyStateIllustration(
        title: 'End of invites list',
        subtitle: 'We\'ll alert you when more elite users are active.',
        icon: Icons.done_all_rounded,
        showPulse: false,
      );
    }

    final currentUserGender = widget.currentUser?.gender ?? 'male';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // The Stack Deck
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cardCount = math.min(3, widget.nearbyUsers.length - _currentIndex);
                return Stack(
                  clipBehavior: Clip.none,
                  children: List.generate(cardCount, (i) {
                    // Render from back to front: last in list = back card, first = top card
                    final revI = cardCount - 1 - i;
                    final userIndex = _currentIndex + revI;
                    if (userIndex >= widget.nearbyUsers.length) return const SizedBox.shrink();

                    final nearbyUser = widget.nearbyUsers[userIndex];
                    final isTopCard = revI == 0;

                    String? requestStatus;
                    if (currentUserGender == 'male' && nearbyUser.gender == 'female') {
                      final sent = widget.sentRequests.cast<dynamic>().firstWhere(
                        (r) => r.toUserId == nearbyUser.id,
                        orElse: () => null,
                      );
                      requestStatus = sent?.status;
                    }

                    final card = NearbyUserCard(
                      user: nearbyUser,
                      currentUserGender: currentUserGender,
                      requestStatus: requestStatus,
                      onSendRequest: () {},
                    );

                    if (isTopCard) {
                      return AnimatedBuilder(
                        animation: _slideAnimation,
                        builder: (context, child) {
                          final double offsetMultiplier = _slideRight ? 1.0 : -1.0;
                          final double slideDistance = constraints.maxWidth * 1.5 * _slideAnimation.value * offsetMultiplier;
                          final double rotationAngle = 0.35 * _slideAnimation.value * offsetMultiplier;
                          return Transform.translate(
                            offset: Offset(slideDistance, 0),
                            child: Transform.rotate(
                              angle: rotationAngle,
                              child: child,
                            ),
                          );
                        },
                        child: card,
                      );
                    } else {
                      // Back cards: shift down, scale smaller
                      final double topShift = revI * 14.0;
                      final double scale = 1.0 - (revI * 0.04);
                      return Positioned.fill(
                        top: topShift,
                        child: Transform.scale(
                          scale: scale,
                          alignment: Alignment.bottomCenter,
                          child: Opacity(
                            opacity: (1.0 - revI * 0.2).clamp(0.0, 1.0),
                            child: card,
                          ),
                        ),
                      );
                    }
                  }),
                );
              },
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Glassmorphic iOS Actions Row
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Pass Button (Dismiss)
              _buildActionButton(
                icon: Icons.close_rounded,
                color: Colors.redAccent,
                onPressed: () => _swipe(false), // Slide Left
              ),
              const SizedBox(width: 24),
              // Connect Button (Send Request / Gold Pulse)
              _buildActionButton(
                icon: Icons.diamond_rounded,
                color: Theme.of(context).colorScheme.primary,
                isLarge: true,
                onPressed: () {
                  final topUser = widget.nearbyUsers[_currentIndex];
                  widget.onConnect(topUser);
                  _swipe(true); // Slide Right (Connect)
                },
              ),
              const SizedBox(width: 24),
              // Info / Details shortcut button
              _buildActionButton(
                icon: Icons.info_outline_rounded,
                color: Colors.blueAccent,
                onPressed: () {
                  final topUser = widget.nearbyUsers[_currentIndex];
                  _showUserDetailDialog(context, topUser);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    bool isLarge = false,
  }) {
    final double size = isLarge ? 64 : 52;
    final double iconSize = isLarge ? 28 : 22;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.8),
        border: Border.all(color: color.withValues(alpha: 0.25), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.08),
            blurRadius: 12,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: Center(
            child: Icon(icon, color: color, size: iconSize),
          ),
        ),
      ),
    );
  }

  void _showUserDetailDialog(BuildContext context, NearbyUser user) {
    showDialog(
      context: context,
      builder: (context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: AlertDialog(
            backgroundColor: Theme.of(
              context,
            ).colorScheme.surface.withValues(alpha: 0.95),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            title: Text(
              user.name.toUpperCase(),
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDialogInfoRow(
                  Icons.person_outline_rounded,
                  'Gender',
                  user.gender.toUpperCase(),
                ),
                const SizedBox(height: 12),
                _buildDialogInfoRow(
                  Icons.radar_rounded,
                  'Distance',
                  user.distanceText,
                ),
                const SizedBox(height: 12),
                _buildDialogInfoRow(
                  Icons.update_rounded,
                  'Last Seen',
                  'Active just now',
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'CLOSE',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDialogInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 10,
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.5),
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RadarScope extends StatefulWidget {
  final List<NearbyUser> nearbyUsers;
  const _RadarScope({required this.nearbyUsers});

  @override
  State<_RadarScope> createState() => _RadarScopeState();
}

class _RadarScopeState extends State<_RadarScope>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Custom Painted Sonar radar grid and sweeping beam
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                size: const Size(280, 280),
                painter: _RadarPainter(
                  angle: _controller.value * 2 * 3.14159,
                  color: primaryColor,
                ),
              );
            },
          ),
          // Plot users as glowing dots on the radar scope
          ...widget.nearbyUsers.asMap().entries.map((entry) {
            final user = entry.value;

            // Generate a deterministic coordinate on the radar scope
            // based on user's ID/distance/hash
            final double distanceRatio = (user.distance / 200.0).clamp(
              0.2,
              0.95,
            );
            final double angle = (user.id.hashCode % 360) * 3.14159 / 180;

            final double radius = 140 * distanceRatio;
            final double dx = radius * math.cos(angle);
            final double dy = radius * math.sin(angle);

            return _RadarUserDot(
              dx: dx,
              dy: dy,
              color: user.gender == 'male'
                  ? AppColors.maleAccent
                  : AppColors.femaleAccent,
            );
          }),
        ],
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  final double angle;
  final Color color;

  _RadarPainter({required this.angle, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Paints
    final gridPaint = Paint()
      ..color = color.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final sweepPaint = Paint()
      ..shader = SweepGradient(
        colors: [
          color.withValues(alpha: 0.0),
          color.withValues(alpha: 0.25),
          color.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.95, 1.0],
        transform: GradientRotation(angle - 3.14159),
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.fill;

    // 1. Draw sweep gradient beam
    canvas.drawCircle(center, radius, sweepPaint);

    // 2. Draw circular rings (iOS Sonar Grid style)
    canvas.drawCircle(center, radius, gridPaint);
    canvas.drawCircle(center, radius * 0.75, gridPaint);
    canvas.drawCircle(center, radius * 0.5, gridPaint);
    canvas.drawCircle(center, radius * 0.25, gridPaint);

    // 3. Draw crosshairs
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      gridPaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - radius),
      Offset(center.dx, center.dy + radius),
      gridPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) {
    return oldDelegate.angle != angle || oldDelegate.color != color;
  }
}

class _RadarUserDot extends StatefulWidget {
  final double dx;
  final double dy;
  final Color color;

  const _RadarUserDot({
    required this.dx,
    required this.dy,
    required this.color,
  });

  @override
  State<_RadarUserDot> createState() => _RadarUserDotState();
}

class _RadarUserDotState extends State<_RadarUserDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _animation = Tween<double>(
      begin: 0.4,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(widget.dx, widget.dy),
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              // Outer pulsing ring
              Container(
                width: 16 * _animation.value,
                height: 16 * _animation.value,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color.withValues(
                    alpha: 0.3 * (1.0 - _animation.value),
                  ),
                ),
              ),
              // Inner solid dot
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color,
                  boxShadow: [
                    BoxShadow(
                      color: widget.color.withValues(alpha: 0.5),
                      blurRadius: 6,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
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
              ? [
                  AppColors.successAccent,
                  AppColors.successAccent.withValues(alpha: 0.8),
                ]
              : [
                  Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.2),
                  Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.1),
                ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          if (isActive)
            BoxShadow(
              color: AppColors.successAccent.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 6),
            ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withOpacity(isActive ? 0.25 : 0.5),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              isActive
                  ? Icons.wifi_tethering_rounded
                  : Icons.wifi_tethering_off_rounded,
              color: isActive
                  ? Theme.of(context).colorScheme.onSurface
                  : colorScheme.onSurface.withOpacity(0.5),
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
                    color: isActive
                        ? Theme.of(context).colorScheme.onSurface
                        : colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isActive
                      ? 'Searching • $userCount nearby'
                      : 'Press Go Active to start',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    color: isActive
                        ? Theme.of(
                            context,
                          ).colorScheme.onSurface.withOpacity(0.85)
                        : colorScheme.onSurface.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
          if (isActive)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withOpacity(0.25),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.circle,
                    size: 8,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'LIVE',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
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

// ─── PROFILE TAB ─────────────────────────────────────────────────
class _ProfileTab extends StatelessWidget {
  final UserModel? user;
  const _ProfileTab({this.user});

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return Center(
        child: CircularProgressIndicator(
          color: Theme.of(context).colorScheme.primary,
        ),
      );
    }

    final avatarColor = user!.gender == 'male'
        ? AppColors.maleAccent
        : AppColors.femaleAccent;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: SizedBox(
            height: MediaQuery.of(context).padding.top + 80,
          ), // Space for header
        ),

        // Immersive Avatar Section (Pulsing Glow)
        SliverToBoxAdapter(
          child: _PulsingAvatar(user: user!, accentColor: avatarColor),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 24)),

        // Name and Gender Tag
        SliverToBoxAdapter(
          child: Column(
            children: [
              Text(
                user!.name.toUpperCase(),
                style: GoogleFonts.outfit(
                  fontSize: 28,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 4,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: avatarColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: avatarColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      user!.gender == 'male'
                          ? Icons.male_rounded
                          : Icons.female_rounded,
                      size: 16,
                      color: avatarColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      user!.gender.toUpperCase(),
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: avatarColor,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 24)),

        // Edit Profile Button (Prominent & Ergonomic)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: OutlinedButton.icon(
              onPressed: () =>
                  Navigator.pushNamed(context, '/setup', arguments: user),
              icon: Icon(
                Icons.edit_rounded,
                size: 18,
                color: Theme.of(context).colorScheme.primary,
              ),
              label: Text(
                'EDIT PROFILE',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                  width: 1.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 24)),

        // Unified Account Details glassmorphic card
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.surface.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.05),
                ),
              ),
              child: Column(
                children: [
                  _ProfileDetailItem(
                    icon: Icons.phone_rounded,
                    title: 'PHONE NUMBER',
                    value: user!.phone,
                  ),
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.05),
                  ),
                  _ProfileDetailItem(
                    icon: Icons.camera_alt_rounded,
                    title: 'INSTAGRAM',
                    value:
                        user!.instagramId != null &&
                            user!.instagramId!.isNotEmpty
                        ? '@${user!.instagramId}'
                        : 'Connect Instagram',
                    isInstagram: true,
                    onTap:
                        user!.instagramId == null || user!.instagramId!.isEmpty
                        ? () => Navigator.pushNamed(
                            context,
                            '/setup',
                            arguments: user,
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 40)),

        // Sleek Logout Button
        SliverToBoxAdapter(
          child: Center(
            child: TextButton.icon(
              onPressed: () {
                context.read<ProfileBloc>().add(ClearProfile());
              },
              icon: const Icon(
                Icons.logout_rounded,
                color: Colors.redAccent,
                size: 18,
              ),
              label: Text(
                'LOG OUT',
                style: GoogleFonts.inter(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
        ),

        const SliverToBoxAdapter(
          child: SizedBox(height: 120),
        ), // Bottom nav padding
      ],
    );
  }
}

class _PulsingAvatar extends StatefulWidget {
  final UserModel user;
  final Color accentColor;

  const _PulsingAvatar({required this.user, required this.accentColor});

  @override
  State<_PulsingAvatar> createState() => _PulsingAvatarState();
}

class _PulsingAvatarState extends State<_PulsingAvatar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(
      begin: 20.0,
      end: 40.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Animated Pulse Glow
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Container(
                width: 150 + _pulseAnimation.value,
                height: 150 + _pulseAnimation.value,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.accentColor.withValues(alpha: 0.1),
                  boxShadow: [
                    BoxShadow(
                      color: widget.accentColor.withValues(alpha: 0.25),
                      blurRadius: _pulseAnimation.value,
                      spreadRadius: _pulseAnimation.value / 2,
                    ),
                  ],
                ),
              );
            },
          ),
          // Actual Avatar Container
          Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Theme.of(context).colorScheme.primary,
                width: 2.5,
              ),
              color: Theme.of(context).scaffoldBackgroundColor,
            ),
            child: ClipOval(
              child: widget.user.photoPath != null
                  ? widget.user.photoPath!.startsWith('http')
                        ? CachedNetworkImage(
                            imageUrl: widget.user.photoPath!,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Center(
                              child: CircularProgressIndicator(
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            errorWidget: (context, url, error) => Icon(
                              Icons.person_off,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurface.withValues(alpha: 0.24),
                              size: 64,
                            ),
                          )
                        : (!kIsWeb)
                        ? Image.file(
                            File(widget.user.photoPath!),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Icon(
                              Icons.person_off,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurface.withValues(alpha: 0.24),
                              size: 64,
                            ),
                          )
                        : Icon(
                            Icons.person_off,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurface.withValues(alpha: 0.24),
                            size: 64,
                          )
                  : Icon(
                      widget.user.gender == 'male'
                          ? Icons.male_rounded
                          : Icons.female_rounded,
                      size: 64,
                      color: widget.accentColor.withValues(alpha: 0.5),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileDetailItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final bool isInstagram;
  final VoidCallback? onTap;

  const _ProfileDetailItem({
    required this.icon,
    required this.title,
    required this.value,
    this.isInstagram = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final body = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isInstagram
                  ? AppColors.instagramAccent.withValues(alpha: 0.1)
                  : Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isInstagram
                  ? AppColors.instagramAccent
                  : Theme.of(context).colorScheme.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.54),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: onTap != null
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null)
            Icon(
              Icons.chevron_right_rounded,
              color: Theme.of(context).colorScheme.primary,
              size: 20,
            ),
        ],
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: body,
      );
    }

    return body;
  }
}
