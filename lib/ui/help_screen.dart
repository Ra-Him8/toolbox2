import 'dart:ui';
import 'package:flutter/material.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> with TickerProviderStateMixin {
  late AnimationController _animController;
  late AnimationController _pulseController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  late Animation<double> _pulseAnimation;
  int _expandedCategory = -1;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _slideAnimation = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _pulseController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFF020617), Color(0xFF000000)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Animated background particles
            ..._buildBackgroundParticles(),

            // Main content
            FadeTransition(
              opacity: _fadeAnimation,
              child: AnimatedBuilder(
                animation: _slideAnimation,
                builder: (context, child) => Transform.translate(
                  offset: Offset(0, _slideAnimation.value),
                  child: child,
                ),
                child: Column(
                  children: [
                    _buildTopBar(),
                    Expanded(
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(24),
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildHeroSection(),
                            const SizedBox(height: 32),
                            _buildQuickStartSection(),
                            const SizedBox(height: 40),
                            _buildToolCategoriesSection(),
                            const SizedBox(height: 40),
                            _buildFeaturesSection(),
                            const SizedBox(height: 40),
                            _buildTipsSection(),
                            const SizedBox(height: 40),
                            _buildKeyboardShortcutsSection(),
                            const SizedBox(height: 60),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildBackgroundParticles() {
    return List.generate(5, (index) {
      return Positioned(
        top: 100.0 + (index * 200),
        left: (index % 2 == 0) ? -50.0 : null,
        right: (index % 2 == 1) ? -50.0 : null,
        child: AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _pulseAnimation.value,
              child: Container(
                width: 200 + (index * 30.0),
                height: 200 + (index * 30.0),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF00BCD4).withValues(alpha: 0.08),
                      const Color(0xFF00BCD4).withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    });
  }

  Widget _buildTopBar() {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white.withValues(alpha: 0.1),
                Colors.white.withValues(alpha: 0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border(
              bottom: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
            ),
          ),
          child: Row(
            children: [
              _buildGlassButton(
                icon: Icons.arrow_back_rounded,
                onTap: () => Navigator.pop(context),
              ),
              const SizedBox(width: 20),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00BCD4), Color(0xFF0097A7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00BCD4).withValues(alpha: 0.4),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.help_outline,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "USER GUIDE",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                      letterSpacing: 3,
                    ),
                  ),
                  Text(
                    "Learn how to master ToolBox",
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 12,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlassButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
          ),
          child: Icon(icon, size: 22, color: Colors.white70),
        ),
      ),
    );
  }

  Widget _buildHeroSection() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF00BCD4).withValues(alpha: 0.2),
            const Color(0xFF00838F).withValues(alpha: 0.1),
            Colors.transparent,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFF00BCD4).withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00BCD4).withValues(alpha: 0.1),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: 0.95 + (_pulseAnimation.value * 0.05),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00BCD4), Color(0xFF00838F)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00BCD4).withValues(alpha: 0.5),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.auto_fix_high,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Colors.white, Color(0xFF00BCD4)],
                  ).createShader(bounds),
                  child: const Text(
                    "Welcome to ToolBox!",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "A powerful, professional-grade image processing application featuring advanced geometric transformations, color manipulations, filtering algorithms, edge detection, and morphological operations — all powered by high-performance C++ OpenCV backend.",
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 15,
                    height: 1.6,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildBadge("26+ Tools", Icons.build),
                    const SizedBox(width: 12),
                    _buildBadge("6 Categories", Icons.category),
                    const SizedBox(width: 12),
                    _buildBadge("Undo/Redo", Icons.history),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.cyanAccent),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: Colors.cyanAccent,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStartSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick Start",
          Icons.rocket_launch,
          "Get started in 3 simple steps",
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 200,
          child: Row(
            children: [
              Expanded(
                child: _buildStepCard(
                  1,
                  "Open Image",
                  Icons.add_photo_alternate_rounded,
                  "Click the Open button in the toolbar or tap anywhere on the empty canvas to import your image. Supports PNG, JPG, BMP formats.",
                  const Color(0xFF4CAF50),
                ),
              ),
              _buildStepConnector(),
              Expanded(
                child: _buildStepCard(
                  2,
                  "Apply Effects",
                  Icons.auto_fix_high,
                  "Browse through 6 tool categories in the bottom panel. Click any tool to open its dialog, adjust parameters with sliders, and preview changes.",
                  const Color(0xFF2196F3),
                ),
              ),
              _buildStepConnector(),
              Expanded(
                child: _buildStepCard(
                  3,
                  "Save Result",
                  Icons.save_alt_rounded,
                  "When satisfied with your edits, click the Save button to export your enhanced image. The file is saved to your Pictures folder.",
                  const Color(0xFFFF9800),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStepConnector() {
    return Container(
      width: 40,
      child: Center(
        child: Icon(
          Icons.arrow_forward_rounded,
          color: Colors.white.withValues(alpha: 0.3),
          size: 24,
        ),
      ),
    );
  }

  Widget _buildStepCard(
    int step,
    String title,
    IconData icon,
    String desc,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.15),
            color.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withValues(alpha: 0.7)],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    "$step",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Icon(icon, color: color, size: 26),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 16,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Text(
              desc,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.65),
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolCategoriesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Tool Categories",
          Icons.category,
          "Explore all 26 professional tools",
        ),
        const SizedBox(height: 20),
        _buildToolCategory(
          0,
          "Geometry",
          Icons.transform,
          "7 tools for spatial transformations",
          const Color(0xFF9C27B0),
          _geometryTools,
        ),
        _buildToolCategory(
          1,
          "Color",
          Icons.palette,
          "7 tools for color & intensity adjustments",
          const Color(0xFFE91E63),
          _colorTools,
        ),
        _buildToolCategory(
          2,
          "Filters",
          Icons.blur_on,
          "7 smoothing & noise reduction filters",
          const Color(0xFF3F51B5),
          _filterTools,
        ),
        _buildToolCategory(
          3,
          "Edge Detection",
          Icons.border_style,
          "2 gradient-based edge detectors",
          const Color(0xFFFF5722),
          _edgeTools,
        ),
        _buildToolCategory(
          4,
          "Morphology",
          Icons.grain,
          "2 binary image operations",
          const Color(0xFF009688),
          _morphoTools,
        ),
        _buildToolCategory(
          5,
          "Analysis",
          Icons.analytics,
          "Image statistics & histogram",
          const Color(0xFF795548),
          _infoTools,
        ),
      ],
    );
  }

  Widget _buildToolCategory(
    int index,
    String title,
    IconData icon,
    String subtitle,
    Color color,
    List<_ToolInfo> tools,
  ) {
    bool isExpanded = _expandedCategory == index;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isExpanded
              ? [color.withValues(alpha: 0.15), color.withValues(alpha: 0.05)]
              : [
                  Colors.white.withValues(alpha: 0.06),
                  Colors.white.withValues(alpha: 0.02),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isExpanded
              ? color.withValues(alpha: 0.4)
              : Colors.white.withValues(alpha: 0.1),
          width: isExpanded ? 1.5 : 1,
        ),
        boxShadow: isExpanded
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.15),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ]
            : [],
      ),
      child: Column(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () =>
                  setState(() => _expandedCategory = isExpanded ? -1 : index),
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isExpanded
                              ? [color, color.withValues(alpha: 0.7)]
                              : [
                                  Colors.white.withValues(alpha: 0.1),
                                  Colors.white.withValues(alpha: 0.05),
                                ],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: isExpanded
                            ? [
                                BoxShadow(
                                  color: color.withValues(alpha: 0.4),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : [],
                      ),
                      child: Icon(
                        icon,
                        color: isExpanded ? Colors.white : color,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              color: isExpanded ? color : Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 17,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.5),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "${tools.length}",
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 300),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Colors.white.withValues(alpha: 0.5),
                        size: 26,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                children: [
                  Divider(color: color.withValues(alpha: 0.2), height: 1),
                  const SizedBox(height: 16),
                  ...tools.map((tool) => _buildToolItem(tool, color)).toList(),
                ],
              ),
            ),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }

  Widget _buildToolItem(_ToolInfo tool, Color categoryColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: categoryColor.withValues(alpha: 0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  categoryColor.withValues(alpha: 0.3),
                  categoryColor.withValues(alpha: 0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(tool.icon, color: categoryColor, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      tool.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    if (tool.params != null) ...[
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: categoryColor.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: categoryColor.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          tool.params!,
                          style: TextStyle(
                            color: categoryColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  tool.description,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.65),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                if (tool.details != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.03),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.05),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 14,
                          color: Colors.white.withValues(alpha: 0.4),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            tool.details!,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.5),
                              fontSize: 11,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Key Features",
          Icons.star,
          "What makes ToolBox special",
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _buildFeatureCard(
                Icons.speed,
                "High Performance",
                "Powered by native C++ OpenCV for blazing-fast processing even on large images",
                const Color(0xFFE91E63),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildFeatureCard(
                Icons.history,
                "Undo/Redo History",
                "Full edit history with unlimited undo/redo to experiment freely",
                const Color(0xFF2196F3),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildFeatureCard(
                Icons.dashboard_customize,
                "Dashboard View",
                "Compare original, edited, difference & histogram in a 4-panel view",
                const Color(0xFF4CAF50),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildFeatureCard(
                Icons.zoom_in,
                "Pan & Zoom",
                "Interactive canvas with smooth pan and zoom for pixel-perfect editing",
                const Color(0xFFFF9800),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildFeatureCard(
                Icons.tune,
                "Preset Values",
                "Quick presets for common adjustments with one-click application",
                const Color(0xFF9C27B0),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildFeatureCard(
                Icons.layers,
                "Stack Effects",
                "Combine multiple effects in sequence to achieve professional results",
                const Color(0xFF00BCD4),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFeatureCard(
    IconData icon,
    String title,
    String desc,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.12),
            color.withValues(alpha: 0.04),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            desc,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Pro Tips",
          Icons.tips_and_updates,
          "Get the most out of ToolBox",
        ),
        const SizedBox(height: 20),
        _buildTipCard(
          Icons.layers,
          "Combine Effects",
          "Apply Histogram Equalization before edge detection for better results. Stack grayscale → sharpen → edge for cleaner outlines.",
          1,
        ),
        _buildTipCard(
          Icons.compare,
          "Use Dashboard",
          "Toggle Dashboard view to see before/after comparison, difference map, and histogram in real-time.",
          2,
        ),
        _buildTipCard(
          Icons.mouse,
          "Zoom to 100%",
          "For pixel-perfect editing, use mouse wheel to zoom in and check details. Click the center button to reset view.",
          3,
        ),
        _buildTipCard(
          Icons.filter_alt,
          "Noise Reduction",
          "Use Median filter to remove salt-and-pepper noise while preserving edges better than blur filters.",
          4,
        ),
        _buildTipCard(
          Icons.wb_sunny,
          "Exposure Fix",
          "Use Gamma < 1 to brighten dark images, Gamma > 1 to darken bright images. Log transform enhances shadow details.",
          5,
        ),
      ],
    );
  }

  Widget _buildTipCard(IconData icon, String title, String desc, int number) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.amber.withValues(alpha: 0.08),
            Colors.amber.withValues(alpha: 0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD54F), Color(0xFFFFC107)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                "#$number",
                style: const TextStyle(
                  color: Colors.black87,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.amber, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.amber,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.65),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeyboardShortcutsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Interface Guide",
          Icons.touch_app,
          "Navigate the app efficiently",
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: Column(
            children: [
              _buildShortcutRow("Mouse Wheel", "Zoom in/out on canvas"),
              _buildShortcutRow("Click + Drag", "Pan around the image"),
              _buildShortcutRow("Center Button", "Reset zoom to fit"),
              _buildShortcutRow("Tool Click", "Open parameter dialog"),
              _buildShortcutRow("Tab Bar", "Switch between tool categories"),
              _buildShortcutRow(
                "Dashboard Toggle",
                "Switch to 4-panel comparison view",
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShortcutRow(String action, String desc) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.cyanAccent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.cyanAccent.withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              action,
              style: const TextStyle(
                color: Colors.cyanAccent,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              desc,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.cyanAccent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.cyanAccent, size: 20),
            ),
            const SizedBox(width: 14),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 46),
          child: Text(
            subtitle,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  // Enhanced tool data with more details
  static const List<_ToolInfo> _geometryTools = [
    _ToolInfo(
      Icons.open_with,
      "Move / Translate",
      "Shifts the entire image position horizontally and vertically by specified pixel amounts.",
      "X, Y pixels",
      "Useful for centering subjects or creating offset effects for layered compositions.",
    ),
    _ToolInfo(
      Icons.rotate_right,
      "Rotate",
      "Rotates the image clockwise around its center point by a specified angle.",
      "0° - 360°",
      "Use 90°, 180°, 270° for exact rotations. Custom angles work great for horizon correction.",
    ),
    _ToolInfo(
      Icons.zoom_in,
      "Zoom / Scale",
      "Uniformly scales the image up or down while maintaining aspect ratio.",
      "0.1x - 5.0x",
      "Values < 1 shrink the image, > 1 enlarge it. 2.0x doubles the dimensions.",
    ),
    _ToolInfo(
      Icons.call_missed,
      "Skew / Shear",
      "Applies horizontal shearing distortion to create perspective-like effects.",
      "-2.0 - 2.0",
      "Creates parallelogram-like distortion. Negative values skew left, positive skew right.",
    ),
    _ToolInfo(
      Icons.swap_horiz,
      "Flip Horizontal",
      "Mirrors the image along the vertical axis, creating a left-right reflection.",
      null,
      "Perfect for creating symmetrical compositions or correcting mirrored selfies.",
    ),
    _ToolInfo(
      Icons.swap_vert,
      "Flip Vertical",
      "Mirrors the image along the horizontal axis, creating an up-down reflection.",
      null,
      "Useful for water reflection effects or correcting upside-down scans.",
    ),
    _ToolInfo(
      Icons.import_export,
      "Flip Both Axes",
      "Combines horizontal and vertical flipping for a 180° rotation effect.",
      null,
      "Equivalent to rotating 180° but faster to compute.",
    ),
  ];

  static const List<_ToolInfo> _colorTools = [
    _ToolInfo(
      Icons.contrast,
      "Grayscale",
      "Converts the color image to grayscale using the luminance formula (0.299R + 0.587G + 0.114B).",
      null,
      "Creates a single-channel image that represents perceived brightness accurately.",
    ),
    _ToolInfo(
      Icons.invert_colors,
      "Invert / Negative",
      "Inverts all pixel values (255 - original) to create a photographic negative effect.",
      null,
      "Useful for analyzing images or creating artistic effects. Works on grayscale too.",
    ),
    _ToolInfo(
      Icons.functions,
      "Log Transform",
      "Applies logarithmic mapping to enhance details in dark regions while compressing bright areas.",
      null,
      "Formula: c × log(1 + r). Great for images with high dynamic range.",
    ),
    _ToolInfo(
      Icons.ssid_chart,
      "Gamma Correction",
      "Adjusts brightness using power-law transformation (s = c × r^γ).",
      "0.1 - 5.0",
      "γ < 1 brightens dark areas, γ > 1 darkens bright areas. 1.0 = no change.",
    ),
    _ToolInfo(
      Icons.memory,
      "Bit Plane Slicing",
      "Extracts and displays a specific bit plane (0-7) from the image.",
      "Bit 0-7",
      "Bit 7 (MSB) contains most visual info. Lower bits can reveal hidden data or noise.",
    ),
    _ToolInfo(
      Icons.tune,
      "Gray Level Slicing",
      "Highlights pixels within a specified intensity range while dimming others.",
      "Min - Max",
      "Great for segmenting specific brightness regions or creating mask effects.",
    ),
    _ToolInfo(
      Icons.equalizer,
      "Histogram Equalization",
      "Redistributes intensity values to achieve uniform histogram distribution.",
      null,
      "Dramatically improves contrast in low-contrast images. Works best on grayscale.",
    ),
  ];

  static const List<_ToolInfo> _filterTools = [
    _ToolInfo(
      Icons.grid_3x3,
      "Box Blur",
      "Applies a 3×3 averaging filter where each pixel becomes the mean of its neighbors.",
      null,
      "Simple and fast blur. Each neighbor contributes equally to the result.",
    ),
    _ToolInfo(
      Icons.change_history,
      "Pyramid Blur",
      "Applies a 5×5 weighted pyramidal smoothing filter with center-weighted kernel.",
      null,
      "More natural-looking blur than box. Center pixels have higher influence.",
    ),
    _ToolInfo(
      Icons.circle_outlined,
      "Circular Blur",
      "Applies a 5×5 circular weighted smoothing filter approximating a disk shape.",
      null,
      "Creates softer, more organic blur effect than rectangular kernels.",
    ),
    _ToolInfo(
      Icons.wifi_tethering,
      "Cone Blur",
      "Applies a 5×5 cone-shaped weighted filter with highest weight at center.",
      null,
      "Similar to Gaussian but with linear falloff instead of exponential.",
    ),
    _ToolInfo(
      Icons.filter_alt,
      "Median Filter",
      "Replaces each pixel with the median value of its 3×3 neighborhood.",
      null,
      "Excellent for removing salt-and-pepper noise while preserving edges better than blur.",
    ),
    _ToolInfo(
      Icons.arrow_downward,
      "Min Filter",
      "Replaces each pixel with the minimum value in its 3×3 neighborhood.",
      null,
      "Erosion-like effect that darkens the image and removes bright noise.",
    ),
    _ToolInfo(
      Icons.arrow_upward,
      "Max Filter",
      "Replaces each pixel with the maximum value in its 3×3 neighborhood.",
      null,
      "Dilation-like effect that brightens the image and removes dark noise.",
    ),
  ];

  static const List<_ToolInfo> _edgeTools = [
    _ToolInfo(
      Icons.border_all,
      "Laplacian",
      "Detects edges using second-order derivatives in all directions.",
      null,
      "Highlights all edges regardless of orientation. Sensitive to noise, apply blur first.",
    ),
    _ToolInfo(
      Icons.gradient,
      "Sobel",
      "Combines horizontal and vertical gradient operators to detect edges.",
      null,
      "More robust than Laplacian. Good for detecting edges in specific directions.",
    ),
  ];

  static const List<_ToolInfo> _morphoTools = [
    _ToolInfo(
      Icons.remove_circle_outline,
      "Erosion",
      "Shrinks white/bright regions by replacing pixels with minimum neighbor value.",
      null,
      "Removes small white noise, separates connected objects, shrinks boundaries.",
    ),
    _ToolInfo(
      Icons.add_circle_outline,
      "Dilation",
      "Expands white/bright regions by replacing pixels with maximum neighbor value.",
      null,
      "Fills small holes, connects nearby objects, enlarges boundaries.",
    ),
  ];

  static const List<_ToolInfo> _infoTools = [
    _ToolInfo(
      Icons.analytics,
      "Analyze",
      "Calculates and displays comprehensive image statistics including min/max intensity values.",
      null,
      "Updates the histogram in Dashboard view. Shows pixel value distribution.",
    ),
  ];
}

class _ToolInfo {
  final IconData icon;
  final String name;
  final String description;
  final String? params;
  final String? details;

  const _ToolInfo(
    this.icon,
    this.name,
    this.description,
    this.params,
    this.details,
  );
}
