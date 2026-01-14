import 'package:flutter/material.dart';

class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool expands;

  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.expands = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: expands ? null : 1,
      expands: expands,
      textAlignVertical: expands ? TextAlignVertical.top : TextAlignVertical.center,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}