import 'package:flutter_test/flutter_test.dart';
import 'package:mood_muse_app/main.dart';

void main() {
  testWidgets('Mood Muse opens the home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MoodMusicApp());
    expect(find.text('Mood Muse'), findsOneWidget);
    expect(find.text('Happy playlist'), findsOneWidget);
  });
}
