import 'package:cursimob/features/chat/presentation/chat_animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ChatWorkingGlow toggles active without crashing', (tester) async {
    var active = true;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              body: ChatWorkingGlow(
                active: active,
                borderColor: Colors.grey,
                glowColor: Colors.blue,
                child: const SizedBox(height: 48, width: 200),
              ),
            );
          },
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    active = false;
    await tester.pumpWidget(
      MaterialApp(
        home: ChatWorkingGlow(
          active: active,
          borderColor: Colors.grey,
          glowColor: Colors.blue,
          child: const SizedBox(height: 48, width: 200),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(tester.takeException(), isNull);
  });

  testWidgets('ChatPulseIcon toggles active without crashing', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ChatPulseIcon(
            icon: Icons.auto_awesome_outlined,
            color: Colors.blue,
            active: true,
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ChatPulseIcon(
            icon: Icons.auto_awesome_outlined,
            color: Colors.blue,
            active: false,
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(tester.takeException(), isNull);
  });
}
