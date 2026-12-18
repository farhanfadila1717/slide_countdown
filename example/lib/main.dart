import 'package:example/basic_example_page.dart';
import 'package:example/control_duration.dart';
import 'package:example/example_raw_slide_countdown.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const App());
}

enum PageDestination { basic, control, raw }

class App extends StatefulWidget {
  const new({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: Wrapper());
  }
}

class Wrapper extends StatefulWidget {
  const new({super.key});

  @override
  State<Wrapper> createState() => _WrapperState();
}

class _WrapperState extends State<Wrapper> {
  void goToPage(PageDestination desination) {
    late Route route;

    switch (desination) {
      case .basic:
        route = MaterialPageRoute(builder: (_) => BasicExamplePage());
      case .control:
        route = MaterialPageRoute(builder: (_) => ControlDurationExamplePage());
      case .raw:
        route = MaterialPageRoute(builder: (_) => ExampleRawSlideCountdown());
    }

    Navigator.of(context).push(route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox.expand(
        child: Column(
          mainAxisAlignment: .center,
          crossAxisAlignment: .center,
          children: [
            ElevatedButton(
              onPressed: () => goToPage(.basic),
              child: Text("Basic Example"),
            ),
            ElevatedButton(
              onPressed: () => goToPage(.raw),
              child: Text("Raw Slide Countdown Example"),
            ),
            ElevatedButton(
              onPressed: () => goToPage(.control),
              child: Text("Control Duration Example"),
            ),
          ],
        ),
      ),
    );
  }
}
