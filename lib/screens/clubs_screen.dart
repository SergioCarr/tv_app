import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ClubsScreen extends StatefulWidget {
  const ClubsScreen({super.key});

  @override
  State<ClubsScreen> createState() => _ClubsScreenState();
}

class _ClubsScreenState extends State<ClubsScreen> {
  final List<Map<String, String>> clubs = [
    {"nombre": "BROS", "imagen": "assets/images/clubs/BROS.jpeg"},
    {"nombre": "MX", "imagen": "assets/images/clubs/MX.jpeg"},
    {"nombre": "SUPREMA", "imagen": "assets/images/clubs/SUPREMA.jpeg"},
    {"nombre": "WORLD", "imagen": "assets/images/clubs/WORLD.jpeg"},
  ];

  int focusedIndex = 0;
  bool zoomed = false;
  bool focusOnBack = false;

  final int columns = 2;
  final double cardWidth = 300;
  final double cardHeight = 180;
  final double spacing = 60;

  void _onClubActivate(int index) {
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
          (focusedIndex + 1) < clubs.length) {
        setState(() => focusedIndex++);
      } else if (key == LogicalKeyboardKey.arrowLeft &&
          (focusedIndex - 1) >= 0) {
        setState(() => focusedIndex--);
      } else if (key == LogicalKeyboardKey.arrowDown &&
          (focusedIndex + columns) < clubs.length) {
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
        _onClubActivate(focusedIndex);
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
                        'CLUBS - NORTEÑOS POKER',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 50),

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

            // 🔹 Zoom del club seleccionado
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
                              clubs[focusedIndex]["imagen"]!,
                              fit: BoxFit.contain,
                              width: MediaQuery.of(context).size.width * 0.8,
                              height: MediaQuery.of(context).size.height * 0.8,
                            ),
                            const SizedBox(height: 20),
                            Text(
                              clubs[focusedIndex]["nombre"]!,
                              style: const TextStyle(
                                fontSize: 34,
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

  /// 🔸 Construye una fila de tarjetas
  Widget _buildRow(int rowIndex) {
    int start = rowIndex * columns;
    int end = (start + columns).clamp(0, clubs.length);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = start; i < end; i++) ...[
          _ClubCard(
            nombre: clubs[i]["nombre"]!,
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

/// 🔸 Tarjeta de club
class _ClubCard extends StatelessWidget {
  final String nombre;
  final bool isFocused;
  final double width;
  final double height;

  const _ClubCard({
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
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: isFocused ? Colors.black : Colors.grey[900],
          ),
        ),
      ),
    );
  }
}

/// 🔸 Botón de volver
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
