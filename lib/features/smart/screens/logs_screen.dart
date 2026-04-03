import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';

// ─── Mock data models ─────────────────────────────────────────────────────────

class _LogEntry {
  final String title;
  final String time;
  final bool succeeded;
  const _LogEntry(this.title, this.time, this.succeeded);
}

class _LogGroup {
  final int day;
  final String month;
  final String dayLabel; // e.g. "Today, Sunday"
  final List<_LogEntry> entries;
  const _LogGroup({
    required this.day,
    required this.month,
    required this.dayLabel,
    required this.entries,
  });
}

// ─── Logs Screen ──────────────────────────────────────────────────────────────

class LogsScreen extends StatelessWidget {
  const LogsScreen({super.key});

  static final _groups = [
    _LogGroup(
      day: 24,
      month: 'December, 2024',
      dayLabel: 'Today, Sunday',
      entries: [
        _LogEntry('Turn on the AC', '09:41', true),
        _LogEntry('Welcome Home Automation', '09:40', false),
        _LogEntry('Quick Lights ON', '09:39', true),
      ],
    ),
    _LogGroup(
      day: 23,
      month: 'December, 2024',
      dayLabel: 'Saturday',
      entries: [
        _LogEntry('Boost Productivity', '10:00', true),
        _LogEntry('Go to Office', '09:00', true),
        _LogEntry('Get Energized', '08:00', false),
      ],
    ),
    _LogGroup(
      day: 22,
      month: 'December, 2024',
      dayLabel: 'Friday',
      entries: [
        _LogEntry('Outdoor Party', '19:30', true),
        _LogEntry('Work Mode Activate', '08:30', true),
        _LogEntry('Energy Saver Mode', '07:00', true),
      ],
    ),
    _LogGroup(
      day: 21,
      month: 'December, 2024',
      dayLabel: 'Thursday',
      entries: [
        _LogEntry('Night Time Bliss', '22:00', true),
        _LogEntry('Bedtime Prep', '21:30', false),
        _LogEntry('Evening Chill', '18:00', true),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      appBar: AppBar(
        
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        ),
        title: const Text('Logs', style: AppTextStyles.heading3),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: Icon(Icons.calendar_today_outlined,
                color: AppColors.textPrimary, size: AppDimensions.iconMedium),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        itemCount: _groups.length,
        itemBuilder: (_, gi) {
          final group = _groups[gi];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Date header ──────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding, AppSpacing.md,
                    AppSpacing.screenPadding, AppSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Day circle
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${group.day}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(group.month,
                          style: AppTextStyles.label
                              .copyWith(fontWeight: FontWeight.w600)),
                    ),
                    Text(group.dayLabel,
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const Divider(height: 1, thickness: 1, color: AppColors.border),

              // ── Log entries ──────────────────────────────────────────
              ...group.entries.map((e) => _LogEntryTile(entry: e)),
            ],
          );
        },
      ),
    );
  }
}

// ─── Log entry tile ───────────────────────────────────────────────────────────

class _LogEntryTile extends StatelessWidget {
  final _LogEntry entry;
  const _LogEntryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding, AppSpacing.md,
          AppSpacing.screenPadding, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status icon
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: entry.succeeded
                  ? AppColors.primary
                  : const Color(0xFFE53935),
              shape: BoxShape.circle,
            ),
            child: Icon(
              entry.succeeded ? Icons.check : Icons.priority_high,
              color: Colors.white,
              size: 14,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          // Vertical line + content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.title,
                    style: AppTextStyles.label
                        .copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  '${entry.time}  ·  ${entry.succeeded ? 'Processing Succeeded' : 'Processing Failed'}',
                  style: AppTextStyles.caption.copyWith(
                    color: entry.succeeded
                        ? AppColors.textSecondary
                        : const Color(0xFFE53935),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                const Divider(height: 1, thickness: 1, color: AppColors.border),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
