import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'main.dart';

class ReelTemplate {
  final String title, subtitle, filter, effect, ratio;
  final double speed;
  final bool isPro;
  const ReelTemplate({
    required this.title,
    required this.subtitle,
    required this.filter,
    required this.effect,
    required this.speed,
    required this.ratio,
    this.isPro = false,
  });
}

const List<ReelTemplate> kTemplates = [
  ReelTemplate(title: 'Velocity Beat', subtitle: '9:16 • 1.5x + Beat Zoom', filter: 'Cyberpunk', effect: 'Beat Zoom', speed: 1.5, ratio: '9:16', isPro: true),
  ReelTemplate(title: '90s Retro VHS', subtitle: '9:16 • Vintage + VHS', filter: 'Vintage', effect: 'VHS 90s', speed: 1.0, ratio: '9:16', isPro: true),
  ReelTemplate(title: 'Golden Hour', subtitle: '9:16 • Warm + 0.75x', filter: 'Golden Hour', effect: 'Warm Glow', speed: 0.75, ratio: '9:16'),
  ReelTemplate(title: 'Moody Cinema', subtitle: '16:9 • Moody + Vignette', filter: 'Moody Dark', effect: 'Vignette', speed: 1.0, ratio: '16:9'),
];

class CaptionItem {
  final String id;
  String text;
  final Duration start, end;
  CaptionItem({required this.id, required this.text, required this.start, required this.end});
}

class ClipSegmentItem {
  String id, path, transitionName;
  Duration startTime, endTime;
  List<Uint8List> thumbnails;
  ClipSegmentItem({required this.id, required this.path, required this.startTime, required this.endTime, this.transitionName = 'None', this.thumbnails = const []});
}

class OverlayItem {
  String id, type, content, fontName, stylePreset;
  double size;
  Offset offset;
  OverlayItem({required this.id, required this.type, required this.content, this.fontName = 'Bebas Neue', this.stylePreset = 'Viral Yellow', this.size = 30, this.offset = const Offset(70, 120)});
}

class SmartMaskClipper extends CustomClipper<Path> {
  final String maskType;
  final double sizeFactor;
  final bool invert;
  SmartMaskClipper({required this.maskType, required this.sizeFactor, required this.invert});

  @override
  Path getClip(Size size) {
    final p = Path();
    final w = size.width, h = size.height, cx = w / 2, cy = h / 2;
    if (maskType == 'Circle') {
      p.addOval(Rect.fromCircle(center: Offset(cx, cy), radius: (math.min(w, h) / 2) * sizeFactor));
    } else if (maskType == 'Rectangle') {
      p.addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, cy), width: w * sizeFactor, height: h * sizeFactor), const Radius.circular(16)));
    } else if (maskType == 'Split') {
      p.addRect(Rect.fromLTWH(0, 0, w * sizeFactor, h));
    } else if (maskType == 'Heart') {
      final s = (math.min(w, h) / 200) * sizeFactor;
      p.moveTo(cx, cy + 40 * s);
      p.cubicTo(cx - 100 * s, cy - 60 * s, cx - 100 * s, cy - 130 * s, cx, cy - 50 * s);
      p.cubicTo(cx + 100 * s, cy - 130 * s, cx + 100 * s, cy - 60 * s, cx, cy + 40 * s);
    } else if (maskType == 'Star') {
      final outer = (math.min(w, h) / 2) * sizeFactor, inner = outer * 0.45;
      for (int i = 0; i < 10; i++) {
        final r = i.isEven ? outer : inner;
        final a = (i * math.pi / 5) - math.pi / 2;
        if (i == 0) p.moveTo(cx + r * math.cos(a), cy + r * math.sin(a));
        else p.lineTo(cx + r * math.cos(a), cy + r * math.sin(a));
      }
      p.close();
    } else {
      p.addRect(Rect.fromLTWH(0, 0, w, h));
    }
    return (invert && maskType != 'None') ? Path.combine(PathOperation.difference, Path()..addRect(Rect.fromLTWH(0, 0, w, h)), p) : p;
  }

  @override
  bool shouldReclip(covariant SmartMaskClipper o) => o.maskType != maskType || o.sizeFactor != sizeFactor || o.invert != invert;
}

// ================= WHITE + BLACK HOME SCREEN =================
class CutAuraHomeScreen extends StatefulWidget {
  const CutAuraHomeScreen({super.key});
  @override
  State<CutAuraHomeScreen> createState() => _CutAuraHomeScreenState();
}

