import 'package:flutter/material.dart';

class WeatherSearchField extends StatelessWidget {
  const WeatherSearchField({
    required this.controller,
    required this.focusNode,
    required this.isLoading,
    required this.onChanged,
    required this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isLoading;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: 'Найти город',
        hintStyle: const TextStyle(color: Color(0xFF828DA4)),
        prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFFA8BDFF)),
        suffixIcon: IconButton(
          tooltip: 'Найти',
          onPressed: isLoading ? null : () => onSubmitted(controller.text),
          icon: const Icon(Icons.arrow_forward_rounded),
        ),
        filled: true,
        fillColor: const Color(0xFF1A2131),
        contentPadding: const EdgeInsets.symmetric(vertical: 17),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFF29334A)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFF829EFF)),
        ),
      ),
    );
  }
}
