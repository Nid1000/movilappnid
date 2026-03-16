import 'dart:convert';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import '../models/order_status_update.dart';
import 'app_config.dart';

class PusherTrackingService {
  final PusherChannelsFlutter _pusher = PusherChannelsFlutter.getInstance();
  bool _initialized = false;
  String? _subscribedChannel;

  String get subscribedChannel => _subscribedChannel ?? '';
  String get expectedEvent => AppConfig.pusherEventName;

  Future<void> connectToOrder({
    required String orderId,
    required void Function(OrderStatusUpdate update) onUpdate,
    void Function(String message)? onError,
    void Function(String message)? onInfo,
  }) async {
    if (AppConfig.pusherKey.isEmpty || AppConfig.pusherCluster.isEmpty) {
      onError?.call('Pusher no está configurado todavía.');
      return;
    }

    if (!_initialized) {
      await _pusher.init(
        apiKey: AppConfig.pusherKey,
        cluster: AppConfig.pusherCluster,
        onConnectionStateChange: (currentState, previousState) {
          onInfo?.call('Pusher: $previousState -> $currentState');
        },
        onEvent: (event) {
          onInfo?.call(
            'Evento recibido: canal=${event.channelName} evento=${event.eventName}',
          );
          if (event.eventName != AppConfig.pusherEventName) return;
          final data = event.data;
          if (data == null || data.isEmpty) return;
          final parsed = jsonDecode(data) as Map<String, dynamic>;
          onUpdate(OrderStatusUpdate.fromMap(parsed));
        },
        onSubscriptionSucceeded: (channelName, data) {
          onInfo?.call('Suscripción activa en $channelName');
        },
        onError: (message, code, e) {
          onError?.call(message);
        },
      );
      _initialized = true;
      await _pusher.connect();
    }

    _subscribedChannel = '${AppConfig.pusherChannelPrefix}$orderId';
    onInfo?.call('Suscribiendo a $_subscribedChannel');
    await _pusher.subscribe(channelName: _subscribedChannel!);
  }

  Future<void> disconnect() async {
    await _pusher.disconnect();
  }
}
