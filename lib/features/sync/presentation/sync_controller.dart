import '../../../services/sync_service.dart';

class SyncController {
  final SyncService service =
      SyncService();

  Future<void> sync() async {
    await service.syncAll();
  }
}