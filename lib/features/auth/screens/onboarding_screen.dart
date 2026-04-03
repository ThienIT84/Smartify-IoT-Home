import 'package:flutter/material.dart';

import 'get_started_screen.dart';

class _OnboardingPageData {
  final String title;
  final String description;
  final int phoneType;

  const _OnboardingPageData({
    required this.title,
    required this.description,
    required this.phoneType,
  });
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<_OnboardingPageData> _pages = [
    _OnboardingPageData(
      title: 'Empower Your Home,\nSimplify Your Life',
      description:
          'Transform your living space into a smarter, more connected home with Smartify. All at your fingertips.',
      phoneType: 0,
    ),
    _OnboardingPageData(
      title: 'Effortless Control,\nAutomate, & Secure',
      description:
          'Smartify empowers you to control your devices, & automate your routines. Embrace a world where your home adapts to your needs.',
      phoneType: 1,
    ),
    _OnboardingPageData(
      title: 'Efficiency that Saves,\nComfort that Lasts.',
      description:
          'Take control of your home\'s energy usage, set preferences, and enjoy a space that adapts to your needs while saving power.',
      phoneType: 2,
    ),
  ];

  void _goToGetStarted() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const GetStartedScreen()),
    );
  }

  void _next() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOut,
      );
    } else {
      _goToGetStarted();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8EAF0),
      body: SafeArea(
        bottom: false,
        child: PageView.builder(
          controller: _pageController,
          itemCount: _pages.length,
          onPageChanged: (index) => setState(() => _currentPage = index),
          itemBuilder: (context, index) {
            return _OnboardingPage(
              data: _pages[index],
              index: index,
              activeIndex: _currentPage,
              totalPages: _pages.length,
              onNext: _next,
              onSkip: _goToGetStarted,
            );
          },
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final _OnboardingPageData data;
  final int index;
  final int activeIndex;
  final int totalPages;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  const _OnboardingPage({
    required this.data,
    required this.index,
    required this.activeIndex,
    required this.totalPages,
    required this.onNext,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final bool small = size.height < 760;
    final double heroHeight = small ? size.height * 0.39 : size.height * 0.45;
    final double overlapSpace = small ? 84 : 108;
    final double phoneScale = small ? 0.67 : 0.78;
    final bool isLast = index == totalPages - 1;

    return Container(
      color: const Color(0xFFE8EAF0),
      child: Column(
        children: [
          SizedBox(
            height: heroHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: ClipPath(
                    clipper: _TopHeroClipper(),
                    child: Container(color: const Color(0xFF4E6BFF)),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: -overlapSpace + 10,
                  child: Center(
                    child: Transform.scale(
                      scale: phoneScale,
                      child: _PhoneMockup(type: data.phoneType),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: overlapSpace),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                small ? 20 : 30,
                6,
                small ? 20 : 30,
                small ? 16 : 22,
              ),
              child: Column(
                children: [
                  Text(
                    data.title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: small ? 22 : 25,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1A2238),
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    data.description,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: small ? 15 : 16,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF6C7388),
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 22),
                  _PageIndicator(
                    activeIndex: activeIndex,
                    pageCount: totalPages,
                  ),
                  const Spacer(),
                  if (!isLast)
                    Row(
                      children: [
                        Expanded(
                          child: _OnboardingButton(
                            text: 'Skip',
                            onTap: onSkip,
                            background: const Color(0xFFD8DDF1),
                            textColor: const Color(0xFF3C63EB),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _OnboardingButton(
                            text: 'Continue',
                            onTap: onNext,
                            background: const Color(0xFF3F66EE),
                            textColor: Colors.white,
                            elevated: true,
                          ),
                        ),
                      ],
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      child: _OnboardingButton(
                        text: 'Let\'s Get Started',
                        onTap: onNext,
                        background: const Color(0xFF3F66EE),
                        textColor: Colors.white,
                        elevated: true,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final Color background;
  final Color textColor;
  final bool elevated;

  const _OnboardingButton({
    required this.text,
    required this.onTap,
    required this.background,
    required this.textColor,
    this.elevated = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: textColor,
          elevation: elevated ? 8 : 0,
          shadowColor: elevated
              ? const Color(0xFF3F66EE).withOpacity(0.35)
              : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(29),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  final int activeIndex;
  final int pageCount;

  const _PageIndicator({required this.activeIndex, required this.pageCount});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(pageCount, (index) {
        final bool active = index == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          width: active ? 42 : 12,
          height: 10,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF3F66EE) : const Color(0xFFC8CEDA),
            borderRadius: BorderRadius.circular(12),
          ),
        );
      }),
    );
  }
}

class _TopHeroClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()..moveTo(0, 0);
    path.lineTo(0, size.height - 24);
    path.cubicTo(
      size.width * 0.18,
      size.height + 16,
      size.width * 0.33,
      size.height - 64,
      size.width * 0.5,
      size.height - 64,
    );
    path.cubicTo(
      size.width * 0.67,
      size.height - 64,
      size.width * 0.82,
      size.height + 16,
      size.width,
      size.height - 24,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _PhoneMockup extends StatelessWidget {
  final int type;

  const _PhoneMockup({required this.type});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 288,
      height: 518,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(46),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.38),
            blurRadius: 34,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(46),
              child: Container(
                margin: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F8FC),
                  borderRadius: BorderRadius.circular(38),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(38),
                  child: _buildScreenContent(),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SizedBox(
              height: 36,
              child: Center(
                child: Container(
                  width: 126,
                  height: 30,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScreenContent() {
    switch (type) {
      case 1:
        return const _AutomationScreen();
      case 2:
        return const _AnalyticsScreen();
      default:
        return const _DashboardScreen();
    }
  }
}

class _DashboardScreen extends StatelessWidget {
  const _DashboardScreen();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 42, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TopRow(
            trailing: [
              _RoundIcon(Icons.feed_outlined),
              const SizedBox(width: 8),
              _RoundIcon(Icons.grid_view_rounded),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4A66F2), Color(0xFF6C86FF)],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '20°C',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'New York City, USA',
                        style: TextStyle(color: Colors.white70, fontSize: 10),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Today Cloudy',
                        style: TextStyle(color: Colors.white70, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.cloud, color: Colors.white, size: 60),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(
                child: _QuickCard(
                  icon: Icons.lightbulb_outline_rounded,
                  title: 'Lightning',
                  subtitle: '12 lights',
                  color: Color(0xFFF7D95C),
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _QuickCard(
                  icon: Icons.videocam_outlined,
                  title: 'Cameras',
                  subtitle: '8 cameras',
                  color: Color(0xFFD9B8FF),
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _QuickCard(
                  icon: Icons.power_outlined,
                  title: 'Electrical',
                  subtitle: '6 devices',
                  color: Color(0xFFFFC2B4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text(
                'All Devices',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Icon(Icons.more_vert, color: Colors.grey[700]),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: const [
                _Chip(text: 'All Rooms (37)', active: false),
                SizedBox(width: 8),
                _Chip(text: 'Living Room (8)', active: true),
                SizedBox(width: 8),
                _Chip(text: 'Bedroom', active: false),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AutomationScreen extends StatelessWidget {
  const _AutomationScreen();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 42, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          _TopRow(
            trailing: [
              _RoundIcon(Icons.assignment_outlined),
              SizedBox(width: 8),
              _RoundIcon(Icons.grid_view_rounded),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _Tab(active: true, text: 'Automation')),
              SizedBox(width: 8),
              Expanded(child: _Tab(active: false, text: 'Tap-to-Run')),
            ],
          ),
          SizedBox(height: 12),
          _AutomationTile(
            title: 'Turn ON All the Lights',
            subtitle: '1 task',
            icons: [
              Icons.circle,
              Icons.arrow_forward_rounded,
              Icons.wb_sunny_rounded,
            ],
          ),
          SizedBox(height: 10),
          _AutomationTile(
            title: 'Go to Office',
            subtitle: '2 tasks',
            icons: [
              Icons.location_on,
              Icons.circle,
              Icons.arrow_forward_rounded,
              Icons.access_time,
              Icons.local_offer_rounded,
            ],
          ),
          SizedBox(height: 10),
          _AutomationTile(
            title: 'Energy Saver Mode',
            subtitle: '2 tasks',
            icons: [
              Icons.cloud,
              Icons.arrow_forward_rounded,
              Icons.security,
              Icons.notifications,
            ],
          ),
        ],
      ),
    );
  }
}

class _AnalyticsScreen extends StatelessWidget {
  const _AnalyticsScreen();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 42, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _TopRow(
            trailing: [
              _RoundIcon(Icons.calendar_month_outlined),
              SizedBox(width: 8),
              _RoundIcon(Icons.more_vert),
            ],
          ),
          const SizedBox(height: 10),
          const Row(
            children: [
              Expanded(
                child: _MetricCard(
                  icon: Icons.bolt,
                  iconColor: Color(0xFFF5A623),
                  value: '825.40',
                  subtitle: 'kWh',
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _MetricCard(
                  icon: Icons.shield_outlined,
                  iconColor: Color(0xFF3F66EE),
                  value: '958.75',
                  subtitle: 'kWh',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Statistics',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F4FA),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Text(
                      'Last 6 Months',
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 3),
                    Icon(
                      Icons.keyboard_arrow_down,
                      size: 14,
                      color: Colors.grey[700],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            height: 132,
            padding: const EdgeInsets.fromLTRB(10, 18, 10, 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FD),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _ChartColumn(label: 'Jul', height: 54, active: false),
                _ChartColumn(label: 'Aug', height: 48, active: false),
                _ChartColumn(label: 'Sept', height: 62, active: false),
                _ChartColumn(label: 'Oct', height: 82, active: true),
                _ChartColumn(label: 'Nov', height: 72, active: false),
                _ChartColumn(label: 'Dec', height: 56, active: false),
              ],
            ),
          ),
          const Spacer(),
          Row(
            children: [
              const Text(
                'Devices',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Icon(Icons.more_vert, color: Colors.grey[700]),
            ],
          ),
        ],
      ),
    );
  }
}

class _TopRow extends StatelessWidget {
  final List<Widget> trailing;

  const _TopRow({required this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text(
          'My Home',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        const SizedBox(width: 4),
        Icon(Icons.keyboard_arrow_down, color: Colors.grey[700]),
        const Spacer(),
        ...trailing,
      ],
    );
  }
}

class _RoundIcon extends StatelessWidget {
  final IconData icon;

  const _RoundIcon(this.icon);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: const BoxDecoration(
        color: Color(0xFFF3F4FA),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 17, color: const Color(0xFF6B7386)),
    );
  }
}

class _QuickCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _QuickCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
          Text(
            subtitle,
            style: const TextStyle(color: Color(0xFF8A90A5), fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final bool active;

  const _Chip({required this.text, required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: active ? const Color(0xFF3F66EE) : const Color(0xFFF2F4FA),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: active ? Colors.white : const Color(0xFF6C7388),
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final bool active;
  final String text;

  const _Tab({required this.active, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: active ? const Color(0xFF3F66EE) : const Color(0xFFF2F4FA),
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: TextStyle(
          color: active ? Colors.white : const Color(0xFF6B7386),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _AutomationTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<IconData> icons;

  const _AutomationTile({
    required this.title,
    required this.subtitle,
    required this.icons,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF8A90A5),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: icons
                      .map(
                        (icon) => Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Icon(
                            icon,
                            size: 12,
                            color: const Color(0xFF8A90A5),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 42,
            height: 24,
            decoration: BoxDecoration(
              color: const Color(0xFF3F66EE),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.all(3),
            child: const CircleAvatar(radius: 9, backgroundColor: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String subtitle;

  const _MetricCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          Text(
            subtitle,
            style: const TextStyle(color: Color(0xFF8A90A5), fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _ChartColumn extends StatelessWidget {
  final String label;
  final double height;
  final bool active;

  const _ChartColumn({
    required this.label,
    required this.height,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    final double barFactor = (height / 82).clamp(0.16, 1.0);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (active)
          Container(
            margin: const EdgeInsets.only(bottom: 3),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFF3F66EE),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              '765',
              style: TextStyle(
                color: Colors.white,
                fontSize: 8,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        Expanded(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: FractionallySizedBox(
              alignment: Alignment.bottomCenter,
              heightFactor: barFactor,
              child: Container(
                width: 24,
                decoration: BoxDecoration(
                  color: active
                      ? const Color(0xFF3F66EE)
                      : const Color(0xFFB9C5FF),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Color(0xFF8A90A5), fontSize: 10),
        ),
      ],
    );
  }
}
