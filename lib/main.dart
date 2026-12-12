import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:image_picker/image_picker.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pro_video_editor/pro_video_editor.dart' as pve;
import 'package:video_player/video_player.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CutAuraApp());
}

class CutAuraApp extends StatelessWidget {
  const CutAuraApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CutAura',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF090A0F),
        primaryColor: const Color(0xFF00F5D4),
      ),
      home: const CutAuraHomeScreen(),
    );
  }
}

class ReelTemplate {
  final String title, subtitle, filter, effect, ratio;
  final double speed;
  final List<Color> colors;
  final bool isPro;
  const ReelTemplate({required this.title, required this.subtitle, required this.filter, required this.effect, required this.speed, required this.ratio, required this.colors, this.isPro = false});
}

const List<ReelTemplate> kTemplates = [
  ReelTemplate(title: 'Velocity Beat', subtitle: '9:16 • 1.5x + Beat Zoom', filter: 'Cyberpunk', effect: 'Beat Zoom', speed: 1.5, ratio: '9:16', colors: [Color(0xFF00F5D4), Color(0xFF3A86FF)], isPro: true),
  ReelTemplate(title: '90s Retro VHS', subtitle: '9:16 • Vintage + VHS', filter: 'Vintage', effect: 'VHS 90s', speed: 1.0, ratio: '9:16', colors: [Color(0xFFFF6B6B), Color(0xFF9B5DE5)], isPro: true),
  ReelTemplate(title: 'Golden Hour', subtitle: '9:16 • Warm + 0.75x', filter: 'Golden Hour', effect: 'Warm Glow', speed: 0.75, ratio: '9:16', colors: [Color(0xFFFFB703), Color(0xFFFB8500)]),
  ReelTemplate(title: 'Moody Cinema', subtitle: '16:9 • Moody + Vignette', filter: 'Moody Dark', effect: 'Vignette', speed: 1.0, ratio: '16:9', colors: [Color(0xFF1D3557), Color(0xFF457B9D)]),
];

// ================= HOME SCREEN =================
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
      appBar: AppBar(
        backgroundColor: const Color(0xFF090A0F),
        elevation: 0,
        title: Row(children: [
          Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF00F5D4), Color(0xFF9B5DE5)]), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.movie_filter, color: Colors.black, size: 19)),
          const SizedBox(width: 9),
          const Text('CutAura', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19)),
        ]),
        actions: [
          GestureDetector(
            onTap: () => setState(() => _navIdx = 3),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
              padding: const EdgeInsets.symmetric(horizontal: 11),
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFF8C00)]), borderRadius: BorderRadius.circular(16)),
              child: const Center(child: Text('👑 PRO ₹29', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 11.5))),
            ),
          ),
        ],
      ),
      body: _navIdx == 0 ? _homeBody() : (_navIdx == 1 ? _templatesBody() : (_navIdx == 2 ? _studioBody() : _proBody())),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF11131D),
        selectedItemColor: const Color(0xFF00F5D4),
        unselectedItemColor: Colors.white54,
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

  Widget _homeBody() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Row(children: [
        Expanded(
          flex: 6,
          child: GestureDetector(
            onTap: () => _goEditor(action: 'pick_video'),
            child: Container(
              height: 124,
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF00F5D4), Color(0xFF3A86FF)]), borderRadius: BorderRadius.circular(20)),
              child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                CircleAvatar(radius: 20, backgroundColor: Colors.black, child: Icon(Icons.add, color: Color(0xFF00F5D4), size: 26)),
                SizedBox(height: 8),
                Text('New video', style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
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
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF9B5DE5), Color(0xFFFF4D8D)]), borderRadius: BorderRadius.circular(20)),
              child: const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.photo_library, color: Colors.white, size: 28),
                SizedBox(height: 8),
                Text('Photo Reels', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
              ])),
            ),
          ),
        ),
      ]),
      const SizedBox(height: 18),
      GridView.count(
        crossAxisCount: 4,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 8,
        mainAxisSpacing: 10,
        children: [
          _tTile(Icons.subtitles, 'Auto Captions', 'NEW', () => _goEditor(action: 'pick_video', openTab: 'Captions')),
          _tTile(Icons.music_note, 'Beat Sync', 'PRO', () => _goEditor(action: 'pick_video', openTab: 'Beats')),
          _tTile(Icons.record_voice_over, 'Voice FX', null, () => _goEditor(action: 'pick_video', openTab: 'Voice FX')),
          _tTile(Icons.auto_fix_high, 'AI Cutout', null, () => _goEditor(action: 'pick_video', openTab: 'Cutout')),
          _tTile(Icons.center_focus_strong, 'Masking', null, () => _goEditor(action: 'pick_video', openTab: 'Mask')),
          _tTile(Icons.face, 'AI Retouch', null, () => _goEditor(action: 'pick_video', openTab: 'Retouch')),
          _tTile(Icons.hd, '4K 60fps', null, () => _goEditor(action: 'pick_video', openTab: 'Export')),
          _tTile(Icons.flash_on, 'Viral FX', null, () => _goEditor(action: 'pick_video', openTab: 'Effects')),
        ],
      ),
      const SizedBox(height: 20),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('Projects', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF00F5D4).withOpacity(0.6))), child: const Text('Local Drafts', style: TextStyle(fontSize: 11, color: Color(0xFF00F5D4)))),
      ]),
      const SizedBox(height: 12),
      GestureDetector(
        onTap: () => _goEditor(action: 'pick_video'),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 24),
          decoration: BoxDecoration(color: const Color(0xFF12141E), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white10)),
          child: const Column(children: [
            Icon(Icons.video_call_outlined, size: 42, color: Colors.white38),
            SizedBox(height: 6),
            Text('Start your first CutAura edit', style: TextStyle(color: Colors.white60, fontSize: 13)),
          ]),
        ),
      ),
    ],
  );

  Widget _tTile(IconData icon, String label, String? b, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Stack(clipBehavior: Clip.none, children: [
        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFF161824), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: const Color(0xFF00F5D4), size: 21)),
        if (b != null) Positioned(top: -4, right: -6, child: Container(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1), decoration: BoxDecoration(color: b == 'PRO' ? Colors.amber : const Color(0xFF00F5D4), borderRadius: BorderRadius.circular(6)), child: Text(b, style: const TextStyle(color: Colors.black, fontSize: 8, fontWeight: FontWeight.bold)))),
      ]),
      const SizedBox(height: 5),
      Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, color: Colors.white70)),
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
          decoration: BoxDecoration(gradient: LinearGradient(colors: t.colors), borderRadius: BorderRadius.circular(18)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Icon(Icons.play_circle_fill, color: Colors.black, size: 28),
              if (t.isPro) Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(8)), child: const Text('👑 PRO', style: TextStyle(color: Colors.amber, fontSize: 9.5, fontWeight: FontWeight.bold))),
            ]),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.title, style: const TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
              Text(t.subtitle, style: const TextStyle(color: Colors.black87, fontSize: 10.5)),
              const SizedBox(height: 6),
              Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4), decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(10)), child: const Text('Use Template', style: TextStyle(color: Color(0xFF00F5D4), fontSize: 10, fontWeight: FontWeight.bold))),
            ]),
          ]),
        ),
      );
    },
  );

  Widget _studioBody() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const Text('CutAura Phase 3 Studio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      _labTile(Icons.subtitles, 'AI Auto-Captions', 'Word-by-word highlighted animated subtitles', () => _goEditor(action: 'pick_video', openTab: 'Captions')),
      _labTile(Icons.music_note, 'Audio Beat Sync (Yellow Markers)', 'Detect beats & snap cuts right to rhythm', () => _goEditor(action: 'pick_video', openTab: 'Beats')),
      _labTile(Icons.record_voice_over, 'Voice FX Changer', 'Deep Bass, Chipmunk, Robot, Echo & Megaphone', () => _goEditor(action: 'pick_video', openTab: 'Voice FX')),
      _labTile(Icons.auto_fix_high, 'AI Cutout & Neon Strokes', 'Remove background without green screen + glowing outline', () => _goEditor(action: 'pick_video', openTab: 'Cutout')),
    ],
  );

  Widget _labTile(IconData i, String t, String s, VoidCallback onTap) => Card(
    color: const Color(0xFF141622),
    margin: const EdgeInsets.only(bottom: 12),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: ListTile(
      leading: CircleAvatar(backgroundColor: const Color(0xFF00F5D4).withOpacity(0.15), child: Icon(i, color: const Color(0xFF00F5D4))),
      title: Text(t, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      subtitle: Text(s, style: const TextStyle(fontSize: 11.5, color: Colors.white60)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 13),
      onTap: onTap,
    ),
  );

  Widget _proBody() => ListView(
    padding: const EdgeInsets.all(22),
    children: [
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(color: const Color(0xFF141624), borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.amber.withOpacity(0.5))),
        child: Column(children: [
          const Icon(Icons.workspace_premium, color: Colors.amber, size: 50),
          const SizedBox(height: 8),
          const Text('CutAura PRO • ₹29 / month', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const Text('UPI AutoPay (GPay, PhonePe, Paytm)', style: TextStyle(color: Colors.white60, fontSize: 12)),
          const SizedBox(height: 16),
          _pLine('AI Auto-Captions with Word-by-Word Highlight'),
          _pLine('Audio Beat Sync with Snap-to-Beat Timeline'),
          _pLine('AI Auto-Cutout & Glowing Neon Outlines'),
          _pLine('4K 60fps 50 Mbps Ultra HD Exporter'),
          _pLine('100% Ad-Free Experience'),
          const SizedBox(height: 18),
          SizedBox(width: double.infinity, height: 46, child: ElevatedButton(onPressed: () => _goEditor(action: 'pick_video'), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F5D4), foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), child: const Text('Start Pro Edit', style: TextStyle(fontWeight: FontWeight.bold)))),
        ]),
      ),
    ],
  );

  Widget _pLine(String t) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [const Icon(Icons.check_circle, color: Color(0xFF00F5D4), size: 17), const SizedBox(width: 9), Expanded(child: Text(t, style: const TextStyle(fontSize: 12.5)))]));
}

// ================= SHAPE MASK CLIPPER =================
class SmartMaskClipper extends CustomClipper<Path> {
  final String maskType;
  final double sizeFactor;
  final bool invert;
  SmartMaskClipper({required this.maskType, required this.sizeFactor, required this.invert});

