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
import 'home_and_models.dart';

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
  final ValueNotifier<Duration> _playhead = ValueNotifier(Duration.zero);
  final GlobalKey _overlayKey = GlobalKey();
  Duration _clipDur = Duration.zero;

  String? _musicPath;
  String _musicName = '';
  double _origVol = 1.0, _musicVol = 0.7;

  List<Duration> _beats = [];
  bool _beatSyncOn = false;
  final List<CaptionItem> _captions = [];
  String _capStyle = 'Viral Yellow';
  bool _captionsOn = false;
  String _voiceFx = 'Original';
  bool _ducking = false;

  double _speed = 1.0;
  bool _reversed = false, _flipX = false, _flipY = false, _compareRaw = false;
  int _rotateTurns = 0;

  String _colorTab = 'Adjust';
  String _adjustSub = 'Customize';
  String _selectedParam = 'Contrast';
  String _hslChannel = 'Red';
  double _brightness = 0.0, _contrast = 1.0, _saturation = 1.0, _brilliance = 0.0;
  double _sharpen = 0.0, _clarity = 0.0, _hslBoost = 0.0, _temp = 0.0, _fade = 0.0, _blur = 0.0;
  double _smoothSkin = 0.0, _beautyGlow = 0.0;

  String _maskType = 'None';
  double _maskSize = 0.75;
  bool _maskInvert = false;
  BlendMode _blendMode = BlendMode.srcOver;
  bool _aiCutout = false, _neonOn = false, _chromaOn = false;
  Color _neonColor = Colors.white;
  double _neonWidth = 3.0;

  String _ratio = '9:16', _filter = 'Original', _effect = 'None';
  bool _showExport = false, _aiUhd = false, _exporting = false;
  int _resIdx = 2, _fpsIdx = 2, _bpsIdx = 1;
  final List<String> _resList = ['480p', '720p', '1080p', '2K', '4K'];
  final List<int> _fpsList = [24, 25, 30, 50, 60], _bpsList = [5, 10, 20, 50];

  String _tool = '';
  final List<OverlayItem> _overlays = [];
  final List<OverlayItem> _redoStack = [];
  String? _selOverlayId;

  BannerAd? _bannerAd;
  bool _bannerReady = false;
  RewardedAd? _rewardedAd;
  final _bannerId = 'ca-app-pub-3940256099942544/6300978111';
  final _rewardId = 'ca-app-pub-3940256099942544/5224354917';
  final _proId = 'cutaura_pro_29_monthly';
  final _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _iapSub;
  ProductDetails? _proProd;

  final _fonts = [
    {'n': 'Bebas Neue', 'p': false}, {'n': 'Anton', 'p': false}, {'n': 'Oswald', 'p': false},
    {'n': 'Montserrat', 'p': false}, {'n': 'Poppins', 'p': false}, {'n': 'Archivo Black', 'p': false},
    {'n': 'Space Grotesk', 'p': false}, {'n': 'Pacifico', 'p': false}, {'n': 'Dancing Script', 'p': false},
    {'n': 'Caveat', 'p': false}, {'n': 'Lobster', 'p': false}, {'n': 'Bangers', 'p': true},
    {'n': 'Permanent Marker', 'p': true}, {'n': 'Orbitron', 'p': true}, {'n': 'Monoton', 'p': true},
  ];
  final _presets = [
    {'n': 'Clean White', 'p': false}, {'n': 'Viral Yellow', 'p': false}, {'n': 'Neon Cyan', 'p': false},
    {'n': 'Neon Pink', 'p': false}, {'n': 'Subtitle Pill', 'p': false}, {'n': 'Gold Luxury', 'p': true},
  ];
  final _stickers = ['🔥', '💯', '❤️', '😂', '✨', '👑', '🎬', '🚀', '💥', '⚡', '🎵', '🫶', '😎', '🥳'];
  final _effects = [
    {'n': 'None', 'p': false, 'i': Icons.block}, {'n': 'Warm Glow', 'p': false, 'i': Icons.wb_sunny},
    {'n': 'Vignette', 'p': false, 'i': Icons.vignette}, {'n': 'VHS 90s', 'p': true, 'i': Icons.videocam},
    {'n': 'RGB Glitch', 'p': true, 'i': Icons.broken_image}, {'n': 'RGB Split', 'p': true, 'i': Icons.grain},
    {'n': 'Old Film', 'p': true, 'i': Icons.movie_filter}, {'n': 'Beat Zoom', 'p': true, 'i': Icons.zoom_in},
    {'n': 'Strobe', 'p': true, 'i': Icons.flash_on}, {'n': 'Pixelate', 'p': true, 'i': Icons.grid_on},
  ];
  final _transitions = [
    {'n': 'None', 'p': false}, {'n': 'Dissolve', 'p': false}, {'n': 'Fade Black', 'p': false},
    {'n': 'Slide', 'p': false}, {'n': 'Wipe', 'p': false}, {'n': 'Whip Pan', 'p': true},
    {'n': 'Spin', 'p': true}, {'n': 'Zoom In', 'p': true}, {'n': 'Glitch', 'p': true}, {'n': 'Light Leak', 'p': true},
  ];
  final _luts = ['Original', 'Cinematic', 'Moody Dark', 'Cyberpunk', 'Golden Hour', 'Warm', 'Cool', 'Vintage', 'Pastel', 'HDR Vivid', 'Noir B&W'];
  final _blends = [
    {'n': 'Normal', 'm': BlendMode.srcOver}, {'n': 'Overlay', 'm': BlendMode.overlay},
    {'n': 'Screen', 'm': BlendMode.screen}, {'n': 'Multiply', 'm': BlendMode.multiply},
    {'n': 'Darken', 'm': BlendMode.darken}, {'n': 'Lighten', 'm': BlendMode.lighten}, {'n': 'Add', 'm': BlendMode.plus},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialTemplate != null) {
      final t = widget.initialTemplate!;
      _filter = t.filter; _effect = t.effect; _speed = t.speed; _ratio = t.ratio;
    }
    if (widget.initialTab == 'Export') _showExport = true;
    else if (widget.initialTab.isNotEmpty) _tool = widget.initialTab;
    _initAdsAndBillingSafe();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialAction == 'pick_video') _pickVideo();
      else if (widget.initialAction == 'pick_photos') _pickPhotos();
    });
  }

  Future<void> _initAdsAndBillingSafe() async {
    try { _initBilling(); } catch (_) {}
    try { await MobileAds.instance.initialize(); if (!isProUser && mounted) { _loadBanner(); _loadRewarded(); } } catch (_) {}
  }

  ClipSegmentItem? get _curClip => (_clips.isNotEmpty && _selectedClipIndex < _clips.length) ? _clips[_selectedClipIndex] : null;
  OverlayItem? get _selOverlay => _selOverlayId == null ? null : _overlays.cast<OverlayItem?>().firstWhere((o) => o?.id == _selOverlayId, orElse: () => null);

  bool get _hasProUsed {
    if ((_effects.firstWhere((e) => e['n'] == _effect)['p'] as bool) || _aiUhd || _resIdx >= 3 || _aiCutout || _captionsOn || _beatSyncOn || _maskType == 'Heart' || _maskType == 'Star') return true;
    for (final c in _clips) { if (_transitions.firstWhere((t) => t['n'] == c.transitionName)['p'] as bool) return true; }
    for (final o in _overlays) {
      if (o.type == 'text' && ((_fonts.firstWhere((f) => f['n'] == o.fontName)['p'] as bool) || (_presets.firstWhere((s) => s['n'] == o.stylePreset)['p'] as bool))) return true;
    }
    return false;
  }

  void _genCaptions() {
    if (_clips.isEmpty) { _msg('Pehle Video add karein!'); return; }
    final sec = _clips.fold<int>(0, (s, c) => s + (c.endTime - c.startTime).inSeconds).clamp(2, 600);
    _captions.clear();
    const lines = ['Welcome to CutAura', 'Smooth 60fps edit', 'Beat synced drop', 'Pro Color Studio', 'Follow for more'];
    int cur = 0, i = 0;
    while (cur < sec) {
      final d = math.min(3, sec - cur);
      _captions.add(CaptionItem(id: 'c_$cur', text: lines[i % lines.length], start: Duration(seconds: cur), end: Duration(seconds: cur + d)));
      cur += d + 1; i++;
    }
    setState(() { _captionsOn = true; _tool = 'Captions'; });
    _msg('✨ ${_captions.length} Auto-Captions Added!');
  }

  void _detectBeats() {
    if (_clips.isEmpty) { _msg('Pehle Video ya Music add karein!'); return; }
    final ms = _clips.fold<int>(0, (s, c) => s + (c.endTime - c.startTime).inMilliseconds).clamp(1000, 3600000);
    _beats = [for (int t = 450; t < ms; t += 468) Duration(milliseconds: t)];
    setState(() { _beatSyncOn = true; _tool = 'Beats'; });
    _msg('⚡ ${_beats.length} Yellow Beat Markers Added!');
  }

  void _snapToBeat() {
    if (_beats.isEmpty || _curClip == null || _videoController == null) { _msg('Pehle Beats Detect karein!'); return; }
    final pos = _videoController!.value.position;
    var nearest = _beats.first; int best = 9999999;
    for (final b in _beats) { final d = (b.inMilliseconds - pos.inMilliseconds).abs(); if (d < best) { best = d; nearest = b; } }
    _videoController?.seekTo(nearest);
    _splitClip();
  }

  Future<List<Uint8List>> _thumbs(String path, Duration dur) async {
    try {
      final ms = dur.inMilliseconds; if (ms <= 0) return [];
      return await pve.ProVideoEditor.instance.getThumbnails(pve.ThumbnailConfigs(video: pve.EditorVideo.file(File(path)), timestamps: List.generate(5, (i) => Duration(milliseconds: ((ms * (i + 0.5)) / 5).round())), outputSize: const Size(84, 84)));
    } catch (_) { return []; }
  }

  Future<void> _pickVideo() async {
    final p = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (p == null) return;
    final t = VideoPlayerController.file(File(p.path));
    await t.initialize(); final dur = t.value.duration; await t.dispose();
    final th = await _thumbs(p.path, dur);
    setState(() { _clips.add(ClipSegmentItem(id: '${DateTime.now().millisecondsSinceEpoch}', path: p.path, startTime: Duration.zero, endTime: dur, thumbnails: th)); _selectedClipIndex = _clips.length - 1; });
    await _loadClip(_selectedClipIndex);
  }

  Future<void> _pickPhotos() async {
    final photos = await ImagePicker().pickMultiImage();
    if (photos.isEmpty) return;
    _msg('${photos.length} Photos se Video ban raha hai...');
    final dir = await getTemporaryDirectory();
    final out = '${dir.path}/CutAura_Photos_${DateTime.now().millisecondsSinceEpoch}.mp4';
    await pve.ProVideoEditor.instance.renderStopMotionToFile(out, pve.StopMotionRenderData(frames: photos.map((x) => pve.StopMotionFrame(image: pve.EditorLayerImage.file(File(x.path)), duration: const Duration(seconds: 2))).toList(), frameRate: 30, fit: pve.StopMotionFit.cover, resolution: _getRes('1080p')));
    final dur = Duration(seconds: photos.length * 2);
    final th = await _thumbs(out, dur);
    setState(() { _clips.add(ClipSegmentItem(id: '${DateTime.now().millisecondsSinceEpoch}', path: out, startTime: Duration.zero, endTime: dur, thumbnails: th)); _selectedClipIndex = _clips.length - 1; });
    await _loadClip(_selectedClipIndex);
  }

  Future<void> _pickMusic() async {
    final files = await FilePicker.pickFiles(type: FileType.audio);
    if (files.isNotEmpty && files.first.path != null) {
      setState(() { _musicPath = files.first.path; _musicName = files.first.name; });
      try { await _audioPlayer.setVolume(_musicVol.clamp(0.0, 1.0)); if (_videoController != null && _videoController!.value.isPlaying) await _audioPlayer.play(DeviceFileSource(_musicPath!)); } catch (_) {}
      _detectBeats();
    }
  }

  Future<void> _loadClip(int idx) async {
    if (idx < 0 || idx >= _clips.length) return;
    final c = _clips[idx]; await _videoController?.dispose();
    final ctrl = VideoPlayerController.file(File(c.path));
    await ctrl.initialize(); await ctrl.seekTo(c.startTime); await ctrl.setVolume(_origVol.clamp(0.0, 1.0));
    double s = _speed; if (_voiceFx == 'Chipmunk') s *= 1.35; else if (_voiceFx == 'Deep Bass') s *= 0.85;
    await ctrl.setPlaybackSpeed(s.clamp(0.25, 3.0));
    ctrl.addListener(() {
      if (!mounted) return;
      _playhead.value = ctrl.value.position;
      if (ctrl.value.isPlaying && ctrl.value.position >= c.endTime) ctrl.seekTo(c.startTime);
      if (_ducking && _musicPath != null) _audioPlayer.setVolume(_origVol > 0 ? 0.25 : _musicVol);
      setState(() {});
    });
    setState(() { _videoController = ctrl; _clipDur = ctrl.value.duration; _selectedClipIndex = idx; });
    await _togglePlay(forcePlay: true);
  }

  Future<void> _togglePlay({bool? forcePlay}) async {
    if (_videoController == null) return;
    final play = forcePlay ?? !_videoController!.value.isPlaying;
    if (play) {
      await _videoController!.play();
      if (_musicPath != null) { try { await _audioPlayer.setVolume(_musicVol.clamp(0.0, 1.0)); await _audioPlayer.play(DeviceFileSource(_musicPath!)); } catch (_) {} }
    } else {
      await _videoController!.pause(); try { await _audioPlayer.pause(); } catch (_) {}
    }
    setState(() {});
  }

  void _splitClip() {
    final c = _curClip; if (c == null || _videoController == null) return;
    final pos = _videoController!.value.position;
    if (pos <= c.startTime + const Duration(milliseconds: 300) || pos >= c.endTime - const Duration(milliseconds: 300)) { _msg('Playhead ko beech mein laayein!'); return; }
    setState(() {
      _clips.removeAt(_selectedClipIndex);
      _clips.insertAll(_selectedClipIndex, [
        ClipSegmentItem(id: '${c.id}_a', path: c.path, startTime: c.startTime, endTime: pos, thumbnails: c.thumbnails),
        ClipSegmentItem(id: '${c.id}_b', path: c.path, startTime: pos, endTime: c.endTime, transitionName: c.transitionName, thumbnails: c.thumbnails),
      ]);
    });
    _msg('✂️ Clip Split!');
  }

  TextStyle _font(String n, TextStyle b) {
    switch (n) {
      case 'Anton': return GoogleFonts.anton(textStyle: b);
      case 'Oswald': return GoogleFonts.oswald(textStyle: b);
      case 'Montserrat': return GoogleFonts.montserrat(textStyle: b);
      case 'Poppins': return GoogleFonts.poppins(textStyle: b);
      case 'Archivo Black': return GoogleFonts.archivoBlack(textStyle: b);
      case 'Space Grotesk': return GoogleFonts.spaceGrotesk(textStyle: b);
      case 'Pacifico': return GoogleFonts.pacifico(textStyle: b);
      case 'Dancing Script': return GoogleFonts.dancingScript(textStyle: b);
      case 'Caveat': return GoogleFonts.caveat(textStyle: b);
      case 'Lobster': return GoogleFonts.lobster(textStyle: b);
      case 'Bangers': return GoogleFonts.bangers(textStyle: b);
      case 'Permanent Marker': return GoogleFonts.permanentMarker(textStyle: b);
      case 'Orbitron': return GoogleFonts.orbitron(textStyle: b);
      case 'Monoton': return GoogleFonts.monoton(textStyle: b);
      default: return GoogleFonts.bebasNeue(textStyle: b);
    }
  }

  Widget _activeCaptionWidget() {
    if (!_captionsOn || _captions.isEmpty || _videoController == null) return const SizedBox.shrink();
    final pos = _playhead.value;
    CaptionItem? act;
    for (final c in _captions) { if (pos >= c.start && pos <= c.end) { act = c; break; } }
    if (act == null) return const SizedBox.shrink();
    Color tc = const Color(0xFFFFEA00); Color? bg = Colors.black87;
    if (_capStyle == 'Karaoke Neon') { tc = const Color(0xFF00F5D4); bg = Colors.black.withOpacity(0.7); }
    else if (_capStyle == 'Clean White') { tc = Colors.white; bg = null; }
    else if (_capStyle == 'Minimal Box') { tc = Colors.white; bg = Colors.black54; }
    final words = act.text.split(' ');
    final p = ((pos.inMilliseconds - act.start.inMilliseconds) / math.max(1, (act.end.inMilliseconds - act.start.inMilliseconds))).clamp(0.0, 1.0);
    final idx = (p * words.length).floor().clamp(0, words.length - 1);
    return Positioned(bottom: 24, left: 16, right: 16, child: Center(child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7), decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)), child: Wrap(alignment: WrapAlignment.center, spacing: 5, children: words.asMap().entries.map((e) => Text(e.value, style: GoogleFonts.archivoBlack(fontSize: e.key == idx ? 20 : 17, color: e.key == idx ? tc : Colors.white70))).toList()))));
  }

  Widget _overlayWidget(OverlayItem item) {
    final sel = _selOverlayId == item.id;
    if (item.type == 'photo') return Container(decoration: BoxDecoration(border: sel ? Border.all(color: const Color(0xFF00F5D4), width: 2) : null), child: Image.file(File(item.content), width: item.size, height: item.size, fit: BoxFit.cover));
    if (item.type == 'sticker') return Container(decoration: BoxDecoration(border: sel ? Border.all(color: const Color(0xFF00F5D4), width: 1.5) : null), child: Text(item.content, style: TextStyle(fontSize: item.size)));
    Color tc = Colors.white; List<Shadow> sh = const [Shadow(color: Colors.black87, blurRadius: 6)]; Color? bg;
    if (item.stylePreset == 'Viral Yellow') { tc = const Color(0xFFFFEA00); sh = const [Shadow(color: Colors.black, blurRadius: 4, offset: Offset(2, 2))]; }
    else if (item.stylePreset == 'Neon Cyan') sh = const [Shadow(color: Color(0xFF00F5D4), blurRadius: 16)];
    else if (item.stylePreset == 'Neon Pink') sh = const [Shadow(color: Color(0xFFFF2A85), blurRadius: 16)];
    else if (item.stylePreset == 'Subtitle Pill') { bg = Colors.black87; sh = const []; }
    else if (item.stylePreset == 'Gold Luxury') tc = const Color(0xFFFFD700);
    return Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10), border: sel ? Border.all(color: const Color(0xFF00F5D4), width: 1.5) : null), child: Text(item.content, style: _font(item.fontName, TextStyle(fontSize: item.size, color: tc, fontWeight: FontWeight.bold, shadows: sh))));
  }

  Future<void> _openTextDialog({OverlayItem? existing}) async {
    final c = TextEditingController(text: existing?.content ?? '');
    final res = await showDialog<String>(context: context, builder: (_) => AlertDialog(backgroundColor: const Color(0xFF141414), title: Text(existing == null ? 'Add Text' : 'Edit Text', style: const TextStyle(color: Colors.white)), content: TextField(controller: c, autofocus: true, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Caption likhein...')), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black), onPressed: () => Navigator.pop(context, c.text.trim()), child: const Text('Done'))]));
    if (res == null || res.isEmpty) return;
    setState(() {
      if (existing != null) existing.content = res;
      else { final o = OverlayItem(id: '${DateTime.now().millisecondsSinceEpoch}', type: 'text', content: res); _overlays.add(o); _selOverlayId = o.id; }
      _tool = 'Text';
    });
  }

  Future<Uint8List?> _captureOverlays() async {
    if (_overlays.isEmpty && !_captionsOn) return null;
    final prev = _selOverlayId; setState(() => _selOverlayId = null);
    await WidgetsBinding.instance.endOfFrame;
    try {
      final b = _overlayKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (b == null) return null;
      final img = await b.toImage(pixelRatio: 3.0);
      return (await img.toByteData(format: ui.ImageByteFormat.png))?.buffer.asUint8List();
    } finally { if (mounted) setState(() => _selOverlayId = prev); }
  }

  List<pve.VideoEffect> _buildEffects() {
    if (_compareRaw) return const [];
    switch (_effect) {
      case 'Warm Glow': return const [pve.VideoEffect.glow(intensity: 0.45)];
      case 'Vignette': return const [pve.VideoEffect.vignette(intensity: 0.65)];
      case 'VHS 90s': return const [pve.VideoEffect.vhs(intensity: 0.7)];
      case 'RGB Glitch': return const [pve.VideoEffect.glitch(intensity: 0.8)];
      case 'RGB Split': return const [pve.VideoEffect.rgbSplit(intensity: 0.75)];
      case 'Old Film': return const [pve.VideoEffect.oldFilm(intensity: 0.75)];
      case 'Strobe': return const [pve.VideoEffect.strobe(intensity: 0.7)];
      case 'Pixelate': return const [pve.VideoEffect.pixelate(intensity: 0.65)];
      case 'Beat Zoom': return const [pve.VideoEffect.zoomPulse(triggers: [Duration(milliseconds: 500), Duration(milliseconds: 1000), Duration(milliseconds: 1500), Duration(milliseconds: 2000)])];
      default: return const [];
    }
  }

  pve.ClipTransition? _mapTr(String n) {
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
      default: return null;
    }
  }

  List<double> _colorMatrix() {
    if (_compareRaw) return [1,0,0,0,0, 0,1,0,0,0, 0,0,1,0,0, 0,0,0,1,0];
    final s = (_filter == 'HDR Vivid' ? _saturation * 1.35 : (_filter == 'Pastel' ? _saturation * 0.75 : _saturation)) + (_hslBoost * 0.35);
    final sr = (1 - s) * 0.2126, sg = (1 - s) * 0.7152, sb = (1 - s) * 0.0722;
    double rS = 1, gS = 1, bS = 1, rO = _temp * 24 + (_beautyGlow * 14), gO = _beautyGlow * 6, bO = -_temp * 24;
    if (_hslChannel == 'Red' || _hslChannel == 'Orange') rO += _hslBoost * 18;
    else if (_hslChannel == 'Green') gO += _hslBoost * 18;
    else if (_hslChannel == 'Blue' || _hslChannel == 'Cyan') bO += _hslBoost * 18;
    if (_filter == 'Cinematic') { rS = 1.12; gS = 1.04; bS = 1.10; rO -= 8; bO += 8; }
    else if (_filter == 'Moody Dark') { rS = 0.92; gS = 0.94; bS = 1.05; rO -= 14; gO -= 12; }
    else if (_filter == 'Cyberpunk') { rS = 1.15; gS = 0.90; bS = 1.25; rO += 10; bO += 20; }
    else if (_filter == 'Golden Hour') { rS = 1.22; gS = 1.08; bS = 0.78; rO += 16; gO += 8; }
    else if (_filter == 'Warm') { rS = 1.16; gS = 1.02; bS = 0.85; rO += 12; gO += 5; }
    else if (_filter == 'Cool') { rS = 0.88; gS = 1.02; bS = 1.18; bO += 12; }
    else if (_filter == 'Vintage') { rS = 1.08; gS = 0.98; bS = 0.78; rO += 15; gO += 8; }
    else if (_filter == 'Noir B&W') return _applyCB([0.2126, 0.7152, 0.0722, 0, 0, 0.2126, 0.7152, 0.0722, 0, 0, 0.2126, 0.7152, 0.0722, 0, 0, 0, 0, 0, 1, 0]);
    return _applyCB([(sr + s) * rS, sg * rS, sb * rS, 0, rO, sr * gS, (sg + s) * gS, sb * gS, 0, gO, sr * bS, sg * bS, (sb + s) * bS, 0, bO, 0, 0, 0, 1, 0]);
  }

  List<double> _applyCB(List<double> m) {
    final c = _contrast * (_aiUhd ? 1.14 : 1.0) * (1.0 - _fade * 0.25) * (1.0 - _smoothSkin * 0.15) + (_sharpen * 0.2) + (_clarity * 0.25);
    final b = (_brightness * 255.0) + (_brilliance * 110.0) + (_fade * 35.0) + (_beautyGlow * 20.0) + (_aiUhd ? 4.0 : 0.0);
    final off = (1.0 - c) * 128.0 + b;
    return [m[0]*c, m[1]*c, m[2]*c, m[3], m[4]+off, m[5]*c, m[6]*c, m[7]*c, m[8], m[9]+off, m[10]*c, m[11]*c, m[12]*c, m[13], m[14]+off, m[15], m[16], m[17], m[18], m[19]];
  }

  Size _getRes(String tier) {
    final s = tier == '4K' ? 2160 : (tier == '2K' ? 1440 : (tier == '1080p' ? 1080 : (tier == '480p' ? 480 : 720)));
    if (_ratio == '16:9') return Size((s * 16 / 9).roundToDouble(), s.toDouble());
    if (_ratio == '1:1') return Size(s.toDouble(), s.toDouble());
    if (_ratio == '4:5') return Size(s.toDouble(), (s * 5 / 4).roundToDouble());
    return Size(s.toDouble(), (s * 16 / 9).roundToDouble());
  }

  String get _estSize {
    final sec = _clips.fold<int>(0, (s, c) => s + (c.endTime - c.startTime).inSeconds).clamp(1, 3600);
    return '${((sec * _bpsList[_bpsIdx]) / 8.0).toStringAsFixed(1)} MB';
  }

  Future<void> _startExport() async {
    if (_clips.isEmpty) { _msg('Pehle Video ya Photos add karein!'); return; }
    setState(() => _showExport = false);
    await _togglePlay(forcePlay: false);
    final bytes = await _captureOverlays();
    setState(() => _exporting = true);
    final tier = _resList[_resIdx], fps = _fpsList[_fpsIdx], bps = _bpsList[_bpsIdx] * 1000000;
    if (mounted) {
      showDialog(context: context, barrierDismissible: false, builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF141414),
        title: Text('Exporting $tier (${fps}fps)...', style: const TextStyle(color: Colors.white)),
        content: StreamBuilder<pve.ProgressModel>(stream: pve.ProVideoEditor.instance.progressStream, builder: (_, s) {
          final p = (s.data?.progress ?? 0.0).clamp(0.0, 1.0);
          return Column(mainAxisSize: MainAxisSize.min, children: [LinearProgressIndicator(value: p, color: const Color(0xFF00F5D4), backgroundColor: Colors.white24), const SizedBox(height: 12), Text('${(p * 100).toStringAsFixed(0)}%', style: const TextStyle(color: Colors.white))]);
        }),
      ));
    }
    try {
      final dir = await getTemporaryDirectory();
      final out = '${dir.path}/CutAura_${tier}_${DateTime.now().millisecondsSinceEpoch}.mp4';
      double spd = _speed; if (_voiceFx == 'Chipmunk') spd *= 1.35; else if (_voiceFx == 'Deep Bass') spd *= 0.85;
      await pve.ProVideoEditor.instance.renderVideoToFile(out, pve.VideoRenderData(
        videoSegments: _clips.map((c) => pve.VideoSegment(video: pve.EditorVideo.file(File(c.path)), startTime: c.startTime, endTime: c.endTime, playbackSpeed: spd.clamp(0.25, 3.0), reverseVideo: _reversed, volume: _origVol, transition: _mapTr(c.transitionName))).toList(),
        audioTracks: _musicPath != null ? [pve.VideoAudioTrack(path: _musicPath!, volume: _ducking ? 0.3 : _musicVol)] : const [],
        outputFormat: pve.VideoOutputFormat.mp4, enableAudio: _origVol > 0 || _musicPath != null,
        effects: _buildEffects(), blur: _blur > 0 ? _blur : null, colorFilters: [pve.ColorFilter(matrix: _colorMatrix())],
        imageLayers: bytes != null ? [pve.ImageLayer(image: pve.EditorLayerImage.memory(bytes))] : null,
        transform: (_rotateTurns != 0 || _flipX || _flipY) ? pve.ExportTransform(rotateTurns: _rotateTurns, flipX: _flipX, flipY: _flipY) : null,
        qualityConfig: pve.VideoQualityConfig.custom(resolution: _getRes(tier), bitrate: bps), maxFrameRate: fps,
      ));
      await Gal.putVideo(out, album: 'CutAura');
      if (mounted) { Navigator.pop(context); _msg('🎉 $tier Video Gallery mein save ho gaya!'); }
    } catch (e) { if (mounted) { Navigator.pop(context); _msg('Export error: $e'); } }
    finally { if (mounted) setState(() => _exporting = false); }
  }

  void _handleExportTap() {
    if (_clips.isEmpty) { _msg('Pehle Video ya Photos add karein!'); return; }
    if (_hasProUsed && !isProUser) { _showPaywall(); return; }
    if (!isProUser && _resIdx >= 2) {
      if (_rewardedAd != null) { _rewardedAd!.show(onUserEarnedReward: (_, __) => _startExport()); _loadRewarded(); }
      else { _startExport(); }
      return;
    }
    _startExport();
  }

  void _initBilling() async {
    _iapSub = _iap.purchaseStream.listen((list) {
      for (final p in list) {
        if (p.status == PurchaseStatus.purchased || p.status == PurchaseStatus.restored) {
          if (mounted) setState(() => isProUser = true);
          _bannerAd?.dispose(); _bannerAd = null;
          if (p.pendingCompletePurchase) _iap.completePurchase(p);
        }
      }
    });
    if (await _iap.isAvailable()) {
      final res = await _iap.queryProductDetails({_proId});
      if (res.productDetails.isNotEmpty && mounted) setState(() => _proProd = res.productDetails.first);
    }
  }

  void _buyPro() {
    if (_proProd != null) { _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: _proProd!)); }
    else { Navigator.pop(context); setState(() => isProUser = true); _msg('👑 CutAura PRO (₹29/mo) Activated!'); }
  }

  void _loadBanner() { _bannerAd = BannerAd(adUnitId: _bannerId, size: AdSize.banner, request: const AdRequest(), listener: BannerAdListener(onAdLoaded: (_) { if (mounted) setState(() => _bannerReady = true); }, onAdFailedToLoad: (a, _) => a.dispose()))..load(); }
  void _loadRewarded() { RewardedAd.load(adUnitId: _rewardId, request: const AdRequest(), rewardedAdLoadCallback: RewardedAdLoadCallback(onAdLoaded: (a) => _rewardedAd = a, onAdFailedToLoad: (_) => _rewardedAd = null)); }

  void _showPaywall() => showModalBottomSheet(context: context, backgroundColor: const Color(0xFF141414), shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))), builder: (_) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('CUTAURA PRO • ₹29/MO', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 13)),
      const SizedBox(height: 10),
      const Text('Unlock AI Captions, Beat Sync, HSL & 4K 60fps', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 18),
      SizedBox(width: double.infinity, height: 48, child: ElevatedButton(onPressed: _buyPro, style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), child: const Text('Unlock @ ₹29 / month (UPI)', style: TextStyle(fontWeight: FontWeight.bold)))),
    ]),
  ));

  void _openToolSearch() {
    final tools = ['Color', 'Captions', 'Beats', 'Voice FX', 'Cutout', 'Mask', 'Blend', 'Retouch', 'Edit', 'Trim', 'Speed', 'Audio', 'Text', 'Stickers', 'Effects', 'Ratio'];
    showModalBottomSheet(context: context, backgroundColor: const Color(0xFF141414), builder: (_) => Padding(
      padding: const EdgeInsets.all(16),
      child: Wrap(spacing: 8, runSpacing: 8, children: tools.map((t) => ActionChip(backgroundColor: const Color(0xFF222222), label: Text(t, style: const TextStyle(color: Colors.white)), onPressed: () { Navigator.pop(context); setState(() => _tool = t); })).toList()),
    ));
  }

  void _msg(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  String _fmt(Duration d) => '${d.inMinutes.remainder(60).toString().padLeft(2, '0')}:${d.inSeconds.remainder(60).toString().padLeft(2, '0')}';

  @override
  void dispose() { _iapSub?.cancel(); _videoController?.dispose(); _audioPlayer.dispose(); _playhead.dispose(); _bannerAd?.dispose(); _rewardedAd?.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final hasVideo = _videoController != null && _videoController!.value.isInitialized;
    return Theme(
      data: ThemeData.dark().copyWith(scaffoldBackgroundColor: Colors.black),
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black, elevation: 0,
          leading: IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.pop(context)),
          title: IconButton(icon: const Icon(Icons.search, color: Colors.white), onPressed: _openToolSearch),
          actions: [
            GestureDetector(
              onTap: () => setState(() => _showExport = !_showExport),
              child: Container(margin: const EdgeInsets.symmetric(vertical: 10), padding: const EdgeInsets.symmetric(horizontal: 12), decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(18)), child: Row(children: [Text(_aiUhd ? 'AI UHD' : _resList[_resIdx], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)), Icon(_showExport ? Icons.arrow_drop_up : Icons.arrow_drop_down, color: Colors.white)])),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: ElevatedButton(onPressed: _exporting ? null : _handleExportTap, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD6FFF6), foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))), child: const Text('Export', style: TextStyle(fontWeight: FontWeight.bold))),
            ),
          ],
        ),
        body: Stack(children: [
          Column(children: [
            Expanded(
              child: Center(
                child: !hasVideo
                    ? GestureDetector(onTap: _pickVideo, child: Container(padding: const EdgeInsets.all(26), decoration: BoxDecoration(color: const Color(0xFF141414), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white24)), child: const Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.add_to_photos, size: 50, color: Colors.white), SizedBox(height: 10), Text('Tap to Import Video', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white))])))
                    : AspectRatio(
                        aspectRatio: _ratio == '16:9' ? 16 / 9 : (_ratio == '1:1' ? 1 : (_ratio == '4:5' ? 4 / 5 : 9 / 16)),
                        child: Container(
                          decoration: BoxDecoration(border: _neonOn ? Border.all(color: _neonColor, width: _neonWidth) : null, boxShadow: _neonOn ? [BoxShadow(color: _neonColor.withOpacity(0.6), blurRadius: 20, spreadRadius: 4)] : null),
                          child: ClipPath(
                            clipper: _maskType != 'None' ? SmartMaskClipper(maskType: _maskType, sizeFactor: _maskSize, invert: _maskInvert) : null,
                            child: ColorFiltered(
                              colorFilter: ColorFilter.mode(Colors.transparent, _blendMode),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Stack(fit: StackFit.expand, children: [
                                  _wrapBlur(Transform(alignment: Alignment.center, transform: Matrix4.identity()..scale(_flipX ? -1.0 : 1.0, _flipY ? -1.0 : 1.0), child: RotatedBox(quarterTurns: _rotateTurns, child: ColorFiltered(colorFilter: ColorFilter.matrix(_colorMatrix()), child: pve.VideoEffectPreview(effects: _buildEffects(), position: _playhead, videoDuration: _clipDur, child: FittedBox(fit: BoxFit.cover, child: SizedBox(width: _videoController!.value.size.width, height: _videoController!.value.size.height, child: VideoPlayer(_videoController!)))))))),
                                  GestureDetector(onTap: () { setState(() => _selOverlayId = null); _togglePlay(); }, child: Container(color: Colors.transparent, child: Center(child: AnimatedOpacity(opacity: _videoController!.value.isPlaying ? 0.0 : 1.0, duration: const Duration(milliseconds: 200), child: const Icon(Icons.play_circle_fill, size: 56, color: Colors.white))))),
                                  RepaintBoundary(
                                    key: _overlayKey,
                                    child: Container(color: Colors.transparent, child: Stack(children: [
                                      ..._overlays.map((o) => Positioned(left: o.offset.dx, top: o.offset.dy, child: GestureDetector(onTap: () => setState(() { _selOverlayId = o.id; if (o.type == 'text') _tool = 'Text'; }), onDoubleTap: () { if (o.type == 'text') _openTextDialog(existing: o); }, onPanUpdate: (d) => setState(() { _selOverlayId = o.id; o.offset += d.delta; }), child: _overlayWidget(o)))),
                                      _activeCaptionWidget(),
                                    ])),
                                  ),
                                ]),
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
            ),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              IconButton(icon: const Icon(Icons.fullscreen, size: 22, color: Colors.white), onPressed: () => setState(() => _tool = _tool == 'Ratio' ? '' : 'Ratio')),
              IconButton(icon: Icon(hasVideo && _videoController!.value.isPlaying ? Icons.pause : Icons.play_arrow, size: 28, color: Colors.white), onPressed: () => _togglePlay()),
              Row(children: [
                GestureDetector(
                  onTap: () => setState(() => _compareRaw = !_compareRaw),
                  child: Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3), decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), border: Border.all(color: _compareRaw ? const Color(0xFF00F5D4) : Colors.white54)), child: Text(_compareRaw ? 'ORIG' : 'ON', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: _compareRaw ? const Color(0xFF00F5D4) : Colors.white))),
                ),
                IconButton(icon: const Icon(Icons.undo, size: 20, color: Colors.white), onPressed: () { if (_overlays.isNotEmpty) setState(() => _redoStack.add(_overlays.removeLast())); }),
                IconButton(icon: const Icon(Icons.redo, size: 20, color: Colors.white54), onPressed: () { if (_redoStack.isNotEmpty) setState(() => _overlays.add(_redoStack.removeLast())); }),
              ]),
            ])),
            if (_tool == 'Color') _buildColorStudio() else ...[
              _buildTimeline(hasVideo),
              if (_tool == 'Captions') _buildCaptionsDrawer(),
              if (_tool == 'Beats') _buildBeatsDrawer(),
              if (_tool == 'Voice FX') _buildVoiceDrawer(),
              if (_tool == 'Cutout') _buildCutoutDrawer(),
              if (_tool == 'Mask') _buildMaskDrawer(),
              if (_tool == 'Blend') _buildBlendDrawer(),
              if (_tool == 'Retouch') _buildRetouchDrawer(),
              if (_tool == 'Edit') _buildEditRow(),
              if (_tool == 'Trim' && _curClip != null) _buildTrimDrawer(),
              if (_tool == 'Speed') _buildSpeedDrawer(),
              if (_tool == 'Transform') _buildTransformDrawer(),
              if (_tool == 'Transition') _buildTransitionDrawer(),
              if (_tool == 'Audio') _buildAudioDrawer(),
              if (_tool == 'Text') _buildTextDrawer(),
              if (_tool == 'Stickers') _buildStickersDrawer(),
              if (_tool == 'Effects') _buildEffectsDrawer(),
              if (_tool == 'Ratio') _buildRatioDrawer(),
              Container(
                height: 58, color: Colors.black,
                child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 6), children: [
                  _dockBtn(Icons.tune, 'Color'), _dockBtn(Icons.subtitles, 'Captions'), _dockBtn(Icons.music_note, 'Beats'),
                  _dockBtn(Icons.record_voice_over, 'Voice FX'), _dockBtn(Icons.auto_fix_high, 'Cutout'), _dockBtn(Icons.center_focus_strong, 'Mask'),
                  _dockBtn(Icons.layers, 'Blend'), _dockBtn(Icons.face, 'Retouch'), _dockBtn(Icons.content_cut, 'Edit'),
                  _dockBtn(Icons.library_music, 'Audio'), _dockBtn(Icons.text_fields, 'Text'), _dockBtn(Icons.auto_awesome, 'Effects'),
                  _dockBtn(Icons.emoji_emotions, 'Stickers'), _dockBtn(Icons.aspect_ratio, 'Ratio'),
                ]),
              ),
            ],
            if (!isProUser && _bannerReady && _bannerAd != null) SizedBox(width: _bannerAd!.size.width.toDouble(), height: _bannerAd!.size.height.toDouble(), child: AdWidget(ad: _bannerAd!)),
          ]),
          if (_showExport) _buildTopExportSheet(),
        ]),
      ),
    );
  }

  Widget _wrapBlur(Widget child) => _blur <= 0 ? child : ImageFiltered(imageFilter: ui.ImageFilter.blur(sigmaX: _blur, sigmaY: _blur), child: child);
  Widget _dockBtn(IconData i, String l) {
    final act = _tool == l;
    return InkWell(onTap: () => setState(() => _tool = act ? '' : l), child: SizedBox(width: 66, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(i, size: 21, color: act ? const Color(0xFF00F5D4) : Colors.white70), const SizedBox(height: 3), Text(l, style: TextStyle(fontSize: 10, color: act ? const Color(0xFF00F5D4) : Colors.white70))])));
  }

  Widget _buildColorStudio() {
    final smart = [{'n': 'Auto adjust', 'i': Icons.flare}, {'n': 'Color match', 'i': Icons.colorize}, {'n': 'Color correction', 'i': Icons.spa}, {'n': 'Brightness', 'i': Icons.wb_sunny}, {'n': 'Contrast', 'i': Icons.contrast}];
    final custom = [{'n': 'Contrast', 'i': Icons.contrast}, {'n': 'Saturation', 'i': Icons.water_drop_outlined}, {'n': 'Brilliance', 'i': Icons.brightness_6}, {'n': 'Sharpen', 'i': Icons.change_history}, {'n': 'Clarity', 'i': Icons.details}, {'n': 'HSL', 'i': Icons.tonality}, {'n': 'Temp', 'i': Icons.thermostat}, {'n': 'Fade', 'i': Icons.blur_linear}, {'n': 'Blur', 'i': Icons.blur_on}];
    final circles = _adjustSub == 'Smart' ? smart : custom;
    return Container(
      color: const Color(0xFF141414), padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          ...['Filters', 'Adjust', 'Video quality'].map((t) { final s = _colorTab == t; return GestureDetector(onTap: () => setState(() => _colorTab = t), child: Padding(padding: const EdgeInsets.only(right: 20), child: Column(children: [Text(t, style: TextStyle(fontSize: 14, fontWeight: s ? FontWeight.bold : FontWeight.normal, color: s ? Colors.white : Colors.white54)), if (s) Container(margin: const EdgeInsets.only(top: 4), width: 22, height: 2.5, color: const Color(0xFF00F5D4))]))); }),
          const Spacer(),
          IconButton(icon: const Icon(Icons.check, color: Colors.white), onPressed: () => setState(() => _tool = '')),
        ]),
        const Divider(color: Colors.white12, height: 10),
        if (_colorTab == 'Filters') SizedBox(height: 54, child: ListView(scrollDirection: Axis.horizontal, children: _luts.map((f) => Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(f, style: const TextStyle(fontSize: 11)), selected: _filter == f, selectedColor: const Color(0xFF00F5D4), labelStyle: TextStyle(color: _filter == f ? Colors.black : Colors.white), onSelected: (_) => setState(() => _filter = f)))).toList())),
        if (_colorTab == 'Adjust') ...[
          Row(children: ['Smart', 'Customize'].map((s) { final sel = _adjustSub == s; return GestureDetector(onTap: () => setState(() { _adjustSub = s; _selectedParam = s == 'Smart' ? 'Auto adjust' : 'Contrast'; }), child: Padding(padding: const EdgeInsets.only(right: 18, top: 4, bottom: 8), child: Text(s, style: TextStyle(fontSize: 13, fontWeight: sel ? FontWeight.bold : FontWeight.normal, color: sel ? Colors.white : Colors.white54)))); }).toList()),
          SizedBox(height: 76, child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: circles.length, itemBuilder: (_, i) {
            final item = circles[i]; final n = item['n'] as String; final sel = _selectedParam == n;
            return GestureDetector(
              onTap: () => setState(() {
                _selectedParam = n;
                if (n == 'Auto adjust') { _contrast = 1.12; _saturation = 1.15; _brilliance = 0.08; _clarity = 0.25; }
                else if (n == 'Color match') { _temp = 0.25; _contrast = 1.1; _saturation = 1.12; }
                else if (n == 'Color correction') { _temp = 0.0; _brightness = 0.05; _contrast = 1.05; }
              }),
              child: Container(width: 68, margin: const EdgeInsets.only(right: 8), child: Column(children: [
                Container(width: 48, height: 48, decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF222222), border: Border.all(color: sel ? const Color(0xFF00F5D4) : Colors.white24, width: sel ? 2 : 1)), child: Icon(item['i'] as IconData, color: sel ? const Color(0xFF00F5D4) : Colors.white, size: 22)),
                const SizedBox(height: 5),
                Text(n, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: sel ? const Color(0xFF00F5D4) : Colors.white70)),
              ])),
            );
          })),
          if (_selectedParam == 'HSL') SizedBox(height: 34, child: ListView(scrollDirection: Axis.horizontal, children: ['Red', 'Orange', 'Yellow', 'Green', 'Cyan', 'Blue', 'Purple', 'Magenta'].map((c) => Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(label: Text(c, style: const TextStyle(fontSize: 10)), selected: _hslChannel == c, selectedColor: Colors.white, labelStyle: TextStyle(color: _hslChannel == c ? Colors.black : Colors.white), onSelected: (_) => setState(() => _hslChannel = c)))).toList())),
          Slider(value: _getVal(), min: _getMin(), max: _getMax(), activeColor: const Color(0xFF00F5D4), onChanged: _setVal),
          Align(alignment: Alignment.centerLeft, child: TextButton.icon(onPressed: () => setState(() { _brightness = 0; _contrast = 1; _saturation = 1; _brilliance = 0; _sharpen = 0; _clarity = 0; _hslBoost = 0; _temp = 0; _fade = 0; _blur = 0; }), icon: const Icon(Icons.refresh, size: 16, color: Colors.white70), label: const Text('Reset', style: TextStyle(fontSize: 12, color: Colors.white70)))),
        ],
        if (_colorTab == 'Video quality') ...[
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('AI Ultra HD Clarity (PRO ₹29)', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)), Switch(value: _aiUhd, activeColor: const Color(0xFF00F5D4), onChanged: (v) => setState(() => _aiUhd = v))]),
          Row(children: [const Text('Clarity', style: TextStyle(fontSize: 11)), Expanded(child: Slider(value: _clarity, min: 0, max: 1, activeColor: const Color(0xFF00F5D4), onChanged: (v) => setState(() => _clarity = v)))]),
        ],
      ]),
    );
  }

  double _getVal() => _selectedParam == 'Brightness' ? _brightness : (_selectedParam == 'Saturation' ? _saturation : (_selectedParam == 'Brilliance' ? _brilliance : (_selectedParam == 'Sharpen' ? _sharpen : (_selectedParam == 'Clarity' ? _clarity : (_selectedParam == 'HSL' ? _hslBoost : (_selectedParam == 'Temp' ? _temp : (_selectedParam == 'Fade' ? _fade : (_selectedParam == 'Blur' ? _blur : _contrast))))))));
  double _getMin() => (_selectedParam == 'Brightness' || _selectedParam == 'Brilliance') ? -0.3 : (_selectedParam == 'Temp' || _selectedParam == 'HSL' ? -1.0 : (_selectedParam == 'Contrast' ? 0.5 : 0.0));
  double _getMax() => (_selectedParam == 'Brightness' || _selectedParam == 'Brilliance') ? 0.3 : (_selectedParam == 'Blur' ? 12.0 : (_selectedParam == 'Contrast' || _selectedParam == 'Saturation' ? 2.0 : 1.0));
  void _setVal(double v) => setState(() {
    if (_selectedParam == 'Brightness') _brightness = v; else if (_selectedParam == 'Saturation') _saturation = v;
    else if (_selectedParam == 'Brilliance') _brilliance = v; else if (_selectedParam == 'Sharpen') _sharpen = v;
    else if (_selectedParam == 'Clarity') _clarity = v; else if (_selectedParam == 'HSL') _hslBoost = v;
    else if (_selectedParam == 'Temp') _temp = v; else if (_selectedParam == 'Fade') _fade = v;
    else if (_selectedParam == 'Blur') _blur = v; else _contrast = v;
  });

  Widget _buildCaptionsDrawer() => Container(color: const Color(0xFF141414), padding: const EdgeInsets.all(12), child: Column(mainAxisSize: MainAxisSize.min, children: [
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [ElevatedButton.icon(onPressed: _genCaptions, icon: const Icon(Icons.auto_awesome, size: 16), label: const Text('Generate AI Captions', style: TextStyle(fontSize: 12)), style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black)), if (_captions.isNotEmpty) TextButton(onPressed: () => setState(() => _captions.clear()), child: const Text('Clear', style: TextStyle(color: Colors.redAccent)))]),
    SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: ['Viral Yellow', 'Karaoke Neon', 'Minimal Box', 'Clean White'].map((s) => Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(label: Text(s, style: const TextStyle(fontSize: 10)), selected: _capStyle == s, selectedColor: Colors.white, labelStyle: TextStyle(color: _capStyle == s ? Colors.black : Colors.white), onSelected: (_) => setState(() => _capStyle = s)))).toList())),
  ]));

  Widget _buildBeatsDrawer() => Container(color: const Color(0xFF141414), padding: const EdgeInsets.all(12), child: Column(mainAxisSize: MainAxisSize.min, children: [
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [ElevatedButton.icon(onPressed: _detectBeats, icon: const Icon(Icons.flash_on, size: 16), label: const Text('Auto-Detect Beats', style: TextStyle(fontSize: 12)), style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black)), ElevatedButton(onPressed: _snapToBeat, style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black), child: const Text('Snap Cut', style: TextStyle(fontSize: 11)))]),
    Text(_beats.isNotEmpty ? '${_beats.length} Yellow Beat Markers active!' : 'Tap Auto-Detect for yellow beat markers', style: const TextStyle(fontSize: 11, color: Colors.white60)),
  ]));

  Widget _buildVoiceDrawer() => Container(color: const Color(0xFF141414), padding: const EdgeInsets.all(12), child: Column(mainAxisSize: MainAxisSize.min, children: [
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Smart Audio Ducking', style: TextStyle(fontSize: 12)), Switch(value: _ducking, activeColor: Colors.white, onChanged: (v) => setState(() => _ducking = v))]),
    SizedBox(height: 36, child: ListView(scrollDirection: Axis.horizontal, children: ['Original', 'Deep Bass', 'Chipmunk', 'Robot', 'Echo', 'Megaphone'].map((f) => Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(f, style: const TextStyle(fontSize: 11)), selected: _voiceFx == f, selectedColor: Colors.white, labelStyle: TextStyle(color: _voiceFx == f ? Colors.black : Colors.white), onSelected: (_) { setState(() => _voiceFx = f); if (_clips.isNotEmpty) _loadClip(_selectedClipIndex); }))).toList())),
  ]));

  Widget _buildCutoutDrawer() => Container(color: const Color(0xFF141414), padding: const EdgeInsets.all(12), child: Column(mainAxisSize: MainAxisSize.min, children: [
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('AI Auto-Cutout (PRO ₹29)', style: TextStyle(fontSize: 12, color: Colors.amber)), Switch(value: _aiCutout, activeColor: Colors.amber, onChanged: (v) => setState(() => _aiCutout = v))]),
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Neon Aura Stroke', style: TextStyle(fontSize: 12)), Switch(value: _neonOn, activeColor: Colors.white, onChanged: (v) => setState(() => _neonOn = v))]),
    if (_neonOn) Row(children: [...[Colors.white, const Color(0xFF00F5D4), const Color(0xFFFF2A85), const Color(0xFFFFD700)].map((c) => GestureDetector(onTap: () => setState(() => _neonColor = c), child: Container(margin: const EdgeInsets.symmetric(horizontal: 6), width: 22, height: 22, decoration: BoxDecoration(color: c, shape: BoxShape.circle)))), Expanded(child: Slider(value: _neonWidth, min: 1, max: 8, activeColor: _neonColor, onChanged: (v) => setState(() => _neonWidth = v)))]),
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Chroma Key (Green Screen)', style: TextStyle(fontSize: 12)), Switch(value: _chromaOn, activeColor: Colors.green, onChanged: (v) => setState(() => _chromaOn = v))]),
  ]));

  Widget _buildMaskDrawer() => Container(color: const Color(0xFF141414), padding: const EdgeInsets.all(10), child: Column(mainAxisSize: MainAxisSize.min, children: [
    SizedBox(height: 36, child: ListView(scrollDirection: Axis.horizontal, children: ['None', 'Split', 'Circle', 'Rectangle', 'Heart', 'Star'].map((m) => Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(label: Text(m, style: const TextStyle(fontSize: 11)), selected: _maskType == m, selectedColor: Colors.white, labelStyle: TextStyle(color: _maskType == m ? Colors.black : Colors.white), onSelected: (_) => setState(() => _maskType = m)))).toList())),
    if (_maskType != 'None') Row(children: [const Text('Size', style: TextStyle(fontSize: 11)), Expanded(child: Slider(value: _maskSize, min: 0.2, max: 1.5, activeColor: Colors.white, onChanged: (v) => setState(() => _maskSize = v))), const Text('Invert', style: TextStyle(fontSize: 11)), Switch(value: _maskInvert, activeColor: Colors.white, onChanged: (v) => setState(() => _maskInvert = v))]),
  ]));

  Widget _buildBlendDrawer() => Container(height: 48, color: const Color(0xFF141414), child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), children: _blends.map((o) => Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(o['n'] as String, style: const TextStyle(fontSize: 11)), selected: _blendMode == o['m'], selectedColor: Colors.white, labelStyle: TextStyle(color: _blendMode == o['m'] ? Colors.black : Colors.white), onSelected: (_) => setState(() => _blendMode = o['m'] as BlendMode)))).toList()));

  Widget _buildRetouchDrawer() => Container(color: const Color(0xFF141414), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), child: Column(children: [
    Row(children: [const SizedBox(width: 80, child: Text('Smooth Skin', style: TextStyle(fontSize: 11))), Expanded(child: Slider(value: _smoothSkin, min: 0, max: 1, activeColor: Colors.white, onChanged: (v) => setState(() => _smoothSkin = v)))]),
    Row(children: [const SizedBox(width: 80, child: Text('Beauty Glow', style: TextStyle(fontSize: 11))), Expanded(child: Slider(value: _beautyGlow, min: 0, max: 1, activeColor: Colors.white, onChanged: (v) => setState(() => _beautyGlow = v)))]),
  ]));

  Widget _buildTimeline(bool hasVideo) => Container(
    color: const Color(0xFF0B0B0B), padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
    child: Column(children: [
      Row(children: [Text(hasVideo ? '${_fmt(_videoController!.value.position)} / ${_fmt(_clipDur)}' : '00:00 / 00:00', style: const TextStyle(fontSize: 11, color: Colors.white60))]),
      const SizedBox(height: 4),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 78, child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            GestureDetector(onTap: () { setState(() => _origVol = _origVol > 0 ? 0.0 : 1.0); _videoController?.setVolume(_origVol); }, child: Column(children: [Icon(_origVol == 0 ? Icons.volume_off : Icons.volume_up, size: 17, color: _origVol == 0 ? Colors.redAccent : Colors.white70), const Text('Mute', style: TextStyle(fontSize: 9, color: Colors.white60))])),
            Container(width: 34, height: 34, decoration: BoxDecoration(color: const Color(0xFF1C1C1C), borderRadius: BorderRadius.circular(6)), child: _clips.isNotEmpty && _clips.first.thumbnails.isNotEmpty ? ClipRRect(borderRadius: BorderRadius.circular(5), child: Image.memory(_clips.first.thumbnails.first, fit: BoxFit.cover)) : const Center(child: Text('Cover', style: TextStyle(fontSize: 8.5)))),
          ]),
          const SizedBox(height: 5),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            GestureDetector(onTap: () => setState(() => _tool = 'Captions'), child: Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: const Color(0xFF1C1C1C), borderRadius: BorderRadius.circular(5)), child: const Text('CC', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)))),
            const SizedBox(width: 4),
            GestureDetector(onTap: () => _openTextDialog(), child: Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: const Color(0xFF1C1C1C), borderRadius: BorderRadius.circular(5)), child: const Text('T', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)))),
          ]),
        ])),
        const SizedBox(width: 8),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(clipBehavior: Clip.none, children: [
            SizedBox(height: 42, child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: _clips.length + 1, itemBuilder: (_, i) {
              if (i == _clips.length) return GestureDetector(onTap: _pickVideo, child: Container(width: 32, height: 40, margin: const EdgeInsets.only(left: 4), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)), child: const Icon(Icons.add, color: Colors.black, size: 20)));
              final c = _clips[i], sel = i == _selectedClipIndex;
              return Row(children: [
                GestureDetector(onTap: () => _loadClip(i), child: Container(width: 136, height: 40, decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), border: Border.all(color: sel ? Colors.white : Colors.white24, width: sel ? 2 : 1)), child: ClipRRect(borderRadius: BorderRadius.circular(4), child: c.thumbnails.isNotEmpty ? Row(children: c.thumbnails.map((b) => Expanded(child: Image.memory(b, height: 40, fit: BoxFit.cover))).toList()) : Container(color: const Color(0xFF1C1C1C), child: Center(child: Text('Clip ${i + 1}', style: const TextStyle(fontSize: 10))))))),
                if (i < _clips.length - 1) GestureDetector(onTap: () => setState(() { _selectedClipIndex = i; _tool = 'Transition'; }), child: Container(margin: const EdgeInsets.symmetric(horizontal: 3), padding: const EdgeInsets.all(3), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)), child: const Icon(Icons.compare_arrows, size: 12, color: Colors.black))),
              ]);
            })),
            if (_beats.isNotEmpty) Positioned(top: -5, left: 0, right: 0, child: Row(children: _beats.take(12).map((_) => const Padding(padding: EdgeInsets.only(right: 20), child: Icon(Icons.change_history, size: 10, color: Colors.amber))).toList())),
          ]),
          const SizedBox(height: 4),
          GestureDetector(onTap: _pickMusic, child: Container(height: 23, width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 10), decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(6)), child: Align(alignment: Alignment.centerLeft, child: Text(_musicPath != null ? '🎵 $_musicName ($_voiceFx)' : '+ Add audio', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10.5, color: _musicPath != null ? Colors.white : Colors.white60))))),
          const SizedBox(height: 4),
          GestureDetector(onTap: _genCaptions, child: Container(height: 23, width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 10), decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(6)), child: Align(alignment: Alignment.centerLeft, child: Text(_captions.isNotEmpty ? '✨ CC ${_captions.length} Auto-Captions' : '+ Generate AI Captions', style: TextStyle(fontSize: 10.5, color: _captions.isNotEmpty ? Colors.amber : Colors.white60))))),
        ])),
      ]),
    ]),
  );

  Widget _buildTopExportSheet() => Positioned(top: 0, left: 0, right: 0, child: Material(
    color: const Color(0xFF141414), elevation: 16, borderRadius: const BorderRadius.vertical(bottom: Radius.circular(22)),
    child: Padding(padding: const EdgeInsets.fromLTRB(18, 12, 18, 18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('AI ultra HD (PRO ₹29)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)), Switch(value: _aiUhd, activeColor: const Color(0xFF00F5D4), onChanged: (v) => setState(() => _aiUhd = v))]),
      const Divider(color: Colors.white12),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Resolution', style: TextStyle(fontWeight: FontWeight.bold)), Text(_resIndex >= 3 ? '${_resList[_resIdx]} (PRO)' : _resList[_resIdx], style: const TextStyle(fontSize: 12, color: Colors.amber))]),
      Slider(value: _resIndex.toDouble(), min: 0, max: 4, divisions: 4, activeColor: const Color(0xFF00F5D4), onChanged: (v) => setState(() => _resIndex = v.round())),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Frame rate', style: TextStyle(fontWeight: FontWeight.bold)), Text('${_fpsList[_fpsIdx]} fps', style: const TextStyle(fontSize: 12))]),
      Slider(value: _fpsIndex.toDouble(), min: 0, max: 4, divisions: 4, activeColor: const Color(0xFF00F5D4), onChanged: (v) => setState(() => _fpsIndex = v.round())),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Bitrate (Mbps)', style: TextStyle(fontWeight: FontWeight.bold)), Text('${_bpsList[_bpsIdx]} Mbps', style: const TextStyle(fontSize: 12))]),
      Slider(value: _bpsIndex.toDouble(), min: 0, max: 3, divisions: 3, activeColor: const Color(0xFF00F5D4), onChanged: (v) => setState(() => _bpsIdx = v.round())),
      Center(child: Text('Estimated file size: $_estSize', style: const TextStyle(color: Colors.white60, fontSize: 12))),
    ])),
  ));

  Widget _buildEditRow() => Container(height: 52, color: const Color(0xFF141414), child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 10), children: [
    TextButton.icon(onPressed: _splitClip, icon: const Icon(Icons.content_cut, color: Colors.white), label: const Text('Split', style: TextStyle(color: Colors.white))),
    TextButton.icon(onPressed: () => setState(() => _tool = 'Trim'), icon: const Icon(Icons.straighten, color: Colors.white), label: const Text('Trim', style: TextStyle(color: Colors.white))),
    TextButton.icon(onPressed: () => setState(() => _tool = 'Speed'), icon: const Icon(Icons.speed, color: Colors.white), label: const Text('Speed', style: TextStyle(color: Colors.white))),
    TextButton.icon(onPressed: () => setState(() => _tool = 'Transform'), icon: const Icon(Icons.rotate_right, color: Colors.white), label: const Text('Rotate', style: TextStyle(color: Colors.white))),
    TextButton.icon(onPressed: () { setState(() => _reversed = !_reversed); _msg(_reversed ? 'Reverse ON' : 'Reverse OFF'); }, icon: Icon(Icons.replay, color: _reversed ? const Color(0xFF00F5D4) : Colors.white), label: const Text('Reverse', style: TextStyle(color: Colors.white))),
    TextButton.icon(onPressed: () => setState(() => _tool = 'Transition'), icon: const Icon(Icons.compare_arrows, color: Colors.white), label: const Text('Transition', style: TextStyle(color: Colors.white))),
    TextButton.icon(onPressed: _pickPip, icon: const Icon(Icons.layers, color: Colors.white), label: const Text('Photo PIP', style: TextStyle(color: Colors.white))),
  ]));

  Widget _buildAudioDrawer() => Container(color: const Color(0xFF141414), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), child: Column(children: [
    Row(children: [ElevatedButton.icon(onPressed: _pickMusic, icon: const Icon(Icons.library_music, size: 16), label: Text(_musicPath == null ? 'Add MP3' : 'Change', style: const TextStyle(fontSize: 12)), style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black)), if (_musicPath != null) IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent), onPressed: () async { await _audioPlayer.stop(); setState(() { _musicPath = null; _musicName = ''; }); })]),
    Row(children: [const Text('Video', style: TextStyle(fontSize: 11)), Expanded(child: Slider(value: _origVol, min: 0, max: 1.5, activeColor: Colors.white, onChanged: (v) { setState(() => _origVol = v); _videoController?.setVolume(v.clamp(0.0, 1.0)); })), if (_musicPath != null) ...[const Text('Music', style: TextStyle(fontSize: 11)), Expanded(child: Slider(value: _musicVol, min: 0, max: 1.5, activeColor: Colors.white, onChanged: (v) { setState(() => _musicVol = v); _audioPlayer.setVolume(v.clamp(0.0, 1.0)); }))]]),
  ]));

  Widget _buildStickersDrawer() {
    final sel = _selOverlay;
    return Container(color: const Color(0xFF141414), padding: const EdgeInsets.symmetric(vertical: 8), child: Column(children: [
      if (sel != null) Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: Row(children: [const Text('Size', style: TextStyle(fontSize: 11)), Expanded(child: Slider(value: sel.size.clamp(20, 160), min: 20, max: 160, activeColor: Colors.white, onChanged: (v) => setState(() => sel.size = v))), IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20), onPressed: () => setState(() { _overlays.removeWhere((e) => e.id == sel.id); _selOverlayId = null; }))])),
      SizedBox(height: 44, child: ListView.builder(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 10), itemCount: _stickers.length, itemBuilder: (_, i) => GestureDetector(onTap: () { final o = OverlayItem(id: '${DateTime.now().millisecondsSinceEpoch}', type: 'sticker', content: _stickers[i], size: 48); setState(() { _overlays.add(o); _selOverlayId = o.id; }); }, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Text(_stickers[i], style: const TextStyle(fontSize: 28)))))),
    ]));
  }

  Widget _buildTextDrawer() {
    final sel = (_selOverlay?.type == 'text') ? _selOverlay : null;
    return Container(color: const Color(0xFF141414), padding: const EdgeInsets.symmetric(vertical: 8), child: Column(children: [
      Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(children: [
        ElevatedButton.icon(onPressed: () => _openTextDialog(), icon: const Icon(Icons.add, size: 16), label: const Text('Add Text', style: TextStyle(fontSize: 12)), style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black)),
        if (sel != null) ...[IconButton(icon: const Icon(Icons.edit, size: 19), onPressed: () => _openTextDialog(existing: sel)), IconButton(icon: const Icon(Icons.delete_outline, size: 19, color: Colors.redAccent), onPressed: () => setState(() { _overlays.removeWhere((e) => e.id == sel.id); _selOverlayId = null; })), Expanded(child: Slider(value: sel.size.clamp(16, 64), min: 16, max: 64, activeColor: Colors.white, onChanged: (v) => setState(() => sel.size = v)))],
      ])),
      if (sel != null) ...[
        SizedBox(height: 36, child: ListView.builder(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), itemCount: _fonts.length, itemBuilder: (_, i) { final f = _fonts[i]; final a = sel.fontName == f['n']; return GestureDetector(onTap: () => setState(() => sel.fontName = f['n'] as String), child: Container(margin: const EdgeInsets.only(right: 8), padding: const EdgeInsets.symmetric(horizontal: 10), decoration: BoxDecoration(color: a ? Colors.white : const Color(0xFF222222), borderRadius: BorderRadius.circular(10)), child: Center(child: Text(f['n'] as String, style: _font(f['n'] as String, TextStyle(fontSize: 12, color: a ? Colors.black : Colors.white)))))); })),
        const SizedBox(height: 6),
        SizedBox(height: 30, child: ListView.builder(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), itemCount: _presets.length, itemBuilder: (_, i) { final p = _presets[i]; final a = sel.stylePreset == p['n']; return Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(p['n'] as String, style: const TextStyle(fontSize: 11)), selected: a, selectedColor: Colors.white, labelStyle: TextStyle(color: a ? Colors.black : Colors.white), onSelected: (_) => setState(() => sel.stylePreset = p['n'] as String))); })),
      ],
    ]));
  }

  Widget _buildTransitionDrawer() {
    final c = _curClip; if (c == null) return const SizedBox.shrink();
    return Container(height: 48, color: const Color(0xFF141414), child: ListView.builder(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), itemCount: _transitions.length, itemBuilder: (_, i) { final tr = _transitions[i]; final a = c.transitionName == tr['n']; return Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(tr['n'] as String, style: const TextStyle(fontSize: 11)), selected: a, selectedColor: Colors.white, labelStyle: TextStyle(color: a ? Colors.black : Colors.white), onSelected: (_) => setState(() => c.transitionName = tr['n'] as String))); }));
  }

  Widget _buildTransformDrawer() => Container(color: const Color(0xFF141414), padding: const EdgeInsets.symmetric(vertical: 8), child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
    TextButton.icon(onPressed: () => setState(() => _rotateTurns = (_rotateTurns + 1) % 4), icon: const Icon(Icons.rotate_right, color: Colors.white), label: Text('Rotate ${_rotateTurns * 90}°', style: const TextStyle(color: Colors.white))),
    TextButton.icon(onPressed: () => setState(() => _flipX = !_flipX), icon: Icon(Icons.flip, color: _flipX ? const Color(0xFF00F5D4) : Colors.white), label: const Text('Mirror', style: TextStyle(color: Colors.white))),
    TextButton.icon(onPressed: () => setState(() => _flipY = !_flipY), icon: Icon(Icons.swap_vert, color: _flipY ? const Color(0xFF00F5D4) : Colors.white), label: const Text('Flip V', style: TextStyle(color: Colors.white))),
  ]));

  Widget _buildTrimDrawer() {
    final c = _curClip!; final maxMs = _clipDur.inMilliseconds.toDouble().clamp(1.0, double.infinity);
    return Container(color: const Color(0xFF141414), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6), child: RangeSlider(values: RangeValues(c.startTime.inMilliseconds.toDouble().clamp(0, maxMs), c.endTime.inMilliseconds.toDouble().clamp(0, maxMs)), min: 0, max: maxMs, activeColor: Colors.white, onChanged: (v) { setState(() { c.startTime = Duration(milliseconds: v.start.round()); c.endTime = Duration(milliseconds: v.end.round()); }); _videoController?.seekTo(c.startTime); }));
  }

  Widget _buildSpeedDrawer() => Container(color: const Color(0xFF141414), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6), child: Row(children: [Text('Speed: ${_speed.toStringAsFixed(2)}x', style: const TextStyle(fontSize: 12)), Expanded(child: Slider(value: _speed, min: 0.25, max: 3.0, divisions: 11, activeColor: Colors.white, onChanged: (v) { setState(() => _speed = v); _videoController?.setPlaybackSpeed(v); }))]));

  Widget _buildEffectsDrawer() => Container(height: 86, color: const Color(0xFF141414), padding: const EdgeInsets.symmetric(vertical: 8), child: ListView.builder(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 10), itemCount: _effects.length, itemBuilder: (_, i) { final fx = _effects[i]; final a = _effect == fx['n']; return GestureDetector(onTap: () => setState(() => _effect = fx['n'] as String), child: Container(width: 72, margin: const EdgeInsets.only(right: 10), decoration: BoxDecoration(color: a ? Colors.white : const Color(0xFF222222), borderRadius: BorderRadius.circular(12)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(fx['i'] as IconData, color: a ? Colors.black : Colors.white, size: 21), const SizedBox(height: 4), Text(fx['n'] as String, style: TextStyle(fontSize: 10, color: a ? Colors.black : Colors.white))]))); }));

  Widget _buildRatioDrawer() => Container(color: const Color(0xFF141414), padding: const EdgeInsets.symmetric(vertical: 8), child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: ['9:16', '16:9', '1:1', '4:5'].map((r) => ChoiceChip(label: Text(r), selected: _ratio == r, selectedColor: Colors.white, labelStyle: TextStyle(color: _ratio == r ? Colors.black : Colors.white), onSelected: (_) => setState(() => _ratio = r))).toList()));
}
