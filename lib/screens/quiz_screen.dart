import 'package:material_ui/material_ui.dart';

class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Học')),
      body: const Center(
        child: Text('Luyện tập Quiz (chưa triển khai)'),
      ),
    );
  }
}
