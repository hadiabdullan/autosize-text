import 'package:auto_size_text_next/auto_size_text_next.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const AutoSizeTextExampleApp());
}

/// Example application demonstrating all features of `autosize_text`.
class AutoSizeTextExampleApp extends StatelessWidget {
  /// Creates an [AutoSizeTextExampleApp].
  const AutoSizeTextExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'autosize_text Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const DemoHomePage(),
    );
  }
}

/// Main demo page with interactive controls for width and [TextScaler].
class DemoHomePage extends StatefulWidget {
  /// Creates a [DemoHomePage].
  const DemoHomePage({super.key});

  @override
  State<DemoHomePage> createState() => _DemoHomePageState();
}

class _DemoHomePageState extends State<DemoHomePage> {
  double _boxWidth = 260;
  double _textScale = 1.0;
  final AutoSizeGroup _buttonGroup = AutoSizeGroup();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('autosize_text Demo')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          _Section(
            title: '1. Basic single line with width slider',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Slider(
                  value: _boxWidth,
                  min: 80,
                  max: 360,
                  label: _boxWidth.round().toString(),
                  onChanged: (double value) {
                    setState(() => _boxWidth = value);
                  },
                ),
                Container(
                  width: _boxWidth,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.indigo),
                  ),
                  child: const AutoSizeText(
                    'This single line resizes smoothly as width changes.',
                    style: TextStyle(fontSize: 28),
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ),
          const _Section(
            title: '2. maxLines: 2 with a long paragraph',
            child: SizedBox(
              width: 260,
              child: AutoSizeText(
                'A longer paragraph that needs to fit cleanly within at most '
                'two lines without overflowing the available horizontal space.',
                style: TextStyle(fontSize: 24),
                maxLines: 2,
              ),
            ),
          ),
          const _Section(
            title: '3. presetFontSizes: [40, 20, 14]',
            child: SizedBox(
              width: 220,
              child: AutoSizeText(
                'Snaps to preset sizes only',
                style: TextStyle(fontSize: 40),
                presetFontSizes: <double>[40, 20, 14],
                maxLines: 1,
              ),
            ),
          ),
          _Section(
            title: '4. AutoSizeGroup of 3 buttons',
            child: Row(
              children: <Widget>[
                Expanded(
                  child: FilledButton(
                    onPressed: () {},
                    child: AutoSizeText(
                      'OK',
                      group: _buttonGroup,
                      maxLines: 1,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: () {},
                    child: AutoSizeText(
                      'Continue',
                      group: _buttonGroup,
                      maxLines: 1,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: () {},
                    child: AutoSizeText(
                      'Confirm Order',
                      group: _buttonGroup,
                      maxLines: 1,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const _Section(
            title: '5. overflowReplacement ("Too long")',
            child: SizedBox(
              width: 120,
              height: 24,
              child: AutoSizeText(
                'This text cannot possibly fit at minFontSize 14 inside 120px.',
                style: TextStyle(fontSize: 20),
                minFontSize: 14,
                maxLines: 1,
                overflowReplacement: Text(
                  'Too long',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ),
          ),
          const _Section(
            title: '6. AutoSizeText.rich with mixed TextSpan sizes',
            child: SizedBox(
              width: 240,
              child: AutoSizeText.rich(
                TextSpan(
                  text: 'Sale: ',
                  children: <InlineSpan>[
                    TextSpan(
                      text: '50% OFF',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrange,
                      ),
                    ),
                    TextSpan(text: ' today only!'),
                  ],
                ),
                style: TextStyle(fontSize: 24),
                maxLines: 1,
              ),
            ),
          ),
          _Section(
            title: '7. TextScaler slider (1.0x to 3.0x)',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Slider(
                  value: _textScale,
                  min: 1.0,
                  max: 3.0,
                  divisions: 8,
                  label: '${_textScale.toStringAsFixed(2)}x',
                  onChanged: (double value) {
                    setState(() => _textScale = value);
                  },
                ),
                SizedBox(
                  width: 240,
                  child: AutoSizeText(
                    'Respects accessibility TextScaler',
                    style: const TextStyle(fontSize: 28),
                    textScaler: TextScaler.linear(_textScale),
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ),
          const _Section(
            title: '8. wrapWords: false with a long single word',
            child: SizedBox(
              width: 180,
              child: AutoSizeText(
                'Supercalifragilisticexpialidocious',
                style: TextStyle(fontSize: 24),
                minFontSize: 6,
                wrapWords: false,
                maxLines: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
