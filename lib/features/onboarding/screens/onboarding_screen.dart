import 'package:flutter/material.dart';
import '../../auth/screens/get_started_screen.dart';
import '../../device_setup/widgets/smart_bulb_painter.dart';

/// Onboarding screen với 3 slides - đồng bộ với stitch design
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const _primaryBlue = Color(0xFF4D6CFF);
  static const _bgGrey = Color(0xFFE5E7EB);
  static const _textDark = Color(0xFF1F2937);
  static const _textGrey = Color(0xFF6B7280);

  final List<_OnboardingData> _pages = const [
    _OnboardingData(
      title: 'Empower Your Home,\nSimplify Your Life',
      description:
          'Transform your living space into a smarter, more connected home with Smartify. All at your fingertips.',
      slideIndex: 0,
    ),
    _OnboardingData(
      title: 'Effortless Control,\nAutomate, & Secure',
      description:
          'Smartify empowers you to control your devices, & automate your routines. Embrace a world where your home adapts to your needs.',
      slideIndex: 1,
    ),
    _OnboardingData(
      title: 'Efficiency that Saves,\nComfort that Lasts.',
      description:
          'Take control of your home\'s energy usage, set preferences, and enjoy a space that adapts to your needs while saving power.',
      slideIndex: 2,
    ),
  ];

  void _nextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  void _skip() {
    _pageController.animateToPage(
      _pages.length - 1,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  void _getStarted() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const GetStartedScreen()),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor: _bgGrey,
      body: Column(
        children: [
          // PageView
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (i) => setState(() => _currentPage = i),
              itemCount: _pages.length,
              itemBuilder: (_, i) => _SlidePage(data: _pages[i]),
            ),
          ),

          // Dots indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_pages.length, (i) {
              final active = i == _currentPage;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: active ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: active ? _primaryBlue : const Color(0xFFD1D5DB),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),

          const SizedBox(height: 28),

          // Bottom buttons
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
            child: isLast
                ? SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _getStarted,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryBlue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: const Text(
                        "Let's Get Started",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  )
                : Row(
                    children: [
                      // Skip
                      Expanded(
                        child: TextButton(
                          onPressed: _skip,
                          child: const Text(
                            'Skip',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: _primaryBlue,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Continue
                      SizedBox(
                        width: 160,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _nextPage,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryBlue,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          child: const Text(
                            'Continue',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

// ─── Data model ──────────────────────────────────────────────────────────────

class _OnboardingData {
  final String title;
  final String description;
  final int slideIndex;

  const _OnboardingData({
    required this.title,
    required this.description,
    required this.slideIndex,
  });
}

// ─── Slide page ───────────────────────────────────────────────────────────────

class _SlidePage extends StatelessWidget {
  final _OnboardingData data;

  const _SlidePage({required this.data});

  static const _primaryBlue = Color(0xFF4D6CFF);
  static const _textDark = Color(0xFF1F2937);
  static const _textGrey = Color(0xFF6B7280);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Blue hero section with curved bottom
        Expanded(
          flex: 55,
          child: ClipPath(
            clipper: _CurvedClipper(),
            child: Container(
              width: double.infinity,
              color: _primaryBlue,
              child: SafeArea(
                bottom: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 16, bottom: 56),
                    child: _PhoneMockup(slideIndex: data.slideIndex),
                  ),
                ),
              ),
            ),
          ),
        ),

        // Text section
        Expanded(
          flex: 45,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  data.title,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: _textDark,
                    height: 1.3,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                Text(
                  data.description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: _textGrey,
                    height: 1.6,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Curved bottom clipper ────────────────────────────────────────────────────

class _CurvedClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..lineTo(0, size.height - 36)
      ..quadraticBezierTo(
        size.width / 2,
        size.height + 36,
        size.width,
        size.height - 36,
      )
      ..lineTo(size.width, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> old) => false;
}

// ─── Phone mockup ─────────────────────────────────────────────────────────────

class _PhoneMockup extends StatelessWidget {
  final int slideIndex;

  const _PhoneMockup({required this.slideIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 210,
      height: 370,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(34),
        border: Border.all(color: Colors.black87, width: 5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Column(
          children: [
            // Dynamic island
            Container(
              height: 22,
              color: Colors.black87,
              alignment: Alignment.center,
              child: Container(
                width: 72,
                height: 14,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            // Screen content
            Expanded(child: _buildScreenContent(slideIndex)),
          ],
        ),
      ),
    );
  }

  Widget _buildScreenContent(int index) {
    switch (index) {
      case 0:
        return const _Screen1Dashboard();
      case 1:
        return const _Screen2Automation();
      case 2:
        return const _Screen3Energy();
      default:
        return const SizedBox();
    }
  }
}

// ─── Screen 1: Dashboard ──────────────────────────────────────────────────────

class _Screen1Dashboard extends StatelessWidget {
  const _Screen1Dashboard();

  static const _blue = Color(0xFF4D6CFF);
  static const _lightBlue = Color(0xFFEEF1FF);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF5F6FA),
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Text(
                        'My Home',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_down,
                        size: 12,
                        color: Color(0xFF1F2937),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: _lightBlue,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.face, size: 12, color: _blue),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: _lightBlue,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.notifications_none,
                          size: 12,
                          color: _blue,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Weather card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _blue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '20 °C',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const Text(
                            'New York City, USA',
                            style: TextStyle(
                              fontSize: 7,
                              color: Colors.white70,
                            ),
                          ),
                          const Text(
                            'Today Cloudy',
                            style: TextStyle(
                              fontSize: 7,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              _miniStat(Icons.air, '40%'),
                              const SizedBox(width: 4),
                              _miniStat(Icons.water_drop, '78%'),
                              const SizedBox(width: 4),
                              _miniStat(Icons.speed, '2.0 m/s'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Sun + cloud illustration
                    SizedBox(
                      width: 56,
                      height: 48,
                      child: Stack(
                        children: [
                          Positioned(
                            right: 0,
                            top: 0,
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFBBF24),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          Positioned(
                            left: 0,
                            bottom: 0,
                            child: Container(
                              width: 40,
                              height: 22,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Category row
              Row(
                children: [
                  _CategoryChip(
                    icon: Icons.lightbulb_outline,
                    label: 'Lightning',
                    sub: '12 lights',
                    color: const Color(0xFFFEF3C7),
                    iconColor: const Color(0xFFF59E0B),
                  ),
                  const SizedBox(width: 6),
                  _CategoryChip(
                    icon: Icons.videocam_outlined,
                    label: 'Cameras',
                    sub: '8 cameras',
                    color: const Color(0xFFFCE7F3),
                    iconColor: const Color(0xFFEC4899),
                  ),
                  const SizedBox(width: 6),
                  _CategoryChip(
                    icon: Icons.electrical_services_outlined,
                    label: 'Electrical',
                    sub: '6 devices',
                    color: const Color(0xFFFFEDD5),
                    iconColor: const Color(0xFFF97316),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // All Devices header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'All Devices',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const Icon(
                    Icons.more_vert,
                    size: 12,
                    color: Color(0xFF6B7280),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // Room tabs
              Row(
                children: [
                  _RoomTab(label: 'All Rooms (37)', active: false),
                  const SizedBox(width: 4),
                  _RoomTab(label: 'Living Room (8)', active: true),
                  const SizedBox(width: 4),
                  _RoomTab(label: 'Bedroom', active: false),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniStat(IconData icon, String val) {
    return Row(
      children: [
        Icon(icon, size: 6, color: Colors.white70),
        const SizedBox(width: 2),
        Text(val, style: const TextStyle(fontSize: 6, color: Colors.white70)),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sub;
  final Color color;
  final Color iconColor;

  const _CategoryChip({
    required this.icon,
    required this.label,
    required this.sub,
    required this.color,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            icon == Icons.lightbulb_outline
                ? const SmartBulbIllustration(isOn: true, size: 14)
                : Icon(icon, size: 14, color: iconColor),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 7,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
            Text(
              sub,
              style: const TextStyle(fontSize: 6, color: Color(0xFF6B7280)),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoomTab extends StatelessWidget {
  final String label;
  final bool active;

  const _RoomTab({required this.label, required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: active ? const Color(0xFF4D6CFF) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 6,
          fontWeight: FontWeight.w600,
          color: active ? Colors.white : const Color(0xFF6B7280),
        ),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

// ─── Screen 2: Automation ─────────────────────────────────────────────────────

class _Screen2Automation extends StatelessWidget {
  const _Screen2Automation();

  static const _blue = Color(0xFF4D6CFF);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF5F6FA),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Text(
                      'My Home',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      size: 12,
                      color: Color(0xFF1F2937),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const Icon(
                      Icons.insert_drive_file_outlined,
                      size: 14,
                      color: Color(0xFF6B7280),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.grid_view,
                      size: 14,
                      color: Color(0xFF6B7280),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Tab bar
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      decoration: BoxDecoration(
                        color: _blue,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'Automation',
                        style: TextStyle(
                          fontSize: 7,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      alignment: Alignment.center,
                      child: const Text(
                        'Tap-to-Run',
                        style: TextStyle(fontSize: 7, color: Color(0xFF6B7280)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Automation items
            _AutomationItem(
              title: 'Turn ON All the Lights',
              taskCount: '1 task',
              dots: const [Color(0xFF10B981), Color(0xFFF59E0B)],
              enabled: true,
            ),
            const SizedBox(height: 8),
            _AutomationItem(
              title: 'Go to Office',
              taskCount: '2 tasks',
              dots: const [
                Color(0xFFEF4444),
                Color(0xFF10B981),
                Color(0xFF3B82F6),
                Color(0xFF8B5CF6),
              ],
              enabled: true,
            ),
            const SizedBox(height: 8),
            _AutomationItem(
              title: 'Energy Saver Mode',
              taskCount: '2 tasks',
              dots: const [
                Color(0xFF93C5FD),
                Color(0xFF8B5CF6),
                Color(0xFFEF4444),
              ],
              enabled: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _AutomationItem extends StatelessWidget {
  final String title;
  final String taskCount;
  final List<Color> dots;
  final bool enabled;

  const _AutomationItem({
    required this.title,
    required this.taskCount,
    required this.dots,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ),
              Row(
                children: [
                  const Icon(
                    Icons.chevron_right,
                    size: 10,
                    color: Color(0xFF9CA3AF),
                  ),
                ],
              ),
            ],
          ),
          Text(
            taskCount,
            style: const TextStyle(fontSize: 6, color: Color(0xFF9CA3AF)),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  for (int i = 0; i < dots.length; i++) ...[
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: dots[i],
                        shape: BoxShape.circle,
                      ),
                    ),
                    if (i < dots.length - 1)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 2),
                        child: Icon(
                          Icons.arrow_forward,
                          size: 6,
                          color: Color(0xFF9CA3AF),
                        ),
                      ),
                  ],
                ],
              ),
              // Mini toggle
              Container(
                width: 26,
                height: 14,
                decoration: BoxDecoration(
                  color: enabled
                      ? const Color(0xFF4D6CFF)
                      : const Color(0xFFD1D5DB),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Align(
                  alignment: enabled
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Screen 3: Energy Stats ───────────────────────────────────────────────────

class _Screen3Energy extends StatelessWidget {
  const _Screen3Energy();

  static const _blue = Color(0xFF4D6CFF);
  static const _lightBlue = Color(0xFFBFCBFF);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF5F6FA),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Text(
                      'My Home',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      size: 12,
                      color: Color(0xFF1F2937),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 12,
                      color: Color(0xFF6B7280),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.more_vert,
                      size: 12,
                      color: Color(0xFF6B7280),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Stats cards row
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.bolt,
                    iconBg: const Color(0xFFFEF3C7),
                    iconColor: const Color(0xFFF59E0B),
                    label: 'This month',
                    value: '825.40',
                    sub: '\$123.8',
                    trend: true,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _StatCard(
                    icon: Icons.shield_outlined,
                    iconBg: const Color(0xFFEEF1FF),
                    iconColor: _blue,
                    label: 'Previous month',
                    value: '958.75',
                    sub: '\$43.81',
                    trend: false,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Statistics header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Statistics',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                Row(
                  children: [
                    const Text(
                      'Last 6 Months',
                      style: TextStyle(fontSize: 7, color: Color(0xFF4D6CFF)),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      size: 10,
                      color: Color(0xFF4D6CFF),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Bar chart
            SizedBox(height: 80, child: _BarChart()),
            const SizedBox(height: 4),

            // Month labels
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: const [
                Text(
                  'Jul',
                  style: TextStyle(fontSize: 6, color: Color(0xFF9CA3AF)),
                ),
                Text(
                  'Aug',
                  style: TextStyle(fontSize: 6, color: Color(0xFF9CA3AF)),
                ),
                Text(
                  'Sept',
                  style: TextStyle(fontSize: 6, color: Color(0xFF9CA3AF)),
                ),
                Text(
                  'Oct',
                  style: TextStyle(
                    fontSize: 6,
                    color: Color(0xFF4D6CFF),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Nov',
                  style: TextStyle(fontSize: 6, color: Color(0xFF9CA3AF)),
                ),
                Text(
                  'Dec',
                  style: TextStyle(fontSize: 6, color: Color(0xFF9CA3AF)),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Devices label
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Devices',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const Icon(Icons.more_vert, size: 12, color: Color(0xFF6B7280)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final String value;
  final String sub;
  final bool trend;

  const _StatCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.sub,
    required this.trend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, size: 12, color: iconColor),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 6, color: Color(0xFF9CA3AF)),
                ),
                Row(
                  children: [
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    Icon(
                      trend ? Icons.trending_up : Icons.trending_down,
                      size: 8,
                      color: trend
                          ? const Color(0xFF10B981)
                          : const Color(0xFFEF4444),
                    ),
                  ],
                ),
                Text(
                  sub,
                  style: const TextStyle(fontSize: 6, color: Color(0xFF9CA3AF)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BarChart extends StatelessWidget {
  // Heights as fractions (0.0 - 1.0), index 3 = Oct (highlighted)
  static const _heights = [0.55, 0.65, 0.72, 0.90, 0.60, 0.50];
  static const _activeIndex = 3;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) {
        final barWidth = constraints.maxWidth / (_heights.length * 2 - 1);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(_heights.length, (i) {
            final isActive = i == _activeIndex;
            final barH = constraints.maxHeight * _heights[i];
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Stack(
                  alignment: Alignment.topCenter,
                  clipBehavior: Clip.none,
                  children: [
                    // Bar
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        height: barH,
                        decoration: BoxDecoration(
                          color: isActive
                              ? const Color(0xFF4D6CFF)
                              : const Color(0xFFBFCBFF),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6),
                          ),
                        ),
                      ),
                    ),
                    // Tooltip on active bar
                    if (isActive)
                      Positioned(
                        top: constraints.maxHeight - barH - 22,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF4D6CFF),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            '795.4k',
                            style: TextStyle(
                              fontSize: 5,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
