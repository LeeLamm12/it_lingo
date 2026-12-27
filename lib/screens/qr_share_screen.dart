import 'package:material_ui/material_ui.dart';

class QrShareScreen extends StatelessWidget {
  const QrShareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tạo mã QR')),
      body: const Center(
        child: Text('Chia sẻ thuật ngữ bằng QR (chưa triển khai)'),
      ),
    );
  }
}
