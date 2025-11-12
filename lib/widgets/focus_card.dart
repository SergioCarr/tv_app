import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class FocusCard extends StatefulWidget {
  final String title;
  final VoidCallback onPressed;

  const FocusCard({
    super.key,
    required this.title,
    required this.onPressed,
  });

  @override
  State<FocusCard> createState() => _FocusCardState();
}

class _FocusCardState extends State<FocusCard> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;
  bool _isPressed = false;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FocusableActionDetector(
      focusNode: _focusNode,
      mouseCursor: SystemMouseCursors.none,
      autofocus: false,
      onShowFocusHighlight: (focused) => setState(() => _isFocused = focused),
      onFocusChange: (focused) => setState(() => _isFocused = focused),
      shortcuts: {
        LogicalKeySet(LogicalKeyboardKey.enter): ActivateIntent(),
        LogicalKeySet(LogicalKeyboardKey.select): ActivateIntent(),
        LogicalKeySet(LogicalKeyboardKey.space): ActivateIntent(),
      },
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (intent) {
            setState(() => _isPressed = true);
            Future.delayed(const Duration(milliseconds: 100), () {
              if (mounted) {
                setState(() => _isPressed = false);
                widget.onPressed();
              }
            });
            return null;
          },
        ),
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        margin: const EdgeInsets.all(16),
        width: 280,
        height: 160,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _isPressed
              ? Colors.yellowAccent.withOpacity(0.9)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            if (_isFocused)
              BoxShadow(
                color: Colors.yellowAccent.withOpacity(0.9),
                blurRadius: 24,
                spreadRadius: 4,
              ),
          ],
        ),
        child: Text(
          widget.title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _isPressed ? Colors.black : Colors.black87,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
