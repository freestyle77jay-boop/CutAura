import 'dart:async';
import 'dart:io';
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
  final String title;
  final String subtitle;
  final String filter;
  final String effect;
  final double speed;
  final String ratio;
  final List<Color> colors;
  final bool isPro;

  const ReelTemplate({
    required this.title,
    required this.subtitle,
    required this.filter,
    required this.effect,
    required this.speed,
    required this.ratio,
    required this.colors,
    this.isPro = false,
  });
}

const List<ReelTemplate> kReelTemplates = [
  ReelTemplate(
    title: 'Velocity Beat',
    subtitle: '9:16 • 1.5x + Beat Zoom',
    filter: 'Cyberpunk',
    effect: 'Beat Zoom',
    speed: 1.5,
    ratio: '9:16',
    colors: [Color(0xFF00F5D4), Color(0xFF3A86FF)],
    isPro: true,
  ),
  ReelTemplate(
    title: '90s Retro VHS',
    subtitle: '9:16 • Vintage + VHS',
    filter: 'Vintage',
    effect: 'VHS 90s',
    speed: 1.0,
    ratio: '9:16',
    colors: [Color(0xFFFF6B6B), Color(0xFF9B5DE5)],
    isPro: true,
  ),
  ReelTemplate(
    title: 'Golden Hour',
    subtitle: '9:16 • Warm + 0.75x Slow',
    filter: 'Golden Hour',
    effect: 'Warm Glow',
    speed: 0.75,
    ratio: '9:16',
    colors: [Color(0xFFFFB703), Color(0xFFFB8500)],
  ),
  ReelTemplate(
    title: 'Moody Cinema',
    subtitle: '16:9 • Moody + Vignette',
    filter: 'Moody Dark',
    effect: 'Vignette',
    speed: 1.0,
    ratio: '16:9',
    colors: [Color(0xFF1D3557), Color(0xFF457B9D)],
  ),
];

class CutAuraHomeScreen extends StatefulWidget {
  const CutAuraHomeScreen({super.key});

  @override
  State<CutAuraHomeScreen> createState() => _CutAuraHomeScreenState();
}

class _CutAuraHomeScreenState extends State<CutAuraHomeScreen> {
  int _navIndex = 0;

  void _openEditor({ReelTemplate? tpl, String action = 'none'}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CutAuraEditorScreen(initialTemplate: tpl, initialAction: action),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF090A0F),
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF00F5D4), Color(0xFF9B5DE5)]),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.movie_creation, color: Colors.black, size: 20),
            ),
            const SizedBox(width: 10),
            const Text('CutAura', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          ],
        ),
        actions: [
          GestureDetector(
            onTap: () => setState(() => _navIndex = 2),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFF8C00)]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(
                child: Text('👑 PRO ₹29', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ),
          ),
        ],
      ),
      body: _navIndex == 0 ? _editTab() : (_navIndex == 1 ? _templatesTab() : _proTab()),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF12141E),
        selectedItemColor: const Color(0xFF00F5D4),
        unselectedItemColor: Colors.white54,
        currentIndex: _navIndex,
        onTap: (i) => setState(() => _navIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.cut), label: 'Edit'),
          BottomNavigationBarItem(icon: Icon(Icons.auto_awesome_mosaic), label: 'Templates'),
          BottomNavigationBarItem(icon: Icon(Icons.workspace_premium), label: 'PRO ₹29'),
        ],
      ),
    );
  }

  Widget _editTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GestureDetector(
          onTap: () => _openEditor(action: 'pick_video'),
          child: Container(
            height: 148,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00F5D4), Color(0xFF3A86FF), Color(0xFF9B5DE5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(radius: 25, backgroundColor: Colors.black, child: Icon(Icons.add, color: Color(0xFF00F5D4), size: 30)),
                SizedBox(height: 10),
                Text('New Project', style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold)),
                Text('Video / Photos • 4K 60fps 50Mbps Studio', style: TextStyle(color: Colors.black87, fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text('Pro Tools', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          children: [
            _qTile(Icons.photo_library, 'Photo Reels', Colors.amber, () => _openEditor(action: 'pick_photos')),
            _qTile(Icons.four_k, '4K 60fps', const Color(0xFF00F5D4), () => _openEditor(action: 'pick_video')),
            _qTile(Icons.color_lens, 'Color Grade', Colors.pinkAccent, () => _openEditor(action: 'pick_video')),
            _qTile(Icons.music_note, 'Music Sync', Colors.lightBlueAccent, () => _openEditor(action: 'pick_video')),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Trending Templates', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            TextButton(onPressed: () => setState(() => _navIndex = 1), child: const Text('See All', style: TextStyle(color: Color(0xFF00F5D4)))),
          ],
        ),
        SizedBox(
          height: 136,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: kReelTemplates.length,
            itemBuilder: (context, i) {
              final tpl = kReelTemplates[i];
              return GestureDetector(
                onTap: () => _openEditor(tpl: tpl, action: 'pick_video'),
                child: Container(
                  width: 142,
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: tpl.colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Icon(Icons.play_circle_fill, color: Colors.black, size: 28),
                          if (tpl.isPro)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(8)),
                              child: const Text('PRO', style: TextStyle(color: Colors.amber, fontSize: 9, fontWeight: FontWeight.bold)),
                            ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tpl.title, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14)),
                          Text(tpl.subtitle, maxLines: 2, style: const TextStyle(color: Colors.black87, fontSize: 10)),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _qTile(IconData icon, String label, Color c, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(color: const Color(0xFF141622), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white10)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: c, size: 25),
            const SizedBox(height: 6),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Colors.white70)),
          ]),
        ),
      );

  Widget _templatesTab() => GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.9),
        itemCount: kReelTemplates.length,
        itemBuilder: (context, i) {
          final tpl = kReelTemplates[i];
          return GestureDetector(
            onTap: () => _openEditor(tpl: tpl, action: 'pick_video'),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(gradient: LinearGradient(colors: tpl.colors), borderRadius: BorderRadius.circular(20)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Icon(Icons.movie_filter, color: Colors.black, size: 30),
                  if (tpl.isPro)
                    Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(10)), child: const Text('👑 PRO', style: TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.bold))),
                ]),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(tpl.title, style: const TextStyle(color: Colors.black, fontSize: 17, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(tpl.subtitle, style: const TextStyle(color: Colors.black87, fontSize: 11)),
                  const SizedBox(height: 8),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(12)), child: const Text('Use Template', style: TextStyle(color: Color(0xFF00F5D4), fontSize: 11, fontWeight: FontWeight.bold))),
                ]),
              ]),
            ),
          );
        },
      );

  Widget _proTab() => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: const Color(0xFF141624), borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.amber.withOpacity(0.5))),
            child: Column(children: [
              const Icon(Icons.workspace_premium, color: Colors.amber, size: 52),
              const SizedBox(height: 10),
              const Text('CutAura PRO • ₹29 / month', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('UPI AutoPay (GPay, PhonePe, Paytm)', style: TextStyle(color: Colors.white60, fontSize: 13)),
              const SizedBox(height: 18),
              _bRow('4K 60fps Ultra HD (50 Mbps) + 2K QHD Export'),
              _bRow('100% Ad-Free + No Watermark'),
              _bRow('All Viral Shaders (VHS, Glitch, Beat Zoom, Strobe)'),
              _bRow('Pro 3D Transitions (Whip Pan, Spin, Light Leak)'),
              _bRow('Pro Gaming & Luxury Fonts + Templates'),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => _openEditor(action: 'pick_video'),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F5D4), foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  child: const Text('Open Pro Studio', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ]),
          ),
        ],
      );

  Widget _bRow(String t) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          const Icon(Icons.check_circle, color: Color(0xFF00F5D4), size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(t, style: const TextStyle(fontSize: 13))),
        ]),
      );
}

class ClipSegmentItem {
  String id;
  String path;
  Duration startTime;
  Duration endTime;
  String transitionName;
  List<Uint8List> thumbnails;

  ClipSegmentItem({
    required this.id,
    required this.path,
    required this.startTime,
    required this.endTime,
    this.transitionName = 'None',
    this.thumbnails = const [],
  });
}

