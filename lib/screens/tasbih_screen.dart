import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../theme.dart';

class TasbihScreen extends StatelessWidget {
  const TasbihScreen({super.key, required this.state});

  final AppState state;

  Future<void> _confirmReset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تصفير العداد'),
        content: const Text('هل تريد إعادة عداد هذا الذكر إلى الصفر؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('تصفير'),
          ),
        ],
      ),
    );
    if (ok == true) state.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('السبحة الإلكترونية')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: state,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < AppState.adhkar.length; i++)
                    ChoiceChip(
                      label: Text(AppState.adhkar[i]),
                      selected: state.selectedDhikr == i,
                      onSelected: (_) => state.selectDhikr(i),
                    ),
                ],
              ),
              const SizedBox(height: 32),
              Center(
                child: Semantics(
                  button: true,
                  label: 'اضغط للتسبيح',
                  child: Material(
                    color: state.goldActive
                        ? const Color(0xFF8A6A0A)
                        : darkGreen,
                    shape: const CircleBorder(
                      side: BorderSide(color: gold, width: 6),
                    ),
                    child: InkWell(
                      key: const Key('tasbih_button'),
                      customBorder: const CircleBorder(),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        state.increment();
                      },
                      child: SizedBox.square(
                        dimension: 240,
                        child: Padding(
                          padding: const EdgeInsets.all(40),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${state.count}',
                              key: const Key('tasbih_count'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 72,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: OutlinedButton.icon(
                  onPressed:
                      state.count == 0 ? null : () => _confirmReset(context),
                  icon: const Icon(Icons.refresh),
                  label: const Text('إعادة التصفير'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
