import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maybach/features/nearby/presentation/bloc/nearby_bloc.dart';
import 'package:maybach/features/nearby/presentation/bloc/nearby_event.dart';
import 'package:maybach/core/constants/app_strings.dart';
import 'package:maybach/core/theme/app_colors.dart';
import 'package:maybach/features/nearby/presentation/bloc/nearby_state.dart';

class RequestsPage extends StatelessWidget {
  const RequestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.connectionRequests),
      ),
      body: BlocBuilder<NearbyBloc, NearbyState>(
        builder: (context, state) {
          if (state is! NearbyActive) {
            return const Center(
              child: Text(AppStrings.offlineMessage),
            );
          }

          final allRequests = state.incomingRequests.toList();
          
          // Sort so pending is at the top, then accepted, then rejected, and newest first.
          allRequests.sort((a, b) {
            if (a.isPending && !b.isPending) return -1;
            if (!a.isPending && b.isPending) return 1;
            return b.timestamp.compareTo(a.timestamp);
          });

          if (allRequests.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_rounded, size: 64, color: colorScheme.onSurface.withValues(alpha: 0.2)),
                  const SizedBox(height: 16),
                  Text(
                    AppStrings.noNewRequests,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: allRequests.length,
            itemBuilder: (context, index) {
              final req = allRequests[index];
              final avatarColor = req.fromUserGender == 'male' 
                  ? AppColors.maleAccent 
                  : AppColors.femaleAccent;

              return Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 12),
                color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: colorScheme.outline.withValues(alpha: 0.1),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [avatarColor.withValues(alpha: 0.7), avatarColor],
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: CircleAvatar(
                            backgroundColor: colorScheme.surface,
                            backgroundImage: (req.fromUserPhotoPath != null)
                                ? (req.fromUserPhotoPath!.startsWith('http')
                                    ? CachedNetworkImageProvider(req.fromUserPhotoPath!) as ImageProvider
                                    : FileImage(File(req.fromUserPhotoPath!)))
                                : null,
                            child: (req.fromUserPhotoPath == null)
                                ? Icon(
                                    req.fromUserGender == 'male' ? Icons.male_rounded : Icons.female_rounded,
                                    color: avatarColor,
                                  )
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              req.fromUserName,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Wants to connect',
                              style: TextStyle(fontSize: 13, color: colorScheme.onSurface.withValues(alpha: 0.6)),
                            ),
                          ],
                        ),
                      ),
                      // Actions
                      if (req.isPending)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () {
                                context.read<NearbyBloc>().add(RespondToRequest(requestId: req.id, accept: false));
                              },
                              style: IconButton.styleFrom(
                                backgroundColor: colorScheme.error.withValues(alpha: 0.1),
                                foregroundColor: colorScheme.error,
                              ),
                              icon: const Icon(Icons.close_rounded),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () {
                                context.read<NearbyBloc>().add(RespondToRequest(requestId: req.id, accept: true));
                              },
                              style: IconButton.styleFrom(
                                backgroundColor: AppColors.successAccent.withValues(alpha: 0.1),
                                foregroundColor: AppColors.successAccent,
                              ),
                              icon: const Icon(Icons.check_rounded),
                            ),
                          ],
                        )
                      else if (req.isAccepted)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.successAccent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(AppStrings.accepted, style: TextStyle(color: AppColors.successAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: colorScheme.error.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text('Declined', style: TextStyle(color: colorScheme.error, fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
