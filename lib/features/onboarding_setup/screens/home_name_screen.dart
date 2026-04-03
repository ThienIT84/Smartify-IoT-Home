import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import '../widgets/setup_scaffold.dart';
import 'room_selection_screen.dart';

/// Step 2/4: Đặt tên ngôi nhà.
class HomeNameScreen extends StatefulWidget {
  final String country;

  const HomeNameScreen({super.key, required this.country});

  @override
  State<HomeNameScreen> createState() => _HomeNameScreenState();
}

class _HomeNameScreenState extends State<HomeNameScreen> {
  final _controller = TextEditingController(text: 'Nhà của tôi');

  void _continue() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RoomSelectionScreen(
          country: widget.country,
          homeName: _controller.text.trim().isEmpty ? 'Nhà của tôi' : _controller.text.trim(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SetupScaffold(
      currentStep: 2,
      totalSteps: 4,
      onContinue: _continue,
      onSkip: _continue,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          AppSpacing.xl,
          AppSpacing.screenPadding,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SetupTitle(prefix: 'Đặt tên ', highlight: 'Ngôi nhà'),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Mỗi ngôi nhà thông minh đều cần một cái tên. Bạn muốn gọi ngôi nhà của mình là gì?',
              style: AppTextStyles.subtitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            // Home name input
            TextField(
              controller: _controller,
              style: AppTextStyles.bodyLarge,
              decoration: const InputDecoration(
                hintText: 'Nhà của tôi',
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
