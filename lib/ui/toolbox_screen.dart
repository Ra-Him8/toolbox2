import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/toolbox_provider.dart';
import 'help_screen.dart';

class ToolboxScreen extends StatefulWidget {
  const ToolboxScreen({super.key});
  @override
  State<ToolboxScreen> createState() => _ToolboxScreenState();
}

class _ToolboxScreenState extends State<ToolboxScreen> {
  int _tabIndex = 0;
  final TransformationController _viewCtrl = TransformationController();
  bool _isDashboard = false; // Toggle for Dashboard View

  final Map<String, String> _toolInfo = {
    'move': 'Shifts the image position. Input X and Y pixels.',
    'rot': 'Rotates the image clockwise. Range: 0 - 360.',
    'zoom': 'Scales the image. Range: 0.1 to 5.0.',
    'skew': 'Distorts geometry. Range: -2.0 to 2.0.',
    'fh': 'Mirrors horizontally.',
    'fv': 'Mirrors vertically.',
    'fb': 'Mirrors both.',
    'gray': 'Converts to Grayscale.',
    'neg': 'Inverts colors.',
    'log': 'Log Transform (Dark details).',
    'gam': 'Gamma Correction (0.1 - 5.0).',
    'bit': 'Bit Plane Slicing (0 - 7).',
    'slc': 'Intensity Slicing (Min - Max).',
    'heq': 'Histogram Equalization - Enhances contrast.',
    'box': 'Box Blur (3x3).',
    'pyr': 'Pyramidal Blur (5x5).',
    'cir': 'Circular Blur (5x5).',
    'con': 'Cone Blur (5x5).',
    'med': 'Median Filter - Removes noise.',
    'min': 'Min Filter - Darkens image.',
    'max': 'Max Filter - Brightens image.',
    'lap': 'Laplacian Edge Detection.',
    'sob': 'Sobel Edge Detection.',
    'ero': 'Erosion - Shrinks white regions.',
    'dil': 'Dilation - Expands white regions.',
    'stat': 'Calculates Min/Max intensity.',
    // NEW tools
    'noise': 'Add salt-and-pepper noise.',
    'open': 'Opening - Erosion then Dilation.',
    'close': 'Closing - Dilation then Erosion.',
    'cstr': 'Contrast Stretching.',
    'sobh': 'Sobel Horizontal edge detection.',
    'sobv': 'Sobel Vertical edge detection.',
    'thresh': 'Threshold-based segmentation.',
    'logedge': 'Laplacian of Gaussian edge detection.',
  };

