import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/term_provider.dart';
import '../screens/main_screen.dart';

/// Nạp dữ liệu thuật ngữ lần đầu trước khi hiển thị [MainScreen].
/// Trạng thái rỗng sẽ do HomeScreen xử lý để vẫn giữ được nút thêm thuật ngữ.
class TermLoader extends StatefulWidget {
  const TermLoader({super.key});

  @override
  State<TermLoader> createState() => _TermLoaderState();
}

class _TermLoaderState extends State<TermLoader> {
  late Future<void> _init;

  @override
  void initState() {
    super.initState();
    _init = context.read<TermProvider>().init();
  }

  void _retry() {
    setState(() {
      _init = context.read<TermProvider>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _init,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      'Không tải được dữ liệu: ${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _retry,
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return const MainScreen();
      },
    );
  }
}
