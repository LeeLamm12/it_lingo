import 'package:material_ui/material_ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: const Center(
        child: Text('Cài đặt ngành, cỡ chữ, giao diện sáng/tối (chưa triển khai)'),
      ),
    );
  }
}
