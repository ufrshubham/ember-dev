import 'package:ember/game/game.dart';
import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(
    GameWidget.managed(
      gameFactory: () => MyGame(),
    ),
  );
}
