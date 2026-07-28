import 'package:flutter/foundation.dart';
import 'package:signalr_netcore/signalr_client.dart';
import '../config/app_config.dart';

class ApplicationHubService {
  HubConnection? _connection;

  Future<void> connect(VoidCallback onApplicationUpdated) async {
    final connection = HubConnectionBuilder()
        .withUrl('${AppConfig.apiBaseUrl}/hubs/applications')
        .withAutomaticReconnect()
        .build();

    // Handler registered before start() - the connection must already
    // know what to do with an event the instant it starts receiving them,
    // not sometime after.
    connection.on('ApplicationStatusUpdated', (_) => onApplicationUpdated());

    connection.onclose(({error}) {
      debugPrint('ApplicationHubService: connection closed. $error');
    });

    connection.onreconnecting(({error}) {
      debugPrint('ApplicationHubService: reconnecting... $error');
    });

    _connection = connection;

    try {
      await connection.start();
      debugPrint(
        'ApplicationHubService: connected to ${AppConfig.apiBaseUrl}/hubs/applications',
      );
    } catch (e) {
      // Not re-thrown on purpose - a missing/unreachable Hub should never
      // crash the /applications screen. Polling-free real-time updates
      // are a nice-to-have here, not a requirement for the screen to
      // work at all (the cache-then-network pattern already covers
      // getting real data onto the screen without this).
      debugPrint('ApplicationHubService: connection failed. $e');
      debugPrint(
        'ApplicationHubService: real-time updates are unavailable - '
        'falling back to manual refresh only.',
      );
    }
  }

  Future<void> disconnect() async {
    if (_connection != null) {
      await _connection!.stop();
      _connection = null;
    }
  }
}