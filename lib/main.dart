import 'dart:async';

import 'package:flutter/material.dart';

import 'package:pokemon_app_games/button.dart';
import 'package:pokemon_app_games/characters/arow.dart';
import 'package:pokemon_app_games/characters/oak.dart';
import 'package:pokemon_app_games/characters/boy.dart';

import 'package:pokemon_app_games/maps/arowboundaries.dart';
import 'package:pokemon_app_games/maps/attacaboundarues.dart';
import 'package:pokemon_app_games/maps/battle/attackoption.dart';
import 'package:pokemon_app_games/maps/battle/battleground_pm.dart';
import 'package:pokemon_app_games/maps/boundaries.dart';
import 'package:pokemon_app_games/maps/littleroot.dart';
import 'package:pokemon_app_games/maps/pokelab.dart';
import 'package:pokemon_app_games/maps/pokelabboundaries.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // ============================================================
  // POSICIONES DE LOS MAPAS
  // ============================================================

  double mapX = 1.7;
  double mapY = 0.55;

  double LabmapX = 0;
  double LabmapY = 0;

  double battlemapX = 0.1;
  double battlemapY = 0.32;

  double attacamapX = 0;
  double attacamapY = 0;

  // ============================================================
  // PERSONAJES
  // ============================================================

  String oakDirection = 'Down';

  static double oakX = 0.1;
  static double oakY = 0.35;

  bool chatStarted = false;
  int countPressingA = -1;

  int boySpriteCount = 0;
  String boyDirection = 'Down';

  int arowSpriteCount = 0;
  String arowDirection = 'Down';

  // ============================================================
  // CONFIGURACIÓN DEL JUEGO
  // ============================================================

  String currentLocation = 'littleroot';

  double step = 0.20;

  int aClickCount = 0;

  Timer? _clickTimer;
  Timer? _walkTimer;
  Timer? _movementTimer;
  bool _isMoving = false;

  bool showImage = false;

  // ============================================================
  // SISTEMA DE BATALLA
  // ============================================================

  double charHp = 1.0;
  double pikaHp = 1.0;

  // Vida de Charmander después de cada golpe de Pikachu.
  static const List<double> charHits = [
    0.65,
    0.35,
    0.0,
  ];

  // Vida de Pikachu después de cada golpe de Charmander.
  static const List<double> pikaHits = [
    0.60,
    0.25,
    0.0,
  ];

  // Animaciones de ataque.
  bool showImageap = false;
  bool showImageF = false;

  // Pantalla de victoria.
  bool pikachuWins = false;

  // Control de turnos.
  bool _battleBusy = false;
  int _battleRound = 0;

  // Control de aparición de barras.
  bool charHasBeenAttacked = false;
  bool pikaHasBeenAttacked = false;

  // ============================================================
  // MOVIMIENTO DEL PERSONAJE
  // ============================================================

  void moveUp() {
    if (_battleBusy) return;

    boyDirection = 'Up';
    arowDirection = 'Up';

    if (currentLocation == 'littleroot') {
      if (canMoveTo(boyDirection, noMansLandLittleroot, mapX, mapY)) {
        setState(() {
          mapY += step;
        });
      }

      if (cleanNum(mapX) == 0.9 && cleanNum(mapY) == -1.05) {
        setState(() {
          currentLocation = 'PokemonLab';
          LabmapX = -0.4;
          LabmapY = -4.8;
        });
      }
    } else if (currentLocation == 'PokemonLab') {
      if (canMoveTo(boyDirection, noMansLandPokeLab, LabmapX, LabmapY)) {
        setState(() {
          LabmapY += step;
        });
      }
    } else if (currentLocation == 'battleground') {
      if (canMoveTo(
          boyDirection, noMansLandBatttleGround, battlemapX, battlemapY)) {
        setState(() {
          battlemapY -= step;
        });
      }

      if (cleanNum(battlemapX) == 0.1 && cleanNum(battlemapY) == 0.22) {
        setState(() {
          battlemapX = 0.1;
          battlemapY = 0.32;
        });
      }

      if (cleanNum(battlemapX) == 0.45 && cleanNum(battlemapY) == 0.22) {
        setState(() {
          battlemapX = 0.45;
          battlemapY = 0.32;
        });
      }

      if (cleanNum(battlemapX) == 0.1 && cleanNum(battlemapY) == 0.12) {
        setState(() {
          battlemapX = 0.1;
          battlemapY = 0.42;
        });
      }

      if (cleanNum(battlemapX) == 0.45 && cleanNum(battlemapY) == 0.12) {
        setState(() {
          battlemapX = 0.45;
          battlemapY = 0.42;
        });
      }
    } else if (currentLocation == 'attackoption') {
      if (canMoveTo(
          boyDirection, noMansLandAttackOption, attacamapX, attacamapY)) {
        setState(() {
          attacamapY -= step;
        });
      }

      if (cleanNum(attacamapX) == -0.7 && cleanNum(attacamapY) == 0.1) {
        setState(() {
          attacamapX = -0.7;
          attacamapY = 0.3;
        });
      }
    }

    animateWalk();
  }

  void moveDown() {
    if (_battleBusy) return;

    boyDirection = 'Down';
    arowDirection = 'Down';

    if (currentLocation == 'littleroot') {
      if (canMoveTo(boyDirection, noMansLandLittleroot, mapX, mapY)) {
        setState(() {
          mapY -= step;
        });
      }
    } else if (currentLocation == 'PokemonLab') {
      if (canMoveTo(boyDirection, noMansLandPokeLab, LabmapX, LabmapY)) {
        setState(() {
          LabmapY -= step;
        });
      }

      if (cleanNum(LabmapX) == -0.4 && cleanNum(LabmapY) == -5.0) {
        setState(() {
          currentLocation = 'littleroot';
          mapX = 0.9;
          mapY = -1.25;
          showImage = false;
        });
      }
    } else if (currentLocation == 'battleground') {
      if (canMoveTo(
          boyDirection, noMansLandBatttleGround, battlemapX, battlemapY)) {
        setState(() {
          battlemapY += step;
        });
      }

      if (cleanNum(battlemapX) == 0.1 && cleanNum(battlemapY) == 0.52) {
        setState(() {
          battlemapX = 0.1;
          battlemapY = 0.42;
        });
      }

      if (cleanNum(battlemapX) == 0.45 && cleanNum(battlemapY) == 0.52) {
        setState(() {
          battlemapX = 0.45;
          battlemapY = 0.42;
        });
      }

      if (cleanNum(battlemapX) == 0.1 && cleanNum(battlemapY) == 0.62) {
        setState(() {
          battlemapX = 0.1;
          battlemapY = 0.32;
        });
      }

      if (cleanNum(battlemapX) == 0.45 && cleanNum(battlemapY) == 0.62) {
        setState(() {
          battlemapX = 0.45;
          battlemapY = 0.32;
        });
      }
    } else if (currentLocation == 'attackoption') {
      if (canMoveTo(
          boyDirection, noMansLandAttackOption, attacamapX, attacamapY)) {
        setState(() {
          attacamapY += step;
        });
      }

      if (cleanNum(attacamapX) == -0.7 && cleanNum(attacamapY) == 0.5) {
        setState(() {
          attacamapX = -0.7;
          attacamapY = 0.3;
        });
      }
    }

    animateWalk();
  }

  void moveLeft() {
    if (_battleBusy) return;

    boyDirection = 'Left';
    arowDirection = 'Left';

    if (currentLocation == 'littleroot') {
      if (canMoveTo(boyDirection, noMansLandLittleroot, mapX, mapY)) {
        setState(() {
          mapX += step;
        });
      }
    } else if (currentLocation == 'PokemonLab') {
      if (canMoveTo(boyDirection, noMansLandPokeLab, LabmapX, LabmapY)) {
        setState(() {
          LabmapX += step;
        });
      }
    } else if (currentLocation == 'battleground') {
      if (canMoveTo(
          boyDirection, noMansLandBatttleGround, battlemapX, battlemapY)) {
        setState(() {
          battlemapX -= step;
        });
      }

      if (cleanNum(battlemapX) == 0.25 && cleanNum(battlemapY) == 0.32) {
        setState(() {
          battlemapX = 0.1;
          battlemapY = 0.32;
        });
      }

      if (cleanNum(battlemapX) == 0.25 && cleanNum(battlemapY) == 0.42) {
        setState(() {
          battlemapX = 0.1;
          battlemapY = 0.42;
        });
      }

      if (cleanNum(battlemapX) == -0.1 && cleanNum(battlemapY) == 0.32) {
        setState(() {
          battlemapX = 0.45;
          battlemapY = 0.32;
        });
      }

      if (cleanNum(battlemapX) == -0.1 && cleanNum(battlemapY) == 0.42) {
        setState(() {
          battlemapX = 0.45;
          battlemapY = 0.42;
        });
      }
    } else if (currentLocation == 'attackoption') {
      if (canMoveTo(
          boyDirection, noMansLandAttackOption, attacamapX, attacamapY)) {
        setState(() {
          attacamapX -= step;
        });
      }

      if (cleanNum(attacamapX) == -0.9 && cleanNum(attacamapY) == 0.3) {
        setState(() {
          attacamapX = -0.7;
          attacamapY = 0.3;
        });
      }
    }

    animateWalk();
  }

  void moveRight() {
    if (_battleBusy) return;

    boyDirection = 'Right';
    arowDirection = 'Right';

    if (currentLocation == 'littleroot') {
      if (canMoveTo(boyDirection, noMansLandLittleroot, mapX, mapY)) {
        setState(() {
          mapX -= step;
        });
      }
    } else if (currentLocation == 'PokemonLab') {
      if (canMoveTo(boyDirection, noMansLandPokeLab, LabmapX, LabmapY)) {
        setState(() {
          LabmapX -= step;
        });
      }
    } else if (currentLocation == 'battleground') {
      if (canMoveTo(
          boyDirection, noMansLandBatttleGround, battlemapX, battlemapY)) {
        setState(() {
          battlemapX += step;
        });
      }

      if (cleanNum(battlemapX) == 0.3 && cleanNum(battlemapY) == 0.32) {
        setState(() {
          battlemapX = 0.45;
          battlemapY = 0.32;
        });
      }

      if (cleanNum(battlemapX) == 0.3 && cleanNum(battlemapY) == 0.42) {
        setState(() {
          battlemapX = 0.45;
          battlemapY = 0.42;
        });
      }

      if (cleanNum(battlemapX) == 0.65 && cleanNum(battlemapY) == 0.32) {
        setState(() {
          battlemapX = 0.1;
          battlemapY = 0.32;
        });
      }

      if (cleanNum(battlemapX) == 0.65 && cleanNum(battlemapY) == 0.42) {
        setState(() {
          battlemapX = 0.1;
          battlemapY = 0.42;
        });
      }
    } else if (currentLocation == 'attackoption') {
      if (canMoveTo(
          boyDirection, noMansLandAttackOption, attacamapX, attacamapY)) {
        setState(() {
          attacamapX += step;
        });
      }

      if (cleanNum(attacamapX) == -0.5 && cleanNum(attacamapY) == 0.3) {
        setState(() {
          attacamapX = -0.7;
          attacamapY = 0.3;
        });
      }
    }

    animateWalk();
  }
  // ============================================================
