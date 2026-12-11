import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Container(
                width: 132,
                height: 132,
                decoration: const BoxDecoration(
                  color: Color(0xFFE9EFE8),
                  shape: BoxShape.circle,
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  'assets/images/11501090-8be4-4f7f-880b-7fff3c2d3e00.jpeg',
                  fit: BoxFit.cover,
                  semanticLabel: 'Naresh Barsaula',
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'Saffron Table',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: inkGreen,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              const Text(
                'A simple recipe explorer made with Flutter.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 26),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _StudentInfo(
                        label: 'Student name',
                        value: 'Naresh Barsaula',
                      ),
                      Divider(height: 24),
                      _StudentInfo(
                        label: 'Student ID',
                        value: '2024991189',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Recipe explorer made with Flutter.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54, height: 1.45),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StudentInfo extends StatelessWidget {
  const _StudentInfo({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: Colors.black54)),
        ),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
