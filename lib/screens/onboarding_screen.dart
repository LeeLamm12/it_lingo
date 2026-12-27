import 'package:material_ui/material_ui.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chọn chuyên ngành')),
      body: const Center(
        child: Text('Màn hình chọn chuyên ngành (chưa triển khai)'),
      ),
    );
  }
}