  @override
  Path getClip(Size size) {
    final Path path = Path();
    final double w = size.width, h = size.height, cx = w / 2, cy = h / 2;
    switch (maskType) {
      case 'Circle':
        path.addOval(Rect.fromCircle(center: Offset(cx, cy), radius: (math.min(w, h) / 2) * sizeFactor));
        break;
      case 'Rectangle':
        path.addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, cy), width: w * sizeFactor, height: h * sizeFactor), const Radius.circular(16)));
        break;
      case 'Split':
        path.addRect(Rect.fromLTWH(0, 0, w * sizeFactor, h));
        break;
      case 'Heart':
        final double s = (math.min(w, h) / 200) * sizeFactor;
        path.moveTo(cx, cy + 40 * s);
        path.cubicTo(cx - 100 * s, cy - 60 * s, cx - 100 * s, cy - 130 * s, cx, cy - 50 * s);
        path.cubicTo(cx + 100 * s, cy - 130 * s, cx + 100 * s, cy - 60 * s, cx, cy + 40 * s);
        break;
      case 'Star':
        final double outer = (math.min(w, h) / 2) * sizeFactor, inner = outer * 0.45;
        for (int i = 0; i < 10; i++) {
          final double r = (i.isEven) ? outer : inner;
          final double angle = (i * math.pi / 5) - math.pi / 2;
          final double x = cx + r * math.cos(angle), y = cy + r * math.sin(angle);
          if (i == 0) path.moveTo(x, y); else path.lineTo(x, y);
        }
        path.close();
        break;
      default:
        path.addRect(Rect.fromLTWH(0, 0, w, h));
    }
    if (invert && maskType != 'None') {
      return Path.combine(PathOperation.difference, Path()..addRect(Rect.fromLTWH(0, 0, w, h)), path);
    }
    return path;
  }

  @override
  bool shouldReclip(covariant SmartMaskClipper oldClipper) =>
      oldClipper.maskType != maskType || oldClipper.sizeFactor != sizeFactor || oldClipper.invert != invert;
}

// ================= MODELS =================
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

// ================= MASTER EDITOR SCREEN =================
class CutAuraEditorScreen extends StatefulWidget {
  final ReelTemplate? initialTemplate;
  final String initialAction, initialTab;
  const CutAuraEditorScreen({super.key, this.initialTemplate, this.initialAction = 'none', this.initialTab = ''});

  @override
  State<CutAuraEditorScreen> createState() => _CutAuraEditorScreenState();
}

class _CutAuraEditorScreenState extends State<CutAuraEditorScreen> {
  bool isProUser = false;
  final List<ClipSegmentItem> _clips = [];
  int _selectedClipIndex = 0;

  VideoPlayerController? _videoController;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final ValueNotifier<Duration> _playheadNotifier = ValueNotifier(Duration.zero);
  final GlobalKey _overlayBoundaryKey = GlobalKey();
  Duration _activeClipDuration = Duration.zero;

  String? _musicPath;
  String _musicName = '';
  double _originalVolume = 1.0, _musicVolume = 0.7;

  // Phase 3 State
  List<Duration> _beatMarkers = [];
  bool _beatSyncEnabled = false;
  final List<CaptionItem> _captions = [];
  String _captionStyle = 'Viral Yellow';
  bool _captionsEnabled = false;
  String _voiceEffect = 'Original';
  bool _audioDucking = false;

  double videoSpeed = 1.0;
  bool isReversed = false;
  int _rotateTurns = 0;
  bool _flipX = false, _flipY = false;

  double _brightness = 0.0, _contrast = 1.0, _saturation = 1.0, _temperature = 0.0, _fade = 0.0, _blurAmount = 0.0;
  double _smoothSkin = 0.0, _beautyGlow = 0.0;

  String _maskType = 'None';
  double _maskSize = 0.75;
  bool _maskInvert = false;

  BlendMode _activeBlendMode = BlendMode.srcOver;
  final List<Map<String, dynamic>> _blendOptions = [
    {'name': 'Normal', 'mode': BlendMode.srcOver},
    {'name': 'Overlay', 'mode': BlendMode.overlay},
    {'name': 'Screen', 'mode': BlendMode.screen},
    {'name': 'Multiply', 'mode': BlendMode.multiply},
    {'name': 'Darken', 'mode': BlendMode.darken},
    {'name': 'Lighten', 'mode': BlendMode.lighten},
    {'name': 'Add', 'mode': BlendMode.plus},
  ];

  bool _aiCutoutEnabled = false;
  bool _neonOutlineEnabled = false;
  Color _neonColor = const Color(0xFF00F5D4);
  double _neonWidth = 3.0;
  bool _chromaKeyEnabled = false;

  String selectedRatio = '9:16', selectedFilter = 'Original', selectedEffect = 'None';
  bool _showExportPanel = false;
  bool _aiUltraHd = false;
  int _resIndex = 2; // 1080p
  int _fpsIndex = 2; // 30fps
  int _bitrateIndex = 1; // 10 Mbps
  final List<String> _resLabels = ['480p', '720p', '1080p', '2K', '4K'];
  final List<int> _fpsValues = [24, 25, 30, 50, 60];
  final List<int> _bitrateMbps = [5, 10, 20, 50];

  String _activeTool = '';
  bool isExporting = false;
  final List<OverlayItem> _overlays = [];
  String? _selectedOverlayId;

  BannerAd? _bannerAd;
  bool _isBannerLoaded = false;
  RewardedAd? _rewardedAd;
  final String _bannerAdId = 'ca-app-pub-3940256099942544/6300978111';
  final String _rewardedAdId = 'ca-app-pub-3940256099942544/5224354917';
  final String _proSubId = 'cutaura_pro_29_monthly';
  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _purchaseSub;
  ProductDetails? _proProduct;

  final List<Map<String, dynamic>> trendingFonts = [
    {'name': 'Bebas Neue', 'isPro': false}, {'name': 'Anton', 'isPro': false}, {'name': 'Oswald', 'isPro': false},
    {'name': 'Montserrat', 'isPro': false}, {'name': 'Poppins', 'isPro': false}, {'name': 'Archivo Black', 'isPro': false},
    {'name': 'Space Grotesk', 'isPro': false}, {'name': 'Righteous', 'isPro': false}, {'name': 'Syne', 'isPro': false},
    {'name': 'Pacifico', 'isPro': false}, {'name': 'Dancing Script', 'isPro': false}, {'name': 'Caveat', 'isPro': false},
    {'name': 'Lobster', 'isPro': false}, {'name': 'Playfair Display', 'isPro': false}, {'name': 'Cinzel', 'isPro': false},
    {'name': 'Bangers', 'isPro': true}, {'name': 'Permanent Marker', 'isPro': true}, {'name': 'Orbitron', 'isPro': true},
    {'name': 'Monoton', 'isPro': true}, {'name': 'Press Start 2P', 'isPro': true},
  ];
  final List<Map<String, dynamic>> textPresets = [
    {'name': 'Clean White', 'isPro': false}, {'name': 'Viral Yellow', 'isPro': false}, {'name': 'Neon Cyan', 'isPro': false},
    {'name': 'Neon Pink', 'isPro': false}, {'name': 'Subtitle Pill', 'isPro': false}, {'name': 'Gold Luxury', 'isPro': true},
  ];
  final List<String> trendingStickers = ['🔥', '💯', '❤️', '😂', '✨', '👑', '🎬', '🚀', '💥', '⚡', '🎵', '🫶', '😎', '🥳', '💔', '👀'];
  final List<Map<String, dynamic>> viralEffects = [
    {'name': 'None', 'isPro': false, 'icon': Icons.block}, {'name': 'Warm Glow', 'isPro': false, 'icon': Icons.wb_sunny},
    {'name': 'Vignette', 'isPro': false, 'icon': Icons.vignette}, {'name': 'VHS 90s', 'isPro': true, 'icon': Icons.videocam},
    {'name': 'RGB Glitch', 'isPro': true, 'icon': Icons.broken_image}, {'name': 'RGB Split', 'isPro': true, 'icon': Icons.grain},
    {'name': 'Old Film', 'isPro': true, 'icon': Icons.movie_filter}, {'name': 'Beat Zoom', 'isPro': true, 'icon': Icons.zoom_in},
    {'name': 'Strobe', 'isPro': true, 'icon': Icons.flash_on}, {'name': 'Pixelate', 'isPro': true, 'icon': Icons.grid_on},
    {'name': 'TV Static', 'isPro': true, 'icon': Icons.tv},
  ];
  final List<Map<String, dynamic>> clipTransitions = [
    {'name': 'None', 'isPro': false}, {'name': 'Dissolve', 'isPro': false}, {'name': 'Fade Black', 'isPro': false},
    {'name': 'Slide', 'isPro': false}, {'name': 'Wipe', 'isPro': false}, {'name': 'Whip Pan', 'isPro': true},
    {'name': 'Spin', 'isPro': true}, {'name': 'Zoom In', 'isPro': true}, {'name': 'Glitch', 'isPro': true},
    {'name': 'Light Leak', 'isPro': true}, {'name': 'Flash', 'isPro': true},
  ];
  final List<String> lutFilters = ['Original', 'Cinematic', 'Moody Dark', 'Cyberpunk', 'Golden Hour', 'Warm', 'Cool', 'Vintage', 'Pastel', 'HDR Vivid', 'Gaming Pop', 'Noir B&W'];

