import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:maybach/features/nearby/domain/entities/nearby_user.dart';

class NearbyUserCard extends StatelessWidget {
  final NearbyUser user;
  final String currentUserGender;
  final String? requestStatus;
  final VoidCallback onSendRequest;

  const NearbyUserCard({
    super.key,
    required this.user,
    required this.currentUserGender,
    required this.requestStatus,
    required this.onSendRequest,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    // Females can always see fully. Males can only see fully if request is accepted.
    final bool canSeeFully = currentUserGender == 'female' || requestStatus == 'accepted';
    final bool isPending = requestStatus == 'pending';
    final bool isAccepted = requestStatus == 'accepted';
    
    final avatarColor = user.gender == 'male' ? const Color(0xFF4A90D9) : const Color(0xFFE91E8C);

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: colorScheme.outline.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Avatar (always visible now)
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [avatarColor.withOpacity(0.7), avatarColor],
                ),
              ),
              child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Container(
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      shape: BoxShape.circle,
                    ),
                    child: user.photoPath != null
                        ? ClipOval(
                            child: user.photoPath!.startsWith('http')
                                ? CachedNetworkImage(
                                    imageUrl: user.photoPath!,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: double.infinity,
                                    placeholder: (context, url) => Icon(Icons.person, color: colorScheme.onSurfaceVariant),
                                    errorWidget: (context, url, error) => Icon(Icons.person_off, color: colorScheme.onSurfaceVariant),
                                  )
                                : (!kIsWeb)
                                    ? Image.file(
                                        File(user.photoPath!),
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        height: double.infinity,
                                        errorBuilder: (context, error, stackTrace) => Icon(Icons.person_off, color: colorScheme.onSurfaceVariant),
                                      )
                                    : Icon(Icons.person_off, color: colorScheme.onSurfaceVariant),
                          )
                        : Icon(
                            user.gender == 'male' ? Icons.male_rounded : Icons.female_rounded,
                            size: 30,
                            color: avatarColor,
                          ),
                  ),
                ),
            ),
            const SizedBox(width: 16),
            
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        size: 14,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          user.distanceText,
                          style: TextStyle(
                            fontSize: 13,
                            color: colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (canSeeFully && user.phone.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.phone_rounded,
                          size: 14,
                          color: colorScheme.secondary,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            user.phone,
                            style: TextStyle(
                              fontSize: 13,
                              color: colorScheme.onSurface.withOpacity(0.6),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (canSeeFully && user.instagramId != null && user.instagramId!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.camera_alt_rounded,
                          size: 14,
                          color: const Color(0xFFE1306C),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '@${user.instagramId}',
                            style: TextStyle(
                              fontSize: 13,
                              color: colorScheme.onSurface.withOpacity(0.6),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            
            // Action Button
            if (isAccepted)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF00C853).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle_rounded, size: 14, color: Color(0xFF00C853)),
                    SizedBox(width: 4),
                    Text('Connected', style: TextStyle(color: Color(0xFF00C853), fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                ),
              )
            else if (currentUserGender == 'male')
              FilledButton.icon(
                onPressed: isPending ? null : onSendRequest,
                icon: Icon(
                  isPending ? Icons.access_time_rounded : Icons.favorite_rounded,
                  size: 14,
                ),
                label: Text(isPending ? 'Sent' : 'Request', style: const TextStyle(fontSize: 11)),
                style: FilledButton.styleFrom(
                  backgroundColor: isPending 
                    ? colorScheme.surfaceContainerHighest
                    : colorScheme.primary,
                  foregroundColor: isPending 
                    ? colorScheme.onSurface
                    : colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                  visualDensity: VisualDensity.compact,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
