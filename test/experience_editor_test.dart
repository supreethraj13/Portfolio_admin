import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_admin/experience_editor.dart';

void main() {
  test('existing experiences retain their stored representation', () {
    const stored = {
      'companyName': 'WhiterApps',
      'role': 'Mobile App Developer Intern',
      'time': 'Jan 2026 - Jul 2026',
      'mode': 'Remote',
      'about': '1> **Flutter** and Firebase.2> Built UI | release tooling.',
    };

    expect(ExperienceDraft.fromMap(stored).toMap(), stored);
  });

  testWidgets('add, validate, edit, and remove independent experience cards', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final saved = ExperienceDraft(
      companyName: 'Existing company',
      role: 'Intern',
      about: 'Existing description',
    );
    final drafts = [saved];
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: StatefulBuilder(
                builder: (context, setState) => ExperienceEditor(
                  experiences: drafts,
                  onAdd: () => setState(() => drafts.add(ExperienceDraft())),
                  onRemove: (draft) => setState(() => drafts.remove(draft)),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Add experience'));
    await tester.pump();
    expect(drafts, hasLength(2));
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Required'), findsNWidgets(3));

    final card = find.byKey(ObjectKey(drafts.last));
    final fields = find.descendant(
      of: card,
      matching: find.byType(TextFormField),
    );
    await tester.enterText(fields.at(0), 'Dotsin');
    await tester.enterText(fields.at(1), 'Flutter Developer Intern');
    await tester.enterText(fields.at(2), 'Nov 2026 - Present');
    await tester.enterText(
      fields.at(4),
      'Developing mobile features.\nWorking with Flutter | Dart.',
    );
    await tester.pump();
    expect(formKey.currentState!.validate(), isTrue);

    final remove = find.descendant(
      of: find.byKey(ObjectKey(saved)),
      matching: find.text('Remove experience'),
    );
    await tester.ensureVisible(remove);
    await tester.tap(remove);
    await tester.pump();

    expect(find.text('Existing company'), findsNothing);
    expect(find.text('Dotsin'), findsOneWidget);
    expect(drafts.single.toMap(), {
      'companyName': 'Dotsin',
      'role': 'Flutter Developer Intern',
      'time': 'Nov 2026 - Present',
      'mode': '',
      'about': 'Developing mobile features.\nWorking with Flutter | Dart.',
    });
    expect(tester.takeException(), isNull);
  });
}