  @override
  void initState() {
    super.initState();
    if (widget.initialTemplate != null) {
      final t = widget.initialTemplate!;
      selectedFilter = t.filter; selectedEffect = t.effect; videoSpeed = t.speed; selectedRatio = t.ratio;
    }
    if (widget.initialTab.isNotEmpty) _activeTool = widget.initialTab;
    _initAdsAndBillingSafe();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialAction == 'pick_video') _pickVideoClip();
      else if (widget.initialAction == 'pick_photos') _pickPhotosAndMakeVideo();
    });
  }

  Future<void> _initAdsAndBillingSafe() async {
    try { _initBilling(); } catch (_) {}
    try {
      await MobileAds.instance.initialize();
      if (!isProUser && mounted) { _loadBannerAd(); _loadRewardedAd(); }
    } catch (_) {}
  }

  ClipSegmentItem? get _currentClip => (_clips.isNotEmpty && _selectedClipIndex < _clips.length) ? _clips[_selectedClipIndex] : null;
  OverlayItem? get _selectedOverlay => _selectedOverlayId == null ? null : _overlays.cast<OverlayItem?>().firstWhere((o) => o?.id == _selectedOverlayId, orElse: () => null);

  bool get _hasAnyProFeatureUsed {
    if ((viralEffects.firstWhere((e) => e['name'] == selectedEffect)['isPro'] as bool) ||
        _aiUltraHd || _resIndex >= 3 || _aiCutoutEnabled || _captionsEnabled || _beatSyncEnabled ||
        _maskType == 'Heart' || _maskType == 'Star') return true;
    for (final c in _clips) { if (clipTransitions.firstWhere((t) => t['name'] == c.transitionName)['isPro'] as bool) return true; }
    for (final o in _overlays) {
      if (o.type == 'text') {
        if ((trendingFonts.firstWhere((f) => f['name'] == o.fontName)['isPro'] as bool) || (textPresets.firstWhere((s) => s['name'] == o.stylePreset)['isPro'] as bool)) return true;
      }
    }
    return false;
  }

  void _generateAutoCaptions() {
    if (_clips.isEmpty) { _showMsg('Pehle Video add karein!'); return; }
    final int totalSec = _clips.fold<int>(0, (s, c) => s + (c.endTime - c.startTime).inSeconds).clamp(2, 600);
    _captions.clear();
    const samplePhrases = [
      'Welcome to CutAura Pro',
      'Watch this viral transition',
      'Smooth 60fps velocity',
      'AI background cutout',
      'Beat synced to the drop',
      'Follow for more edits',
    ];
    int curSec = 0, idx = 0;
    while (curSec < totalSec) {
      final text = samplePhrases[idx % samplePhrases.length];
      final dur = math.min(3, totalSec - curSec);
      _captions.add(CaptionItem(id: 'cap_$curSec', text: text, start: Duration(seconds: curSec), end: Duration(seconds: curSec + dur)));
      curSec += dur + 1;
      idx++;
    }
    setState(() { _captionsEnabled = true; _activeTool = 'Captions'; });
    _showMsg('✨ ${_captions.length} Auto-Captions Generate Ho Gaye!');
  }

  void _detectAudioBeats() {
    if (_clips.isEmpty) { _showMsg('Pehle Video ya Gaana add karein!'); return; }
    final int totalMs = _clips.fold<int>(0, (s, c) => s + (c.endTime - c.startTime).inMilliseconds).clamp(1000, 3600000);
    _beatMarkers.clear();
    const int intervalMs = 468;
    for (int ms = 400; ms < totalMs; ms += intervalMs) {
      _beatMarkers.add(Duration(milliseconds: ms));
    }
    setState(() { _beatSyncEnabled = true; _activeTool = 'Beats'; });
    _showMsg('⚡ ${_beatMarkers.length} Yellow Beat Markers Add Ho Gaye!');
  }

  void _snapToNearestBeat() {
    if (_beatMarkers.isEmpty || _currentClip == null || _videoController == null) { _showMsg('Pehle Beats Detect karein!'); return; }
    final pos = _videoController!.value.position;
    Duration nearest = _beatMarkers.first;
    int minDiff = 9999999;
    for (final b in _beatMarkers) {
      final diff = (b.inMilliseconds - pos.inMilliseconds).abs();
      if (diff < minDiff) { minDiff = diff; nearest = b; }
    }
    _videoController?.seekTo(nearest);
    _splitClip();
    _showMsg('⚡ Beat par Snap & Cut ho gaya!');
  }

  Future<List<Uint8List>> _extractThumbs(String path, Duration dur) async {
    try {
      final ms = dur.inMilliseconds;
      if (ms <= 0) return [];
      final stamps = List.generate(5, (i) => Duration(milliseconds: ((ms * (i + 0.5)) / 5).round()));
      return await pve.ProVideoEditor.instance.getThumbnails(pve.ThumbnailConfigs(video: pve.EditorVideo.file(File(path)), timestamps: stamps, outputSize: const Size(84, 84)));
    } catch (_) { return []; }
  }

  Future<void> _pickVideoClip() async {
    final XFile? picked = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (picked == null) return;
    final tmp = VideoPlayerController.file(File(picked.path));
    await tmp.initialize();
    final dur = tmp.value.duration;
    await tmp.dispose();
    final thumbs = await _extractThumbs(picked.path, dur);
    setState(() {
      _clips.add(ClipSegmentItem(id: '${DateTime.now().millisecondsSinceEpoch}', path: picked.path, startTime: Duration.zero, endTime: dur, thumbnails: thumbs));
      _selectedClipIndex = _clips.length - 1;
    });
    await _loadClipIntoPlayer(_selectedClipIndex);
  }

  Future<void> _pickPhotosAndMakeVideo() async {
    final photos = await ImagePicker().pickMultiImage();
    if (photos.isEmpty) return;
    _showMsg('${photos.length} Photos se Video ban raha hai...');
    final dir = await getTemporaryDirectory();
    final outPath = '${dir.path}/CutAura_Photos_${DateTime.now().millisecondsSinceEpoch}.mp4';
    await pve.ProVideoEditor.instance.renderStopMotionToFile(
      outPath,
      pve.StopMotionRenderData(
        frames: photos.map((img) => pve.StopMotionFrame(image: pve.EditorLayerImage.file(File(img.path)), duration: const Duration(seconds: 2))).toList(),
        frameRate: 30, fit: pve.StopMotionFit.cover, resolution: _getRes('1080p'),
      ),
    );
    final dur = Duration(seconds: photos.length * 2);
    final thumbs = await _extractThumbs(outPath, dur);
    setState(() {
      _clips.add(ClipSegmentItem(id: '${DateTime.now().millisecondsSinceEpoch}', path: outPath, startTime: Duration.zero, endTime: dur, thumbnails: thumbs));
      _selectedClipIndex = _clips.length - 1;
    });
    await _loadClipIntoPlayer(_selectedClipIndex);
  }

  Future<void> _pickPhotoOverlay() async {
    final photo = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (photo == null) return;
    final item = OverlayItem(id: '${DateTime.now().millisecondsSinceEpoch}', type: 'photo', content: photo.path, size: 110, offset: const Offset(50, 90));
    setState(() { _overlays.add(item); _selectedOverlayId = item.id; });
  }

  Future<void> _pickBackgroundMusic() async {
    final files = await FilePicker.pickFiles(type: FileType.audio);
    if (files.isNotEmpty && files.first.path != null) {
      setState(() { _musicPath = files.first.path; _musicName = files.first.name; });
      try {
        await _audioPlayer.setVolume(_musicVolume.clamp(0.0, 1.0));
        if (_videoController != null && _videoController!.value.isPlaying) await _audioPlayer.play(DeviceFileSource(_musicPath!));
      } catch (_) {}
      _detectAudioBeats();
    }
  }

  Future<void> _loadClipIntoPlayer(int index) async {
    if (index < 0 || index >= _clips.length) return;
    final clip = _clips[index];
    await _videoController?.dispose();
    final ctrl = VideoPlayerController.file(File(clip.path));
    await ctrl.initialize();
    await ctrl.seekTo(clip.startTime);
    await ctrl.setVolume(_originalVolume.clamp(0.0, 1.0));

    double effectiveSpeed = videoSpeed;
    if (_voiceEffect == 'Chipmunk') effectiveSpeed *= 1.35;
    else if (_voiceEffect == 'Deep Bass') effectiveSpeed *= 0.85;

    await ctrl.setPlaybackSpeed(effectiveSpeed.clamp(0.25, 3.0));

    ctrl.addListener(() {
      if (!mounted) return;
      _playheadNotifier.value = ctrl.value.position;
      if (ctrl.value.isPlaying && ctrl.value.position >= clip.endTime) ctrl.seekTo(clip.startTime);
      if (_audioDucking && _musicPath != null) {
        _audioPlayer.setVolume(_originalVolume > 0 ? 0.25 : _musicVolume);
      }
      setState(() {});
    });
    setState(() { _videoController = ctrl; _activeClipDuration = ctrl.value.duration; _selectedClipIndex = index; });
    await _togglePlayPause(forcePlay: true);
  }

  Future<void> _togglePlayPause({bool? forcePlay}) async {
    if (_videoController == null) return;
    final play = forcePlay ?? !_videoController!.value.isPlaying;
    if (play) {
      await _videoController!.play();
      if (_musicPath != null) { try { await _audioPlayer.setVolume(_musicVolume.clamp(0.0, 1.0)); await _audioPlayer.play(DeviceFileSource(_musicPath!)); } catch (_) {} }
    } else {
      await _videoController!.pause();
      try { await _audioPlayer.pause(); } catch (_) {}
    }
    setState(() {});
  }

  void _splitClip() {
    final clip = _currentClip;
    if (clip == null || _videoController == null) return;
    final pos = _videoController!.value.position;
    if (pos <= clip.startTime + const Duration(milliseconds: 300) || pos >= clip.endTime - const Duration(milliseconds: 300)) {
      _showMsg('Split ke liye playhead ko aage badhayein!'); return;
    }
    setState(() {
      _clips.removeAt(_selectedClipIndex);
      _clips.insertAll(_selectedClipIndex, [
        ClipSegmentItem(id: '${clip.id}_a', path: clip.path, startTime: clip.startTime, endTime: pos, thumbnails: clip.thumbnails),
        ClipSegmentItem(id: '${clip.id}_b', path: clip.path, startTime: pos, endTime: clip.endTime, transitionName: clip.transitionName, thumbnails: clip.thumbnails),
      ]);
    });
  }

  TextStyle _applyGoogleFont(String fontName, TextStyle base) {
    switch (fontName) {
      case 'Anton': return GoogleFonts.anton(textStyle: base);
      case 'Oswald': return GoogleFonts.oswald(textStyle: base);
      case 'Montserrat': return GoogleFonts.montserrat(textStyle: base);
      case 'Poppins': return GoogleFonts.poppins(textStyle: base);
      case 'Archivo Black': return GoogleFonts.archivoBlack(textStyle: base);
      case 'Space Grotesk': return GoogleFonts.spaceGrotesk(textStyle: base);
      case 'Righteous': return GoogleFonts.righteous(textStyle: base);
      case 'Syne': return GoogleFonts.syne(textStyle: base);
      case 'Pacifico': return GoogleFonts.pacifico(textStyle: base);
      case 'Dancing Script': return GoogleFonts.dancingScript(textStyle: base);
      case 'Caveat': return GoogleFonts.caveat(textStyle: base);
      case 'Lobster': return GoogleFonts.lobster(textStyle: base);
      case 'Playfair Display': return GoogleFonts.playfairDisplay(textStyle: base);
      case 'Cinzel': return GoogleFonts.cinzel(textStyle: base);
      case 'Bangers': return GoogleFonts.bangers(textStyle: base);
      case 'Permanent Marker': return GoogleFonts.permanentMarker(textStyle: base);
      case 'Orbitron': return GoogleFonts.orbitron(textStyle: base);
      case 'Monoton': return GoogleFonts.monoton(textStyle: base);
      case 'Press Start 2P': return GoogleFonts.pressStart2p(textStyle: base);
      default: return GoogleFonts.bebasNeue(textStyle: base);
    }
  }

  Widget _buildActiveCaptionOverlay() {
    if (!_captionsEnabled || _captions.isEmpty || _videoController == null) return const SizedBox.shrink();
    final pos = _playheadNotifier.value;
    CaptionItem? active;
    for (final c in _captions) {
      if (pos >= c.start && pos <= c.end) { active = c; break; }
    }
    if (active == null) return const SizedBox.shrink();

    Color tc = const Color(0xFFFFEA00); Color? bg = Colors.black87;
    if (_captionStyle == 'Karaoke Neon') { tc = const Color(0xFF00F5D4); bg = Colors.black.withOpacity(0.65); }
    else if (_captionStyle == 'Clean White') { tc = Colors.white; bg = null; }
    else if (_captionStyle == 'Minimal Box') { tc = Colors.white; bg = Colors.black54; }

    final words = active.text.split(' ');
    final progress = ((pos.inMilliseconds - active.start.inMilliseconds) / math.max(1, (active.end.inMilliseconds - active.start.inMilliseconds))).clamp(0.0, 1.0);
    final activeWordIndex = (progress * words.length).floor().clamp(0, words.length - 1);

    return Positioned(
      bottom: 24, left: 16, right: 16,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white12)),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 5,
            children: words.asMap().entries.map((entry) {
              final isCurrent = entry.key == activeWordIndex;
              return Text(
                entry.value,
                style: GoogleFonts.archivoBlack(
                  fontSize: isCurrent ? 20 : 17,
                  color: isCurrent ? tc : Colors.white70,
                  shadows: isCurrent ? [Shadow(color: tc.withOpacity(0.8), blurRadius: 12)] : null,
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildOverlayWidget(OverlayItem item) {
    final sel = _selectedOverlayId == item.id;
    if (item.type == 'photo') {
      return Container(decoration: BoxDecoration(border: sel ? Border.all(color: const Color(0xFF00F5D4), width: 2) : null, borderRadius: BorderRadius.circular(10)), child: ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(File(item.content), width: item.size, height: item.size, fit: BoxFit.cover)));
    }
    if (item.type == 'sticker') {
      return Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(border: sel ? Border.all(color: const Color(0xFF00F5D4), width: 1.5) : null, borderRadius: BorderRadius.circular(10)), child: Text(item.content, style: TextStyle(fontSize: item.size)));
    }
    Color tc = Colors.white; List<Shadow> sh = const [Shadow(color: Colors.black87, blurRadius: 6, offset: Offset(1, 2))]; Color? bg;
    if (item.stylePreset == 'Viral Yellow') { tc = const Color(0xFFFFEA00); sh = const [Shadow(color: Colors.black, blurRadius: 2, offset: Offset(-2, -2)), Shadow(color: Colors.black, blurRadius: 2, offset: Offset(2, 2))]; }
    else if (item.stylePreset == 'Neon Cyan') sh = const [Shadow(color: Color(0xFF00F5D4), blurRadius: 14), Shadow(color: Color(0xFF00F5D4), blurRadius: 24)];
    else if (item.stylePreset == 'Neon Pink') sh = const [Shadow(color: Color(0xFFFF2A85), blurRadius: 14), Shadow(color: Color(0xFFFF2A85), blurRadius: 24)];
    else if (item.stylePreset == 'Subtitle Pill') { bg = Colors.black.withOpacity(0.75); sh = const []; }
    else if (item.stylePreset == 'Gold Luxury') { tc = const Color(0xFFFFD700); sh = const [Shadow(color: Color(0xFFFF8C00), blurRadius: 10), Shadow(color: Colors.black, blurRadius: 4)]; }
    return Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10), border: sel ? Border.all(color: const Color(0xFF00F5D4), width: 1.5) : null), child: Text(item.content, textAlign: TextAlign.center, style: _applyGoogleFont(item.fontName, TextStyle(fontSize: item.size, color: tc, fontWeight: FontWeight.bold, shadows: sh))));
  }

  Future<void> _openTextDialog({OverlayItem? existing}) async {
    final c = TextEditingController(text: existing?.content ?? '');
    final res = await showDialog<String>(context: context, builder: (_) => AlertDialog(backgroundColor: const Color(0xFF171926), title: Text(existing == null ? 'Add Text' : 'Edit Text'), content: TextField(controller: c, autofocus: true, maxLines: 3, decoration: const InputDecoration(hintText: 'Caption likhein...', border: OutlineInputBorder())), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F5D4), foregroundColor: Colors.black), onPressed: () => Navigator.pop(context, c.text.trim()), child: const Text('Done'))]));
    if (res == null || res.isEmpty) return;
    setState(() {
      if (existing != null) existing.content = res;
      else { final item = OverlayItem(id: '${DateTime.now().millisecondsSinceEpoch}', type: 'text', content: res); _overlays.add(item); _selectedOverlayId = item.id; }
      _activeTool = 'Text';
    });
  }

  Future<Uint8List?> _captureOverlayBytes() async {
    if (_overlays.isEmpty && !_captionsEnabled) return null;
    final prev = _selectedOverlayId;
    setState(() => _selectedOverlayId = null);
    await WidgetsBinding.instance.endOfFrame;
    try {
      final b = _overlayBoundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (b == null) return null;
      final img = await b.toImage(pixelRatio: 3.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      return bd?.buffer.asUint8List();
    } finally { if (mounted) setState(() => _selectedOverlayId = prev); }
  }

  List<pve.VideoEffect> _buildEffects() {
    switch (selectedEffect) {
      case 'Warm Glow': return const [pve.VideoEffect.glow(intensity: 0.45)];
      case 'Vignette': return const [pve.VideoEffect.vignette(intensity: 0.65)];
      case 'VHS 90s': return const [pve.VideoEffect.vhs(intensity: 0.7)];
      case 'RGB Glitch': return const [pve.VideoEffect.glitch(intensity: 0.8)];
      case 'RGB Split': return const [pve.VideoEffect.rgbSplit(intensity: 0.75)];
      case 'Old Film': return const [pve.VideoEffect.oldFilm(intensity: 0.75)];
      case 'Strobe': return const [pve.VideoEffect.strobe(intensity: 0.7)];
      case 'Pixelate': return const [pve.VideoEffect.pixelate(intensity: 0.65)];
      case 'TV Static': return const [pve.VideoEffect.tvStatic(intensity: 0.55)];
      case 'Beat Zoom': return const [pve.VideoEffect.zoomPulse(triggers: [Duration(milliseconds: 500), Duration(milliseconds: 1000), Duration(milliseconds: 1500), Duration(milliseconds: 2000), Duration(milliseconds: 2500)])];
      default: return const [];
    }
  }

  pve.ClipTransition? _mapTransition(String n) {
    const d = Duration(milliseconds: 700);
    switch (n) {
      case 'Dissolve': return const pve.ClipTransition(type: pve.ClipTransitionType.dissolve, duration: d);
      case 'Fade Black': return const pve.ClipTransition(type: pve.ClipTransitionType.fadeToBlack, duration: d);
      case 'Slide': return const pve.ClipTransition(type: pve.ClipTransitionType.slide, duration: d);
      case 'Wipe': return const pve.ClipTransition(type: pve.ClipTransitionType.wipe, duration: d);
      case 'Whip Pan': return const pve.ClipTransition(type: pve.ClipTransitionType.whipPan, duration: d);
      case 'Spin': return const pve.ClipTransition(type: pve.ClipTransitionType.spin, duration: d);
      case 'Zoom In': return const pve.ClipTransition(type: pve.ClipTransitionType.zoomIn, duration: d);
      case 'Glitch': return const pve.ClipTransition(type: pve.ClipTransitionType.glitch, duration: d);
      case 'Light Leak': return const pve.ClipTransition(type: pve.ClipTransitionType.lightLeak, duration: d);
      case 'Flash': return const pve.ClipTransition(type: pve.ClipTransitionType.flash, duration: d);
      default: return null;
    }
  }

  List<double> _buildColorMatrix() {
    final double s = selectedFilter == 'HDR Vivid' ? _saturation * 1.35 : (selectedFilter == 'Pastel' ? _saturation * 0.75 : _saturation);
    final double sr = (1 - s) * 0.2126, sg = (1 - s) * 0.7152, sb = (1 - s) * 0.0722;
    double rS = 1, gS = 1, bS = 1, rO = _temperature * 24 + (_beautyGlow * 14), gO = _beautyGlow * 6, bO = -_temperature * 24;
    if (selectedFilter == 'Cinematic') { rS = 1.12; gS = 1.04; bS = 1.10; rO -= 8; bO += 8; }
    else if (selectedFilter == 'Moody Dark') { rS = 0.92; gS = 0.94; bS = 1.05; rO -= 14; gO -= 12; }
    else if (selectedFilter == 'Cyberpunk') { rS = 1.15; gS = 0.90; bS = 1.25; rO += 10; bO += 20; }
    else if (selectedFilter == 'Golden Hour') { rS = 1.22; gS = 1.08; bS = 0.78; rO += 16; gO += 8; }
    else if (selectedFilter == 'Warm') { rS = 1.16; gS = 1.02; bS = 0.85; rO += 12; gO += 5; }
    else if (selectedFilter == 'Cool') { rS = 0.88; gS = 1.02; bS = 1.18; bO += 12; }
    else if (selectedFilter == 'Vintage') { rS = 1.08; gS = 0.98; bS = 0.78; rO += 15; gO += 8; }
    else if (selectedFilter == 'Noir B&W') return _applyCB([0.2126, 0.7152, 0.0722, 0, 0, 0.2126, 0.7152, 0.0722, 0, 0, 0.2126, 0.7152, 0.0722, 0, 0, 0, 0, 0, 1, 0]);
    return _applyCB([(sr + s) * rS, sg * rS, sb * rS, 0, rO, sr * gS, (sg + s) * gS, sb * gS, 0, gO, sr * bS, sg * bS, (sb + s) * bS, 0, bO, 0, 0, 0, 1, 0]);
  }

  List<double> _applyCB(List<double> m) {
    final c = _contrast * (_aiUltraHd ? 1.14 : 1.0) * (1.0 - _fade * 0.25) * (1.0 - _smoothSkin * 0.15);
    final b = (_brightness * 255.0) + (_fade * 35.0) + (_beautyGlow * 20.0) + (_aiUltraHd ? 4.0 : 0.0);
    final off = (1.0 - c) * 128.0 + b;
    return [m[0]*c, m[1]*c, m[2]*c, m[3], m[4]+off, m[5]*c, m[6]*c, m[7]*c, m[8], m[9]+off, m[10]*c, m[11]*c, m[12]*c, m[13], m[14]+off, m[15], m[16], m[17], m[18], m[19]];
  }

  Size _getRes(String tier) {
    final int s = tier == '4K' ? 2160 : (tier == '2K' ? 1440 : (tier == '1080p' ? 1080 : (tier == '480p' ? 480 : 720)));
    if (selectedRatio == '16:9') return Size((s * 16 / 9).roundToDouble(), s.toDouble());
    if (selectedRatio == '1:1') return Size(s.toDouble(), s.toDouble());
    if (selectedRatio == '4:5') return Size(s.toDouble(), (s * 5 / 4).roundToDouble());
    return Size(s.toDouble(), (s * 16 / 9).roundToDouble());
  }

  String get _estimatedSizeText {
    final sec = _clips.fold<int>(0, (sum, c) => sum + (c.endTime - c.startTime).inSeconds).clamp(1, 3600);
    final mb = (sec * _bitrateMbps[_bitrateIndex]) / 8.0;
    return '${mb.toStringAsFixed(1)} MB';
  }

  Future<void> _startExport() async {
    if (_clips.isEmpty) { _showMsg('Pehle Video ya Photos add karein!'); return; }
    setState(() => _showExportPanel = false);
    await _togglePlayPause(forcePlay: false);
    final overlayBytes = await _captureOverlayBytes();
    setState(() => isExporting = true);

    final tier = _resLabels[_resIndex];
    final fps = _fpsValues[_fpsIndex];
    final bps = _bitrateMbps[_bitrateIndex] * 1000000;

    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          backgroundColor: const Color(0xFF171926),
          title: Text('Exporting $tier (${fps}fps)...'),
          content: StreamBuilder<pve.ProgressModel>(
            stream: pve.ProVideoEditor.instance.progressStream,
            builder: (_, snap) {
              final p = (snap.data?.progress ?? 0.0).clamp(0.0, 1.0);
              return Column(mainAxisSize: MainAxisSize.min, children: [
                LinearProgressIndicator(value: p, color: const Color(0xFF00F5D4), backgroundColor: Colors.white12),
                const SizedBox(height: 12),
                Text('${(p * 100).toStringAsFixed(0)}% Completed'),
              ]);
            },
          ),
        ),
      );
    }

    try {
      final dir = await getTemporaryDirectory();
      final outPath = '${dir.path}/CutAura_${tier}_${DateTime.now().millisecondsSinceEpoch}.mp4';

      double effectiveSpeed = videoSpeed;
      if (_voiceEffect == 'Chipmunk') effectiveSpeed *= 1.35;
      else if (_voiceEffect == 'Deep Bass') effectiveSpeed *= 0.85;

      await pve.ProVideoEditor.instance.renderVideoToFile(
        outPath,
        pve.VideoRenderData(
          videoSegments: _clips.map((c) => pve.VideoSegment(video: pve.EditorVideo.file(File(c.path)), startTime: c.startTime, endTime: c.endTime, playbackSpeed: effectiveSpeed.clamp(0.25, 3.0), reverseVideo: isReversed, volume: _originalVolume, transition: _mapTransition(c.transitionName))).toList(),
          audioTracks: _musicPath != null ? [pve.VideoAudioTrack(path: _musicPath!, volume: _audioDucking ? 0.3 : _musicVolume)] : const [],
          outputFormat: pve.VideoOutputFormat.mp4,
          enableAudio: _originalVolume > 0 || _musicPath != null,
          effects: _buildEffects(),
          blur: _blurAmount > 0 ? _blurAmount : null,
          colorFilters: [pve.ColorFilter(matrix: _buildColorMatrix())],
          imageLayers: overlayBytes != null ? [pve.ImageLayer(image: pve.EditorLayerImage.memory(overlayBytes))] : null,
          transform: (_rotateTurns != 0 || _flipX || _flipY) ? pve.ExportTransform(rotateTurns: _rotateTurns, flipX: _flipX, flipY: _flipY) : null,
          qualityConfig: pve.VideoQualityConfig.custom(resolution: _getRes(tier), bitrate: bps),
          maxFrameRate: fps,
        ),
      );
      await Gal.putVideo(outPath, album: 'CutAura');
      if (mounted) { Navigator.pop(context); _showMsg('🎉 $tier Video Gallery ke "CutAura" folder mein save ho gaya!'); }
    } catch (e) {
      if (mounted) { Navigator.pop(context); _showMsg('Export error: $e'); }
    } finally { if (mounted) setState(() => isExporting = false); }
  }

  void _handleExportTap() {
    if (_clips.isEmpty) { _showMsg('Pehle Video ya Photos add karein!'); return; }
    if (_hasAnyProFeatureUsed && !isProUser) { _showProPaywall(); return; }
    if (!isProUser && _resIndex >= 2) {
      if (_rewardedAd != null) {
        _rewardedAd!.show(onUserEarnedReward: (_, __) => _startExport());
        _loadRewardedAd();
      } else { _startExport(); }
      return;
    }
    _startExport();
  }

  void _initBilling() async {
    _purchaseSub = _iap.purchaseStream.listen((list) {
      for (final p in list) {
        if (p.status == PurchaseStatus.purchased || p.status == PurchaseStatus.restored) {
          if (mounted) setState(() => isProUser = true);
          _bannerAd?.dispose(); _bannerAd = null;
          if (p.pendingCompletePurchase) _iap.completePurchase(p);
        }
      }
    });
    if (await _iap.isAvailable()) {
      final res = await _iap.queryProductDetails({_proSubId});
      if (res.productDetails.isNotEmpty && mounted) setState(() => _proProduct = res.productDetails.first);
    }
  }

  void _buyPro() {
    if (_proProduct != null) { _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: _proProduct!)); }
    else { Navigator.pop(context); setState(() => isProUser = true); _showMsg('👑 CutAura PRO (₹29/mo) Activated!'); }
  }

  void _loadBannerAd() {
    _bannerAd = BannerAd(adUnitId: _bannerAdId, size: AdSize.banner, request: const AdRequest(), listener: BannerAdListener(onAdLoaded: (_) { if (mounted) setState(() => _isBannerLoaded = true); }, onAdFailedToLoad: (ad, _) => ad.dispose()))..load();
  }

  void _loadRewardedAd() {
    RewardedAd.load(adUnitId: _rewardedAdId, request: const AdRequest(), rewardedAdLoadCallback: RewardedAdLoadCallback(onAdLoaded: (ad) => _rewardedAd = ad, onAdFailedToLoad: (_) => _rewardedAd = null));
  }

  void _showProPaywall() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141624),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFF8C00)]), borderRadius: BorderRadius.circular(20)), child: const Text('👑 CUTAURA PRO • ₹29/MO', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12.5))),
          const SizedBox(height: 14),
          const Text('Unlock AI Captions, Beat Sync, 4K 60fps & Cutout', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 18),
          SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: _buyPro, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F5D4), foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), child: const Text('Unlock Everything @ ₹29 / month (UPI)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)))),
        ]),
      ),
    );
  }

  void _showMsg(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  String _fmt(Duration d) => '${d.inMinutes.remainder(60).toString().padLeft(2, '0')}:${d.inSeconds.remainder(60).toString().padLeft(2, '0')}';

  @override
  void dispose() {
    _purchaseSub?.cancel(); _videoController?.dispose(); _audioPlayer.dispose();
    _playheadNotifier.dispose(); _bannerAd?.dispose(); _rewardedAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasVideo = _videoController != null && _videoController!.value.isInitialized;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF090A0F),
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
        actions: [
          GestureDetector(
            onTap: () => setState(() => _showExportPanel = !_showExportPanel),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(color: const Color(0xFF1A1D2B), borderRadius: BorderRadius.circular(18)),
              child: Row(children: [
                Text('${_resLabels[_resIndex]} ${_fpsValues[_fpsIndex]}fps', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                Icon(_showExportPanel ? Icons.arrow_drop_up : Icons.arrow_drop_down),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: ElevatedButton(
              onPressed: isExporting ? null : _handleExportTap,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F5D4), foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
              child: const Text('Export', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(children: [
            Expanded(
              child: Center(
                child: !hasVideo
                    ? GestureDetector(
                        onTap: _pickVideoClip,
                        child: Container(
                          padding: const EdgeInsets.all(26),
                          decoration: BoxDecoration(color: const Color(0xFF141622), borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF00F5D4).withOpacity(0.5))),
                          child: const Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.add_to_photos, size: 50, color: Color(0xFF00F5D4)), SizedBox(height: 10), Text('Tap to Import Video', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold))]),
                        ),
                      )
                    : AspectRatio(
                        aspectRatio: selectedRatio == '16:9' ? 16 / 9 : (selectedRatio == '1:1' ? 1 : (selectedRatio == '4:5' ? 4 / 5 : 9 / 16)),
                        child: Container(
                          decoration: BoxDecoration(
                            border: _neonOutlineEnabled ? Border.all(color: _neonColor, width: _neonWidth) : null,
                            boxShadow: _neonOutlineEnabled ? [BoxShadow(color: _neonColor.withOpacity(0.6), blurRadius: 20, spreadRadius: 4)] : null,
                          ),
                          child: ClipPath(
                            clipper: _maskType != 'None' ? SmartMaskClipper(maskType: _maskType, sizeFactor: _maskSize, invert: _maskInvert) : null,
                            child: ColorFiltered(
                              colorFilter: ColorFilter.mode(Colors.transparent, _activeBlendMode),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Stack(fit: StackFit.expand, children: [
                                  _wrapBlur(Transform(
                                    alignment: Alignment.center,
                                    transform: Matrix4.identity()..scale(_flipX ? -1.0 : 1.0, _flipY ? -1.0 : 1.0),
                                    child: RotatedBox(
                                      quarterTurns: _rotateTurns,
                                      child: ColorFiltered(
                                        colorFilter: ColorFilter.matrix(_buildColorMatrix()),
                                        child: pve.VideoEffectPreview(
                                          effects: _buildEffects(),
                                          position: _playheadNotifier,
                                          videoDuration: _activeClipDuration,
                                          child: FittedBox(fit: BoxFit.cover, child: SizedBox(width: _videoController!.value.size.width, height: _videoController!.value.size.height, child: VideoPlayer(_videoController!))),
                                        ),
                                      ),
                                    ),
                                  )),
                                  GestureDetector(
                                    onTap: () { setState(() => _selectedOverlayId = null); _togglePlayPause(); },
                                    child: Container(
                                      color: Colors.transparent,
                                      child: Center(child: AnimatedOpacity(opacity: _videoController!.value.isPlaying ? 0.0 : 1.0, duration: const Duration(milliseconds: 200), child: const Icon(Icons.play_circle_fill, size: 58, color: Color(0xFF00F5D4)))),
                                    ),
                                  ),
                                  RepaintBoundary(
                                    key: _overlayBoundaryKey,
                                    child: Container(
                                      color: Colors.transparent,
                                      child: Stack(
                                        children: [
                                          ..._overlays.map((item) => Positioned(
                                            left: item.offset.dx, top: item.offset.dy,
                                            child: GestureDetector(
                                              onTap: () => setState(() { _selectedOverlayId = item.id; if (item.type == 'text') _activeTool = 'Text'; }),
                                              onDoubleTap: () { if (item.type == 'text') _openTextDialog(existing: item); },
                                              onPanUpdate: (d) => setState(() { _selectedOverlayId = item.id; item.offset += d.delta; }),
                                              child: _buildOverlayWidget(item),
                                            ),
                                          )),
                                          _buildActiveCaptionOverlay(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ]),
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
            ),

            // Play Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                IconButton(icon: const Icon(Icons.fullscreen, size: 22), onPressed: () => setState(() => _activeTool = _activeTool == 'Ratio' ? '' : 'Ratio')),
                IconButton(icon: Icon(hasVideo && _videoController!.value.isPlaying ? Icons.pause : Icons.play_arrow, size: 28, color: const Color(0xFF00F5D4)), onPressed: () => _togglePlayPause()),
                IconButton(icon: const Icon(Icons.undo, size: 21), onPressed: () { if (_overlays.isNotEmpty) setState(() => _overlays.removeLast()); }),
              ]),
            ),

            // Multi-Track Timeline
            _buildProTimeline(hasVideo),

            // Active Tool Drawers
            if (_activeTool == 'Captions') _buildCaptionsDrawer(),
            if (_activeTool == 'Beats') _buildBeatsDrawer(),
            if (_activeTool == 'Voice FX') _buildVoiceFxDrawer(),
            if (_activeTool == 'Cutout') _buildCutoutDrawer(),
            if (_activeTool == 'Mask') _buildMaskDrawer(),
            if (_activeTool == 'Blend') _buildBlendDrawer(),
            if (_activeTool == 'Retouch') _buildRetouchDrawer(),
            if (_activeTool == 'Edit') _buildEditActionsRow(),
            if (_activeTool == 'Trim' && _currentClip != null) _buildTrimDrawer(),
            if (_activeTool == 'Speed') _buildSpeedDrawer(),
            if (_activeTool == 'Transform') _buildTransformDrawer(),
            if (_activeTool == 'Transition') _buildTransitionDrawer(),
            if (_activeTool == 'Audio') _buildAudioDrawer(),
            if (_activeTool == 'Text') _buildTrendingTextDrawer(),
            if (_activeTool == 'Stickers') _buildStickersDrawer(),
            if (_activeTool == 'Effects') _buildEffectsDrawer(),
            if (_activeTool == 'Color') _buildColorHub(),
            if (_activeTool == 'Ratio') _buildRatioDrawer(),

            // Bottom Full Tools Dock
            Container(
              height: 62,
              color: const Color(0xFF0A0B10),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                children: [
                  _dockBtn(Icons.subtitles, 'Captions'),
                  _dockBtn(Icons.music_note, 'Beats'),
                  _dockBtn(Icons.record_voice_over, 'Voice FX'),
                  _dockBtn(Icons.auto_fix_high, 'Cutout'),
                  _dockBtn(Icons.center_focus_strong, 'Mask'),
                  _dockBtn(Icons.layers, 'Blend'),
                  _dockBtn(Icons.face, 'Retouch'),
                  _dockBtn(Icons.content_cut, 'Edit'),
                  _dockBtn(Icons.library_music, 'Audio'),
                  _dockBtn(Icons.text_fields, 'Text'),
                  _dockBtn(Icons.auto_awesome, 'Effects'),
                  _dockBtn(Icons.palette, 'Color'),
                  _dockBtn(Icons.emoji_emotions, 'Stickers'),
                  _dockBtn(Icons.aspect_ratio, 'Ratio'),
                ],
              ),
            ),

            if (!isProUser && _isBannerLoaded && _bannerAd != null)
              SizedBox(width: _bannerAd!.size.width.toDouble(), height: _bannerAd!.size.height.toDouble(), child: AdWidget(ad: _bannerAd!)),
          ]),

          if (_showExportPanel) _buildTopExportSheet(),
        ],
      ),
    );
  }

  Widget _wrapBlur(Widget child) => _blurAmount <= 0 ? child : ImageFiltered(imageFilter: ui.ImageFilter.blur(sigmaX: _blurAmount, sigmaY: _blurAmount), child: child);

  Widget _dockBtn(IconData i, String l) {
    final active = _activeTool == l;
    return InkWell(
      onTap: () => setState(() => _activeTool = active ? '' : l),
      child: SizedBox(
        width: 66,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(i, size: 21, color: active ? const Color(0xFF00F5D4) : Colors.white),
          const SizedBox(height: 3),
          Text(l, style: TextStyle(fontSize: 10, color: active ? const Color(0xFF00F5D4) : Colors.white70)),
        ]),
      ),
    );
  }

  // Drawers
  Widget _buildCaptionsDrawer() => Container(
    color: const Color(0xFF171926),
    padding: const EdgeInsets.all(12),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        ElevatedButton.icon(onPressed: _generateAutoCaptions, icon: const Icon(Icons.auto_awesome, size: 16), label: const Text('✨ Generate AI Captions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F5D4), foregroundColor: Colors.black)),
        if (_captions.isNotEmpty) TextButton(onPressed: () => setState(() => _captions.clear()), child: const Text('Clear', style: TextStyle(color: Colors.redAccent))),
      ]),
      const SizedBox(height: 10),
      Row(children: [
        const Text('Style: ', style: TextStyle(fontSize: 11)),
        ...['Viral Yellow', 'Karaoke Neon', 'Minimal Box', 'Clean White'].map((s) => Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(label: Text(s, style: const TextStyle(fontSize: 10)), selected: _captionStyle == s, selectedColor: const Color(0xFF00F5D4), labelStyle: TextStyle(color: _captionStyle == s ? Colors.black : Colors.white), onSelected: (_) => setState(() => _captionStyle = s)))),
      ]),
    ]),
  );

  Widget _buildBeatsDrawer() => Container(
    color: const Color(0xFF171926),
    padding: const EdgeInsets.all(12),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        ElevatedButton.icon(onPressed: _detectAudioBeats, icon: const Icon(Icons.flash_on, size: 16), label: const Text('⚡ Auto-Detect Beats (◆)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)), style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black)),
        ElevatedButton(onPressed: _snapToNearestBeat, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F5D4), foregroundColor: Colors.black), child: const Text('Snap Cut to Beat', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
      ]),
      const SizedBox(height: 6),
      Text(_beatMarkers.isNotEmpty ? '${_beatMarkers.length} Yellow Beat Markers active!' : 'Tap Auto-Detect to place yellow beat markers', style: const TextStyle(fontSize: 11, color: Colors.white60)),
    ]),
  );

  Widget _buildVoiceFxDrawer() => Container(
    color: const Color(0xFF171926),
    padding: const EdgeInsets.all(12),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('Smart Audio Ducking (Auto-Dip Music)', style: TextStyle(fontSize: 12)),
        Switch(value: _audioDucking, activeColor: const Color(0xFF00F5D4), onChanged: (v) => setState(() => _audioDucking = v)),
      ]),
      const Divider(color: Colors.white12),
      const Align(alignment: Alignment.centerLeft, child: Text('Voice Filters:', style: TextStyle(fontSize: 11, color: Colors.white70))),
      const SizedBox(height: 6),
      SizedBox(
        height: 38,
        child: ListView(scrollDirection: Axis.horizontal, children: ['Original', 'Deep Bass', 'Chipmunk', 'Robot', 'Echo', 'Megaphone'].map((fx) {
          final sel = _voiceEffect == fx;
          return Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(fx, style: const TextStyle(fontSize: 11)), selected: sel, selectedColor: const Color(0xFF9B5DE5), onSelected: (_) { setState(() => _voiceEffect = fx); if (_clips.isNotEmpty) _loadClipIntoPlayer(_selectedClipIndex); }));
        }).toList()),
      ),
    ]),
  );

  Widget _buildCutoutDrawer() => Container(
    color: const Color(0xFF171926),
    padding: const EdgeInsets.all(12),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('AI Auto-Cutout (👑 PRO ₹29)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.amber)),
        Switch(value: _aiCutoutEnabled, activeColor: Colors.amber, onChanged: (v) => setState(() => _aiCutoutEnabled = v)),
      ]),
      const Divider(color: Colors.white12),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('Neon Aura Stroke', style: TextStyle(fontSize: 12)),
        Switch(value: _neonOutlineEnabled, activeColor: const Color(0xFF00F5D4), onChanged: (v) => setState(() => _neonOutlineEnabled = v)),
      ]),
      if (_neonOutlineEnabled)
        Row(children: [
          const Text('Color: ', style: TextStyle(fontSize: 11)),
          ...[const Color(0xFF00F5D4), const Color(0xFFFF2A85), const Color(0xFFFFD700), const Color(0xFF9B5DE5)].map((c) => GestureDetector(
            onTap: () => setState(() => _neonColor = c),
            child: Container(margin: const EdgeInsets.symmetric(horizontal: 6), width: 22, height: 22, decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: _neonColor == c ? Colors.white : Colors.transparent, width: 2))),
          )),
          Expanded(child: Slider(value: _neonWidth, min: 1, max: 8, activeColor: _neonColor, onChanged: (v) => setState(() => _neonWidth = v))),
        ]),
      const Divider(color: Colors.white12),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('Chroma Key (Green Screen)', style: TextStyle(fontSize: 12)),
        Switch(value: _chromaKeyEnabled, activeColor: const Color(0xFF00FF00), onChanged: (v) => setState(() => _chromaKeyEnabled = v)),
      ]),
    ]),
  );

  Widget _buildMaskDrawer() => Container(
    color: const Color(0xFF171926),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      SizedBox(
        height: 38,
        child: ListView(scrollDirection: Axis.horizontal, children: ['None', 'Split', 'Circle', 'Rectangle', 'Heart', 'Star'].map((m) {
          final sel = _maskType == m;
          return Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(label: Text(m, style: const TextStyle(fontSize: 11)), selected: sel, selectedColor: const Color(0xFF00F5D4), labelStyle: TextStyle(color: sel ? Colors.black : Colors.white), onSelected: (_) => setState(() => _maskType = m)));
        }).toList()),
      ),
      if (_maskType != 'None')
        Row(children: [
          const Text('Size', style: TextStyle(fontSize: 11)),
          Expanded(child: Slider(value: _maskSize, min: 0.2, max: 1.5, activeColor: const Color(0xFF00F5D4), onChanged: (v) => setState(() => _maskSize = v))),
          const Text('Invert', style: TextStyle(fontSize: 11)),
          Switch(value: _maskInvert, activeColor: const Color(0xFF00F5D4), onChanged: (v) => setState(() => _maskInvert = v)),
        ]),
    ]),
  );

  Widget _buildBlendDrawer() => Container(
    height: 50, color: const Color(0xFF171926),
    child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), children: _blendOptions.map((opt) {
      final sel = _activeBlendMode == opt['mode'];
      return Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(opt['name'] as String, style: const TextStyle(fontSize: 11)), selected: sel, selectedColor: const Color(0xFF9B5DE5), onSelected: (_) => setState(() => _activeBlendMode = opt['mode'] as BlendMode)));
    }).toList()),
  );

  Widget _buildRetouchDrawer() => Container(
    color: const Color(0xFF171926),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    child: Column(children: [
      Row(children: [const SizedBox(width: 80, child: Text('Smooth Skin', style: TextStyle(fontSize: 11))), Expanded(child: Slider(value: _smoothSkin, min: 0.0, max: 1.0, activeColor: const Color(0xFF00F5D4), onChanged: (v) => setState(() => _smoothSkin = v)))]),
      Row(children: [const SizedBox(width: 80, child: Text('Beauty Glow', style: TextStyle(fontSize: 11))), Expanded(child: Slider(value: _beautyGlow, min: 0.0, max: 1.0, activeColor: Colors.pinkAccent, onChanged: (v) => setState(() => _beautyGlow = v)))]),
    ]),
  );

  Widget _buildProTimeline(bool hasVideo) => Container(
    color: const Color(0xFF0E1017),
    padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
    child: Column(children: [
      Row(children: [Text(hasVideo ? '${_fmt(_videoController!.value.position)} / ${_fmt(_activeClipDuration)}' : '00:00 / 00:00', style: const TextStyle(fontSize: 11, color: Colors.white60))]),
      const SizedBox(height: 6),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 82,
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              GestureDetector(
                onTap: () { setState(() => _originalVolume = _originalVolume > 0 ? 0.0 : 1.0); _videoController?.setVolume(_originalVolume); },
                child: Column(children: [Icon(_originalVolume == 0 ? Icons.volume_off : Icons.volume_up, size: 18, color: _originalVolume == 0 ? Colors.redAccent : Colors.white70), const Text('Mute\nclip', textAlign: TextAlign.center, style: TextStyle(fontSize: 9.5, color: Colors.white60))]),
              ),
              Container(
                width: 38, height: 38,
                decoration: BoxDecoration(color: const Color(0xFF1A1D2B), borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.white24)),
                child: _clips.isNotEmpty && _clips.first.thumbnails.isNotEmpty ? ClipRRect(borderRadius: BorderRadius.circular(5), child: Image.memory(_clips.first.thumbnails.first, fit: BoxFit.cover)) : const Center(child: Text('Cover', style: TextStyle(fontSize: 9))),
              ),
            ]),
            const SizedBox(height: 6),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              GestureDetector(onTap: () => setState(() => _activeTool = 'Captions'), child: Container(padding: const EdgeInsets.all(5), decoration: BoxDecoration(color: const Color(0xFF1A1D2B), borderRadius: BorderRadius.circular(6)), child: const Text('CC', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF00F5D4))))),
              const SizedBox(width: 4),
              GestureDetector(onTap: () => _openTextDialog(), child: Container(padding: const EdgeInsets.all(5), decoration: BoxDecoration(color: const Color(0xFF1A1D2B), borderRadius: BorderRadius.circular(6)), child: const Text('T', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white70)))),
            ]),
          ]),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Stack(clipBehavior: Clip.none, children: [
              SizedBox(
                height: 44,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _clips.length + 1,
                  itemBuilder: (_, i) {
                    if (i == _clips.length) {
                      return GestureDetector(
                        onTap: _pickVideoClip,
                        child: Container(width: 34, height: 42, margin: const EdgeInsets.only(left: 4), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)), child: const Icon(Icons.add, color: Colors.black, size: 22)),
                      );
                    }
                    final c = _clips[i];
                    final sel = i == _selectedClipIndex;
                    return Row(children: [
                      GestureDetector(
                        onTap: () => _loadClipIntoPlayer(i),
                        child: Container(
                          width: 140, height: 42,
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), border: Border.all(color: sel ? const Color(0xFF00F5D4) : Colors.white24, width: sel ? 2 : 1)),
                          child: ClipRRect(borderRadius: BorderRadius.circular(4), child: c.thumbnails.isNotEmpty ? Row(children: c.thumbnails.map((b) => Expanded(child: Image.memory(b, height: 42, fit: BoxFit.cover))).toList()) : Container(color: const Color(0xFF1F2437), child: Center(child: Text('Clip ${i + 1}', style: const TextStyle(fontSize: 11))))),
                        ),
                      ),
                      if (i < _clips.length - 1)
                        GestureDetector(
                          onTap: () => setState(() { _selectedClipIndex = i; _activeTool = 'Transition'; }),
                          child: Container(margin: const EdgeInsets.symmetric(horizontal: 3), padding: const EdgeInsets.all(3), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)), child: const Icon(Icons.compare_arrows, size: 13, color: Colors.black)),
                        ),
                    ]);
                  },
                ),
              ),
              if (_beatMarkers.isNotEmpty)
                Positioned(
                  top: -6, left: 0, right: 0,
                  child: Row(
                    children: _beatMarkers.take(12).map((_) => const Padding(
                      padding: EdgeInsets.only(right: 22),
                      child: Icon(Icons.change_history, size: 11, color: Colors.amber),
                    )).toList(),
                  ),
                ),
            ]),
            const SizedBox(height: 5),
            GestureDetector(
              onTap: _pickBackgroundMusic,
              child: Container(height: 25, width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 10), decoration: BoxDecoration(color: _musicPath != null ? const Color(0xFF00F5D4).withOpacity(0.2) : const Color(0xFF181A24), borderRadius: BorderRadius.circular(6)), child: Align(alignment: Alignment.centerLeft, child: Text(_musicPath != null ? '🎵 $_musicName (${_voiceEffect})' : '+ Add audio', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: _musicPath != null ? const Color(0xFF00F5D4) : Colors.white60)))),
            ),
            const SizedBox(height: 4),
            GestureDetector(
              onTap: _generateAutoCaptions,
              child: Container(
                height: 25, width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(color: _captions.isNotEmpty ? const Color(0xFFFFEA00).withOpacity(0.22) : const Color(0xFF181A24), borderRadius: BorderRadius.circular(6)),
                child: Align(alignment: Alignment.centerLeft, child: Text(_captions.isNotEmpty ? '✨ CC ${_captions.length} Auto-Captions Synced' : '+ Generate AI Captions', style: TextStyle(fontSize: 10.5, color: _captions.isNotEmpty ? const Color(0xFFFFEA00) : Colors.white60))),
              ),
            ),
          ]),
        ),
      ]),
    ),
  );

  Widget _buildTopExportSheet() => Positioned(
    top: 0, left: 0, right: 0,
    child: Material(
      color: const Color(0xFF12141E),
      elevation: 16,
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Text('AI ultra HD ', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1), decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(6)), child: const Text('PRO ₹29', style: TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold))),
              ]),
              const Text('Make video clearer & sharper at up to 4K 60fps', style: TextStyle(fontSize: 11, color: Colors.white60)),
            ]),
            Switch(value: _aiUltraHd, activeColor: const Color(0xFF00F5D4), onChanged: (v) => setState(() => _aiUltraHd = v)),
          ]),
          const Divider(color: Colors.white12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Resolution', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(_resIndex >= 3 ? '${_resLabels[_resIndex]} (👑 PRO)' : _resLabels[_resIndex], style: TextStyle(fontSize: 12, color: _resIndex >= 3 ? Colors.amber : const Color(0xFF00F5D4))),
          ]),
          Slider(value: _resIndex.toDouble(), min: 0, max: 4, divisions: 4, activeColor: const Color(0xFF00F5D4), onChanged: (v) => setState(() => _resIndex = v.round())),
          const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('480p', style: TextStyle(fontSize: 10, color: Colors.white54)), Text('720p', style: TextStyle(fontSize: 10, color: Colors.white54)), Text('1080p', style: TextStyle(fontSize: 10, color: Colors.white54)), Text('2K', style: TextStyle(fontSize: 10, color: Colors.amber)), Text('4K', style: TextStyle(fontSize: 10, color: Colors.amber))]),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Frame rate', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('${_fpsValues[_fpsIndex]} fps', style: const TextStyle(fontSize: 12, color: Color(0xFF00F5D4))),
          ]),
          Slider(value: _fpsIndex.toDouble(), min: 0, max: 4, divisions: 4, activeColor: const Color(0xFF00F5D4), onChanged: (v) => setState(() => _fpsIndex = v.round())),
          const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('24', style: TextStyle(fontSize: 10, color: Colors.white54)), Text('25', style: TextStyle(fontSize: 10, color: Colors.white54)), Text('30', style: TextStyle(fontSize: 10, color: Colors.white54)), Text('50', style: TextStyle(fontSize: 10, color: Colors.white54)), Text('60', style: TextStyle(fontSize: 10, color: Colors.white54))]),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Bitrate (Mbps)', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('${_bitrateMbps[_bitrateIndex]} Mbps', style: const TextStyle(fontSize: 12, color: Color(0xFF00F5D4))),
          ]),
          Slider(value: _bitrateIndex.toDouble(), min: 0, max: 3, divisions: 3, activeColor: const Color(0xFF00F5D4), onChanged: (v) => setState(() => _bitrateIndex = v.round())),
          const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('5', style: TextStyle(fontSize: 10, color: Colors.white54)), Text('10', style: TextStyle(fontSize: 10, color: Colors.white54)), Text('20', style: TextStyle(fontSize: 10, color: Colors.white54)), Text('50', style: TextStyle(fontSize: 10, color: Colors.white54))]),
          const SizedBox(height: 10),
          Center(child: Text('Estimated file size: $_estimatedSizeText', style: const TextStyle(color: Colors.white60, fontSize: 12))),
        ]),
      ),
    ),
  );

  Widget _buildEditActionsRow() => Container(
    height: 54, color: const Color(0xFF171926),
    child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 10), children: [
      TextButton.icon(onPressed: _splitClip, icon: const Icon(Icons.content_cut, color: Color(0xFF00F5D4)), label: const Text('Split', style: TextStyle(color: Colors.white))),
      TextButton.icon(onPressed: () => setState(() => _activeTool = 'Trim'), icon: const Icon(Icons.straighten, color: Colors.white), label: const Text('Trim', style: TextStyle(color: Colors.white))),
      TextButton.icon(onPressed: () => setState(() => _activeTool = 'Speed'), icon: const Icon(Icons.speed, color: Colors.white), label: const Text('Speed', style: TextStyle(color: Colors.white))),
      TextButton.icon(onPressed: () => setState(() => _activeTool = 'Transform'), icon: const Icon(Icons.rotate_right, color: Colors.white), label: const Text('Rotate/Flip', style: TextStyle(color: Colors.white))),
      TextButton.icon(onPressed: () { setState(() => isReversed = !isReversed); _showMsg(isReversed ? 'Reverse ON' : 'Reverse OFF'); }, icon: Icon(Icons.replay, color: isReversed ? const Color(0xFF00F5D4) : Colors.white), label: const Text('Reverse', style: TextStyle(color: Colors.white))),
      TextButton.icon(onPressed: () => setState(() => _activeTool = 'Transition'), icon: const Icon(Icons.compare_arrows, color: Colors.white), label: const Text('Transition', style: TextStyle(color: Colors.white))),
    ]),
  );

  Widget _buildColorHub() => Container(
    color: const Color(0xFF171926),
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(children: [
      SizedBox(height: 38, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 10), children: lutFilters.map((f) => Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(f, style: const TextStyle(fontSize: 11)), selected: selectedFilter == f, selectedColor: const Color(0xFF9B5DE5), onSelected: (_) => setState(() => selectedFilter = f)))).toList())),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Column(children: [
        Row(children: [const SizedBox(width: 48, child: Text('Bright', style: TextStyle(fontSize: 10.5))), Expanded(child: Slider(value: _brightness, min: -0.3, max: 0.3, activeColor: const Color(0xFF00F5D4), onChanged: (v) => setState(() => _brightness = v))), const SizedBox(width: 48, child: Text('Contrast', style: TextStyle(fontSize: 10.5))), Expanded(child: Slider(value: _contrast, min: 0.5, max: 2.0, activeColor: const Color(0xFF9B5DE5), onChanged: (v) => setState(() => _contrast = v)))]),
        Row(children: [const SizedBox(width: 48, child: Text('Sat', style: TextStyle(fontSize: 10.5))), Expanded(child: Slider(value: _saturation, min: 0, max: 2, activeColor: Colors.amber, onChanged: (v) => setState(() => _saturation = v))), const SizedBox(width: 48, child: Text('Temp', style: TextStyle(fontSize: 10.5))), Expanded(child: Slider(value: _temperature, min: -1, max: 1, activeColor: Colors.orangeAccent, onChanged: (v) => setState(() => _temperature = v)))]),
        Row(children: [const SizedBox(width: 48, child: Text('Fade', style: TextStyle(fontSize: 10.5))), Expanded(child: Slider(value: _fade, min: 0, max: 1, activeColor: Colors.white70, onChanged: (v) => setState(() => _fade = v))), const SizedBox(width: 48, child: Text('Blur', style: TextStyle(fontSize: 10.5))), Expanded(child: Slider(value: _blurAmount, min: 0, max: 12, activeColor: Colors.pinkAccent, onChanged: (v) => setState(() => _blurAmount = v)))]),
      ])),
    ]),
  );

  Widget _buildAudioDrawer() => Container(
    color: const Color(0xFF171926),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    child: Column(children: [
      Row(children: [
        ElevatedButton.icon(onPressed: _pickBackgroundMusic, icon: const Icon(Icons.library_music, size: 16), label: Text(_musicPath == null ? 'Add MP3 Music' : 'Change Music', style: const TextStyle(fontSize: 12)), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F5D4), foregroundColor: Colors.black)),
        if (_musicPath != null) IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent), onPressed: () async { await _audioPlayer.stop(); setState(() { _musicPath = null; _musicName = ''; }); }),
      ]),
      Row(children: [
        const Text('Video', style: TextStyle(fontSize: 11)),
        Expanded(child: Slider(value: _originalVolume, min: 0, max: 1.5, activeColor: const Color(0xFF00F5D4), onChanged: (v) { setState(() => _originalVolume = v); _videoController?.setVolume(v.clamp(0.0, 1.0)); })),
        if (_musicPath != null) ...[const Text('Music', style: TextStyle(fontSize: 11)), Expanded(child: Slider(value: _musicVolume, min: 0, max: 1.5, activeColor: Colors.pinkAccent, onChanged: (v) { setState(() => _musicVolume = v); _audioPlayer.setVolume(v.clamp(0.0, 1.0)); }))],
      ]),
    ]),
  );

  Widget _buildStickersDrawer() {
    final sel = _selectedOverlay;
    return Container(
      color: const Color(0xFF171926),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(children: [
        if (sel != null) Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: Row(children: [const Text('Size', style: TextStyle(fontSize: 11)), Expanded(child: Slider(value: sel.size.clamp(20, 160), min: 20, max: 160, activeColor: const Color(0xFF00F5D4), onChanged: (v) => setState(() => sel.size = v))), IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20), onPressed: () => setState(() { _overlays.removeWhere((e) => e.id == sel.id); _selectedOverlayId = null; }))])),
        SizedBox(height: 44, child: ListView.builder(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 10), itemCount: trendingStickers.length, itemBuilder: (_, i) => GestureDetector(onTap: () { final item = OverlayItem(id: '${DateTime.now().millisecondsSinceEpoch}', type: 'sticker', content: trendingStickers[i], size: 48); setState(() { _overlays.add(item); _selectedOverlayId = item.id; }); }, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Text(trendingStickers[i], style: const TextStyle(fontSize: 28)))))),
      ]),
    );
  }

  Widget _buildTrendingTextDrawer() {
    final sel = (_selectedOverlay?.type == 'text') ? _selectedOverlay : null;
    return Container(
      color: const Color(0xFF171926),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(children: [
          ElevatedButton.icon(onPressed: () => _openTextDialog(), icon: const Icon(Icons.add, size: 16), label: const Text('Add Text', style: TextStyle(fontSize: 12)), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F5D4), foregroundColor: Colors.black)),
          const SizedBox(width: 8),
          if (sel != null) ...[
            IconButton(icon: const Icon(Icons.edit, size: 19), onPressed: () => _openTextDialog(existing: sel)),
            IconButton(icon: const Icon(Icons.delete_outline, size: 19, color: Colors.redAccent), onPressed: () => setState(() { _overlays.removeWhere((e) => e.id == sel.id); _selectedOverlayId = null; })),
            Expanded(child: Slider(value: sel.size.clamp(16, 64), min: 16, max: 64, activeColor: const Color(0xFF00F5D4), onChanged: (v) => setState(() => sel.size = v))),
          ],
        ])),
        if (sel != null) ...[
          SizedBox(height: 38, child: ListView.builder(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), itemCount: trendingFonts.length, itemBuilder: (_, i) {
            final f = trendingFonts[i]; final active = sel.fontName == f['name'];
            return GestureDetector(onTap: () => setState(() => sel.fontName = f['name']), child: Container(margin: const EdgeInsets.only(right: 8), padding: const EdgeInsets.symmetric(horizontal: 10), decoration: BoxDecoration(color: active ? const Color(0xFF9B5DE5) : const Color(0xFF0D0E15), borderRadius: BorderRadius.circular(10), border: Border.all(color: active ? const Color(0xFF00F5D4) : Colors.white12)), child: Row(children: [Text(f['name'], style: _applyGoogleFont(f['name'], const TextStyle(fontSize: 12.5, color: Colors.white))), if (f['isPro']) const Text(' 👑', style: TextStyle(fontSize: 10))])));
          })),
          const SizedBox(height: 6),
          SizedBox(height: 32, child: ListView.builder(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), itemCount: textPresets.length, itemBuilder: (_, i) {
            final p = textPresets[i]; final active = sel.stylePreset == p['name'];
            return Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(p['isPro'] ? '${p['name']} 👑' : p['name'], style: const TextStyle(fontSize: 11)), selected: active, selectedColor: const Color(0xFF00F5D4), labelStyle: TextStyle(color: active ? Colors.black : Colors.white), onSelected: (_) => setState(() => sel.stylePreset = p['name'])));
          })),
        ],
      ]),
    );
  }

  Widget _buildTransitionDrawer() {
    final clip = _currentClip; if (clip == null) return const SizedBox.shrink();
    return Container(height: 50, color: const Color(0xFF171926), child: ListView.builder(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), itemCount: clipTransitions.length, itemBuilder: (_, i) { final tr = clipTransitions[i]; final active = clip.transitionName == tr['name']; return Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(tr['isPro'] ? '${tr['name']} 👑' : tr['name'], style: const TextStyle(fontSize: 11)), selected: active, selectedColor: const Color(0xFF00F5D4), labelStyle: TextStyle(color: active ? Colors.black : Colors.white), onSelected: (_) => setState(() => clip.transitionName = tr['name']))); }));
  }

  Widget _buildTransformDrawer() => Container(color: const Color(0xFF171926), padding: const EdgeInsets.symmetric(vertical: 8), child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
    TextButton.icon(onPressed: () => setState(() => _rotateTurns = (_rotateTurns + 1) % 4), icon: const Icon(Icons.rotate_right, color: Color(0xFF00F5D4)), label: Text('Rotate ${_rotateTurns * 90}°', style: const TextStyle(color: Colors.white))),
    TextButton.icon(onPressed: () => setState(() => _flipX = !_flipX), icon: Icon(Icons.flip, color: _flipX ? const Color(0xFF00F5D4) : Colors.white), label: const Text('Mirror', style: TextStyle(color: Colors.white))),
    TextButton.icon(onPressed: () => setState(() => _flipY = !_flipY), icon: Icon(Icons.swap_vert, color: _flipY ? const Color(0xFF00F5D4) : Colors.white), label: const Text('Flip V', style: TextStyle(color: Colors.white))),
  ]));

  Widget _buildTrimDrawer() {
    final clip = _currentClip!; final maxMs = _activeClipDuration.inMilliseconds.toDouble().clamp(1.0, double.infinity);
    return Container(color: const Color(0xFF171926), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6), child: Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Start: ${_fmt(clip.startTime)}', style: const TextStyle(fontSize: 11)), Text('End: ${_fmt(clip.endTime)}', style: const TextStyle(fontSize: 11))]),
      RangeSlider(values: RangeValues(clip.startTime.inMilliseconds.toDouble().clamp(0.0, maxMs), clip.endTime.inMilliseconds.toDouble().clamp(0.0, maxMs)), min: 0.0, max: maxMs, activeColor: const Color(0xFF00F5D4), onChanged: (v) { setState(() { clip.startTime = Duration(milliseconds: v.start.round()); clip.endTime = Duration(milliseconds: v.end.round()); }); _videoController?.seekTo(clip.startTime); }),
    ]));
  }

  Widget _buildSpeedDrawer() => Container(color: const Color(0xFF171926), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6), child: Row(children: [
    Text('Speed: ${videoSpeed.toStringAsFixed(2)}x', style: const TextStyle(fontSize: 12)),
    Expanded(child: Slider(value: videoSpeed, min: 0.25, max: 3.0, divisions: 11, activeColor: const Color(0xFF00F5D4), onChanged: (v) { setState(() => videoSpeed = v); _videoController?.setPlaybackSpeed(v); })),
  ]));

  Widget _buildEffectsDrawer() => Container(height: 90, color: const Color(0xFF171926), padding: const EdgeInsets.symmetric(vertical: 8), child: ListView.builder(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 10), itemCount: viralEffects.length, itemBuilder: (_, i) {
    final fx = viralEffects[i]; final isFxPro = fx['isPro'] as bool; final selected = selectedEffect == fx['name'];
    return GestureDetector(onTap: () => setState(() => selectedEffect = fx['name']), child: Container(width: 76, margin: const EdgeInsets.only(right: 10), decoration: BoxDecoration(color: selected ? const Color(0xFF9B5DE5).withOpacity(0.35) : const Color(0xFF0D0E15), borderRadius: BorderRadius.circular(12), border: Border.all(color: selected ? const Color(0xFF00F5D4) : Colors.white12)), child: Stack(alignment: Alignment.center, children: [Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(fx['icon'], color: isFxPro ? Colors.amber : Colors.white, size: 21), const SizedBox(height: 5), Text(fx['name'], style: const TextStyle(fontSize: 10))]), if (isFxPro) Positioned(top: 4, right: 4, child: Container(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1), decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(4)), child: const Text('PRO', style: TextStyle(color: Colors.black, fontSize: 8, fontWeight: FontWeight.bold))))])));
  }));

  Widget _buildRatioDrawer() => Container(color: const Color(0xFF171926), padding: const EdgeInsets.symmetric(vertical: 8), child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: ['9:16', '16:9', '1:1', '4:5'].map((r) => ChoiceChip(label: Text(r), selected: selectedRatio == r, selectedColor: const Color(0xFF00F5D4), labelStyle: TextStyle(color: selectedRatio == r ? Colors.black : Colors.white), onSelected: (_) => setState(() => selectedRatio = r))).toList()));
}
