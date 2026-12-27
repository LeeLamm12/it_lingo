import 'package:material_ui/material_ui.dart';

class QrScanScreen extends StatelessWidget {
  const QrScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quét mã QR')),
      body: const Center(
        child: Text('Quét mã QR nhận thuật ngữ (chưa triển khai)'),
      ),
    );
  }
}
