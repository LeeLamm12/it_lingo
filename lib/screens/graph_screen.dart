import 'package:material_ui/material_ui.dart';

class GraphScreen extends StatelessWidget {
  const GraphScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bản đồ thuật ngữ')),
      body: const Center(
        child: Text('Bản đồ thuật ngữ liên quan (chưa triển khai)'),
      ),
    );
  }
}
