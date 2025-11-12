import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class NominasScreen extends StatefulWidget {
  const NominasScreen({super.key});

  @override
  State<NominasScreen> createState() => _NominasScreenState();
}

class _NominasScreenState extends State<NominasScreen> {
  final List<Map<String, String>> empleados = [
    {"nombre": "ALAN", "imagen": "assets/images/players/ALAN.jpeg"},
    {"nombre": "BRIAN", "imagen": "assets/images/players/BRIAN.jpeg"},
    {"nombre": "CRISTOPHER", "imagen": "assets/images/players/CRISTOPHER.jpeg"},
    {"nombre": "IVAN", "imagen": "assets/images/players/IVAN.jpeg"},
    {"nombre": "KEVIN", "imagen": "assets/images/players/KEVIN.jpeg"},
    {"nombre": "ROHAN", "imagen": "assets/images/players/ROHAN.jpeg"},
  ];

  int focusedIndex = 0;
  bool zoomed = false;
  bool focusOnBack = false;

  final int columns = 3;
  final double cardWidth = 260;
  final double cardHeight = 160;
  final double spacing = 50;

  void _onEmpleadoActivate(int index) {
    setState(() {
      focusedIndex = index;
      zoomed = true;
    });
  }

  void _closeZoom() => setState(() => zoomed = false);

  void _handleKey(RawKeyEvent event) {
    if (event is! RawKeyDownEvent) return;
    final key = event.logicalKey;

    if (zoomed) {
      if (key == LogicalKeyboardKey.escape ||
          key == LogicalKeyboardKey.goBack ||
          key == LogicalKeyboardKey.arrowLeft) {
        _closeZoom();
      }
      return;
    }

    if (!focusOnBack) {
      if (key == LogicalKeyboardKey.arrowRight &&
          (focusedIndex + 1) < empleados.length) {
        setState(() => focusedIndex++);
      } else if (key == LogicalKeyboardKey.arrowLeft &&
          (focusedIndex - 1) >= 0) {
        setState(() => focusedIndex--);
      } else if (key == LogicalKeyboardKey.arrowDown &&
          (focusedIndex + columns) < empleados.length) {
        setState(() => focusedIndex += columns);
      } else if (key == LogicalKeyboardKey.arrowUp) {
        if ((focusedIndex - columns) >= 0) {
          setState(() => focusedIndex -= columns);
        } else {
          setState(() => focusOnBack = true);
        }
      } else if (key == LogicalKeyboardKey.enter ||
          key == LogicalKeyboardKey.select ||
          key == LogicalKeyboardKey.space) {
        _onEmpleadoActivate(focusedIndex);
      } else if (key == LogicalKeyboardKey.escape) {
        Navigator.pop(context);
      }
    } else {
      if (key == LogicalKeyboardKey.arrowDown) {
        setState(() => focusOnBack = false);
      } else if (key == LogicalKeyboardKey.enter ||
          key == LogicalKeyboardKey.select ||
          key == LogicalKeyboardKey.space) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return RawKeyboardListener(
      autofocus: true,
      focusNode: FocusNode(),
      onKey: _handleKey,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset('assets/images/fondo.jpeg', fit: BoxFit.cover),
            ),
            Container(color: Colors.black.withOpacity(0.5)),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 24, left: 16, right: 16),
                  child: Row(
                    children: [
                      _FocusableBackButton(
                        isFocused: focusOnBack,
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 16),
                      const Text(
                        'NÓMINAS - EMPLEADOS',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                // 🔹 Grid fijo centrado (3x2)
                Expanded(
                  child: Center(
                    child: SizedBox(
                      width: (cardWidth * columns) + (spacing * (columns - 1)),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildRow(0),
                          const SizedBox(height: 60),
                          _buildRow(1),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // 🔹 Zoom al seleccionar nómina
            if (zoomed)
              AnimatedOpacity(
                opacity: zoomed ? 1 : 0,
                duration: const Duration(milliseconds: 300),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(color: Colors.black.withOpacity(0.9)),
                      ),
                    ),
                    Center(
                      child: AnimatedScale(
                        scale: zoomed ? 1 : 0.8,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              empleados[focusedIndex]["imagen"]!,
                              fit: BoxFit.contain,
                              width: MediaQuery.of(context).size.width * 0.7,
                              height: MediaQuery.of(context).size.height * 0.7,
                            ),
                            const SizedBox(height: 20),
                            Text(
                              empleados[focusedIndex]["nombre"]!,
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 🔸 Crea filas del grid
  Widget _buildRow(int rowIndex) {
    int start = rowIndex * columns;
    int end = (start + columns).clamp(0, empleados.length);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = start; i < end; i++) ...[
          _EmpleadoCard(
            nombre: empleados[i]["nombre"]!,
            isFocused: !focusOnBack && i == focusedIndex,
            width: cardWidth,
            height: cardHeight,
          ),
          if (i < end - 1) SizedBox(width: spacing),
        ],
      ],
    );
  }
}

/// 🔸 Tarjeta de empleado redondeada (fija, sin cambio de layout)
class _EmpleadoCard extends StatelessWidget {
  final String nombre;
  final bool isFocused;
  final double width;
  final double height;

  const _EmpleadoCard({
    required this.nombre,
    required this.isFocused,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isFocused
              ? Colors.yellowAccent.withOpacity(0.9)
              : Colors.transparent,
          width: 3,
        ),
        boxShadow: [
          if (isFocused)
            BoxShadow(
              color: Colors.yellowAccent.withOpacity(0.6),
              blurRadius: 25,
              spreadRadius: 3,
            ),
        ],
      ),
      child: Center(
        child: Text(
          nombre,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: isFocused ? Colors.black : Colors.grey[900],
          ),
        ),
      ),
    );
  }
}

/// 🔸 Botón volver con foco y feedback
class _FocusableBackButton extends StatelessWidget {
  final bool isFocused;
  final VoidCallback onPressed;
  const _FocusableBackButton({
    required this.isFocused,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isFocused ? Colors.yellowAccent.withOpacity(0.2) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isFocused ? Colors.yellowAccent : Colors.transparent,
          width: 2,
        ),
      ),
      child: IconButton(
        mouseCursor: SystemMouseCursors.none,
        icon: const Icon(Icons.arrow_back, color: Colors.white, size: 36),
        onPressed: onPressed,
      ),
    );
  }
}