// MOVIMIENTO CONTINUO
// ============================================================

  void startMoving(VoidCallback moveFunction) {
    // Evitar varios temporizadores simultáneos.
    _movementTimer?.cancel();

    if (_battleBusy) return;

    _isMoving = true;

    // Primer movimiento inmediato.
    moveFunction();

    // Repetir mientras se mantenga presionado.
    _movementTimer = Timer.periodic(
      const Duration(milliseconds: 180),
      (timer) {
        if (!mounted || !_isMoving || _battleBusy) {
          timer.cancel();
          return;
        }

        moveFunction();
      },
    );
  }

  void stopMoving() {
    _isMoving = false;
    _movementTimer?.cancel();
    _movementTimer = null;
  }

  // ============================================================
  // ANIMACIÓN DE CAMINAR
  // ============================================================

  void animateWalk() {
    _walkTimer?.cancel();

    _walkTimer = Timer.periodic(
      const Duration(milliseconds: 50),
      (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        setState(() {
          boySpriteCount++;
          arowSpriteCount++;

          if (boySpriteCount >= 3) boySpriteCount = 0;
          if (arowSpriteCount >= 3) arowSpriteCount = 0;
        });

        timer.cancel();
      },
    );
  }

  // ============================================================
  // SISTEMA DE BATALLA POKEMON
  // ============================================================

  Future<void> playBattleTurn() async {
    if (_battleBusy ||
        currentLocation != 'attackoption' ||
        _battleRound >= charHits.length) {
      return;
    }

    _battleBusy = true;

    final int round = _battleRound;

    // ==========================================================
    // PRIMER ATAQUE: PIKACHU ATACA A CHARMANDER
    // ==========================================================

    setState(() {
      showImage = true;
    });

    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    // Charmander recibe el golpe.
    setState(() {
      showImage = false;
      charHp = charHits[round];
      charHasBeenAttacked = true;
    });

    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    // ==========================================================
    // COMPROBAR SI PIKACHU GANÓ
    // ==========================================================

    // Si Charmander llegó a cero, Pikachu gana inmediatamente.
    // Charmander ya no realiza su ataque.

    if (charHp <= 0) {
      setState(() {
        pikachuWins = true;
      });

      await Future.delayed(const Duration(seconds: 3));
      if (!mounted) return;

      resetBattle();
      return;
    }

    // ==========================================================
    // SEGUNDO ATAQUE: CHARMANDER ATACA A PIKACHU
    // ==========================================================

    setState(() {
      showImageap = true;
    });

    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    // Pikachu recibe el golpe.
    setState(() {
      showImageap = false;
      pikaHp = pikaHits[round];
      pikaHasBeenAttacked = true;

      _battleRound++;
    });

    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    // ==========================================================
    // COMPROBAR SI PIKACHU PERDIÓ
    // ==========================================================

    if (pikaHp <= 0) {
      setState(() {
        showImageF = true;
      });

      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;

      resetBattle();
      return;
    }

    _battleBusy = false;
  }

  // ============================================================
  // REINICIAR BATALLA
  // ============================================================

  void resetBattle() {
    setState(() {
      currentLocation = 'littleroot';

      mapX = 0.1000000000000002;
      mapY = 0.15000000000000002;

      showImage = false;
      showImageap = false;
      showImageF = false;
      pikachuWins = false;

      charHp = 1.0;
      pikaHp = 1.0;

      charHasBeenAttacked = false;
      pikaHasBeenAttacked = false;

      _battleRound = 0;
    });

    _battleBusy = false;
  }

  // ============================================================
  // BOTÓN B
  // ============================================================

  void pressedB() {
    if (_battleBusy) return;

    if (currentLocation == 'littleroot') {
      setState(() {
        showImage = false;
      });
    }

    if (currentLocation == 'attackoption') {
      if (cleanNum(attacamapX) == -0.7 && cleanNum(attacamapY) == 0.3) {
        setState(() {
          currentLocation = 'battleground';
          battlemapX = 0.1;
          battlemapY = 0.32;
        });
      }
    }
  }

  // ============================================================
  // BOTÓN A
  // ============================================================

  void pressedA() {
    // Durante el combate, una pulsación de A ejecuta una ronda.
    if (currentLocation == 'attackoption') {
      if (_battleBusy || pikachuWins || showImageF) return;

      if (cleanNum(attacamapX) == -0.7 && cleanNum(attacamapY) == 0.3) {
        playBattleTurn();
      }

      return;
    }

    aClickCount++;

    if (_clickTimer != null && _clickTimer!.isActive) {
      _clickTimer!.cancel();
    }

    _clickTimer = Timer(const Duration(seconds: 1), () {
      aClickCount = 0;
    });

    // ----------------------------------------------------------
    // INTERACCIÓN CON OAK
    // ----------------------------------------------------------

    if (currentLocation == 'littleroot') {
      if (aClickCount == 1) {
        const double interactionRange = 0.1;

        for (var entry in oakPositions.entries) {
          String direction = entry.key;
          List<List<double>> positions = entry.value;

          for (var position in positions) {
            double positionX = position[0];
            double positionY = position[1];

            if ((cleanNum(mapX - positionX).abs() < interactionRange) &&
                (cleanNum(mapY - positionY).abs() < interactionRange)) {
              setState(() {
                showImage = true;
                oakDirection = direction;
              });
            }
          }
        }
      } else if (aClickCount == 2) {
        const double interactionRange = 0.2;

        for (var entry in oakPositions.entries) {
          List<List<double>> positions = entry.value;

          for (var position in positions) {
            double positionX = position[0];
            double positionY = position[1];

            if ((cleanNum(mapX - positionX).abs() < interactionRange) &&
                (cleanNum(mapY - positionY).abs() < interactionRange)) {
              setState(() {
                currentLocation = 'battleground';
                mapX = 0;
                mapY = 0;
              });
            }
          }
        }
      }
    }

    // ----------------------------------------------------------
    // SALIR DEL CAMPO DE BATALLA
    // ----------------------------------------------------------

    if (currentLocation == 'battleground') {
      if (aClickCount == 1 &&
          cleanNum(battlemapX) == 0.45 &&
          cleanNum(battlemapY) == 0.42) {
        setState(() {
          currentLocation = 'littleroot';

          mapX = 0.1000000000000002;
          mapY = 0.15000000000000002;

          showImage = false;
        });
      }
    }

    // ----------------------------------------------------------
    // ENTRAR AL COMBATE
    // ----------------------------------------------------------

    if (currentLocation == 'battleground') {
      if (aClickCount == 1 &&
          cleanNum(battlemapX) == 0.1 &&
          cleanNum(battlemapY) == 0.32) {
        setState(() {
          currentLocation = 'attackoption';

          attacamapX = -0.7;
          attacamapY = 0.3;

          showImage = false;
          showImageap = false;
          showImageF = false;
          pikachuWins = false;

          charHp = 1.0;
          pikaHp = 1.0;

          // Las barras aparecen después de recibir el primer golpe.
          charHasBeenAttacked = false;
          pikaHasBeenAttacked = false;

          _battleRound = 0;
          _battleBusy = false;
        });
      }
    }
  }

  // ============================================================
  // FUNCIONES AUXILIARES
  // ============================================================

  double cleanNum(double num) {
    return double.parse(num.toStringAsFixed(4));
  }

  // Más del 50 % = amarillo.
  // 50 % o menos = rojo.
  String getHealthBarColor(double hp) {
    if (hp > 0.50) {
      return 'lib/pokemom_image/yellow.png';
    }

    return 'lib/pokemom_image/redbar.png';
  }

  bool canMoveTo(
    String direction,
    var noMansLand,
    double x,
    double y,
  ) {
    double stepX = 0;
    double stepY = 0;

    if (direction == 'Left') {
      stepX = step;
    } else if (direction == 'Right') {
      stepX = -step;
    } else if (direction == 'Up') {
      stepY = step;
    } else if (direction == 'Down') {
      stepY = -step;
    }

    for (int i = 0; i < noMansLand.length; i++) {
      if (cleanNum(noMansLand[i][0]) == cleanNum(x + stepX) &&
          cleanNum(noMansLand[i][1]) == cleanNum(y + stepY)) {
        return false;
      }
    }

    return true;
  }

  // ============================================================
  // LIBERAR TEMPORIZADORES
  // ============================================================

  @override
  void dispose() {
    _clickTimer?.cancel();
    _walkTimer?.cancel();
    _movementTimer?.cancel();

    super.dispose();
  }

  // ============================================================
  // INTERFAZ DEL JUEGO
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Container(
              color: Colors.black,
              child: Stack(
                children: [
                  // LITTLEROOT

                  LittleRoot(
                    x: mapX,
                    y: mapY,
                    currentMap: currentLocation,
                  ),

                  // POKEMON LAB

                  MyPokeLab(
                    x: LabmapX,
                    y: LabmapY,
                    currentMap: currentLocation,
                  ),

                  // BATTLEGROUND

                  BattlegroundPm(
                    x: 0,
                    y: 0,
                    currentMap: currentLocation,
                  ),

                  // ATTACK OPTION

                  Attackoption(
                    x: 0,
                    y: 0,
                    currentMap: currentLocation,
                  ),

                  // PERSONAJE PRINCIPAL

                  Container(
                    alignment: const Alignment(0, 0),
                    child: MyBoy(
                      location: currentLocation,
                      boySpriteCount: boySpriteCount,
                      direction: boyDirection,
                    ),
                  ),

                  // =================================================
                  // CAPA DE PROFUNDIDAD: LITTLEROOT2
                  // =================================================

                  if (currentLocation == 'littleroot')
                    Container(
                      alignment: Alignment(mapX, mapY),
                      child: Image.asset(
                        'lib/pokemom_image/Littleroot2.png',
                        width: MediaQuery.of(context).size.width * 0.85,
                        fit: BoxFit.cover,
                      ),
                    ),

                  // AROW EN BATTLEGROUND

                  if (currentLocation == 'battleground')
                    Container(
                      alignment: Alignment(
                        battlemapX,
                        battlemapY,
                      ),
                      child: Arow(
                        location: currentLocation,
                        arowSpriteCount: arowSpriteCount,
                        direction: arowDirection,
                      ),
                    ),

                  // PROFESSOR OAK

                  Container(
                    alignment: const Alignment(0, 0),
                    child: ProfOak(
                      x: mapX,
                      y: mapY + 0.05,
                      location: currentLocation,
                      oakDirection: oakDirection,
                    ),
                  ),

                  // DIÁLOGO CON OAK

                  if (currentLocation == 'littleroot' && showImage)
                    Container(
                      alignment: Alignment.center,
                      child: Image.asset(
                        'lib/pokemom_image/text.png',
                      ),
                    ),

                  // =================================================
                  // BARRAS DE VIDA
                  // =================================================

                  // CHARMANDER

                  if (currentLocation == 'attackoption' && charHasBeenAttacked)
                    Align(
                      alignment: const Alignment(-0.52, -0.35),
                      child: ImageHealthBar(
                        hp: charHp,
                        colorBar: getHealthBarColor(charHp),
                        width: 75,
                        height: 10,
                      ),
                    ),

                  // PIKACHU

                  if (currentLocation == 'attackoption' && pikaHasBeenAttacked)
                    Align(
                      alignment: const Alignment(0.57, 0.10),
                      child: ImageHealthBar(
                        hp: pikaHp,
                        colorBar: getHealthBarColor(pikaHp),
                        width: 50,
                        height: 5,
                      ),
                    ),

                  // ATAQUE A PIKACHU

                  if (currentLocation == 'attackoption' && showImageap)
                    Container(
                      alignment: const Alignment(-0.4, 0.05),
                      child: Image.asset(
                        'lib/pokemom_image/attackimage.png',
                      ),
                    ),

                  // MARCO DE BATALLA

                  if (currentLocation == 'attackoption')
                    Container(
                      alignment: const Alignment(0, 0),
                      child: Image.asset(
                        'lib/pokemom_image/attackoption_2.png',
                        width: 275,
                        height: 275,
                      ),
                    ),

                  // ATAQUE A CHARMANDER

                  if (currentLocation == 'attackoption' && showImage)
                    Container(
                      alignment: const Alignment(0.4, -0.3),
                      child: Image.asset(
                        'lib/pokemom_image/attackimage.png',
                      ),
                    ),

                  // AROW EN BATALLA

                  if (currentLocation == 'attackoption')
                    Container(
                      alignment: Alignment(
                        attacamapX,
                        attacamapY,
                      ),
                      child: Arow(
                        location: currentLocation,
                        arowSpriteCount: arowSpriteCount,
                        direction: arowDirection,
                      ),
                    ),

                  // =================================================
                  // MENSAJE DE VICTORIA DE PIKACHU
                  // =================================================

                  if (currentLocation == 'attackoption' && pikachuWins)
                    Container(
                      alignment: Alignment.center,
                      child: Image.asset(
                        'lib/pokemom_image/battlefinishedscreen.png',
                        width: 275,
                        height: 275,
                      ),
                    ),

                  // FIN DE BATALLA SI PIKACHU PIERDE

                  if (currentLocation == 'attackoption' && showImageF)
                    Container(
                      alignment: const Alignment(0, 0),
                      child: Image.asset(
                        'lib/pokemom_image/battlefinishedscreen.png',
                        width: 275,
                        height: 275,
                      ),
                    ),
                ],
              ),
            ),
          ),

          // ======================================================
          // CONTROLES GAMEBOY
          // ======================================================

          Expanded(
            child: Container(
              color: Colors.grey[800],
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Text(
                          'G A M E B O Y',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          '❤️',
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 20,
                          ),
                        ),
                        Text(
                          'F L U T T E R',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // CRUCETA

                        Row(
                          children: [
                            Column(
                              children: [
                                Container(
                                  height: 50,
                                  width: 50,
                                ),
                                MyButton(
                                  text: ' ◁ ',
                                  function: () {},
                                  onPressed: () => startMoving(moveLeft),
                                  onReleased: stopMoving,
                                ),
                                Container(
                                  height: 50,
                                  width: 50,
                                ),
                              ],
                            ),
                            Column(
                              children: [
                                MyButton(
                                  text: ' △ ',
                                  function: () {},
                                  onPressed: () => startMoving(moveUp),
                                  onReleased: stopMoving,
                                ),
                                Container(
                                  height: 50,
                                  width: 50,
                                ),
                                MyButton(
                                  text: ' ▽ ',
                                  function: () {},
                                  onPressed: () => startMoving(moveDown),
                                  onReleased: stopMoving,
                                ),
                              ],
                            ),
                            Column(
                              children: [
                                Container(
                                  height: 50,
                                  width: 50,
                                ),
                                MyButton(
                                  text: ' ▷ ',
                                  function: () {},
                                  onPressed: () => startMoving(moveRight),
                                  onReleased: stopMoving,
                                ),
                                Container(
                                  height: 50,
                                  width: 50,
                                ),
                              ],
                            ),
                          ],
                        ),

                        // BOTONES A Y B

                        Row(
                          children: [
                            Column(
                              children: [
                                Container(
                                  height: 50,
                                  width: 50,
                                ),
                                MyButton(
                                  text: 'B',
                                  function: pressedB,
                                ),
                              ],
                            ),
                            Column(
                              children: [
                                MyButton(
                                  text: 'A',
                                  function: pressedA,
                                ),
                                Container(
                                  height: 50,
                                  width: 50,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Text(
                      'C R E A T E D B Y K O K O',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// BARRA DE VIDA CON IMÁGENES PNG
// ================================================================

class ImageHealthBar extends StatelessWidget {
  final double hp;
  final String colorBar;
  final double width;
  final double height;

  const ImageHealthBar({
    super.key,
    required this.hp,
    required this.colorBar,
    this.width = 110,
    this.height = 10,
  });

  @override
  Widget build(BuildContext context) {
    final double health = hp.clamp(0.0, 1.0).toDouble();

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          // FONDO: VIDA PERDIDA

          Image.asset(
            'lib/pokemom_image/blackbar.png',
            width: width,
            height: height,
            fit: BoxFit.fill,
          ),

          // VIDA RESTANTE

          if (health > 0)
            Positioned(
              left: 0,
              top: 0,
              child: ClipRect(
                child: Align(
                  alignment: Alignment.centerLeft,
                  widthFactor: health,
                  child: Image.asset(
                    colorBar,
                    width: width,
                    height: height,
                    fit: BoxFit.fill,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
