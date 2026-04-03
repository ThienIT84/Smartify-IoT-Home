import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import 'google_assistant_screen.dart';

class VoiceAssistantsScreen extends StatefulWidget {
  const VoiceAssistantsScreen({super.key});

  @override
  State<VoiceAssistantsScreen> createState() => _VoiceAssistantsScreenState();
}

class _VoiceAssistantsScreenState extends State<VoiceAssistantsScreen> {
  // Track linked state per assistant
  final Map<String, bool> _linked = {
    'Google Assistant': false,
    'Amazon Alexa': true,
    'Microsoft Cortana': true,
    'Samsung Bixby': false,
    'Naver Clova': false,
  };

  @override
  Widget build(BuildContext context) {
    final assistants = [
      _AssistantInfo('Google Assistant', _GoogleAssistantIcon()),
      _AssistantInfo('Amazon Alexa', _AlexaIcon()),
      _AssistantInfo('Microsoft Cortana', _CortanaIcon()),
      _AssistantInfo('Samsung Bixby', _BixbyIcon()),
      _AssistantInfo('Naver Clova', _ClovaIcon()),
    ];

    return Scaffold(
      
      appBar: AppBar(
        
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back,
              color: AppColors.textPrimary, size: AppDimensions.iconMedium),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Voice Assistants',
            style: AppTextStyles.heading3
                .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert,
                color: AppColors.textSecondary,
                size: AppDimensions.iconMedium),
            onPressed: () {},
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: AppSpacing.md,
            mainAxisSpacing: AppSpacing.md,
            childAspectRatio: 1.1,
          ),
          itemCount: assistants.length,
          itemBuilder: (_, i) {
            final a = assistants[i];
            return _AssistantCard(
              info: a,
              linked: _linked[a.name] ?? false,
              onTap: () async {
                if (a.name == 'Google Assistant') {
                  final result = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                        builder: (_) => GoogleAssistantLinkScreen(
                            initialLinked: _linked[a.name] ?? false)),
                  );
                  if (result != null) {
                    setState(() => _linked[a.name] = result);
                  }
                }
              },
            );
          },
        ),
      ),
    );
  }
}

// ─── Data model ───────────────────────────────────────────────────────────────

class _AssistantInfo {
  final String name;
  final Widget icon;
  const _AssistantInfo(this.name, this.icon);
}

// ─── Assistant card ───────────────────────────────────────────────────────────

class _AssistantCard extends StatelessWidget {
  final _AssistantInfo info;
  final bool linked;
  final VoidCallback onTap;
  const _AssistantCard(
      {required this.info, required this.linked, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(width: 56, height: 56, child: info.icon),
            const SizedBox(height: AppSpacing.sm),
            Text(info.name,
                textAlign: TextAlign.center,
                style: AppTextStyles.label
                    .copyWith(fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(linked ? 'Linked' : 'Unlinked',
                style: AppTextStyles.caption.copyWith(
                    color: linked
                        ? AppColors.success
                        : AppColors.textTertiary)),
          ],
        ),
      ),
    );
  }
}

// ─── Assistant icons (drawn with CustomPaint / widgets) ───────────────────────

class _GoogleAssistantIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _GoogleDotsPainter());
  }
}

class _GoogleDotsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    void dot(double x, double y, double r, Color c) =>
        canvas.drawCircle(Offset(x, y), r,
            Paint()..color = c);
    dot(size.width * 0.38, size.height * 0.38, size.width * 0.28,
        const Color(0xFF4285F4));
    dot(size.width * 0.68, size.height * 0.58, size.width * 0.14,
        const Color(0xFFEA4335));
    dot(size.width * 0.78, size.height * 0.44, size.width * 0.08,
        const Color(0xFF34A853));
    dot(size.width * 0.62, size.height * 0.72, size.width * 0.16,
        const Color(0xFFFBBC05));
  }

  @override
  bool shouldRepaint(_) => false;
}

class _AlexaIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(shape: BoxShape.circle),
      child: CustomPaint(painter: _AlexaPainter()),
    );
  }
}

class _AlexaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    canvas.drawCircle(c, r,
        Paint()
          ..color = const Color(0xFF00CAFF).withOpacity(0.15)
          ..style = PaintingStyle.fill);
    canvas.drawCircle(c, r * 0.85,
        Paint()
          ..color = const Color(0xFF00CAFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3);
    canvas.drawCircle(c, r * 0.55,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _CortanaIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _CortanaPainter());
  }
}

class _CortanaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    for (int i = 3; i >= 1; i--) {
      canvas.drawCircle(
          c, r * (i / 3),
          Paint()
            ..color = const Color(0xFF0078D4).withOpacity(0.3 * i / 3)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5);
    }
    canvas.drawCircle(c, r * 0.28,
        Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _BixbyIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1428A0),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Center(
        child: Text('b',
            style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                fontStyle: FontStyle.italic)),
      ),
    );
  }
}

class _ClovaIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF03C75A),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Center(
        child: Icon(Icons.add_box_outlined, color: Colors.white, size: 30),
      ),
    );
  }
}
