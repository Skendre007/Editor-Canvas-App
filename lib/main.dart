import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/text_item.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CanvasModel(),
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: TextEditorUI(),
      ),
    );
  }
}

class TextEditorUI extends StatelessWidget {
  const TextEditorUI({super.key});

  @override
  Widget build(BuildContext context) {
    final model = Provider.of<CanvasModel>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Canvas Editor'),
        centerTitle: true,
        backgroundColor: Colors.green,
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Column(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.undo, color: Colors.black),
                        onPressed: model.undo,
                      ),
                      const Text("undo",
                          style: TextStyle(
                              color: Colors.black,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(width: 40),
                  Column(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.redo, color: Colors.black),
                        onPressed: model.redo,
                      ),
                      const Text("redo",
                          style: TextStyle(
                              color: Colors.black,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const double canvasWidth = 300;
                    const double canvasHeight = 400;

                    return GestureDetector(
                      onTap: model.deselect,
                      child: Container(
                        width: canvasWidth,
                        height: canvasHeight,
                        decoration: BoxDecoration(
                          color: Colors.white30,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.shade300,
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: model.items.map((item) {
                            final isSelected = item.id == model.selectedId;
                            return Positioned(
                              left: item.left,
                              top: item.top,
                              child: GestureDetector(
                                behavior: HitTestBehavior.translucent,
                                onPanUpdate: (details) {
                                  model.moveWithinBounds(
                                    item.id,
                                    details.delta.dx,
                                    details.delta.dy,
                                    canvasWidth,
                                    canvasHeight,
                                  );
                                },
                                onTap: () => model.select(item.id),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 4, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? Colors.lightBlue.withOpacity(0.2)
                                        : Colors.transparent,
                                    border: isSelected
                                        ? Border.all(
                                            color: Colors.blueAccent,
                                            width: 1.5)
                                        : null,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(item.text, style: item.style),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Colors.grey.shade300)),
              ),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
              child: Column(
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        DropdownButton<String>(
                          value: model.currentFont,
                          items: model.availableFonts
                              .map(
                                (font) => DropdownMenuItem(
                                  value: font,
                                  child: Text(font,
                                      style: TextStyle(fontFamily: font)),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) model.changeFont(value);
                          },
                        ),
                        const SizedBox(width: 10),
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: model.decreaseFont,
                        ),
                        Text(model.fontSize.round().toString()),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: model.increaseFont,
                        ),
                        const SizedBox(width: 10),
                        IconButton(
                          icon: Icon(Icons.format_bold,
                              color: model.isBold ? Colors.blue : Colors.black),
                          onPressed: model.toggleBold,
                        ),
                        IconButton(
                          icon: Icon(Icons.format_italic,
                              color:
                                  model.isItalic ? Colors.blue : Colors.black),
                          onPressed: model.toggleItalic,
                        ),
                        IconButton(
                          icon: Icon(Icons.format_underline,
                              color: model.isUnderline
                                  ? Colors.blue
                                  : Colors.black),
                          onPressed: model.toggleUnderline,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: () async {
                      String? newText = await _showAddTextDialog(context);
                      if (newText != null && newText.trim().isNotEmpty) {
                        model.addText(newText.trim());
                      }
                    },
                    icon: const Icon(Icons.text_fields),
                    label: const Text("Add text"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF5F5F5),
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 10),
                      elevation: 0,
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

  Future<String?> _showAddTextDialog(BuildContext context) async {
    final controller = TextEditingController();

    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Enter your text"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Type something..."),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }
}
