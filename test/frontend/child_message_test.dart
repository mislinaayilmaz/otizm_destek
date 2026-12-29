import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';

void main() {
  testWidgets('dar alanda durum yazısı kaydırmadan sığar', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            height: 240,
            child: ChildMessage(emoji: '📻', title: 'Bekle', message: 'Az.'),
          ),
        ),
      ),
    );
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(scroll.position.maxScrollExtent, 0);
  });
}
