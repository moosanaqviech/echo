import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/preferences_service.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  void _next() {
    _controller.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _requestMicAndContinue() async {
    final result = await Permission.microphone.request();
    if (!mounted) return;
    if (result.isGranted) {
      _next();
    } else {
      // Stay on the page; user can tap again or system will direct to settings.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: EchoColors.ink,
          content: Text(
            "Echo needs the microphone to listen.",
            style: EchoType.serifBody(size: 14, color: EchoColors.paper),
          ),
        ),
      );
    }
  }

  Future<void> _finish() async {
    await PreferencesService().setOnboardingComplete();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: PageView(
          controller: _controller,
          onPageChanged: (i) => setState(() => _page = i),
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _WelcomePage(onContinue: _next),
            _PermissionPage(onContinue: _requestMicAndContinue),
            _FirstEntryPage(onContinue: _finish),
          ],
        ),
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  final VoidCallback onContinue;
  const _WelcomePage({required this.onContinue});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(32, 60, 32, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('echo', style: EchoType.monoLabel(size: 14, color: EchoColors.ink)),
            const SizedBox(height: 80),
            Text(
              "A quiet place\nto think out loud.",
              style: EchoType.serifDisplay(size: 34, w: FontWeight.w500),
            ),
            const SizedBox(height: 24),
            Text(
              "Speak when something's on your mind. Echo listens, organizes, and gives you back your own thoughts—cleaner on the page.",
              style: EchoType.serifBody(size: 17, color: EchoColors.inkSoft),
            ),
            const Spacer(),
            _ContinueButton(label: 'BEGIN', onTap: onContinue),
          ],
        ),
      );
}

class _PermissionPage extends StatelessWidget {
  final VoidCallback onContinue;
  const _PermissionPage({required this.onContinue});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(32, 60, 32, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('echo', style: EchoType.monoLabel(size: 14, color: EchoColors.ink)),
            const SizedBox(height: 80),
            Text(
              "Echo needs to listen.",
              style: EchoType.serifDisplay(size: 32, w: FontWeight.w500),
            ),
            const SizedBox(height: 24),
            Text(
              "Your voice is how you start an entry. Audio is sent securely for transcription, then organized into text.",
              style: EchoType.serifBody(size: 17, color: EchoColors.inkSoft),
            ),
            const SizedBox(height: 16),
            Text(
              "We'll ask your phone for microphone permission next.",
              style: EchoType.serifItalic(size: 16, color: EchoColors.inkFaint),
            ),
            const Spacer(),
            _ContinueButton(label: 'ALLOW MICROPHONE', onTap: onContinue),
          ],
        ),
      );
}

class _FirstEntryPage extends StatelessWidget {
  final VoidCallback onContinue;
  const _FirstEntryPage({required this.onContinue});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(32, 60, 32, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('echo', style: EchoType.monoLabel(size: 14, color: EchoColors.ink)),
            const SizedBox(height: 80),
            Text(
              "One thing,\nbefore you start.",
              style: EchoType.serifDisplay(size: 32, w: FontWeight.w500),
            ),
            const SizedBox(height: 24),
            Text(
              "There's no right way to do this. No prompts, no streaks, no shape your entry needs to fit. Speak naturally—about your day, about nothing in particular, about whatever's there.",
              style: EchoType.serifBody(size: 17, color: EchoColors.inkSoft),
            ),
            const SizedBox(height: 20),
            Text(
              "Echo will handle the rest.",
              style: EchoType.serifItalic(size: 17, color: EchoColors.ink),
            ),
            const Spacer(),
            _ContinueButton(label: "I'M READY", onTap: onContinue),
          ],
        ),
      );
}

class _ContinueButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _ContinueButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: EchoColors.ink,
            borderRadius: BorderRadius.circular(2),
          ),
          child: Center(
            child: Text(label,
                style: EchoType.monoLabel(size: 12, color: EchoColors.paper)),
          ),
        ),
      );
}