import 'package:ember/game/game.dart';
import 'package:flame/components.dart';
import 'package:flame/sprite.dart';

enum CellType {
  empty,
  wall,
  ember,
  block,
  target,
}

class Grid extends PositionComponent with HasGameRef<MyGame> {
  final Vector2 tileSize;
  late final List<List<CellType>> data;

  Grid({
    required List<List<int>> rawData,
    required this.tileSize,
    super.position,
    super.anchor,
  }) {
    data = List<List<CellType>>.generate(
      rawData.length,
      (i) => List<CellType>.generate(
        rawData.elementAt(i).length,
        (j) => CellType.values.elementAt(
          rawData.elementAt(i).elementAt(j),
        ),
      ),
    );

    size = Vector2(nCols * tileSize.x, nRows * tileSize.y);
  }

  int get nRows => data.length;
  int get nCols => data.first.length;

  CellType getCellType(int row, int column) {
    if (column < data.length && row < data.first.length) {
      return data.elementAt(column).elementAt(row);
    }
    return CellType.wall;
  }

  @override
  Future<void>? onLoad() async {
    fillCells();
  }

  void fillCells() {
    for (var i = 0; i < nRows; ++i) {
      for (var j = 0; j < nCols; ++j) {
        switch (getCellType(j, i)) {
          case CellType.empty:
            break;
          case CellType.wall:
            add(
              SpriteComponent.fromImage(
                gameRef.images.fromCache('assets/images/Wall.png'),
                size: tileSize,
                position: tileSize.clone()
                  ..multiply(
                    Vector2(j.toDouble(), i.toDouble()),
                  ),
              ),
            );
            break;
          case CellType.ember:
            add(
              Ember(
                animation: SpriteSheet(
                  image: gameRef.images.fromCache('assets/images/ember.png'),
                  srcSize: Vector2.all(16),
                ).createAnimation(row: 0, stepTime: 0.1),
                size: tileSize,
                position: tileSize.clone()
                  ..multiply(
                    Vector2(j.toDouble(), i.toDouble()),
                  ),
              ),
            );
            break;
          case CellType.block:
            add(
              SpriteComponent.fromImage(
                gameRef.images.fromCache('assets/images/Block.png'),
                size: tileSize,
                position: tileSize.clone()
                  ..multiply(
                    Vector2(j.toDouble(), i.toDouble()),
                  ),
              ),
            );
            break;
          case CellType.target:
            add(
              SpriteComponent.fromImage(
                gameRef.images.fromCache('assets/images/Target.png'),
                size: tileSize,
                position: tileSize.clone()
                  ..multiply(
                    Vector2(j.toDouble(), i.toDouble()),
                  ),
              ),
            );
            break;
        }
      }
    }
  }
}
