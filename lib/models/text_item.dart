import 'package:flutter/material.dart';
import 'dart:collection';
import 'dart:math';

class TextItem {
  final String id;
  final String text;
  final double left;
  final double top;
  final TextStyle style;

  TextItem({
    required this.id,
    required this.text,
    required this.left,
    required this.top,
    required this.style,
  });

  TextItem copyWith({
    String? id,
    String? text,
    double? left,
    double? top,
    TextStyle? style,
  }) {
    return TextItem(
      id: id ?? this.id,
      text: text ?? this.text,
      left: left ?? this.left,
      top: top ?? this.top,
      style: style ?? this.style,
    );
  }
}

class CanvasModel extends ChangeNotifier {
  List<TextItem> items = [];
  String? selectedId;

  double fontSize = 16;
  bool isBold = false;
  bool isItalic = false;
  bool isUnderline = false;
  String currentFont = 'Roboto';
  List<String> availableFonts = ['Roboto', 'Montserrat', 'Lobster', 'TNR'];

  final List<List<TextItem>> _undoStack = [];
  final List<List<TextItem>> _redoStack = [];

  CanvasModel() {
    items.add(
      TextItem(
        id: 'default',
        text: 'Saurabh',
        left: 110,
        top: 180,
        style: const TextStyle(
          fontSize: 16,
          color: Colors.black,
        ),
      ),
    );
  }

  UnmodifiableListView<TextItem> get allItems => UnmodifiableListView(items);

  void addText(String text) {
    _saveState();
    final newItem = TextItem(
      id: UniqueKey().toString(),
      text: text,
      left: Random().nextDouble() * 120 + 80,
      top: Random().nextDouble() * 120 + 80,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
        fontStyle: isItalic ? FontStyle.italic : FontStyle.normal,
        decoration:
            isUnderline ? TextDecoration.underline : TextDecoration.none,
        fontFamily: currentFont,
        color: Colors.black,
      ),
    );
    items.add(newItem);
    selectedId = newItem.id;
    notifyListeners();
  }

  void select(String id) {
    selectedId = id;
    notifyListeners();
  }

  void deselect() {
    selectedId = null;
    notifyListeners();
  }

  void moveWithinBounds(
    String id,
    double dx,
    double dy,
    double maxWidth,
    double maxHeight,
  ) {
    final index = items.indexWhere((e) => e.id == id);
    if (index == -1) return;

    final item = items[index];
    double newLeft = (item.left + dx).clamp(0, maxWidth - 80);
    double newTop = (item.top + dy).clamp(0, maxHeight - 30);

    items[index] = item.copyWith(left: newLeft, top: newTop);
    notifyListeners();
  }

  void increaseFont() {
    if (selectedId == null) return;
    _saveState();
    fontSize += 2;
    _updateSelectedStyle();
  }

  void decreaseFont() {
    if (selectedId == null) return;
    _saveState();
    fontSize = (fontSize - 2).clamp(8, 100);
    _updateSelectedStyle();
  }

  void toggleBold() {
    if (selectedId == null) return;
    _saveState();
    isBold = !isBold;
    _updateSelectedStyle();
  }

  void toggleItalic() {
    if (selectedId == null) return;
    _saveState();
    isItalic = !isItalic;
    _updateSelectedStyle();
  }

  void toggleUnderline() {
    if (selectedId == null) return;
    _saveState();
    isUnderline = !isUnderline;
    _updateSelectedStyle();
  }

  void changeFont(String font) {
    if (selectedId == null) return;
    _saveState();
    currentFont = font;
    _updateSelectedStyle();
  }

  void _saveState() {
    _undoStack.add(List.from(items));
    _redoStack.clear();
  }

  void undo() {
    if (_undoStack.isEmpty) return;
    _redoStack.add(List.from(items));
    items = _undoStack.removeLast();
    notifyListeners();
  }

  void redo() {
    if (_redoStack.isEmpty) return;
    _undoStack.add(List.from(items));
    items = _redoStack.removeLast();
    notifyListeners();
  }

  void _updateSelectedStyle() {
    if (selectedId == null) return;

    final index = items.indexWhere((e) => e.id == selectedId);
    if (index == -1) return;

    final oldItem = items[index];
    items[index] = oldItem.copyWith(
      style: oldItem.style.copyWith(
        fontSize: fontSize,
        fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
        fontStyle: isItalic ? FontStyle.italic : FontStyle.normal,
        decoration:
            isUnderline ? TextDecoration.underline : TextDecoration.none,
        fontFamily: currentFont,
      ),
    );
    notifyListeners();
  }
}