  @override
  Widget build(BuildContext context) {
    final studio = context.watch<ToolboxProvider>();
    final hasImg = studio.state.bytes != null;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFF000000)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            // --- TOP BAR with Glassmorphism ---
            ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.08),
                        Colors.white.withValues(alpha: 0.03),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: const Border(
                      bottom: BorderSide(color: Colors.white12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Logo
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF00BCD4), Color(0xFF00ACC1)],
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.auto_fix_high,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            "TOOLBOX",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),
                      // Actions
                      Row(
                        children: [
                          // Undo/Redo Buttons
                          if (hasImg) ...[
                            _actionBtn(
                              Icons.undo_rounded,
                              "Undo",
                              studio.canUndo ? studio.undo : null,
                              enabled: studio.canUndo,
                            ),
                            _actionBtn(
                              Icons.redo_rounded,
                              "Redo",
                              studio.canRedo ? studio.redo : null,
                              enabled: studio.canRedo,
                            ),
                            Container(
                              width: 1,
                              height: 24,
                              margin: const EdgeInsets.symmetric(horizontal: 8),
                              color: Colors.white24,
                            ),
                          ],
                          // Dashboard Toggle
                          if (hasImg)
                            _actionBtn(
                              _isDashboard
                                  ? Icons.image
                                  : Icons.dashboard_rounded,
                              _isDashboard ? "Single View" : "Dashboard",
                              () {
                                setState(() => _isDashboard = !_isDashboard);
                                if (_isDashboard) studio.analyze();
                              },
                              highlighted: _isDashboard,
                            ),
                          _actionBtn(
                            Icons.add_photo_alternate_rounded,
                            "Open",
                            studio.import,
                          ),
                          if (hasImg)
                            _actionBtn(
                              Icons.save_alt_rounded,
                              "Save",
                              studio.saveImage,
                            ),
                          _actionBtn(
                            Icons.restart_alt_rounded,
                            "Reset",
                            studio.reset,
                          ),
                          _actionBtn(
                            Icons.help_outline_rounded,
                            "Help",
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const HelpScreen(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // --- MAIN CANVAS ---
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _CheckerPainter()),
                  ),

                  if (studio.state.bytes != null)
                    _isDashboard
                        ? _buildDashboard(studio) // NEW DASHBOARD
                        : InteractiveViewer(
                            transformationController: _viewCtrl,
                            minScale: 0.1,
                            maxScale: 10.0,
                            boundaryMargin: const EdgeInsets.all(
                              double.infinity,
                            ),
                            child: Center(
                              child: Container(
                                decoration: BoxDecoration(
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.5,
                                      ),
                                      blurRadius: 20,
                                    ),
                                  ],
                                ),
                                child: Image.memory(
                                  studio.state.bytes!,
                                  fit: BoxFit.contain,
                                  gaplessPlayback: true,
                                  filterQuality: FilterQuality.none,
                                ),
                              ),
                            ),
                          )
                  else
                    _buildEmptyState(studio.import),

                  if (studio.state.busy)
                    Container(
                      color: Colors.black54,
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: Colors.cyanAccent,
                        ),
                      ),
                    ),

                  if (hasImg && !_isDashboard)
                    Positioned(
                      right: 20,
                      bottom: 20,
                      child: FloatingActionButton.small(
                        backgroundColor: Colors.black54,
                        foregroundColor: Colors.white,
                        child: const Icon(Icons.center_focus_strong),
                        onPressed: () => _viewCtrl.value = Matrix4.identity(),
                      ),
                    ),

                  Positioned(
                    top: 20,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Text(
                        studio.state.msg,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // --- BOTTOM CONTROLS ---
            if (hasImg)
              Container(
                height: 185,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF1E293B).withValues(alpha: 0.95),
                      const Color(0xFF0F172A).withValues(alpha: 0.98),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  border: const Border(
                    top: BorderSide(color: Colors.white12, width: 1),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // History indicator
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.history, size: 14, color: Colors.white38),
                          const SizedBox(width: 6),
                          Text(
                            "Step ${studio.currentStep} of ${studio.historyCount}",
                            style: const TextStyle(
                              color: Colors.white38,
                              fontSize: 11,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.cyanAccent.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.cyanAccent.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Text(
                              studio.state.msg,
                              style: const TextStyle(
                                color: Colors.cyanAccent,
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        children: _buildTools(),
                      ),
                    ),
                    Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        border: Border(
                          top: BorderSide(
                            color: Colors.white.withValues(alpha: 0.05),
                          ),
                        ),
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _tab(0, "Geometry", Icons.transform),
                            _tab(1, "Color", Icons.palette),
                            _tab(2, "Filters", Icons.blur_on),
                            _tab(3, "Edge", Icons.border_style),
                            _tab(4, "Morpho", Icons.grain),
                            _tab(5, "Info", Icons.analytics),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  // --- DASHBOARD WIDGETS ---
  Widget _buildDashboard(ToolboxProvider studio) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(child: _panel("ORIGINAL", studio.state.original)),
                const SizedBox(width: 10),
                Expanded(child: _panel("ENHANCED", studio.state.bytes)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Row(
              children: [
                Expanded(child: _panel("DIFFERENCE", studio.state.diff)),
                const SizedBox(width: 10),
                Expanded(child: _histPanel(studio.state.hist)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _panel(String title, Uint8List? bytes) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black26,
        border: Border.all(color: Colors.white12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            color: Colors.white.withValues(alpha: 0.05),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: bytes != null
                ? Image.memory(
                    bytes,
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                  )
                : const Center(
                    child: Text(
                      "No Data",
                      style: TextStyle(color: Colors.white24),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _histPanel(List<int>? bins) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black26,
        border: Border.all(color: Colors.white12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            color: Colors.white.withValues(alpha: 0.05),
            child: const Text(
              "HISTOGRAM",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: bins != null
                  ? CustomPaint(painter: HistogramPainter(bins))
                  : const Center(
                      child: Text(
                        "Analyzing...",
                        style: TextStyle(color: Colors.white24),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET HELPERS ---
  Widget _buildEmptyState(VoidCallback onTap) {
    return Center(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 300,
          height: 200,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white10, width: 2),
            borderRadius: BorderRadius.circular(12),
            color: Colors.white.withValues(alpha: 0.02),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_photo_alternate_outlined,
                size: 48,
                color: Colors.white24,
              ),
              SizedBox(height: 16),
              Text(
                "Click to Open Image",
                style: TextStyle(color: Colors.white24, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Enhanced action button for top bar
  Widget _actionBtn(
    IconData icon,
    String tooltip,
    VoidCallback? onPressed, {
    bool enabled = true,
    bool highlighted = false,
  }) {
    return Tooltip(
      message: tooltip,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: highlighted
                    ? Colors.cyanAccent.withValues(alpha: 0.2)
                    : (enabled
                          ? Colors.white.withValues(alpha: 0.05)
                          : Colors.transparent),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: highlighted
                      ? Colors.cyanAccent.withValues(alpha: 0.5)
                      : Colors.white.withValues(alpha: enabled ? 0.1 : 0.05),
                ),
              ),
              child: Icon(
                icon,
                size: 20,
                color: highlighted
                    ? Colors.cyanAccent
                    : (enabled ? Colors.white70 : Colors.white24),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(int idx, String lbl, IconData ico) {
    bool active = _tabIndex == idx;
    return InkWell(
      onTap: () => setState(() => _tabIndex = idx),
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: active
              ? Colors.cyanAccent.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: active
              ? Border.all(color: Colors.cyanAccent.withValues(alpha: 0.3))
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              ico,
              color: active ? Colors.cyanAccent : Colors.grey,
              size: 18,
            ),
            const SizedBox(height: 2),
            Text(
              lbl,
              style: TextStyle(
                color: active ? Colors.white : Colors.grey,
                fontSize: 9,
                fontWeight: active ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildTools() {
    List<Widget> list = [];
    if (_tabIndex == 0) {
      list = [
        _toolBtn("Move", "move", Icons.open_with, ["X", "Y"]),
        _toolBtn("Rotate", "rot", Icons.rotate_right, ["Deg"]),
        _toolBtn("Zoom", "zoom", Icons.zoom_in, ["Factor"]),
        _toolBtn("Skew", "skew", Icons.call_missed, ["V"]),
        _toolBtn("Flip H", "fh", Icons.swap_horiz),
        _toolBtn("Flip V", "fv", Icons.swap_vert),
        _toolBtn("Flip All", "fb", Icons.import_export),
      ];
    } else if (_tabIndex == 1) {
      list = [
        _toolBtn("Gray", "gray", Icons.contrast),
        _toolBtn("Invert", "neg", Icons.invert_colors),
        _toolBtn("Log", "log", Icons.functions),
        _toolBtn("Gamma", "gam", Icons.ssid_chart, ["Val"]),
        _toolBtn("Bits", "bit", Icons.memory, ["Bit 0-7"]),
        _toolBtn("Slice", "slc", Icons.tune, ["Min", "Max"]),
        _toolBtn("Hist Eq", "heq", Icons.equalizer),
        _toolBtn("Contrast", "cstr", Icons.brightness_6),
        _toolBtn("Thresh", "thresh", Icons.tonality, ["Val"]),
      ];
    } else if (_tabIndex == 2) {
      list = [
        _toolBtn("Box", "box", Icons.grid_3x3),
        _toolBtn("Pyramid", "pyr", Icons.change_history),
        _toolBtn("Circular", "cir", Icons.circle_outlined),
        _toolBtn("Cone", "con", Icons.wifi_tethering),
        _toolBtn("Median", "med", Icons.filter_alt),
        _toolBtn("Min", "min", Icons.arrow_downward),
        _toolBtn("Max", "max", Icons.arrow_upward),
        _toolBtn("Noise", "noise", Icons.grain, ["Amount"]),
      ];
    } else if (_tabIndex == 3) {
      list = [
        _toolBtn("Laplacian", "lap", Icons.border_all),
        _toolBtn("Sobel", "sob", Icons.gradient),
        _toolBtn("Sobel H", "sobh", Icons.swap_horiz),
        _toolBtn("Sobel V", "sobv", Icons.swap_vert),
        _toolBtn("LoG Edge", "logedge", Icons.blur_circular),
      ];
    } else if (_tabIndex == 4) {
      list = [
        _toolBtn("Erode", "ero", Icons.remove_circle_outline),
        _toolBtn("Dilate", "dil", Icons.add_circle_outline),
        _toolBtn("Opening", "open", Icons.lock_open),
        _toolBtn("Closing", "close", Icons.lock),
      ];
    } else {
      list = [_toolBtn("Analyze", "stat", Icons.analytics)];
    }
    return list;
  }

  Widget _toolBtn(String lbl, String cmd, IconData ico, [List<String>? args]) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Tooltip(
        message: _toolInfo[cmd] ?? lbl,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 54,
              height: 54,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _run(cmd, args),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.08),
                          Colors.white.withValues(alpha: 0.03),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(ico, color: Colors.cyanAccent, size: 24),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              lbl,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _run(String cmd, List<String>? args) async {
    final studio = context.read<ToolboxProvider>();
    Map<String, dynamic> p = {};
    String info = _toolInfo[cmd] ?? "Apply Effect";

    // Show enhanced dialog based on command type
    var result = await showDialog<Map<String, dynamic>?>(
      context: context,
      builder: (c) => _EnhancedToolDialog(
        command: cmd,
        title: _getToolTitle(cmd),
        description: info,
        icon: _getToolIcon(cmd),
        args: args ?? [],
      ),
    );

    if (result == null) return;
    p = result;

    studio.run(cmd, p);
    if (_isDashboard) {
      Future.delayed(const Duration(milliseconds: 100), () => studio.analyze());
    }
  }

  String _getToolTitle(String cmd) {
    const titles = {
      'move': 'Move / Translate',
      'rot': 'Rotate Image',
      'zoom': 'Zoom / Scale',
      'skew': 'Skew / Shear',
      'fh': 'Flip Horizontal',
      'fv': 'Flip Vertical',
      'fb': 'Flip Both Axes',
      'gray': 'Convert to Grayscale',
      'neg': 'Negative / Invert',
      'log': 'Log Transform',
      'gam': 'Gamma Correction',
      'bit': 'Bit Plane Slicing',
      'slc': 'Gray Level Slicing',
      'heq': 'Histogram Equalization',
      'box': 'Box Blur Filter',
      'pyr': 'Pyramidal Filter',
      'cir': 'Circular Filter',
      'con': 'Cone Filter',
      'med': 'Median Filter',
      'min': 'Minimum Filter',
      'max': 'Maximum Filter',
      'lap': 'Laplacian Edge Detection',
      'sob': 'Sobel Edge Detection',
      'ero': 'Erosion',
      'dil': 'Dilation',
      'stat': 'Analyze Image',
    };
    return titles[cmd] ?? cmd.toUpperCase();
  }

  IconData _getToolIcon(String cmd) {
    const icons = {
      'move': Icons.open_with,
      'rot': Icons.rotate_right,
      'zoom': Icons.zoom_in,
      'skew': Icons.call_missed,
      'fh': Icons.swap_horiz,
      'fv': Icons.swap_vert,
      'fb': Icons.import_export,
      'gray': Icons.contrast,
      'neg': Icons.invert_colors,
      'log': Icons.functions,
      'gam': Icons.ssid_chart,
      'bit': Icons.memory,
      'slc': Icons.tune,
      'heq': Icons.equalizer,
      'box': Icons.grid_3x3,
      'pyr': Icons.change_history,
      'cir': Icons.circle_outlined,
      'con': Icons.wifi_tethering,
      'med': Icons.filter_alt,
      'min': Icons.arrow_downward,
      'max': Icons.arrow_upward,
      'lap': Icons.border_all,
      'sob': Icons.gradient,
      'ero': Icons.remove_circle_outline,
      'dil': Icons.add_circle_outline,
      'stat': Icons.analytics,
    };
    return icons[cmd] ?? Icons.auto_fix_high;
  }
}

/// Enhanced tool dialog with sliders, presets, and better styling
class _EnhancedToolDialog extends StatefulWidget {
  final String command;
  final String title;
  final String description;
  final IconData icon;
  final List<String> args;

  const _EnhancedToolDialog({
    required this.command,
    required this.title,
    required this.description,
    required this.icon,
    required this.args,
  });

  @override
  State<_EnhancedToolDialog> createState() => _EnhancedToolDialogState();
}

class _EnhancedToolDialogState extends State<_EnhancedToolDialog> {
  // Slider values
  double _rotValue = 0;
  double _zoomValue = 1.0;
  double _skewValue = 0;
  double _gammaValue = 1.0;
  int _bitValue = 7;
  double _moveX = 0;
  double _moveY = 0;
  double _sliceMin = 100;
  double _sliceMax = 200;
  // NEW slider values
  double _threshValue = 128;
  double _noiseAmount = 5;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 380,
        constraints: const BoxConstraints(maxHeight: 500),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [const Color(0xFF1E293B), const Color(0xFF0F172A)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.5),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF00BCD4), Color(0xFF00838F)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(widget.icon, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.description,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white54),
                  ),
                ],
              ),
            ),

            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: _buildContent(),
              ),
            ),

            // Actions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.2),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  if (widget.args.isNotEmpty)
                    TextButton.icon(
                      onPressed: _resetValues,
                      icon: const Icon(Icons.restart_alt, size: 18),
                      label: const Text("Reset"),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white54,
                      ),
                    ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "Cancel",
                      style: TextStyle(color: Colors.white54),
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed: _applyEffect,
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text("Apply"),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.cyanAccent,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    switch (widget.command) {
      case 'rot':
        return _buildRotateContent();
      case 'zoom':
        return _buildZoomContent();
      case 'skew':
        return _buildSkewContent();
      case 'move':
        return _buildMoveContent();
      case 'gam':
        return _buildGammaContent();
      case 'bit':
        return _buildBitPlaneContent();
      case 'slc':
        return _buildSliceContent();
      case 'thresh':
        return _buildThresholdContent();
      case 'noise':
        return _buildNoiseContent();
      default:
        return _buildSimpleContent();
    }
  }

  Widget _buildRotateContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildValueDisplay("Angle", "${_rotValue.toInt()}°"),
        const SizedBox(height: 12),
        _buildSlider(
          value: _rotValue,
          min: 0,
          max: 360,
          divisions: 72,
          onChanged: (v) => setState(() => _rotValue = v),
        ),
        const SizedBox(height: 20),
        _buildPresets("Quick Presets", [
          _PresetButton("90°", () => setState(() => _rotValue = 90)),
          _PresetButton("180°", () => setState(() => _rotValue = 180)),
          _PresetButton("270°", () => setState(() => _rotValue = 270)),
          _PresetButton("-45°", () => setState(() => _rotValue = 315)),
        ]),
      ],
    );
  }

  Widget _buildZoomContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildValueDisplay("Scale Factor", "${_zoomValue.toStringAsFixed(2)}x"),
        const SizedBox(height: 12),
        _buildSlider(
          value: _zoomValue,
          min: 0.1,
          max: 5.0,
          divisions: 49,
          onChanged: (v) => setState(() => _zoomValue = v),
        ),
        const SizedBox(height: 20),
        _buildPresets("Quick Presets", [
          _PresetButton("0.5x", () => setState(() => _zoomValue = 0.5)),
          _PresetButton("1x", () => setState(() => _zoomValue = 1.0)),
          _PresetButton("2x", () => setState(() => _zoomValue = 2.0)),
          _PresetButton("3x", () => setState(() => _zoomValue = 3.0)),
        ]),
      ],
    );
  }

  Widget _buildSkewContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildValueDisplay("Skew Value", _skewValue.toStringAsFixed(2)),
        const SizedBox(height: 12),
        _buildSlider(
          value: _skewValue,
          min: -2.0,
          max: 2.0,
          divisions: 40,
          onChanged: (v) => setState(() => _skewValue = v),
        ),
        const SizedBox(height: 20),
        _buildPresets("Quick Presets", [
          _PresetButton("-1.0", () => setState(() => _skewValue = -1.0)),
          _PresetButton("-0.5", () => setState(() => _skewValue = -0.5)),
          _PresetButton("0.5", () => setState(() => _skewValue = 0.5)),
          _PresetButton("1.0", () => setState(() => _skewValue = 1.0)),
        ]),
      ],
    );
  }

  Widget _buildMoveContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildValueDisplay("X Offset", "${_moveX.toInt()} px"),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildValueDisplay("Y Offset", "${_moveY.toInt()} px"),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          "Horizontal (X)",
          style: TextStyle(color: Colors.white54, fontSize: 12),
        ),
        const SizedBox(height: 8),
        _buildSlider(
          value: _moveX,
          min: -500,
          max: 500,
          divisions: 100,
          onChanged: (v) => setState(() => _moveX = v),
        ),
        const SizedBox(height: 16),
        const Text(
          "Vertical (Y)",
          style: TextStyle(color: Colors.white54, fontSize: 12),
        ),
        const SizedBox(height: 8),
        _buildSlider(
          value: _moveY,
          min: -500,
          max: 500,
          divisions: 100,
          onChanged: (v) => setState(() => _moveY = v),
        ),
      ],
    );
  }

  Widget _buildGammaContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildValueDisplay("Gamma Value", _gammaValue.toStringAsFixed(2)),
        const SizedBox(height: 12),
        _buildSlider(
          value: _gammaValue,
          min: 0.1,
          max: 5.0,
          divisions: 49,
          onChanged: (v) => setState(() => _gammaValue = v),
        ),
        const SizedBox(height: 12),
        Text(
          _gammaValue < 1
              ? "← Darker (shadows)"
              : (_gammaValue > 1 ? "Brighter (highlights) →" : "Neutral"),
          style: TextStyle(
            color: Colors.cyanAccent.withValues(alpha: 0.7),
            fontSize: 11,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        _buildPresets("Quick Presets", [
          _PresetButton("0.5", () => setState(() => _gammaValue = 0.5)),
          _PresetButton("1.0", () => setState(() => _gammaValue = 1.0)),
          _PresetButton("1.5", () => setState(() => _gammaValue = 1.5)),
          _PresetButton("2.2", () => setState(() => _gammaValue = 2.2)),
        ]),
      ],
    );
  }

  Widget _buildBitPlaneContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildValueDisplay(
          "Bit Plane",
          "Bit $_bitValue (${_bitValue == 7
              ? 'MSB'
              : _bitValue == 0
              ? 'LSB'
              : ''})",
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(
            8,
            (i) => ChoiceChip(
              label: Text("${7 - i}"),
              selected: _bitValue == 7 - i,
              onSelected: (s) => setState(() => _bitValue = 7 - i),
              selectedColor: Colors.cyanAccent,
              labelStyle: TextStyle(
                color: _bitValue == 7 - i ? Colors.black : Colors.white70,
                fontWeight: FontWeight.bold,
              ),
              backgroundColor: Colors.white.withValues(alpha: 0.1),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline,
                color: Colors.cyanAccent,
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "Bit 7 (MSB) contains most detail. Lower bits contain noise/fine detail.",
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSliceContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _buildValueDisplay("Min", "${_sliceMin.toInt()}")),
            const SizedBox(width: 16),
            Expanded(child: _buildValueDisplay("Max", "${_sliceMax.toInt()}")),
          ],
        ),
        const SizedBox(height: 16),
        RangeSlider(
          values: RangeValues(_sliceMin, _sliceMax),
          min: 0,
          max: 255,
          divisions: 255,
          activeColor: Colors.cyanAccent,
          inactiveColor: Colors.white.withValues(alpha: 0.2),
          onChanged: (v) => setState(() {
            _sliceMin = v.start;
            _sliceMax = v.end;
          }),
        ),
        const SizedBox(height: 12),
        Container(
          height: 30,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: List.generate(256, (i) {
                bool inRange = i >= _sliceMin && i <= _sliceMax;
                return inRange ? Colors.white : Colors.black;
              }),
            ),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.white24),
          ),
        ),
      ],
    );
  }

  Widget _buildThresholdContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildValueDisplay("Threshold", "${_threshValue.toInt()}"),
        const SizedBox(height: 12),
        _buildSlider(
          value: _threshValue,
          min: 0,
          max: 255,
          divisions: 255,
          onChanged: (v) => setState(() => _threshValue = v),
        ),
        const SizedBox(height: 20),
        _buildPresets("Quick Presets", [
          _PresetButton("64", () => setState(() => _threshValue = 64)),
          _PresetButton("128", () => setState(() => _threshValue = 128)),
          _PresetButton("192", () => setState(() => _threshValue = 192)),
        ]),
      ],
    );
  }

  Widget _buildNoiseContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildValueDisplay("Noise Amount", "${_noiseAmount.toInt()}%"),
        const SizedBox(height: 12),
        _buildSlider(
          value: _noiseAmount,
          min: 1,
          max: 50,
          divisions: 49,
          onChanged: (v) => setState(() => _noiseAmount = v),
        ),
        const SizedBox(height: 20),
        _buildPresets("Quick Presets", [
          _PresetButton("5%", () => setState(() => _noiseAmount = 5)),
          _PresetButton("10%", () => setState(() => _noiseAmount = 10)),
          _PresetButton("20%", () => setState(() => _noiseAmount = 20)),
          _PresetButton("30%", () => setState(() => _noiseAmount = 30)),
        ]),
      ],
    );
  }

  Widget _buildSimpleContent() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Icons.auto_fix_high,
            color: Colors.cyanAccent.withValues(alpha: 0.5),
            size: 40,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              "Click Apply to process the image with ${widget.title}.",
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

  Widget _buildValueDisplay(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.cyanAccent,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlider({
    required double value,
    required double min,
    required double max,
    int? divisions,
    required ValueChanged<double> onChanged,
  }) {
    return SliderTheme(
      data: SliderThemeData(
        activeTrackColor: Colors.cyanAccent,
        inactiveTrackColor: Colors.white.withValues(alpha: 0.2),
        thumbColor: Colors.cyanAccent,
        overlayColor: Colors.cyanAccent.withValues(alpha: 0.2),
        trackHeight: 6,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
      ),
      child: Slider(
        value: value,
        min: min,
        max: max,
        divisions: divisions,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildPresets(String title, List<_PresetButton> presets) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.5),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: presets
              .map(
                (p) => OutlinedButton(
                  onPressed: p.onTap,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.cyanAccent,
                    side: BorderSide(
                      color: Colors.cyanAccent.withValues(alpha: 0.5),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  child: Text(p.label),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  void _resetValues() {
    setState(() {
      _rotValue = 0;
      _zoomValue = 1.0;
      _skewValue = 0;
      _gammaValue = 1.0;
      _bitValue = 7;
      _moveX = 0;
      _moveY = 0;
      _sliceMin = 100;
      _sliceMax = 200;
    });
  }

  void _applyEffect() {
    Map<String, dynamic> result = {};

    switch (widget.command) {
      case 'rot':
        result['a'] = _rotValue.toInt();
        break;
      case 'zoom':
        result['f'] = _zoomValue;
        break;
      case 'skew':
        result['s'] = _skewValue;
        break;
      case 'move':
        result['x'] = _moveX.toInt();
        result['y'] = _moveY.toInt();
        break;
      case 'gam':
        result['g'] = _gammaValue;
        break;
      case 'bit':
        result['b'] = _bitValue;
        break;
      case 'slc':
        result['min'] = _sliceMin.toInt();
        result['max'] = _sliceMax.toInt();
        break;
      case 'thresh':
        result['t'] = _threshValue.toInt();
        break;
      case 'noise':
        result['amount'] = _noiseAmount.toInt();
        break;
    }

    Navigator.pop(context, result);
  }
}

class _PresetButton {
  final String label;
  final VoidCallback onTap;
  _PresetButton(this.label, this.onTap);
}

class _CheckerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white.withValues(alpha: 0.03);
    for (double y = 0; y < size.height; y += 20) {
      for (double x = 0; x < size.width; x += 20) {
        if ((x / 20).floor() % 2 == (y / 20).floor() % 2) {
          canvas.drawRect(Rect.fromLTWH(x, y, 20, 20), p);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class HistogramPainter extends CustomPainter {
  final List<int> bins;
  HistogramPainter(this.bins);
  @override
  void paint(Canvas canvas, Size size) {
    if (bins.isEmpty) return;
    final paint = Paint()
      ..color = Colors.cyanAccent
      ..style = PaintingStyle.fill;
    int maxVal = bins.reduce((curr, next) => curr > next ? curr : next);
    if (maxVal == 0) maxVal = 1;
    double barWidth = size.width / 256;
    for (int i = 0; i < 256; i++) {
      double h = (bins[i] / maxVal) * size.height;
      canvas.drawRect(
        Rect.fromLTWH(i * barWidth, size.height - h, barWidth, h),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}
