import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'dart:developer';
import 'app_config.dart';

class PusherConfig {
  final PusherChannelsFlutter pusher = PusherChannelsFlutter.getInstance();

  Future<void> initPusher({
    required String channelName,
    required String eventName,
    required Function(PusherEvent) onEventTriggered,
  }) async {
    if (AppConfig.pusherKey.isEmpty || AppConfig.pusherCluster.isEmpty) {
      log("Pusher no configurado: faltan PUSHER_KEY o PUSHER_CLUSTER");
      return;
    }

    try {
      await pusher.init(
        apiKey: AppConfig.pusherKey,
        cluster: AppConfig.pusherCluster,
        onConnectionStateChange: (currentState, previousState) {
          log("Conexión: $previousState -> $currentState");
        },
        onError: (message, code, e) {
          log("Error Pusher: $message (Código: $code)");
        },
        onEvent: (PusherEvent event) {
          log("Evento recibido en canal general: ${event.eventName}");
          // Solo ejecutamos el callback si es el evento que nos interesa
          if (event.eventName == eventName) {
            onEventTriggered(event);
          }
        },
        onSubscriptionSucceeded: (channel, data) {
          log("Suscrito con éxito a: $channel");
        },
      );

      await pusher.subscribe(channelName: channelName);
      await pusher.connect();
    } catch (e) {
      log("Error al inicializar Pusher: $e");
    }
  }

  Future<void> disconnect() async {
    await pusher.disconnect();
  }
}
