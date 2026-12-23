import 'package:flutter/material.dart';

import 'src/app.dart';
import 'src/overlay/overlay_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ToneThreeApp());
}

@pragma('vm:entry-point')
void overlayMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ToneThreeOverlayApp());
}
