import 'dart:async';
import 'package:flutter/material.dart';

class DebouncedSearchField extends StatefulWidget {
  final String value;
  final String hintText;
  final Duration delay;
  final ValueChanged<String> onChanged;

  const DebouncedSearchField({
    super.key,
    required this.value,
    required this.onChanged,
    this.hintText = 'Поиск...',
    this.delay = const Duration(milliseconds: 350),
  });

  @override
  State<DebouncedSearchField> createState() => _DebouncedSearchFieldState();
}

class _DebouncedSearchFieldState extends State<DebouncedSearchField> {
  late final TextEditingController _controller;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant DebouncedSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Синхронизируем поле, если query изменился через URL или кнопку сброса
    if (widget.value != oldWidget.value && widget.value != _controller.text) {
      _debounce?.cancel();
      _controller.text = widget.value;
      _controller.selection = TextSelection.collapsed(
        offset: _controller.text.length,
      );
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged(String text) {
    setState(() {}); // Обновляем отображение кнопки очистки
    _debounce?.cancel();
    _debounce = Timer(widget.delay, () {
      if (mounted && text != widget.value) {
        widget.onChanged(text);
      }
    });
  }

  void _clear() {
    _debounce?.cancel();
    _controller.clear();
    setState(() {});
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: _onTextChanged,
      decoration: InputDecoration(
        hintText: widget.hintText,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _controller.text.isNotEmpty
            ? IconButton(
                tooltip: 'Очистить поиск',
                icon: const Icon(Icons.clear),
                onPressed: _clear,
              )
            : null,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
    );
  }
}