import 'package:material_ui/material_ui.dart';

class PasteScreen extends StatelessWidget {
  const PasteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dán log / OCR')),
      body: const Center(
        child: Text('Dán log và nhận chữ OCR (chưa triển khai)'),
      ),
    );
  }
}