class _CutAuraHomeScreenState extends State<CutAuraHomeScreen> {
  int _navIdx = 0;

  void _goEditor({ReelTemplate? tpl, String action = 'none', String openTab = ''}) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => CutAuraEditorScreen(initialTemplate: tpl, initialAction: action, initialTab: openTab)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(children: [
          Container(width: 32, height: 32, decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(9)), child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 22)),
          const SizedBox(width: 9),
          const Text('CutAura', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 20)),
        ]),
        actions: [
          GestureDetector(
            onTap: () => setState(() => _navIdx = 3),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(16)),
              child: const Center(child: Text('PRO ₹29', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11.5))),
            ),
          ),
        ],
      ),
      body: _navIdx == 0 ? _homeBody() : (_navIdx == 1 ? _templatesBody() : (_navIdx == 2 ? _studioBody() : _proBody())),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.black45,
        currentIndex: _navIdx,
        onTap: (i) => setState(() => _navIdx = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.cut), label: 'Edit'),
          BottomNavigationBarItem(icon: Icon(Icons.auto_awesome_mosaic), label: 'Templates'),
          BottomNavigationBarItem(icon: Icon(Icons.auto_fix_high), label: 'AI Studio'),
          BottomNavigationBarItem(icon: Icon(Icons.workspace_premium), label: 'PRO ₹29'),
        ],
      ),
    );
  }

  Widget _homeBody() => ListView(padding: const EdgeInsets.all(16), children: [
    Row(children: [
      Expanded(
        flex: 6,
        child: GestureDetector(
          onTap: () => _goEditor(action: 'pick_video'),
          child: Container(
            height: 124,
            decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(20)),
            child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              CircleAvatar(radius: 20, backgroundColor: Colors.white, child: Icon(Icons.add, color: Colors.black, size: 26)),
              SizedBox(height: 8),
              Text('New video', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ]),
          ),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        flex: 4,
        child: GestureDetector(
          onTap: () => _goEditor(action: 'pick_photos'),
          child: Container(
            height: 124,
            decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.black, width: 1.5)),
            child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.photo_library, color: Colors.black, size: 28),
              SizedBox(height: 8),
              Text('Photo Reels', style: TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.bold)),
            ]),
          ),
        ),
      ),
    ]),
    const SizedBox(height: 18),
    GridView.count(
      crossAxisCount: 4, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisSpacing: 8, mainAxisSpacing: 12,
      children: [
        _tTile(Icons.tune, 'Adjust & HSL', 'NEW', () => _goEditor(action: 'pick_video', openTab: 'Color')),
        _tTile(Icons.subtitles, 'Captions', null, () => _goEditor(action: 'pick_video', openTab: 'Captions')),
        _tTile(Icons.music_note, 'Beat Sync', 'PRO', () => _goEditor(action: 'pick_video', openTab: 'Beats')),
        _tTile(Icons.record_voice_over, 'Voice FX', null, () => _goEditor(action: 'pick_video', openTab: 'Voice FX')),
        _tTile(Icons.auto_fix_high, 'AI Cutout', null, () => _goEditor(action: 'pick_video', openTab: 'Cutout')),
        _tTile(Icons.center_focus_strong, 'Masking', null, () => _goEditor(action: 'pick_video', openTab: 'Mask')),
        _tTile(Icons.face, 'Retouch', null, () => _goEditor(action: 'pick_video', openTab: 'Retouch')),
        _tTile(Icons.hd, '4K 60fps', null, () => _goEditor(action: 'pick_video', openTab: 'Export')),
      ],
    ),
    const SizedBox(height: 22),
    const Text('Projects', style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    GestureDetector(
      onTap: () => _goEditor(action: 'pick_video'),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 28),
        decoration: BoxDecoration(color: const Color(0xFFF6F7F9), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.black12)),
        child: const Column(children: [
          Icon(Icons.video_call_outlined, size: 42, color: Colors.black54),
          SizedBox(height: 6),
          Text('Tap to start your CutAura edit', style: TextStyle(color: Colors.black87, fontSize: 13, fontWeight: FontWeight.w500)),
        ]),
      ),
    ),
  ]);

  Widget _tTile(IconData icon, String label, String? b, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Stack(clipBehavior: Clip.none, children: [
        Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.black12)), child: Icon(icon, color: Colors.black, size: 21)),
        if (b != null) Positioned(top: -4, right: -6, child: Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1), decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(6)), child: Text(b, style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)))),
      ]),
      const SizedBox(height: 5),
      Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, color: Colors.black, fontWeight: FontWeight.w600)),
    ]),
  );

  Widget _templatesBody() => GridView.builder(
    padding: const EdgeInsets.all(16),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.9),
    itemCount: kTemplates.length,
    itemBuilder: (_, i) {
      final t = kTemplates[i];
      return GestureDetector(
        onTap: () => _goEditor(tpl: t, action: 'pick_video'),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: i.isEven ? Colors.black : const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.black)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Icon(Icons.play_circle_fill, color: i.isEven ? Colors.white : Colors.black, size: 28),
              if (t.isPro) Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: i.isEven ? Colors.white : Colors.black, borderRadius: BorderRadius.circular(8)), child: Text('PRO', style: TextStyle(color: i.isEven ? Colors.black : Colors.white, fontSize: 9.5, fontWeight: FontWeight.bold))),
            ]),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.title, style: TextStyle(color: i.isEven ? Colors.white : Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
              Text(t.subtitle, style: TextStyle(color: i.isEven ? Colors.white70 : Colors.black54, fontSize: 10.5)),
            ]),
          ]),
        ),
      );
    },
  );

  Widget _studioBody() => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('CutAura Pro AI Studio', style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    _labTile(Icons.tune, 'Pro Adjust & HSL Studio', 'Smart Auto-Adjust, Color Match, Clarity, Sharpen & HSL', () => _goEditor(action: 'pick_video', openTab: 'Color')),
    _labTile(Icons.subtitles, 'AI Auto-Captions', 'Synced word-by-word highlighted subtitles', () => _goEditor(action: 'pick_video', openTab: 'Captions')),
    _labTile(Icons.music_note, 'Audio Beat Sync', 'Yellow beat markers + Snap cut to beat', () => _goEditor(action: 'pick_video', openTab: 'Beats')),
    _labTile(Icons.record_voice_over, 'Voice FX & Audio Ducking', 'Deep Bass, Chipmunk, Robot, Echo & Auto-Dip', () => _goEditor(action: 'pick_video', openTab: 'Voice FX')),
    _labTile(Icons.auto_fix_high, 'AI Cutout, Masks & Blend', 'Neon strokes, Chroma Key & Shape Masks', () => _goEditor(action: 'pick_video', openTab: 'Cutout')),
  ]);

  Widget _labTile(IconData i, String t, String s, VoidCallback onTap) => Card(
    color: const Color(0xFFF6F7F9), margin: const EdgeInsets.only(bottom: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Colors.black12)),
    child: ListTile(leading: CircleAvatar(backgroundColor: Colors.black, child: Icon(i, color: Colors.white)), title: Text(t, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14)), subtitle: Text(s, style: const TextStyle(fontSize: 11.5, color: Colors.black54)), trailing: const Icon(Icons.arrow_forward_ios, size: 13, color: Colors.black), onTap: onTap),
  );

  Widget _proBody() => ListView(padding: const EdgeInsets.all(22), children: [
    Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(22)),
      child: Column(children: [
        const Icon(Icons.workspace_premium, color: Colors.white, size: 50),
        const SizedBox(height: 8),
        const Text('CutAura PRO • ₹29 / month', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const Text('UPI AutoPay (GPay, PhonePe, Paytm)', style: TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 16),
        _pLine('AI Auto-Captions + Word Highlight'),
        _pLine('Audio Beat Sync + Snap-to-Beat'),
        _pLine('AI Cutout + Smart Masks + HSL + Sharpen/Clarity'),
        _pLine('4K 60fps 50 Mbps + Ad-Free'),
        const SizedBox(height: 18),
        SizedBox(width: double.infinity, height: 46, child: ElevatedButton(onPressed: () => _goEditor(action: 'pick_video'), style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), child: const Text('Open Pro Studio', style: TextStyle(fontWeight: FontWeight.bold)))),
      ]),
    ),
  ]);

  Widget _pLine(String t) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [const Icon(Icons.check_circle, color: Colors.white, size: 17), const SizedBox(width: 9), Expanded(child: Text(t, style: const TextStyle(color: Colors.white, fontSize: 12.5)))]));
}
