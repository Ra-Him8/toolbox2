import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/toolbox_provider.dart';

class ToolboxScreen extends StatefulWidget {
  const ToolboxScreen({super.key});
  @override
  State<ToolboxScreen> createState() => _ToolboxScreenState();
}

class _ToolboxScreenState extends State<ToolboxScreen> {
  int _tabIndex = 0;
  final TransformationController _viewCtrl = TransformationController();

  // --- Tool Descriptions (Now with RANGES) ---
  final Map<String, String> _toolInfo = {
    // Geometry
    'move': 'Shifts the image position. Input X and Y pixels (e.g. 50, -20).',
    'rot': 'Rotates the image clockwise. Range: 0 - 360 degrees.',
    'zoom': 'Scales the image. Range: 0.1 to 5.0 (1.0 is original size).',
    'skew': 'Distorts the image geometry. Range: -2.0 to 2.0 (0.0 is normal).',
    'fh': 'Mirrors the image horizontally (Left <-> Right).',
    'fv': 'Mirrors the image vertically (Top <-> Bottom).',
    'fb': 'Mirrors both axes (Rotates 180 degrees).',

    // Color & Transformations
    'gray': 'Converts colors to Grayscale (Luminance).',
    'neg': 'Inverts all colors (255 - value). White becomes Black.',
    'log': 'Logarithmic Transform. Reveals details in dark/shadow areas.',
    'gam': 'Gamma Correction. Range: 0.1 to 5.0.\n• < 1.0: Brighter\n• > 1.0: Darker',
    'bit': 'Bit Plane Slicing. Range: 0 - 7.\n• 7: Structure\n• 0: Noise',
    'slc': 'Intensity Slicing. Range: 0 - 255 (Min/Max intensity).',

    // Smoothing / Blur
    'box': 'Box Blur (3x3). Averages pixels to remove noise.',
    'pyr': 'Pyramidal Blur (5x5). Soft Gaussian-like smoothing.',
    'cir': 'Circular Blur (5x5). Simulates out-of-focus lens.',
    'con': 'Cone Blur (5x5). Preserves some center details.',

    // Info
    'stat': 'Calculates Min and Max pixel intensity (0-255).',
  };

