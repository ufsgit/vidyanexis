import 'package:flutter/material.dart';
import 'package:vidyanexis/controller/notification_provider.dart';
import 'package:vidyanexis/presentation/widgets/notification_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NotificationOverlay extends StatelessWidget {
  const NotificationOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 16,
      right: 16,
      child: BlocBuilder<NotificationProvider, int>(
        builder: (context, _) {
final provider = context.read<NotificationProvider>();
          if (provider.notifications.isEmpty) {
            return const SizedBox.shrink();
          }

          return SizedBox(
            width: 340,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: provider.notifications.map((notification) {
                return NotificationWidget(
                  notification: notification,
                  onDismiss: () => provider.removeNotification(
                      int.tryParse(notification.notificationId ?? '') ?? 0),
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }
}
