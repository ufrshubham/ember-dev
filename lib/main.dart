import 'package:ember/game/game.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(
    GameWidget.managed(
      gameFactory: () => MyGame(),
    ),
  );
}
