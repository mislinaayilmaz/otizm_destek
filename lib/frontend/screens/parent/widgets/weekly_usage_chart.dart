import 'package:flutter/material.dart';

import 'package:otizm_destek/backend/logic/report_summary.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/utils/time_format.dart';

/// Son 7 günün günlük kullanımı: tek seri, tek renk çubuk grafik.
///
/// Çubuklar en fazla 24 px kalın, tabanı düz ve üstü 4 px yuvarlak; ızgara
/// tek bir silik tavan çizgisi. Değer yalnızca seçili gün için yazılır
/// (varsayılan bugün); çubuğa dokununca o günün değeri görünür.
class WeeklyUsageChart extends StatefulWidget {
  const WeeklyUsageChart({super.key, required this.daily});

  final List<DailyUsage> daily;

  @override
  State<WeeklyUsageChart> createState() => _WeeklyUsageChartState();
}

class _WeeklyUsageChartState extends State<WeeklyUsageChart> {
  static const _plotHeight = 140.0;
  static const _barWidth = 24.0;

  late int _selected = widget.daily.length - 1;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final minutes = [for (final d in widget.daily) d.time.inMinutes];
    final maxMinutes = minutes.fold(0, (a, b) => a > b ? a : b);
    // Tavan: en büyük değerin üstünde yuvarlak bir sayı (en az 10 dk).
    final ceiling = maxMinutes <= 10 ? 10 : ((maxMinutes + 9) ~/ 10) * 10;
    final selected = widget.daily[_selected];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${_dayName(selected.day)} · ${context.strings.duration(selected.time)}',
          style: text.titleMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: _plotHeight + 28,
          child: Stack(
            children: [
              // Tavan çizgisi ve değeri (silik).
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: Row(
                  children: [
                    Expanded(
                      child: Container(height: 1, color: AppColors.border),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      context.strings.minutesShort(ceiling),
                      style: text.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: _plotHeight,
                child: Container(height: 1, color: AppColors.border),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < widget.daily.length; i++)
                    Expanded(child: _bar(i, minutes[i], ceiling)),
                  // Tavan değerinin yazısına yer kalsın.
                  const SizedBox(width: 40),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bar(int index, int value, int ceiling) {
    final day = widget.daily[index];
    final isSelected = index == _selected;
    final height = value == 0
        ? 0.0
        : (value / ceiling * _plotHeight).clamp(4.0, _plotHeight);

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${_dayName(day.day)}: ${context.strings.duration(day.time)}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _selected = index),
        child: Column(
          children: [
            // Çubuk alanı sabit: taban her zaman taban çizgisinin üstünde,
            // gün yazısı da kalan yerde (yazı büyüse bile taşmaz).
            SizedBox(
              height: _plotHeight,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: _barWidth,
                  height: height,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.primary.withValues(alpha: 0.35),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              context.strings.weekdayNames.split(' ')[day.day.weekday - 1],
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _dayName(DateTime day) {
    final label = context.strings.day(day);
    return label == context.strings.today || label == context.strings.yesterday
        ? label
        : '${context.strings.weekdayNames.split(' ')[day.weekday - 1]}, $label';
  }
}
