import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'providers/vault_controller.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await StorageService.create();
  final controller = VaultController(storage: storage);
  await controller.initialize();
  runApp(VaultaApp(controller: controller));
}
