import 'dart:math';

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
      backgroundColor: deepGreen,
      appBar: AppBar(
        backgroundColor: deepGreen,
        title: const Text('السبحة الإلكترونية'),
      ),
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
                  for (var i = 0; i < AppState.adhkar.length; i++) _chip(i),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                AppState.adhkar[state.selectedDhikr],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: lightGold,
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Semantics(
                  button: true,
                  label: 'اضغط للتسبيح',
                  child: GestureDetector(
                    key: const Key('tasbih_button'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      state.increment();
                    },
                    child: SizedBox.square(
                      dimension:
                          min(320, MediaQuery.sizeOf(context).width - 40),
                      child: CustomPaint(
                        painter: _BeadsPainter(state.count, state.goldActive),
                        child: Padding(
                          padding: const EdgeInsets.all(70),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${state.count}',
                              key: const Key('tasbih_count'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 88,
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
              const SizedBox(height: 12),
              const Text(
                'كل خرزة تسبيحة · 33 في الدورة',
                textAlign: TextAlign.center,
                style: TextStyle(color: mint),
              ),
              const SizedBox(height: 16),
              Center(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    disabledForegroundColor: Colors.white38,
                    side: const BorderSide(color: lightGold),
                    minimumSize: const Size(0, 48),
                  ),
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

  Widget _chip(int i) {
    final selected = state.selectedDhikr == i;
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: selected ? lightGold : Colors.transparent,
        foregroundColor: selected ? deepGreen : Colors.white,
        side: BorderSide(
            color: selected ? lightGold : const Color(0xFF4C7A6A)),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      onPressed: () => state.selectDhikr(i),
      child: Text(AppState.adhkar[i]),
    );
  }
}

/// حلقة من 33 خرزة تضيء مع العد.
class _BeadsPainter extends CustomPainter {
  const _BeadsPainter(this.count, this.golden);

  final int count;
  final bool golden;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    canvas.drawCircle(center, radius * 0.70,
        Paint()..color = golden ? const Color(0xFF8A6A0A) : darkGreen);
    final lit = count == 0 ? 0 : (count - 1) % 33 + 1;
    for (var i = 0; i < 33; i++) {
      final angle = i / 33 * 2 * pi - pi / 2;
      canvas.drawCircle(
        center + Offset(cos(angle), sin(angle)) * (radius * 0.89),
        radius * 0.056,
        Paint()..color = i < lit ? lightGold : const Color(0xFF1F5C4A),
      );
    }
  }

  @override
  bool shouldRepaint(_BeadsPainter old) =>
      old.count != count || old.golden != golden;
}
