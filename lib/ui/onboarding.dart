import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'toolbox_screen.dart';

class IntroPage extends StatefulWidget {
  const IntroPage({super.key});

  @override
  State<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<IntroPage> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _pages = [
    {
      "title": "WELCOME TO TOOLBOX",
      "desc": "The ultimate high-performance image processing suite powered by Native C++.",
      "icon": Icons.rocket_launch_rounded,
    },
    {
      "title": "PRECISION TOOLS",
      "desc": "Rotate, Resize, Skew, and Translate your images with pixel-perfect accuracy.",
      "icon": Icons.architecture_rounded,
    },
    {
      "title": "ADVANCED FILTERS",
      "desc": "Apply Gamma Correction, Log Transforms, and Frequency Filters instantly.",
      "icon": Icons.filter_b_and_w_rounded,
    },
    {
      "title": "INSTANT RESULTS",
      "desc": "Zero lag. We use direct memory manipulation and BMP encoding for maximum speed.",
      "icon": Icons.speed_rounded,
    },
  ];

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seen_intro', true);

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ToolboxScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Same Gradient as Main App
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFF000000)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Row(
          children: [
            // LEFT: Carousel
            Expanded(
              flex: 3,
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (idx) => setState(() => _currentPage = idx),
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  return _buildSlide(_pages[index]);
                },
              ),
            ),

            // RIGHT: Navigation Panel
            Container(
              width: 350,
              color: Colors.black26, // Semi-transparent sidebar
              padding: const EdgeInsets.all(40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Progress Dots
                  Row(
                    children: List.generate(_pages.length, (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.only(right: 8),
                      height: 6,
                      width: _currentPage == index ? 30 : 10,
                      decoration: BoxDecoration(
                        color: _currentPage == index ? Colors.cyanAccent : Colors.white10,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    )),
                  ),
                  const Spacer(),

                  Text(
                    "STEP ${_currentPage + 1} / ${_pages.length}",
                    style: const TextStyle(color: Colors.cyanAccent, fontSize: 12, letterSpacing: 2, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _pages[_currentPage]['title'],
                    style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 1.0),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _pages[_currentPage]['desc'],
                    style: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.5),
                  ),

                  const Spacer(),

                  // Navigation Button
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: FilledButton(
                      onPressed: () {
                        if (_currentPage < _pages.length - 1) {
                          _controller.nextPage(duration: const Duration(milliseconds: 500), curve: Curves.easeOutQuint);
                        } else {
                          _finish();
                        }
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.cyanAccent,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text(
                        _currentPage == _pages.length - 1 ? "LAUNCH STUDIO" : "NEXT",
                        style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
                      ),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildSlide(Map<String, dynamic> data) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.cyanAccent.withOpacity(0.05),
          border: Border.all(color: Colors.cyanAccent.withOpacity(0.2), width: 2),
        ),
        child: Icon(data['icon'], size: 120, color: Colors.cyanAccent),
      ),
    );
  }
}