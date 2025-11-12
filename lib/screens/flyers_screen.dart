import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class FlyersScreen extends StatefulWidget {
  const FlyersScreen({super.key});

  @override
  State<FlyersScreen> createState() => _FlyersScreenState();
}

class _FlyersScreenState extends State<FlyersScreen> {
  final List<String> flyers =
      List.generate(12, (i) => 'assets/images/flyers/flyer${i + 1}.jpeg');

  int focusedIndex = 0;
  bool zoomed = false;
  bool focusOnBack = false;
  late final ScrollController _scrollController;

  final double flyerWidth = 260;
  final double flyerHeight = 100; // 🔹 más bajo que antes
  final double flyerSpacing = 24;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onFlyerActivate(int index) {
    setState(() {
      focusedIndex = index;
      zoomed = true;
    });
  }

  void _closeZoom() => setState(() => zoomed = false);

  void _scrollToIndex(int index) {
    final double offset = index * (flyerWidth + flyerSpacing) - 400;
    _scrollController.animateTo(
      offset.clamp(0, _scrollController.position.maxScrollExtent),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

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
      if (key == LogicalKeyboardKey.arrowRight) {
        if (focusedIndex < flyers.length - 1) {
          setState(() => focusedIndex++);
          _scrollToIndex(focusedIndex);
        }
      } else if (key == LogicalKeyboardKey.arrowLeft) {
        if (focusedIndex > 0) {
          setState(() => focusedIndex--);
          _scrollToIndex(focusedIndex);
        }
      } else if (key == LogicalKeyboardKey.enter ||
          key == LogicalKeyboardKey.select ||
          key == LogicalKeyboardKey.space) {
        _onFlyerActivate(focusedIndex);
      } else if (key == LogicalKeyboardKey.arrowUp) {
        setState(() => focusOnBack = true);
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
                        'NORTEÑOS POKER - FLYERS',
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

                // 🔹 Centrado del carrusel
                Expanded(
                  child: Align(
                    alignment: Alignment.center,
                    child: ListView.builder(
                      controller: _scrollController,
                      scrollDirection: Axis.horizontal,
                      itemCount: flyers.length,
                      itemBuilder: (context, index) {
                        return _FlyerItem(
                          imagePath: flyers[index],
                          isFocused: !focusOnBack && index == focusedIndex,
                          onActivate: () => _onFlyerActivate(index),
                          width: flyerWidth,
                          height: flyerHeight,
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),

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
                        child: Image.asset(
                          flyers[focusedIndex],
                          fit: BoxFit.contain,
                          width: MediaQuery.of(context).size.width * 0.9,
                          height: MediaQuery.of(context).size.height * 0.9,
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
}

/// 🔸 Item individual con animación de foco y bordes rectos
class _FlyerItem extends StatelessWidget {
  final String imagePath;
  final bool isFocused;
  final VoidCallback onActivate;
  final double width;
  final double height;

  const _FlyerItem({
    required this.imagePath,
    required this.isFocused,
    required this.onActivate,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final double scale = isFocused ? 1.1 : 1.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      width: width * scale,
      height: height * scale,
      curve: Curves.easeOut,
      transformAlignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(
          color: isFocused
              ? Colors.yellowAccent.withOpacity(0.9)
              : Colors.transparent,
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: isFocused
                ? Colors.yellowAccent.withOpacity(0.6)
                : Colors.transparent,
            blurRadius: 25,
            spreadRadius: isFocused ? 3 : 0,
          ),
        ],
        image: DecorationImage(
          image: AssetImage(imagePath),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

/// 🔸 Botón de regresar con control de foco único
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
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isFocused ? Colors.yellowAccent : Colors.transparent,
          width: 2,
        ),
      ),
      child: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white, size: 36),
        onPressed: onPressed,
      ),
    );
  }
}