class OverlayItem {
  String id;
  String type;
  String content;
  String fontName;
  String stylePreset;
  double size;
  Offset offset;

  OverlayItem({
    required this.id,
    required this.type,
    required this.content,
    this.fontName = 'Bebas Neue',
    this.stylePreset = 'Viral Yellow',
    this.size = 30,
    this.offset = const Offset(70, 140),
  });
}

class CutAuraEditorScreen extends StatefulWidget {
  final ReelTemplate? initialTemplate;
  final String initialAction;

  const CutAuraEditorScreen({super.key, this.initialTemplate, this.initialAction = 'none'});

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
  double _originalVolume = 1.0;
  double _musicVolume = 0.7;

  double videoSpeed = 1.0;
  bool isReversed = false;
  int _rotateTurns = 0;
  bool _flipX = false;
  bool _flipY = false;

  double _brightness = 0.0;
  double _contrast = 1.0;
  double _saturation = 1.0;
  double _temperature = 0.0;
  double _tint = 0.0;
  double _fade = 0.0;
  double _blurAmount = 0.0;
  bool qualityEnhance = false;

  String selectedRatio = '9:16';
  String selectedFilter = 'Original';
  String selectedEffect = 'None';

  String _mainCat = 'Edit';
  String _subTool = '';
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
    {'name': 'Bebas Neue', 'isPro': false},
    {'name': 'Anton', 'isPro': false},
    {'name': 'Oswald', 'isPro': false},
    {'name': 'Montserrat', 'isPro': false},
    {'name': 'Poppins', 'isPro': false},
    {'name': 'Archivo Black', 'isPro': false},
    {'name': 'Space Grotesk', 'isPro': false},
    {'name': 'Righteous', 'isPro': false},
    {'name': 'Syne', 'isPro': false},
    {'name': 'Pacifico', 'isPro': false},
    {'name': 'Dancing Script', 'isPro': false},
    {'name': 'Caveat', 'isPro': false},
    {'name': 'Lobster', 'isPro': false},
    {'name': 'Playfair Display', 'isPro': false},
    {'name': 'Cinzel', 'isPro': false},
    {'name': 'Bangers', 'isPro': true},
    {'name': 'Permanent Marker', 'isPro': true},
    {'name': 'Orbitron', 'isPro': true},
    {'name': 'Monoton', 'isPro': true},
    {'name': 'Press Start 2P', 'isPro': true},
  ];

  final List<Map<String, dynamic>> textPresets = [
    {'name': 'Clean White', 'isPro': false},
    {'name': 'Viral Yellow', 'isPro': false},
    {'name': 'Neon Cyan', 'isPro': false},
    {'name': 'Neon Pink', 'isPro': false},
    {'name': 'Subtitle Pill', 'isPro': false},
    {'name': 'Gold Luxury', 'isPro': true},
  ];

  final List<String> trendingStickers = ['🔥', '💯', '❤️', '😂', '✨', '👑', '🎬', '🚀', '💥', '⚡', '🎵', '🫶', '😎', '🥳', '💔', '👀'];

  final List<Map<String, dynamic>> viralEffects = [
    {'name': 'None', 'isPro': false, 'icon': Icons.block},
    {'name': 'Warm Glow', 'isPro': false, 'icon': Icons.wb_sunny},
    {'name': 'Vignette', 'isPro': false, 'icon': Icons.vignette},
    {'name': 'VHS 90s', 'isPro': true, 'icon': Icons.videocam},
    {'name': 'RGB Glitch', 'isPro': true, 'icon': Icons.broken_image},
    {'name': 'RGB Split', 'isPro': true, 'icon': Icons.grain},
    {'name': 'Old Film', 'isPro': true, 'icon': Icons.movie_filter},
    {'name': 'Beat Zoom', 'isPro': true, 'icon': Icons.zoom_in},
    {'name': 'Strobe', 'isPro': true, 'icon': Icons.flash_on},
    {'name': 'Pixelate', 'isPro': true, 'icon': Icons.grid_on},
    {'name': 'TV Static', 'isPro': true, 'icon': Icons.tv},
  ];

  final List<Map<String, dynamic>> clipTransitions = [
    {'name': 'None', 'isPro': false},
    {'name': 'Dissolve', 'isPro': false},
    {'name': 'Fade Black', 'isPro': false},
    {'name': 'Slide', 'isPro': false},
    {'name': 'Wipe', 'isPro': false},
    {'name': 'Whip Pan', 'isPro': true},
    {'name': 'Spin', 'isPro': true},
    {'name': 'Zoom In', 'isPro': true},
    {'name': 'Glitch', 'isPro': true},
    {'name': 'Light Leak', 'isPro': true},
    {'name': 'Flash', 'isPro': true},
  ];

  final List<String> lutFilters = [
    'Original', 'Cinematic', 'Moody Dark', 'Cyberpunk', 'Golden Hour',
    'Warm', 'Cool', 'Vintage', 'Pastel', 'HDR Vivid', 'Gaming Pop', 'Noir B&W',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialTemplate != null) {
      final t = widget.initialTemplate!;
      selectedFilter = t.filter;
      selectedEffect = t.effect;
      videoSpeed = t.speed;
      selectedRatio = t.ratio;
    }
    _initAdsAndBillingSafe();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialAction == 'pick_video') {
        _pickVideoClip();
      } else if (widget.initialAction == 'pick_photos') {
        _pickPhotosAndMakeVideo();
      }
    });
  }

  Future<void> _initAdsAndBillingSafe() async {
    try {
      _initBilling();
    } catch (_) {}
    try {
      await MobileAds.instance.initialize();
      if (!isProUser && mounted) {
        _loadBannerAd();
        _loadRewardedAd();
      }
    } catch (_) {}
  }

  ClipSegmentItem? get _currentClip =>
      (_clips.isNotEmpty && _selectedClipIndex < _clips.length) ? _clips[_selectedClipIndex] : null;

  OverlayItem? get _selectedOverlay {
    if (_selectedOverlayId == null) return null;
    for (final o in _overlays) {
      if (o.id == _selectedOverlayId) return o;
    }
    return null;
  }

  bool get _hasAnyProFeatureUsed {
    final fxPro = viralEffects.firstWhere((e) => e['name'] == selectedEffect)['isPro'] as bool;
    if (fxPro || qualityEnhance) return true;
    for (final c in _clips) {
      final tPro = clipTransitions.firstWhere((t) => t['name'] == c.transitionName)['isPro'] as bool;
      if (tPro) return true;
    }
    for (final o in _overlays) {
      if (o.type == 'text') {
        final fPro = trendingFonts.firstWhere((f) => f['name'] == o.fontName)['isPro'] as bool;
        final sPro = textPresets.firstWhere((s) => s['name'] == o.stylePreset)['isPro'] as bool;
        if (fPro || sPro) return true;
      }
    }
    return false;
  }

  void _showMediaImportSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF171926),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Add Photo, Video or Music', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.video_library, color: Color(0xFF00F5D4)),
              title: Text(_clips.isEmpty ? 'Import Video' : 'Add Next Video Clip (Merge)'),
              onTap: () { Navigator.pop(context); _pickVideoClip(); },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.amber),
              title: const Text('Create Video from Photos'),
              onTap: () { Navigator.pop(context); _pickPhotosAndMakeVideo(); },
            ),
            if (_clips.isNotEmpty) ...[
              ListTile(
                leading: const Icon(Icons.layers, color: Color(0xFF9B5DE5)),
                title: const Text('Add Photo / Logo Overlay (PIP)'),
                onTap: () { Navigator.pop(context); _pickPhotoOverlay(); },
              ),
              ListTile(
                leading: const Icon(Icons.music_note, color: Colors.pinkAccent),
                title: const Text('Add Background Music (MP3)'),
                onTap: () { Navigator.pop(context); _pickBackgroundMusic(); },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<List<Uint8List>> _extractFilmstripThumbs(String path, Duration dur) async {
    try {
      final int ms = dur.inMilliseconds;
      if (ms <= 0) return [];
      const int count = 6;
      final List<Duration> stamps = List.generate(count, (i) => Duration(milliseconds: ((ms * (i + 0.5)) / count).round()));
      return await pve.ProVideoEditor.instance.getThumbnails(
        pve.ThumbnailConfigs(video: pve.EditorVideo.file(File(path)), timestamps: stamps, outputSize: const Size(90, 90)),
      );
    } catch (_) {
      return [];
    }
  }

  Future<void> _pickVideoClip() async {
    final XFile? picked = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (picked == null) return;
    final tempCtrl = VideoPlayerController.file(File(picked.path));
    await tempCtrl.initialize();
    final dur = tempCtrl.value.duration;
    await tempCtrl.dispose();

    final thumbs = await _extractFilmstripThumbs(picked.path, dur);
    final clip = ClipSegmentItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      path: picked.path,
      startTime: Duration.zero,
      endTime: dur,
      thumbnails: thumbs,
    );
    setState(() { _clips.add(clip); _selectedClipIndex = _clips.length - 1; });
    await _loadClipIntoPlayer(_selectedClipIndex);
  }

  Future<void> _pickPhotosAndMakeVideo() async {
    final List<XFile> photos = await ImagePicker().pickMultiImage();
    if (photos.isEmpty) return;
    _showMsg('${photos.length} Photos ko video mein convert kar rahe hain...');
    final dir = await getTemporaryDirectory();
    final String outPath = '${dir.path}/CutAura_Photos_${DateTime.now().millisecondsSinceEpoch}.mp4';

    final stopMotionData = pve.StopMotionRenderData(
      frames: photos.map((img) => pve.StopMotionFrame(image: pve.EditorLayerImage.file(File(img.path)), duration: const Duration(seconds: 2))).toList(),
      frameRate: 30,
      fit: pve.StopMotionFit.cover,
      resolution: _getExportResolution('1080p'),
    );
    await pve.ProVideoEditor.instance.renderStopMotionToFile(outPath, stopMotionData);
    final dur = Duration(seconds: photos.length * 2);
    final thumbs = await _extractFilmstripThumbs(outPath, dur);

    final clip = ClipSegmentItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      path: outPath,
      startTime: Duration.zero,
      endTime: dur,
      thumbnails: thumbs,
    );
    setState(() { _clips.add(clip); _selectedClipIndex = _clips.length - 1; });
    await _loadClipIntoPlayer(_selectedClipIndex);
  }

  Future<void> _pickPhotoOverlay() async {
    final XFile? photo = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (photo == null) return;
    final item = OverlayItem(id: DateTime.now().millisecondsSinceEpoch.toString(), type: 'photo', content: photo.path, size: 110, offset: const Offset(50, 90));
    setState(() { _overlays.add(item); _selectedOverlayId = item.id; });
  }

  Future<void> _pickBackgroundMusic() async {
    final List<PlatformFile> files = await FilePicker.pickFiles(type: FileType.audio);
    if (files.isNotEmpty && files.first.path != null) {
      setState(() { _musicPath = files.first.path; _musicName = files.first.name; });
      try {
        await _audioPlayer.setVolume(_musicVolume.clamp(0.0, 1.0));
        if (_videoController != null && _videoController!.value.isPlaying) {
          await _audioPlayer.play(DeviceFileSource(_musicPath!));
        }
      } catch (_) {}
      _showMsg('🎵 Music Added: $_musicName');
    }
  }

  Future<void> _loadClipIntoPlayer(int index) async {
    if (index < 0 || index >= _clips.length) return;
    final clip = _clips[index];
    await _videoController?.dispose();

    final controller = VideoPlayerController.file(File(clip.path));
    await controller.initialize();
    await controller.seekTo(clip.startTime);
    await controller.setVolume(_originalVolume.clamp(0.0, 1.0));
    await controller.setPlaybackSpeed(videoSpeed);

    controller.addListener(() {
      if (!mounted) return;
      _playheadNotifier.value = controller.value.position;
      if (controller.value.isPlaying && controller.value.position >= clip.endTime) {
        controller.seekTo(clip.startTime);
      }
      setState(() {});
    });

    setState(() { _videoController = controller; _activeClipDuration = controller.value.duration; _selectedClipIndex = index; });
    await _togglePlayPause(forcePlay: true);
  }

  Future<void> _togglePlayPause({bool? forcePlay}) async {
    if (_videoController == null) return;
    final bool shouldPlay = forcePlay ?? !_videoController!.value.isPlaying;
    if (shouldPlay) {
      await _videoController!.play();
      if (_musicPath != null) {
        try {
          await _audioPlayer.setVolume(_musicVolume.clamp(0.0, 1.0));
          await _audioPlayer.play(DeviceFileSource(_musicPath!));
        } catch (_) {}
      }
    } else {
      await _videoController!.pause();
      try { await _audioPlayer.pause(); } catch (_) {}
    }
    setState(() {});
  }

  Future<void> _splitCurrentClip() async {
    final clip = _currentClip;
    if (clip == null || _videoController == null) return;
    final Duration pos = _videoController!.value.position;
    if (pos <= clip.startTime + const Duration(milliseconds: 300) || pos >= clip.endTime - const Duration(milliseconds: 300)) {
      _showMsg('Split karne ke liye video ko thoda aage badhayein!');
      return;
    }
    final firstHalf = ClipSegmentItem(id: '${clip.id}_a', path: clip.path, startTime: clip.startTime, endTime: pos, thumbnails: clip.thumbnails);
    final secondHalf = ClipSegmentItem(id: '${clip.id}_b', path: clip.path, startTime: pos, endTime: clip.endTime, transitionName: clip.transitionName, thumbnails: clip.thumbnails);
    setState(() {
      _clips.removeAt(_selectedClipIndex);
      _clips.insertAll(_selectedClipIndex, [firstHalf, secondHalf]);
    });
    _showMsg('✂️ Clip Split Ho Gaya!');
  }

  void _duplicateCurrentClip() {
    final clip = _currentClip;
    if (clip == null) return;
    setState(() {
      _clips.insert(_selectedClipIndex + 1, ClipSegmentItem(id: DateTime.now().millisecondsSinceEpoch.toString(), path: clip.path, startTime: clip.startTime, endTime: clip.endTime, thumbnails: clip.thumbnails));
    });
  }

  Future<void> _deleteCurrentClip() async {
    if (_clips.length <= 1) { _showMsg('Kam se kam 1 clip zaroori hai!'); return; }
    setState(() { _clips.removeAt(_selectedClipIndex); _selectedClipIndex = (_selectedClipIndex - 1).clamp(0, _clips.length - 1); });
    await _loadClipIntoPlayer(_selectedClipIndex);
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

  Widget _buildOverlayWidget(OverlayItem item) {
    final bool isSelected = _selectedOverlayId == item.id;
    if (item.type == 'photo') {
      return Container(
        decoration: BoxDecoration(border: isSelected ? Border.all(color: const Color(0xFF00F5D4), width: 2) : null, borderRadius: BorderRadius.circular(10)),
        child: ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(File(item.content), width: item.size, height: item.size, fit: BoxFit.cover)),
      );
    }
    if (item.type == 'sticker') {
      return Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(border: isSelected ? Border.all(color: const Color(0xFF00F5D4), width: 1.5) : null, borderRadius: BorderRadius.circular(10)),
        child: Text(item.content, style: TextStyle(fontSize: item.size)),
      );
    }
    Color textColor = Colors.white;
    List<Shadow> shadows = const [Shadow(color: Colors.black87, blurRadius: 6, offset: Offset(1, 2))];
    Color? bgColor;
    switch (item.stylePreset) {
      case 'Viral Yellow':
        textColor = const Color(0xFFFFEA00);
        shadows = const [Shadow(color: Colors.black, blurRadius: 2, offset: Offset(-2, -2)), Shadow(color: Colors.black, blurRadius: 2, offset: Offset(2, 2))];
        break;
      case 'Neon Cyan':
        shadows = const [Shadow(color: Color(0xFF00F5D4), blurRadius: 14), Shadow(color: Color(0xFF00F5D4), blurRadius: 24)];
        break;
      case 'Neon Pink':
        shadows = const [Shadow(color: Color(0xFFFF2A85), blurRadius: 14), Shadow(color: Color(0xFFFF2A85), blurRadius: 24)];
        break;
      case 'Subtitle Pill':
        bgColor = Colors.black.withOpacity(0.75);
        shadows = const [];
        break;
      case 'Gold Luxury':
        textColor = const Color(0xFFFFD700);
        shadows = const [Shadow(color: Color(0xFFFF8C00), blurRadius: 10), Shadow(color: Colors.black, blurRadius: 4, offset: Offset(1, 2))];
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(10), border: isSelected ? Border.all(color: const Color(0xFF00F5D4), width: 1.5) : null),
      child: Text(item.content, textAlign: TextAlign.center, style: _applyGoogleFont(item.fontName, TextStyle(fontSize: item.size, color: textColor, fontWeight: FontWeight.bold, shadows: shadows))),
    );
  }

  Future<void> _openTextInputDialog({OverlayItem? existing}) async {
    final controller = TextEditingController(text: existing?.content ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF171926),
        title: Text(existing == null ? 'Add Trending Text' : 'Edit Text'),
        content: TextField(controller: controller, autofocus: true, maxLines: 3, decoration: const InputDecoration(hintText: 'Caption ya shayari likhein...', border: OutlineInputBorder())),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F5D4), foregroundColor: Colors.black), onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Done')),
        ],
      ),
    );
    if (result == null || result.isEmpty) return;
    setState(() {
      if (existing != null) { existing.content = result; } else {
        final item = OverlayItem(id: DateTime.now().millisecondsSinceEpoch.toString(), type: 'text', content: result);
        _overlays.add(item);
        _selectedOverlayId = item.id;
      }
      _mainCat = 'Text';
      _subTool = 'Text';
    });
  }

  Future<Uint8List?> _captureOverlayBytes() async {
    if (_overlays.isEmpty) return null;
    final prev = _selectedOverlayId;
    setState(() => _selectedOverlayId = null);
    await WidgetsBinding.instance.endOfFrame;
    try {
      final boundary = _overlayBoundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } finally {
      if (mounted) setState(() => _selectedOverlayId = prev);
    }
  }

  List<pve.VideoEffect> _buildProVideoEffects() {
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
      case 'Beat Zoom':
        return const [
          pve.VideoEffect.zoomPulse(triggers: [
            Duration(milliseconds: 500),
            Duration(milliseconds: 1000),
            Duration(milliseconds: 1500),
            Duration(milliseconds: 2000),
            Duration(milliseconds: 2500),
          ])
        ];
      default: return const [];
    }
  }

  pve.ClipTransition? _mapClipTransition(String name) {
    const dur = Duration(milliseconds: 700);
    switch (name) {
      case 'Dissolve': return const pve.ClipTransition(type: pve.ClipTransitionType.dissolve, duration: dur);
      case 'Fade Black': return const pve.ClipTransition(type: pve.ClipTransitionType.fadeToBlack, duration: dur);
      case 'Slide': return const pve.ClipTransition(type: pve.ClipTransitionType.slide, duration: dur);
      case 'Wipe': return const pve.ClipTransition(type: pve.ClipTransitionType.wipe, duration: dur);
      case 'Whip Pan': return const pve.ClipTransition(type: pve.ClipTransitionType.whipPan, duration: dur);
      case 'Spin': return const pve.ClipTransition(type: pve.ClipTransitionType.spin, duration: dur);
      case 'Zoom In': return const pve.ClipTransition(type: pve.ClipTransitionType.zoomIn, duration: dur);
      case 'Glitch': return const pve.ClipTransition(type: pve.ClipTransitionType.glitch, duration: dur);
      case 'Light Leak': return const pve.ClipTransition(type: pve.ClipTransitionType.lightLeak, duration: dur);
      case 'Flash': return const pve.ClipTransition(type: pve.ClipTransitionType.flash, duration: dur);
      default: return null;
    }
  }

  List<double> _buildColorMatrix() {
    final double s = selectedFilter == 'HDR Vivid' ? _saturation * 1.35 : (selectedFilter == 'Pastel' ? _saturation * 0.75 : _saturation);
    final double sr = (1.0 - s) * 0.2126;
    final double sg = (1.0 - s) * 0.7152;
    final double sb = (1.0 - s) * 0.0722;

    double rS = 1.0, gS = 1.0, bS = 1.0, rO = _temperature * 24 + _tint * 12, gO = -_tint * 16, bO = -_temperature * 24 + _tint * 12;

    switch (selectedFilter) {
      case 'Cinematic': rS = 1.12; gS = 1.04; bS = 1.10; rO -= 8; bO += 8; break;
      case 'Moody Dark': rS = 0.92; gS = 0.94; bS = 1.05; rO -= 14; gO -= 12; break;
      case 'Cyberpunk': rS = 1.15; gS = 0.90; bS = 1.25; rO += 10; bO += 20; break;
      case 'Golden Hour': rS = 1.22; gS = 1.08; bS = 0.78; rO += 16; gO += 8; break;
      case 'Warm': rS = 1.16; gS = 1.02; bS = 0.85; rO += 12; gO += 5; break;
      case 'Cool': rS = 0.88; gS = 1.02; bS = 1.18; bO += 12; break;
      case 'Vintage': rS = 1.08; gS = 0.98; bS = 0.78; rO += 15; gO += 8; break;
      case 'Pastel': rS = 1.02; gS = 1.04; bS = 1.06; rO += 14; gO += 14; bO += 14; break;
      case 'Gaming Pop': rS = 1.20; gS = 1.15; bS = 1.20; break;
      case 'Noir B&W':
        return _applyContrastBrightness([0.2126, 0.7152, 0.0722, 0, 0, 0.2126, 0.7152, 0.0722, 0, 0, 0.2126, 0.7152, 0.0722, 0, 0, 0, 0, 0, 1, 0]);
    }

    return _applyContrastBrightness([
      (sr + s) * rS, sg * rS, sb * rS, 0, rO,
      sr * gS, (sg + s) * gS, sb * gS, 0, gO,
      sr * bS, sg * bS, (sb + s) * bS, 0, bO,
      0, 0, 0, 1, 0,
    ]);
  }

  List<double> _applyContrastBrightness(List<double> m) {
    final double c = _contrast * (qualityEnhance ? 1.14 : 1.0) * (1.0 - _fade * 0.25);
    final double b = (_brightness * 255.0) + (_fade * 35.0) + (qualityEnhance ? 4.0 : 0.0);
    final double off = (1.0 - c) * 128.0 + b;
    return [
      m[0] * c, m[1] * c, m[2] * c, m[3], m[4] + off,
      m[5] * c, m[6] * c, m[7] * c, m[8], m[9] + off,
      m[10] * c, m[11] * c, m[12] * c, m[13], m[14] + off,
      m[15], m[16], m[17], m[18], m[19],
    ];
  }

  Size _getExportResolution(String tier) {
    final int shortSide = tier == '4K' ? 2160 : (tier == '2K' ? 1440 : (tier == '1080p' ? 1080 : 720));
    if (selectedRatio == '16:9') return Size((shortSide * 16 / 9).roundToDouble(), shortSide.toDouble());
    if (selectedRatio == '1:1') return Size(shortSide.toDouble(), shortSide.toDouble());
    if (selectedRatio == '4:5') return Size(shortSide.toDouble(), (shortSide * 5 / 4).roundToDouble());
    return Size(shortSide.toDouble(), (shortSide * 16 / 9).roundToDouble());
  }

  Future<void> _startRealExport({required String label, required String resolutionTier, required int targetBitrate, required int maxFps}) async {
    if (_clips.isEmpty) { _showMsg('Pehle Video ya Photos add karein!'); return; }
    await _togglePlayPause(forcePlay: false);
    final Uint8List? overlayBytes = await _captureOverlayBytes();
    setState(() => isExporting = true);

    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          backgroundColor: const Color(0xFF171926),
          title: Text('Exporting $label...'),
          content: StreamBuilder<pve.ProgressModel>(
            stream: pve.ProVideoEditor.instance.progressStream,
            builder: (context, snapshot) {
              final double progress = (snapshot.data?.progress ?? 0.0).clamp(0.0, 1.0);
              return Column(mainAxisSize: MainAxisSize.min, children: [
                LinearProgressIndicator(value: progress, color: const Color(0xFF00F5D4), backgroundColor: Colors.white12),
                const SizedBox(height: 12),
                Text('${(progress * 100).toStringAsFixed(0)}% Completed'),
              ]);
            },
          ),
        ),
      );
    }

    try {
      final dir = await getTemporaryDirectory();
      final String outputPath = '${dir.path}/CutAura_${resolutionTier}_${DateTime.now().millisecondsSinceEpoch}.mp4';
      final renderData = pve.VideoRenderData(
        videoSegments: _clips.map((c) => pve.VideoSegment(
          video: pve.EditorVideo.file(File(c.path)),
          startTime: c.startTime,
          endTime: c.endTime,
          playbackSpeed: videoSpeed,
          reverseVideo: isReversed,
          volume: _originalVolume,
          transition: _mapClipTransition(c.transitionName),
        )).toList(),
        audioTracks: _musicPath != null ? [pve.VideoAudioTrack(path: _musicPath!, volume: _musicVolume)] : const [],
        outputFormat: pve.VideoOutputFormat.mp4,
        enableAudio: _originalVolume > 0 || _musicPath != null,
        effects: _buildProVideoEffects(),
        blur: _blurAmount > 0 ? _blurAmount : null,
        colorFilters: [pve.ColorFilter(matrix: _buildColorMatrix())],
        imageLayers: overlayBytes != null ? [pve.ImageLayer(image: pve.EditorLayerImage.memory(overlayBytes))] : null,
        transform: (_rotateTurns != 0 || _flipX || _flipY) ? pve.ExportTransform(rotateTurns: _rotateTurns, flipX: _flipX, flipY: _flipY) : null,
        qualityConfig: pve.VideoQualityConfig.custom(resolution: _getExportResolution(resolutionTier), bitrate: targetBitrate),
        maxFrameRate: maxFps,
      );
      await pve.ProVideoEditor.instance.renderVideoToFile(outputPath, renderData);
      await Gal.putVideo(outputPath, album: 'CutAura');
      if (mounted) { Navigator.pop(context); _showMsg('🎉 $label Video Gallery ke "CutAura" folder mein save ho gaya!'); }
    } catch (e) {
      if (mounted) { Navigator.pop(context); _showMsg('Export error: $e'); }
    } finally {
      if (mounted) setState(() => isExporting = false);
    }
  }

  void _initBilling() async {
    _purchaseSub = _iap.purchaseStream.listen((purchases) {
      for (final purchase in purchases) {
        if (purchase.status == PurchaseStatus.purchased || purchase.status == PurchaseStatus.restored) {
          if (mounted) setState(() => isProUser = true);
          _bannerAd?.dispose();
          _bannerAd = null;
          if (purchase.pendingCompletePurchase) _iap.completePurchase(purchase);
        }
      }
    });
    final available = await _iap.isAvailable();
    if (available) {
      final response = await _iap.queryProductDetails({_proSubId});
      if (response.productDetails.isNotEmpty && mounted) setState(() => _proProduct = response.productDetails.first);
    }
  }

  void _buyProSubscription() {
    if (_proProduct != null) {
      _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: _proProduct!));
    } else {
      Navigator.pop(context);
      setState(() => isProUser = true);
      _showMsg('👑 CutAura PRO (₹29/mo) Activated!');
    }
  }

  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: _bannerAdId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(onAdLoaded: (_) { if (mounted) setState(() => _isBannerLoaded = true); }, onAdFailedToLoad: (ad, _) => ad.dispose()),
    )..load();
  }

  void _loadRewardedAd() {
    RewardedAd.load(adUnitId: _rewardedAdId, request: const AdRequest(), rewardedAdLoadCallback: RewardedAdLoadCallback(onAdLoaded: (ad) => _rewardedAd = ad, onAdFailedToLoad: (_) => _rewardedAd = null));
  }

  void _showProPaywall() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF141624),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFF8C00)]), borderRadius: BorderRadius.circular(20)), child: const Text('👑 CUTAURA PRO • ₹29/MO', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12.5))),
          const SizedBox(height: 14),
          const Text('4K 60fps 50Mbps + All Viral Effects', textAlign: TextAlign.center, style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _buyProSubscription,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F5D4), foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              child: const Text('Unlock Everything @ ₹29 / month (UPI)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ),
          ),
        ]),
      ),
    );
  }

  void _handleExportClick() {
    if (_clips.isEmpty) { _showMsg('Pehle Video ya Photos add karein!'); return; }
    if (_hasAnyProFeatureUsed && !isProUser) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: const Color(0xFF171926),
          title: const Text('👑 PRO Feature Used'),
          content: const Text('Sirf ₹29/month mein PRO unlock karein ya Free features ke saath export karein.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  qualityEnhance = false;
                  selectedEffect = 'None';
                  for (final c in _clips) { c.transitionName = 'None'; }
                  for (final o in _overlays) { if (o.type == 'text') { o.fontName = 'Bebas Neue'; o.stylePreset = 'Viral Yellow'; } }
                });
                _openExportQualitySheet();
              },
              child: const Text('Switch to Free', style: TextStyle(color: Colors.white70)),
            ),
            ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F5D4), foregroundColor: Colors.black), onPressed: () { Navigator.pop(context); _showProPaywall(); }, child: const Text('Go PRO ₹29/mo')),
          ],
        ),
      );
      return;
    }
    _openExportQualitySheet();
  }

  void _openExportQualitySheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF171926),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(18),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Export Settings (Up to 4K 60fps 50Mbps)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ListTile(
            leading: const Icon(Icons.sd, color: Colors.white70),
            title: const Text('720p Standard (Free)'),
            trailing: ElevatedButton(onPressed: () { Navigator.pop(context); _startRealExport(label: '720p HD', resolutionTier: '720p', targetBitrate: 4000000, maxFps: 30); }, child: const Text('Export')),
          ),
          ListTile(
            leading: const Icon(Icons.hd, color: Color(0xFF00F5D4)),
            title: const Text('1080p Full HD (60fps)'),
            subtitle: Text(isProUser ? '12 Mbps • PRO Direct' : 'Watch 1 Short Ad to Unlock', style: const TextStyle(color: Color(0xFF00F5D4))),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F5D4), foregroundColor: Colors.black),
              onPressed: () {
                Navigator.pop(context);
                if (isProUser) {
                  _startRealExport(label: '1080p 60fps', resolutionTier: '1080p', targetBitrate: 12000000, maxFps: 60);
                } else if (_rewardedAd != null) {
                  _rewardedAd!.show(onUserEarnedReward: (_, __) => _startRealExport(label: '1080p HD', resolutionTier: '1080p', targetBitrate: 10000000, maxFps: 60));
                  _loadRewardedAd();
                } else {
                  _startRealExport(label: '1080p HD', resolutionTier: '1080p', targetBitrate: 10000000, maxFps: 60);
                }
              },
              child: Text(isProUser ? 'Export' : 'Watch Ad'),
            ),
          ),
          const Divider(color: Colors.white12),
          ListTile(
            leading: const Icon(Icons.high_quality, color: Colors.amber),
            title: const Text('2K QHD + Quality Enhance'),
            subtitle: const Text('1440p • 60fps • 25 Mbps • PRO ₹29', style: TextStyle(color: Colors.amber, fontSize: 12)),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
              onPressed: () {
                Navigator.pop(context);
                if (!isProUser) { _showProPaywall(); } else {
                  setState(() => qualityEnhance = true);
                  _startRealExport(label: '2K 60fps', resolutionTier: '2K', targetBitrate: 25000000, maxFps: 60);
                }
              },
              child: Text(isProUser ? 'Export 2K' : '👑 ₹29'),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.four_k, color: Colors.amber),
            title: const Text('4K Ultra HD (50 Mbps • 60fps)'),
            subtitle: const Text('2160p • 60fps • 50 Mbps • PRO ₹29', style: TextStyle(color: Colors.amber, fontSize: 12)),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
              onPressed: () {
                Navigator.pop(context);
                if (!isProUser) { _showProPaywall(); } else {
                  setState(() => qualityEnhance = true);
                  _startRealExport(label: '4K 60fps 50Mbps', resolutionTier: '4K', targetBitrate: 50000000, maxFps: 60);
                }
              },
              child: Text(isProUser ? 'Export 4K' : '👑 ₹29'),
            ),
          ),
        ]),
      ),
    );
  }

  void _showMsg(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  String _fmt(Duration d) => '${d.inMinutes.remainder(60).toString().padLeft(2, '0')}:${d.inSeconds.remainder(60).toString().padLeft(2, '0')}';

  @override
  void dispose() {
    _purchaseSub?.cancel();
    _videoController?.dispose();
    _audioPlayer.dispose();
    _playheadNotifier.dispose();
    _bannerAd?.dispose();
    _rewardedAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool hasVideo = _videoController != null && _videoController!.value.isInitialized;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF090A0F),
        elevation: 0,
        title: Row(children: [
          const Text('CutAura', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: isProUser ? null : _showProPaywall,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: isProUser ? const Color(0xFF00F5D4) : Colors.amber, borderRadius: BorderRadius.circular(12)),
              child: Text(isProUser ? 'PRO' : '👑 ₹29', style: const TextStyle(color: Colors.black, fontSize: 11, fontWeight: FontWeight.bold)),
            ),
          ),
        ]),
        actions: [
          IconButton(icon: const Icon(Icons.add_circle_outline, color: Color(0xFF00F5D4)), onPressed: _showMediaImportSheet),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: ElevatedButton(
              onPressed: isExporting ? null : _handleExportClick,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F5D4), foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
              child: const Text('Export', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: !hasVideo
                  ? GestureDetector(
                      onTap: _showMediaImportSheet,
                      child: Container(
                        padding: const EdgeInsets.all(26),
                        decoration: BoxDecoration(color: const Color(0xFF141622), borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF00F5D4).withOpacity(0.5))),
                        child: const Column(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.add_to_photos, size: 52, color: Color(0xFF00F5D4)),
                          SizedBox(height: 10),
                          Text('Tap to Add Video or Photos', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                        ]),
                      ),
                    )
                  : AspectRatio(
                      aspectRatio: selectedRatio == '16:9' ? 16 / 9 : (selectedRatio == '1:1' ? 1 : (selectedRatio == '4:5' ? 4 / 5 : 9 / 16)),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            _wrapBlur(
                              Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.identity()..scale(_flipX ? -1.0 : 1.0, _flipY ? -1.0 : 1.0),
                                child: RotatedBox(
                                  quarterTurns: _rotateTurns,
                                  child: ColorFiltered(
                                    colorFilter: ColorFilter.matrix(_buildColorMatrix()),
                                    child: pve.VideoEffectPreview(
                                      effects: _buildProVideoEffects(),
                                      position: _playheadNotifier,
                                      videoDuration: _activeClipDuration,
                                      child: FittedBox(
                                        fit: BoxFit.cover,
                                        child: SizedBox(width: _videoController!.value.size.width, height: _videoController!.value.size.height, child: VideoPlayer(_videoController!)),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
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
                                  children: _overlays.map((item) => Positioned(
                                    left: item.offset.dx,
                                    top: item.offset.dy,
                                    child: GestureDetector(
                                      onTap: () => setState(() { _selectedOverlayId = item.id; if (item.type == 'text') { _mainCat = 'Text'; _subTool = 'Text'; } }),
                                      onDoubleTap: () { if (item.type == 'text') _openTextInputDialog(existing: item); },
                                      onPanUpdate: (d) => setState(() { _selectedOverlayId = item.id; item.offset += d.delta; }),
                                      child: _buildOverlayWidget(item),
                                    ),
                                  )).toList(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ),

          // Filmstrip Multi-Clip Timeline
          if (_clips.isNotEmpty) _buildFilmstripTimeline(),

          // Level 2 Sub-Panel Drawer
          if (_subTool == 'Trim' && _currentClip != null) _buildTrimDrawer(),
          if (_subTool == 'Speed') _buildSpeedDrawer(),
          if (_subTool == 'Transform') _buildTransformDrawer(),
          if (_subTool == 'Transition') _buildTransitionDrawer(),
          if (_subTool == 'Music') _buildAudioDrawer(),
          if (_subTool == 'Text') _buildTrendingTextDrawer(),
          if (_subTool == 'Stickers') _buildStickersDrawer(),
          if (_subTool == 'Filters') _buildFiltersDrawer(),
          if (_subTool == 'Tune') _buildTuneDrawer(),
          if (_subTool == 'Enhance') _buildEnhanceDrawer(),
          if (_subTool == 'Viral FX') _buildEffectsDrawer(),
          if (_subTool == 'Ratio') _buildRatioDrawer(),

          // Collapsible Level 2 Sub-Tools Bar
          _buildSubToolsStrip(),

          // Level 1 Main CapCut Category Bar
          _buildMainCategoryBar(),

          if (!isProUser && _isBannerLoaded && _bannerAd != null)
            SizedBox(width: _bannerAd!.size.width.toDouble(), height: _bannerAd!.size.height.toDouble(), child: AdWidget(ad: _bannerAd!)),
        ],
      ),
    );
  }

  Widget _wrapBlur(Widget child) => _blurAmount <= 0 ? child : ImageFiltered(imageFilter: ui.ImageFilter.blur(sigmaX: _blurAmount, sigmaY: _blurAmount), child: child);

  Widget _buildFilmstripTimeline() {
    return Container(
      color: const Color(0xFF11131D),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(_videoController != null ? '${_fmt(_videoController!.value.position)} / ${_fmt(_activeClipDuration)}' : '00:00', style: const TextStyle(fontSize: 11, color: Colors.white70)),
          Row(children: [
            InkWell(onTap: _duplicateCurrentClip, child: const Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Icon(Icons.copy, size: 16, color: Colors.white70))),
            InkWell(onTap: _deleteCurrentClip, child: const Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Icon(Icons.delete_outline, size: 17, color: Colors.redAccent))),
          ]),
        ]),
        const SizedBox(height: 4),
        SizedBox(
          height: 46,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _clips.length + 1,
            itemBuilder: (context, i) {
              if (i == _clips.length) {
                return GestureDetector(
                  onTap: _showMediaImportSheet,
                  child: Container(width: 40, margin: const EdgeInsets.only(left: 4), decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.add, color: Color(0xFF00F5D4))),
                );
              }
              final clip = _clips[i];
              final active = i == _selectedClipIndex;
              return Row(children: [
                GestureDetector(
                  onTap: () => _loadClipIntoPlayer(i),
                  child: Container(
                    width: 132,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C2033),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: active ? const Color(0xFF00F5D4) : Colors.white24, width: active ? 2 : 1),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: clip.thumbnails.isNotEmpty
                          ? Row(children: clip.thumbnails.map((bytes) => Expanded(child: Image.memory(bytes, height: 44, fit: BoxFit.cover))).toList())
                          : Center(child: Text('Clip ${i + 1} • ${_fmt(clip.endTime - clip.startTime)}', style: const TextStyle(fontSize: 10))),
                    ),
                  ),
                ),
                if (i < _clips.length - 1)
                  GestureDetector(
                    onTap: () => setState(() { _selectedClipIndex = i; _mainCat = 'Edit'; _subTool = 'Transition'; }),
                    child: Container(margin: const EdgeInsets.symmetric(horizontal: 4), padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)), child: Icon(Icons.compare_arrows, size: 14, color: clip.transitionName == 'None' ? Colors.black54 : const Color(0xFF9B5DE5))),
                  ),
              ]);
            },
          ),
        ),
        if (_musicPath != null)
          Container(
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            width: double.infinity,
            decoration: BoxDecoration(color: const Color(0xFF00F5D4).withOpacity(0.16), borderRadius: BorderRadius.circular(6)),
            child: Text('🎵 $_musicName • Vol ${(_musicVolume * 100).round()}%', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: Color(0xFF00F5D4))),
          ),
      ]),
    );
  }

  Widget _buildSubToolsStrip() {
    List<Map<String, dynamic>> tools = [];
    if (_mainCat == 'Edit') {
      tools = [
        {'l': 'Split', 'i': Icons.content_cut},
        {'l': 'Trim', 'i': Icons.straighten},
        {'l': 'Speed', 'i': Icons.speed},
        {'l': 'Transform', 'i': Icons.rotate_right},
        {'l': 'Reverse', 'i': Icons.replay},
        {'l': 'Transition', 'i': Icons.compare_arrows},
      ];
    } else if (_mainCat == 'Audio') {
      tools = [{'l': 'Music', 'i': Icons.library_music}];
    } else if (_mainCat == 'Text') {
      tools = [
        {'l': 'Text', 'i': Icons.text_fields},
        {'l': 'Stickers', 'i': Icons.emoji_emotions},
        {'l': 'Photo PIP', 'i': Icons.layers},
      ];
    } else if (_mainCat == 'Color') {
      tools = [
        {'l': 'Filters', 'i': Icons.auto_awesome},
        {'l': 'Tune', 'i': Icons.tune},
        {'l': 'Enhance', 'i': Icons.hd},
      ];
    } else if (_mainCat == 'Effects') {
      tools = [{'l': 'Viral FX', 'i': Icons.flash_on}];
    } else if (_mainCat == 'Canvas') {
      tools = [{'l': 'Ratio', 'i': Icons.aspect_ratio}];
    }

    return Container(
      height: 56,
      color: const Color(0xFF141622),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: tools.length,
        itemBuilder: (context, idx) {
          final label = tools[idx]['l'] as String;
          final icon = tools[idx]['i'] as IconData;
          final sel = _subTool == label;
          return InkWell(
            onTap: () {
              if (label == 'Split') { _splitCurrentClip(); return; }
              if (label == 'Reverse') { setState(() => isReversed = !isReversed); _showMsg(isReversed ? 'Reverse ON' : 'Reverse OFF'); return; }
              if (label == 'Photo PIP') { _pickPhotoOverlay(); return; }
              setState(() => _subTool = sel ? '' : label);
            },
            child: Container(
              width: 72,
              margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 3),
              decoration: BoxDecoration(color: sel ? const Color(0xFF00F5D4).withOpacity(0.18) : Colors.transparent, borderRadius: BorderRadius.circular(10)),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(icon, size: 19, color: label == 'Enhance' ? Colors.amber : (sel ? const Color(0xFF00F5D4) : Colors.white)),
                const SizedBox(height: 2),
                Text(label, style: TextStyle(fontSize: 10.5, color: label == 'Enhance' ? Colors.amber : (sel ? const Color(0xFF00F5D4) : Colors.white70))),
              ]),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMainCategoryBar() {
    const cats = ['Edit', 'Audio', 'Text', 'Color', 'Effects', 'Canvas'];
    return Container(
      height: 44,
      color: const Color(0xFF090A0F),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: cats.map((c) {
          final active = _mainCat == c;
          return GestureDetector(
            onTap: () => setState(() { _mainCat = c; _subTool = ''; }),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(c, style: TextStyle(fontSize: 12, fontWeight: active ? FontWeight.bold : FontWeight.normal, color: active ? const Color(0xFF00F5D4) : Colors.white60)),
              if (active) Container(margin: const EdgeInsets.only(top: 3), width: 18, height: 2.5, color: const Color(0xFF00F5D4)),
            ]),
          );
        }).toList(),
      ),
    );
  }

  // ================== SUB-DRAWERS ==================
  Widget _buildAudioDrawer() => Container(
        color: const Color(0xFF1A1C29),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Column(children: [
          Row(children: [
            ElevatedButton.icon(onPressed: _pickBackgroundMusic, icon: const Icon(Icons.library_music, size: 16), label: Text(_musicPath == null ? 'Add MP3 Music' : 'Change Music', style: const TextStyle(fontSize: 12)), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F5D4), foregroundColor: Colors.black)),
            if (_musicPath != null) IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent), onPressed: () async { await _audioPlayer.stop(); setState(() { _musicPath = null; _musicName = ''; }); }),
          ]),
          Row(children: [
            const Text('Video', style: TextStyle(fontSize: 11)),
            Expanded(child: Slider(value: _originalVolume, min: 0, max: 1.5, activeColor: const Color(0xFF00F5D4), onChanged: (v) { setState(() => _originalVolume = v); _videoController?.setVolume(v.clamp(0.0, 1.0)); })),
            if (_musicPath != null) ...[
              const Text('Music', style: TextStyle(fontSize: 11)),
              Expanded(child: Slider(value: _musicVolume, min: 0, max: 1.5, activeColor: Colors.pinkAccent, onChanged: (v) { setState(() => _musicVolume = v); _audioPlayer.setVolume(v.clamp(0.0, 1.0)); })),
            ],
          ]),
        ]),
      );

  Widget _buildStickersDrawer() {
    final sel = _selectedOverlay;
    return Container(
      color: const Color(0xFF1A1C29),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(children: [
        if (sel != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(children: [
              const Text('Size', style: TextStyle(fontSize: 11)),
              Expanded(child: Slider(value: sel.size.clamp(20, 160), min: 20, max: 160, activeColor: const Color(0xFF00F5D4), onChanged: (v) => setState(() => sel.size = v))),
              IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20), onPressed: () => setState(() { _overlays.removeWhere((e) => e.id == sel.id); _selectedOverlayId = null; })),
            ]),
          ),
        SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            itemCount: trendingStickers.length,
            itemBuilder: (context, i) => GestureDetector(
              onTap: () { final item = OverlayItem(id: DateTime.now().millisecondsSinceEpoch.toString(), type: 'sticker', content: trendingStickers[i], size: 48); setState(() { _overlays.add(item); _selectedOverlayId = item.id; }); },
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Text(trendingStickers[i], style: const TextStyle(fontSize: 28))),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _buildTrendingTextDrawer() {
    final sel = (_selectedOverlay?.type == 'text') ? _selectedOverlay : null;
    return Container(
      color: const Color(0xFF1A1C29),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(children: [
            ElevatedButton.icon(onPressed: () => _openTextInputDialog(), icon: const Icon(Icons.add, size: 16), label: const Text('Add Text', style: TextStyle(fontSize: 12)), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F5D4), foregroundColor: Colors.black)),
            const SizedBox(width: 8),
            if (sel != null) ...[
              IconButton(icon: const Icon(Icons.edit, size: 19), onPressed: () => _openTextInputDialog(existing: sel)),
              IconButton(icon: const Icon(Icons.delete_outline, size: 19, color: Colors.redAccent), onPressed: () => setState(() { _overlays.removeWhere((e) => e.id == sel.id); _selectedOverlayId = null; })),
              Expanded(child: Slider(value: sel.size.clamp(16, 64), min: 16, max: 64, activeColor: const Color(0xFF00F5D4), onChanged: (v) => setState(() => sel.size = v))),
            ],
          ]),
        ),
        if (sel != null) ...[
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: trendingFonts.length,
              itemBuilder: (context, i) {
                final f = trendingFonts[i];
                final active = sel.fontName == f['name'];
                return GestureDetector(
                  onTap: () => setState(() => sel.fontName = f['name']),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(color: active ? const Color(0xFF9B5DE5) : const Color(0xFF0D0E15), borderRadius: BorderRadius.circular(10), border: Border.all(color: active ? const Color(0xFF00F5D4) : Colors.white12)),
                    child: Row(children: [
                      Text(f['name'], style: _applyGoogleFont(f['name'], const TextStyle(fontSize: 12.5, color: Colors.white))),
                      if (f['isPro']) const Text(' 👑', style: TextStyle(fontSize: 10)),
                    ]),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 32,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: textPresets.length,
              itemBuilder: (context, i) {
                final p = textPresets[i];
                final active = sel.stylePreset == p['name'];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(label: Text(p['isPro'] ? '${p['name']} 👑' : p['name'], style: const TextStyle(fontSize: 11)), selected: active, selectedColor: const Color(0xFF00F5D4), labelStyle: TextStyle(color: active ? Colors.black : Colors.white), onSelected: (_) => setState(() => sel.stylePreset = p['name'])),
                );
              },
            ),
          ),
        ],
      ]),
    );
  }

  Widget _buildTuneDrawer() => Container(
        color: const Color(0xFF1A1C29),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(children: [
          Row(children: [
            const SizedBox(width: 58, child: Text('Bright', style: TextStyle(fontSize: 11))),
            Expanded(child: Slider(value: _brightness, min: -0.3, max: 0.3, activeColor: const Color(0xFF00F5D4), onChanged: (v) => setState(() => _brightness = v))),
            const SizedBox(width: 52, child: Text('Contrast', style: TextStyle(fontSize: 11))),
            Expanded(child: Slider(value: _contrast, min: 0.5, max: 2.0, activeColor: const Color(0xFF9B5DE5), onChanged: (v) => setState(() => _contrast = v))),
          ]),
          Row(children: [
            const SizedBox(width: 58, child: Text('Sat', style: TextStyle(fontSize: 11))),
            Expanded(child: Slider(value: _saturation, min: 0.0, max: 2.0, activeColor: Colors.amber, onChanged: (v) => setState(() => _saturation = v))),
            const SizedBox(width: 52, child: Text('Temp', style: TextStyle(fontSize: 11))),
            Expanded(child: Slider(value: _temperature, min: -1.0, max: 1.0, activeColor: Colors.orangeAccent, onChanged: (v) => setState(() => _temperature = v))),
          ]),
          Row(children: [
            const SizedBox(width: 58, child: Text('Fade', style: TextStyle(fontSize: 11))),
            Expanded(child: Slider(value: _fade, min: 0.0, max: 1.0, activeColor: Colors.white70, onChanged: (v) => setState(() => _fade = v))),
            const SizedBox(width: 52, child: Text('Blur', style: TextStyle(fontSize: 11))),
            Expanded(child: Slider(value: _blurAmount, min: 0.0, max: 12.0, activeColor: Colors.pinkAccent, onChanged: (v) => setState(() => _blurAmount = v))),
          ]),
        ]),
      );

  Widget _buildTransitionDrawer() {
    final clip = _currentClip;
    if (clip == null) return const SizedBox.shrink();
    return Container(
      height: 52,
      color: const Color(0xFF1A1C29),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        itemCount: clipTransitions.length,
        itemBuilder: (context, i) {
          final tr = clipTransitions[i];
          final active = clip.transitionName == tr['name'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(label: Text(tr['isPro'] ? '${tr['name']} 👑' : tr['name'], style: const TextStyle(fontSize: 11)), selected: active, selectedColor: const Color(0xFF00F5D4), labelStyle: TextStyle(color: active ? Colors.black : Colors.white), onSelected: (_) => setState(() => clip.transitionName = tr['name'])),
          );
        },
      ),
    );
  }

  Widget _buildTransformDrawer() => Container(
        color: const Color(0xFF1A1C29),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          TextButton.icon(onPressed: () => setState(() => _rotateTurns = (_rotateTurns + 1) % 4), icon: const Icon(Icons.rotate_right, color: Color(0xFF00F5D4)), label: Text('Rotate ${_rotateTurns * 90}°', style: const TextStyle(color: Colors.white))),
          TextButton.icon(onPressed: () => setState(() => _flipX = !_flipX), icon: Icon(Icons.flip, color: _flipX ? const Color(0xFF00F5D4) : Colors.white), label: const Text('Mirror', style: TextStyle(color: Colors.white))),
          TextButton.icon(onPressed: () => setState(() => _flipY = !_flipY), icon: Icon(Icons.swap_vert, color: _flipY ? const Color(0xFF00F5D4) : Colors.white), label: const Text('Flip V', style: TextStyle(color: Colors.white))),
        ]),
      );

  Widget _buildTrimDrawer() {
    final clip = _currentClip!;
    final maxMs = _activeClipDuration.inMilliseconds.toDouble().clamp(1.0, double.infinity);
    return Container(
      color: const Color(0xFF1A1C29),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Start: ${_fmt(clip.startTime)}', style: const TextStyle(fontSize: 11)), Text('End: ${_fmt(clip.endTime)}', style: const TextStyle(fontSize: 11))]),
        RangeSlider(
          values: RangeValues(clip.startTime.inMilliseconds.toDouble().clamp(0.0, maxMs), clip.endTime.inMilliseconds.toDouble().clamp(0.0, maxMs)),
          min: 0.0,
          max: maxMs,
          activeColor: const Color(0xFF00F5D4),
          onChanged: (values) { setState(() { clip.startTime = Duration(milliseconds: values.start.round()); clip.endTime = Duration(milliseconds: values.end.round()); }); _videoController?.seekTo(clip.startTime); },
        ),
      ]),
    );
  }

  Widget _buildEnhanceDrawer() => Container(
        color: const Color(0xFF1A1C29),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Text('2K/4K Quality Enhance ', style: TextStyle(fontWeight: FontWeight.bold)), Text('👑 PRO ₹29', style: TextStyle(color: Colors.amber, fontSize: 11))]),
            Text('Boost HD Clarity & Sharpness', style: TextStyle(fontSize: 11, color: Colors.white60)),
          ]),
          Switch(value: qualityEnhance, activeColor: Colors.amber, onChanged: (v) => setState(() => qualityEnhance = v)),
        ]),
      );

  Widget _buildSpeedDrawer() => Container(
        color: const Color(0xFF1A1C29),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(children: [
          Text('Speed: ${videoSpeed.toStringAsFixed(2)}x', style: const TextStyle(fontSize: 12)),
          Expanded(child: Slider(value: videoSpeed, min: 0.25, max: 3.0, divisions: 11, activeColor: const Color(0xFF00F5D4), onChanged: (v) { setState(() => videoSpeed = v); _videoController?.setPlaybackSpeed(v); })),
        ]),
      );

  Widget _buildEffectsDrawer() => Container(
        height: 92,
        color: const Color(0xFF1A1C29),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          itemCount: viralEffects.length,
          itemBuilder: (context, i) {
            final fx = viralEffects[i];
            final isFxPro = fx['isPro'] as bool;
            final selected = selectedEffect == fx['name'];
            return GestureDetector(
              onTap: () => setState(() => selectedEffect = fx['name']),
              child: Container(
                width: 76,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(color: selected ? const Color(0xFF9B5DE5).withOpacity(0.35) : const Color(0xFF0D0E15), borderRadius: BorderRadius.circular(12), border: Border.all(color: selected ? const Color(0xFF00F5D4) : Colors.white12)),
                child: Stack(alignment: Alignment.center, children: [
                  Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(fx['icon'], color: isFxPro ? Colors.amber : Colors.white, size: 22), const SizedBox(height: 5), Text(fx['name'], style: const TextStyle(fontSize: 10))]),
                  if (isFxPro) Positioned(top: 4, right: 4, child: Container(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1), decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(4)), child: const Text('PRO', style: TextStyle(color: Colors.black, fontSize: 8, fontWeight: FontWeight.bold)))),
                ]),
              ),
            );
          },
        ),
      );

  Widget _buildFiltersDrawer() => Container(
        height: 48,
        color: const Color(0xFF1A1C29),
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          children: lutFilters.map((f) => Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(f), selected: selectedFilter == f, selectedColor: const Color(0xFF9B5DE5), onSelected: (_) => setState(() => selectedFilter = f)))).toList(),
        ),
      );

  Widget _buildRatioDrawer() => Container(
        color: const Color(0xFF1A1C29),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: ['9:16', '16:9', '1:1', '4:5'].map((r) => ChoiceChip(label: Text(r), selected: selectedRatio == r, selectedColor: const Color(0xFF00F5D4), labelStyle: TextStyle(color: selectedRatio == r ? Colors.black : Colors.white), onSelected: (_) => setState(() => selectedRatio = r))).toList(),
        ),
      );
}
