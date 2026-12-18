import 'package:material_ui/material_ui.dart';
import 'package:slide_countdown/slide_countdown.dart';

class BasicExamplePage extends StatelessWidget {
  const BasicExamplePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Example')),
      body: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SlideCountdown(duration: Duration(days: 2)),
          SizedBox(height: 20),
          SlideCountdownSeparated(duration: Duration(days: 2)),
        ],
      ),
    );
  }
}
