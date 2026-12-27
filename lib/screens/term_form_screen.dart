import 'package:material_ui/material_ui.dart';

class TermFormScreen extends StatelessWidget {
  const TermFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thêm / Sửa thuật ngữ')),
      body: const Center(
        child: Text('Biểu mẫu thuật ngữ (chưa triển khai)'),
      ),
    );
  }
}
