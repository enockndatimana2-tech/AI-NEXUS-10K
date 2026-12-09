import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:ai_nexus_10k/main.dart';
import 'package:ai_nexus_10k/auth_page.dart';

void main() {
  testWidgets('sign-in screen shows email and password fields', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SignInPage(onSignedIn: _noop)));
    expect(find.text('AI NEXUS 10K'), findsOneWidget);
    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('main workspace exposes its navigation', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: NexusHome(email: 'test@example.com', onLogout: _noopSync),
    ));
    expect(find.text('AI NEXUS 10K'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Chat'), findsOneWidget);
    expect(find.text('Tools'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
  testWidgets('phone layout uses bottom navigation', (tester) async {
    tester.view.physicalSize = const Size(411, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(
      home: NexusHome(email: 'test@example.com', onLogout: _noopSync),
    ));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
  });

  testWidgets('wide layout uses navigation rail', (tester) async {
    tester.view.physicalSize = const Size(1100, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(
      home: NexusHome(email: 'test@example.com', onLogout: _noopSync),
    ));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('assistant Markdown renders formatting and tables', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: MarkdownBody(
          data: '**Business Communication**\n\n| Purpose | Channel |\n|---|---|\n| Internal | Email |',
          selectable: true,
        ),
      ),
    ));

    expect(find.byType(MarkdownBody), findsOneWidget);
    expect(find.byType(Table), findsOneWidget);
    expect(find.textContaining('**'), findsNothing);
  });

}

Future<void> _noop(String token, String email) async {}
void _noopSync() {}
