import 'package:flutter/material.dart';
import '../widgets/auth_widgets.dart';
import 'signup_screen.dart';
import 'signin_screen.dart';

/// Màn hình khởi đầu — "Let's Get Started!"
/// Converted from HTML design in stitch/auth_get_started/code.html
class GetStartedScreen extends StatelessWidget {
  const GetStartedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE5E7EB), // Light grey background
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const SizedBox(height: 48),

              const SizedBox(height: 24),

              // WiFi logo with shield (pentagon shape)
              ClipPath(
                clipper: _PentagonClipper(),
                child: Container(
                  width: 96,
                  height: 96,
                  color: const Color(0xFF4F70FF),
                  child: const Center(
                    child: Icon(Icons.wifi, size: 48, color: Colors.white),
                  ),
                ),
              ),

              const SizedBox(height: 48),

              // Title
              const Text(
                "Let's Get Started!",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                "Let's dive in into your account",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 48),

              // Social buttons
              _SocialButton(
                logo: const GoogleLogo(),
                label: 'Continue with Google',
                onTap: () {},
              ),
              const SizedBox(height: 16),
              _SocialButton(
                logo: const Icon(Icons.apple, size: 24, color: Colors.black),
                label: 'Continue with Apple',
                onTap: () {},
              ),
              const SizedBox(height: 16),
              _SocialButton(
                logo: const FacebookLogo(),
                label: 'Continue with Facebook',
                onTap: () {},
              ),
              const SizedBox(height: 16),
              _SocialButton(
                logo: Icon(
                  Icons.chat_bubble,
                  size: 24,
                  color: Colors.blue[400],
                ),
                label: 'Continue with Twitter',
                onTap: () {},
              ),

              const SizedBox(height: 64),

              // Sign up button
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SignUpScreen()),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4F70FF),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 4,
                  ),
                  child: const Text(
                    'Sign up',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Sign in button
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SignInScreen()),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE5E7EB),
                    foregroundColor: const Color(0xFF4F70FF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Sign in',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Footer links
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Privacy Policy',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      '•',
                      style: TextStyle(color: Colors.grey[400], fontSize: 14),
                    ),
                  ),
                  Text(
                    'Terms of Service',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Pentagon Clipper for Shield Logo ─────────────────────────────────────────

class _PentagonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final w = size.width;
    final h = size.height;

    // Pentagon shape (shield-like)
    path.moveTo(w * 0.5, 0); // Top center
    path.lineTo(w, h * 0.25); // Top right
    path.lineTo(w, h * 0.75); // Bottom right
    path.lineTo(w * 0.5, h); // Bottom center
    path.lineTo(0, h * 0.75); // Bottom left
    path.lineTo(0, h * 0.25); // Top left
    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

// ─── Social button ────────────────────────────────────────────────────────────

class _SocialButton extends StatelessWidget {
  final Widget logo;
  final String label;
  final VoidCallback onTap;

  const _SocialButton({
    required this.logo,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.transparent),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(width: 24, height: 24, child: logo),
            const SizedBox(width: 16),
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF374151),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
