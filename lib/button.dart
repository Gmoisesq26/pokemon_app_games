import 'package:flutter/material.dart';

class MyButton extends StatelessWidget {
  final String text;
  final VoidCallback? function;
  final VoidCallback? onPressed;
  final VoidCallback? onReleased;

  const MyButton({
    super.key,
    required this.text,
    this.function,
    this.onPressed,
    this.onReleased,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: function,

      // Se ejecuta al comenzar a presionar.
      onTapDown: (_) {
        onPressed?.call();
      },

      // Se ejecuta al soltar el botón.
      onTapUp: (_) {
        onReleased?.call();
      },

      // Se ejecuta si se cancela el gesto.
      onTapCancel: () {
        onReleased?.call();
      },

      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              width: 2,
              color: Colors.white,
            ),
          ),
          height: 50,
          width: 50,
          child: Center(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
