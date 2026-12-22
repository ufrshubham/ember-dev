import 'package:ember/game/grid.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flame/extensions.dart';

import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'level.dart';

class MyGame extends FlameGame with HasKeyboardHandlerComponents {
  MyGame()
      : super(
          camera: CameraComponent.withFixedResolution(
            width: 320,
            height: 180,
          ),
        );

  @override
  Color backgroundColor() => const Color.fromARGB(255, 32, 90, 30);

  @override
  Future<void> onLoad() async {
    // debugMode = true;

    await images.loadAll([
      'assets/images/Wall.png',
      'assets/images/Block.png',
      'assets/images/ember.png',
      'assets/images/Target.png',
    ]);

    world.add(
      Grid(
        rawData: level1,
        tileSize: Vector2.all(16),
        anchor: Anchor.center,
        position: size / 2,
      ),
    );

    camera.moveTo(camera.viewport.virtualSize * 0.5);

    // final spriteSheet = SpriteSheet(
    //   image: await images.load('ember.png'),
    //   srcSize: Vector2.all(16),
    // );

    // add(
    //   Ember(
    //     animation: spriteSheet.createAnimation(row: 0, stepTime: 0.1),
    //     position: size / 2,
    //     size: Vector2.all(16),
    //     anchor: Anchor.center,
    //     playing: false,
    //   ),
    // );

    return super.onLoad();
  }
}

enum MoveDirection { up, down, left, right }

class Ember extends SpriteAnimationComponent
    with KeyboardHandler, ParentIsA<Grid> {
  Ember({
    super.animation,
    super.removeOnFinish,
    super.playing,
    super.paint,
    super.position,
    super.size,
    super.scale,
    super.angle,
    super.nativeAngle,
    super.anchor,
    super.children,
    super.priority,
  });

  final _movers = <MoveDirection, MoveByEffect? Function(Ember)>{
    MoveDirection.up: (ember) {
      final moveDir = Vector2(0, -16);
      if (ember.tryMove(moveDir) != CellType.wall) {
        return MoveByEffect(
          moveDir,
          EffectController(duration: 0.2, curve: Curves.easeOut),
        );
      }
      return null;
    },
    MoveDirection.down: (ember) {
      final moveDir = Vector2(0, 16);
      if (ember.tryMove(moveDir) != CellType.wall) {
        return MoveByEffect(
          moveDir,
          EffectController(duration: 0.2, curve: Curves.easeOut),
        );
      }
      return null;
    },
    MoveDirection.left: (ember) {
      final moveDir = Vector2(-16, 0);
      if (ember.tryMove(moveDir) != CellType.wall) {
        return MoveByEffect(
          moveDir,
          EffectController(duration: 0.2, curve: Curves.easeOut),
        );
      }
      return null;
    },
    MoveDirection.right: (ember) {
      final moveDir = Vector2(16, 0);
      if (ember.tryMove(moveDir) != CellType.wall) {
        return MoveByEffect(
          moveDir,
          EffectController(duration: 0.2, curve: Curves.easeOut),
        );
      }
      return null;
    }
  };

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    if (!_isMoving) {
      MoveByEffect? moveByEffect;
      if (keysPressed.contains(LogicalKeyboardKey.keyW)) {
        moveByEffect = _movers[MoveDirection.up]!.call(this);
      } else if (keysPressed.contains(LogicalKeyboardKey.keyS)) {
        moveByEffect = _movers[MoveDirection.down]!.call(this);
      } else if (keysPressed.contains(LogicalKeyboardKey.keyA)) {
        moveByEffect = _movers[MoveDirection.left]!.call(this);
      } else if (keysPressed.contains(LogicalKeyboardKey.keyD)) {
        moveByEffect = _movers[MoveDirection.right]!.call(this);
      }

      moveByEffect?.mounted.then((value) => _isMoving = true);
      moveByEffect?.onComplete = _onMoveComplete;
      moveByEffect?.addToParent(this);
    }
    return true;
  }

  bool _isMoving = false;
  void _onMoveComplete() {
    _isMoving = false;
  }

  CellType tryMove(Vector2 moveDirection) {
    final cellX =
        (((center.x + moveDirection.x) / (parent.tileSize.x * parent.width)) *
                100)
            .toInt();
    final cellY =
        (((center.y + moveDirection.y) / (parent.tileSize.y * parent.height)) *
                100)
            .toInt();

    return parent.getCellType(cellX, cellY);
  }
}