  @override
  Widget build(BuildContext context) {
    final studio = context.watch<ToolboxProvider>();
    final hasImg = studio.state.raw != null;

    return Scaffold(
      // Gradient Background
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
            // --- TOP BAR ---
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              color: Colors.black26,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("TOOLBOX", style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, letterSpacing: 3)),
                  Row(
                    children: [
                      _iconBtn(Icons.add_a_photo, "Open", studio.import),
                      const SizedBox(width: 10),
                      _iconBtn(Icons.restart_alt, "Reset", studio.reset),
                    ],
                  )
                ],
              ),
            ),

            // --- MAIN CANVAS ---
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // 1. Checkerboard
                  Positioned.fill(child: CustomPaint(painter: _CheckerPainter())),

                  // 2. Image
                  if (studio.state.bytes != null)
                    InteractiveViewer(
                      transformationController: _viewCtrl,
                      minScale: 0.1, maxScale: 10.0,
                      boundaryMargin: const EdgeInsets.all(double.infinity),
                      child: Center(
                        child: Container(
                          decoration: BoxDecoration(boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20)]),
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

                  // 3. Loader
                  if (studio.state.busy)
                    Container(
                      color: Colors.black54,
                      child: const Center(child: CircularProgressIndicator(color: Colors.cyanAccent)),
                    ),

                  // 4. Reset View Button
                  if (hasImg)
                    Positioned(
                      right: 20, bottom: 20,
                      child: FloatingActionButton.small(
                        backgroundColor: Colors.black54,
                        foregroundColor: Colors.white,
                        tooltip: "Reset View",
                        child: const Icon(Icons.center_focus_strong),
                        onPressed: () => _viewCtrl.value = Matrix4.identity(),
                      ),
                    ),

                  // 5. Status Pill
                  Positioned(
                    top: 20,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white12)
                      ),
                      child: Text(studio.state.msg, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    ),
                  )
                ],
              ),
            ),

            // --- BOTTOM CONTROLS ---
            if (hasImg)
              Container(
                height: 160,
                decoration: const BoxDecoration(
                  color: Color(0xFF1E293B),
                  border: Border(top: BorderSide(color: Colors.white10)),
                ),
                child: Column(
                  children: [
                    // Tools Scroll View
                    Expanded(
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                        children: _buildTools(),
                      ),
                    ),
                    // Tabs Row
                    Container(
                      height: 50,
                      color: const Color(0xFF0F172A),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _tab(0, "Geometry", Icons.transform),
                          _tab(1, "Color", Icons.palette),
                          _tab(2, "Filters", Icons.blur_on),
                          _tab(3, "Info", Icons.analytics),
                        ],
                      ),
                    )
                  ],
                ),
              )
          ],
        ),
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
          width: 300, height: 200,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white10, width: 2),
            borderRadius: BorderRadius.circular(12),
            color: Colors.white.withOpacity(0.02),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.add_photo_alternate_outlined, size: 48, color: Colors.white24),
              SizedBox(height: 16),
              Text("Click to Open Image", style: TextStyle(color: Colors.white24, fontSize: 16)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _iconBtn(IconData icon, String tooltip, VoidCallback tap) {
    return IconButton(
      icon: Icon(icon),
      onPressed: tap,
      tooltip: tooltip,
      style: IconButton.styleFrom(foregroundColor: Colors.white70),
    );
  }

  Widget _tab(int idx, String lbl, IconData ico) {
    bool active = _tabIndex == idx;
    return InkWell(
      onTap: () => setState(() => _tabIndex = idx),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(ico, color: active ? Colors.cyanAccent : Colors.grey, size: 20),
            const SizedBox(height: 4),
            Text(lbl, style: TextStyle(color: active ? Colors.white : Colors.grey, fontSize: 10, fontWeight: FontWeight.bold))
          ],
        ),
      ),
    );
  }

  List<Widget> _buildTools() {
    List<Widget> list = [];

    // 1. GEOMETRY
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
    }
    // 2. COLOR
    else if (_tabIndex == 1) {
      list = [
        _toolBtn("Gray", "gray", Icons.contrast),
        _toolBtn("Invert", "neg", Icons.invert_colors),
        _toolBtn("Log", "log", Icons.functions),
        _toolBtn("Gamma", "gam", Icons.ssid_chart, ["Val"]),
        _toolBtn("Bits", "bit", Icons.memory, ["Bit 0-7"]),
        _toolBtn("Slice", "slc", Icons.tune, ["Min", "Max"]),
      ];
    }
    // 3. FILTERS
    else if (_tabIndex == 2) {
      list = [
        _toolBtn("Box", "box", Icons.grid_3x3),
        _toolBtn("Pyramid", "pyr", Icons.change_history),
        _toolBtn("Circular", "cir", Icons.circle_outlined),
        _toolBtn("Cone", "con", Icons.wifi_tethering),
      ];
    }
    // 4. INFO
    else {
      list = [_toolBtn("Analyze", "stat", Icons.analytics)];
    }
    return list;
  }

  Widget _toolBtn(String lbl, String cmd, IconData ico, [List<String>? args]) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          SizedBox(
            width: 50, height: 50,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.zero,
                side: BorderSide(color: Colors.white.withOpacity(0.1)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                backgroundColor: Colors.white.withOpacity(0.05),
              ),
              onPressed: () => _run(cmd, args),
              child: Icon(ico, color: Colors.cyanAccent, size: 22),
            ),
          ),
          const SizedBox(height: 8),
          Text(lbl, style: const TextStyle(color: Colors.white70, fontSize: 11)),
        ],
      ),
    );
  }

  // --- ACTION HANDLER ---
  void _run(String cmd, List<String>? args) async {
    final studio = context.read<ToolboxProvider>();
    Map<String, dynamic> p = {};
    String info = _toolInfo[cmd] ?? "Apply Effect";

    // 1. Show Description + Inputs (if any)
    if (args != null) {
      var vals = await showDialog<List<String>>(context: context, builder: (c) => _InputDialog(cmd, info, args));
      if (vals == null) return;

      if (cmd == "move") { p['x']=int.parse(vals[0]); p['y']=int.parse(vals[1]); }
      if (cmd == "rot") p['a']=int.tryParse(vals[0])??0;
      if (cmd == "zoom") p['f']=double.tryParse(vals[0])??1.0;
      if (cmd == "skew") p['s']=double.tryParse(vals[0])??0.0;
      if (cmd == "gam") p['g']=double.tryParse(vals[0])??1.0;
      if (cmd == "bit") p['b']=int.tryParse(vals[0])??7;
      if (cmd == "slc") { p['min']=int.tryParse(vals[0])??100; p['max']=int.tryParse(vals[1])??200; }
    } else {
      // 2. Show Description Only (Confirmation)
      bool? ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
        backgroundColor: const Color(0xFF252526),
        title: Text(cmd.toUpperCase(), style: const TextStyle(color: Colors.cyanAccent)),
        content: Text(info, style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: ()=>Navigator.pop(c, false), child: const Text("Cancel", style: TextStyle(color: Colors.grey))),
          FilledButton(onPressed: ()=>Navigator.pop(c, true), style: FilledButton.styleFrom(backgroundColor: Colors.cyanAccent, foregroundColor: Colors.black), child: const Text("Apply")),
        ],
      ));
      if (ok != true) return;
    }

    studio.run(cmd, p);
  }
}

// --- HELPER: Input Dialog ---
class _InputDialog extends StatelessWidget {
  final String title; final String desc; final List<String> labels;
  _InputDialog(this.title, this.desc, this.labels);
  final List<TextEditingController> _cs = [];

  @override
  Widget build(BuildContext context) {
    for(var _ in labels) _cs.add(TextEditingController());
    return AlertDialog(
      backgroundColor: const Color(0xFF252526),
      title: Text(title.toUpperCase(), style: const TextStyle(color: Colors.cyanAccent)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(desc, style: const TextStyle(color: Colors.white54, fontSize: 13)),
          const SizedBox(height: 15),
          ...List.generate(labels.length, (i) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TextField(
              controller: _cs[i],
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: labels[i],
                filled: true, fillColor: Colors.black12,
                labelStyle: const TextStyle(color: Colors.grey),
                border: const OutlineInputBorder(),
                focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.cyanAccent)),
              ),
              keyboardType: TextInputType.number,
            ),
          ))
        ],
      ),
      actions: [
        TextButton(onPressed: ()=>Navigator.pop(context), child: const Text("Cancel", style: TextStyle(color: Colors.grey))),
        FilledButton(onPressed: ()=>Navigator.pop(context, _cs.map((c)=>c.text).toList()), style: FilledButton.styleFrom(backgroundColor: Colors.cyanAccent, foregroundColor: Colors.black), child: const Text("Run")),
      ],
    );
  }
}

class _CheckerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white.withOpacity(0.03);
    for(double y=0; y<size.height; y+=20) {
      for(double x=0; x<size.width; x+=20) {
        if ((x/20).floor()%2 == (y/20).floor()%2) canvas.drawRect(Rect.fromLTWH(x,y,20,20), p);
      }
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}