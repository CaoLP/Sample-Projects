import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'controllers/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF031B3B),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final AppController controller = AppController();
  await controller.initialize();

  runApp(
    ChangeNotifierProvider<AppController>.value(
      value: controller,
      child: const AquaSentinelApp(),
    ),
  );
}
