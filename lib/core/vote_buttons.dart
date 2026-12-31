import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/providers.dart';
import 'date_utils.dart';
import 'haptic_service.dart';
import 'theme.dart';

class VoteButtons extends ConsumerWidget {
  const VoteButtons({
    super.key,
    required this.habitId,
    required this.status, // status of the shown day: 1, -1 or 0
    required this.percent,
    this.day, // yyyy-MM-dd, defaults to today
  });
  final int habitId;
  final int status;
  final int percent;
  final String? day;

  // 48px tap area, 32px visible box
  Widget _box(
      IconData icon, bool active, Color activeColor, VoidCallback onTap) {
    // Black or white icon, whichever is readable on the button color
    final fg = !active
        ? Colors.white
        : (ThemeData.estimateBrightnessForColor(activeColor) ==
                Brightness.light
            ? Colors.black
            : Colors.white);

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () {
        HapticService.tap();
        onTap();
      },
      child: SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: active ? activeColor : AppColors.background,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, size: 18, color: fg),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.read(dbProvider);
    final target = day ?? dayKey(DateTime.now());
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _box(Icons.arrow_downward, status == -1, const Color(0xFF8B2E3C),
            () => db.setStatus(habitId, target, -1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text('$percent%'),
        ),
        _box(Icons.arrow_upward, status == 1, AppColors.accent,
            () => db.setStatus(habitId, target, 1)),
      ],
    );
  }
}