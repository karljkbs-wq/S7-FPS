import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

void main() => runApp(const S7FpsApp());

const _bg = Color(0xFF080D18);
const _panel = Color(0xFF15102B);
const _cyan = Color(0xFF35D8F2);
const _purple = Color(0xFF8B20FF);
const _purpleBright = Color(0xFFB20CFF);

class S7FpsApp extends StatelessWidget {
  const S7FpsApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'S7 FPS',
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: _bg,
          colorScheme: ColorScheme.fromSeed(seedColor: _purple, brightness: Brightness.dark),
          useMaterial3: true,
        ),
        home: const StudioHome(),
      );
}

class StudioHome extends StatefulWidget {
  const StudioHome({super.key});

  @override
  State<StudioHome> createState() => _StudioHomeState();
}

class _StudioHomeState extends State<StudioHome> {
  final List<File> _videos = [];
  VideoPlayerController? _player;
  int _selected = 0;
  bool _loading = false;
  String _preset = 'PUBG';
  String _resolution = '1080p';
  double _previewStrength = 0.65;

  Future<void> _pickVideos() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.video,
        allowMultiple: true,
        withData: false,
      );
      if (result == null) return;
      final files = result.files.where((f) => f.path != null).map((f) => File(f.path!)).toList();
      if (files.isEmpty) {
        _message('تعذر الوصول إلى ملفات الفيديو المحددة.');
        return;
      }
      setState(() {
        for (final file in files) {
          if (!_videos.any((v) => v.path == file.path)) _videos.add(file);
        }
        _selected = _videos.length - files.length < 0 ? 0 : _selected;
      });
      await _openVideo(_videos.length - files.length < 0 ? 0 : _videos.indexWhere((v) => v.path == files.first.path));
    } catch (e) {
      _message('صار خطأ أثناء اختيار الفيديو.');
    }
  }

  Future<void> _openVideo(int index) async {
    if (index < 0 || index >= _videos.length) return;
    setState(() {
      _loading = true;
      _selected = index;
    });
    final old = _player;
    _player = null;
    await old?.dispose();
    final controller = VideoPlayerController.file(_videos[index]);
    try {
      await controller.initialize();
      await controller.setLooping(true);
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _player = controller;
        _loading = false;
      });
    } catch (_) {
      await controller.dispose();
      if (mounted) {
        setState(() => _loading = false);
        _message('ما قدرنا نفتح هذا الفيديو. جرّب ملف MP4 آخر.');
      }
    }
  }

  void _message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          backgroundColor: _bg,
          title: const Text('S7 FPS', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5, fontStyle: FontStyle.italic)),
          actions: const [Padding(padding: EdgeInsets.only(right: 16), child: Icon(Icons.account_circle_outlined))],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF35106D), Color(0xFF17102E), Color(0xFF090D1B)]),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: _purple.withValues(alpha: .75), width: 1.4),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('♛  S7 FPS  •  VIDEO ENHANCEMENT STUDIO', style: TextStyle(color: _cyan, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2)),
                  const SizedBox(height: 10),
                  const Text('Make Your Gameplay Better'), style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  const Text('استوديو تحسين فيديوهات PUBG و TikTok'), style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _pickVideos,
                      icon: const Icon(Icons.video_library_outlined),
                      label: const Text('اختيار فيديو أو عدة فيديوهات'),
                      style: FilledButton.styleFrom(backgroundColor: _purpleBright, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 20),
              const Text('أدوات S7', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              _toolGrid(),
              const SizedBox(height: 20),
              const Text('معاينة قبل وبعد التحسين', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('قبل التحسين', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 7),
                      _preview(),
                    ]),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('بعد التحسين', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 7),
                      _afterPreview(),
                    ]),
                  ),
                ],
              ),
              if (_videos.isNotEmpty) ...[
                const SizedBox(height: 18),
                const Text('قائمة الفيديوهات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...List.generate(_videos.length, (i) => Card(
                  color: _panel,
                  child: ListTile(
                    selected: i == _selected,
                    leading: const Icon(Icons.movie_outlined, color: _cyan),
                    title: Text(_videos[i].uri.pathSegments.last, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(i == _selected ? 'قيد المعاينة' : 'اضغط للمعاينة'),
                    trailing: IconButton(
                      tooltip: 'إزالة',
                      icon: const Icon(Icons.close),
                      onPressed: () async {
                        setState(() => _videos.removeAt(i));
                        if (_videos.isEmpty) {
                          await _player?.dispose();
                          setState(() => _player = null);
                        } else {
                          await _openVideo((_selected >= _videos.length ? _videos.length - 1 : _selected));
                        }
                      },
                    ),
                    onTap: () => _openVideo(i),
                  ),
                )),
              ],
              const SizedBox(height: 20),
              const Text('إعدادات المشروع', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              _settings(),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(14)),
                child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.info_outline, color: _cyan),
                  SizedBox(width: 10),
                  Expanded(child: Text('اختيار الفيديو والمعاينة قبل وبعد تعملان. تأثير المقارنة الحالي معاينة لونية فقط ولا يغيّر الملف الأصلي. خدمة AI Cloud والتصدير النهائي يحتاجان خادم معالجة فعلياً.', style: TextStyle(color: Colors.white70, fontSize: 12))),
                ]),
              ),
            ],
          ),
        ),
      );

  Widget _toolGrid() => GridView.count(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 1.9,
        children: [
          _toolTile(icon: Icons.high_quality, title: 'تحسين الفيديو', subtitle: 'رفع الدقة حتى 4K', onTap: _pickVideos),
          _toolTile(icon: Icons.music_video_outlined, title: 'TikTok Studio', subtitle: 'تحرير وتجهيز للنشر', onTap: () => _message('النشر المباشر يحتاج ربط حساب TikTok وصلاحيات النشر الرسمية.')),
          _toolTile(icon: Icons.memory, title: 'AI Upscale', subtitle: 'زيادة الدقة بالذكاء الاصطناعي', onTap: () => _message('واجهة AI Upscale جاهزة للتصميم؛ محرك المعالجة الفعلي يحتاج ربط نموذج مرخّص.')),
          _toolTile(icon: Icons.graphic_eq, title: 'AI Denoise', subtitle: 'تقليل التشويش', onTap: () => _message('واجهة AI Denoise جاهزة؛ المعالجة الفعلية غير مفعّلة بعد.')),
          _toolTile(icon: Icons.diamond_outlined, title: 'AI Sharpen', subtitle: 'تحسين وضوح التفاصيل', onTap: () => _message('واجهة AI Sharpen جاهزة؛ المعالجة الفعلية غير مفعّلة بعد.')),
          _toolTile(icon: Icons.center_focus_strong, title: 'AI Stabilize', subtitle: 'تثبيت الفيديو', onTap: () => _message('واجهة AI Stabilize جاهزة؛ المعالجة الفعلية غير مفعّلة بعد.')),
          _toolTile(icon: Icons.directions_run, title: 'Frame Interpolation', subtitle: 'زيادة FPS وتنعيم الحركة', onTap: () => _message('واجهة Frame Interpolation جاهزة؛ المعالجة الفعلية غير مفعّلة بعد.')),
          _toolTile(icon: Icons.water_drop_outlined, title: 'Motion Deblur', subtitle: 'تقليل ضبابية الحركة', onTap: () => _message('واجهة Motion Deblur جاهزة؛ المعالجة الفعلية غير مفعّلة بعد.')),
          _toolTile(icon: Icons.wb_sunny_outlined, title: 'HDR Enhance', subtitle: 'تحسين الألوان والإضاءة', onTap: () => _message('واجهة HDR Enhance جاهزة؛ المعالجة الفعلية غير مفعّلة بعد.')),
          _toolTile(icon: Icons.face_retouching_natural, title: 'Face Restore', subtitle: 'تحسين تفاصيل الوجوه', onTap: () => _message('واجهة Face Restore جاهزة؛ المعالجة الفعلية غير مفعّلة بعد.')),
        ],
      );

  Widget _toolTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) => Material(
        color: const Color(0xFF17112D),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _purple.withValues(alpha: .65), width: 1.15),
            ),
            child: Row(children: [
              Icon(icon, color: _purpleBright, size: 27),
              const SizedBox(width: 9),
              Expanded(child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 3),
                  Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white60, fontSize: 10)),
                ],
              )),
            ]),
          ),
        ),
      );

  Widget _preview() {
    if (_loading) {
      return Container(height: 210, decoration: BoxDecoration(color: const Color(0xFF17112D), borderRadius: BorderRadius.circular(18), border: Border.all(color: _purple.withValues(alpha: .45))), child: const Center(child: CircularProgressIndicator()));
    }
    final player = _player;
    if (player == null || !player.value.isInitialized) {
      return Container(
        height: 190,
        decoration: BoxDecoration(color: const Color(0xFF17112D), borderRadius: BorderRadius.circular(18), border: Border.all(color: _purple.withValues(alpha: .45))),
        child: const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.play_circle_outline, size: 54, color: _cyan),
          SizedBox(height: 8),
          Text('اختَر فيديو حتى تظهر المعاينة', style: TextStyle(color: Colors.white70)),
        ])),
      );
    }
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18)),
      child: Column(children: [
        AspectRatio(aspectRatio: player.value.aspectRatio, child: ClipRRect(borderRadius: BorderRadius.circular(12), child: VideoPlayer(player))),
        IconButton.filledTonal(
          onPressed: () => setState(() => player.value.isPlaying ? player.pause() : player.play()),
          icon: Icon(player.value.isPlaying ? Icons.pause : Icons.play_arrow),
        ),
      ]),
    );
  }

  Widget _afterPreview() {
    final player = _player;
    if (_loading || player == null || !player.value.isInitialized) {
      return Container(
        height: 190,
        decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18)),
        child: const Center(child: Text('اختَر فيديو أولاً لعرض المقارنة', style: TextStyle(color: Colors.white70))),
      );
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: player.value.aspectRatio,
            child: ColorFiltered(
              colorFilter: ColorFilter.matrix(_previewMatrix(_previewStrength)),
              child: VideoPlayer(player),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(children: [
          const Expanded(child: Text('قوة تأثير المعاينة')),
          Text('${(_previewStrength * 100).round()}%'),
        ]),
        Slider(
          value: _previewStrength,
          onChanged: (value) => setState(() => _previewStrength = value),
          min: 0,
          max: 1,
        ),
        const Text('هذه معاينة لونية داخل التطبيق فقط؛ لا يتم حفظ التغيير داخل ملف الفيديو.', style: TextStyle(color: Colors.white60, fontSize: 11)),
      ]),
    );
  }

  List<double> _previewMatrix(double strength) {
    final contrast = 1.0 + (0.18 * strength);
    final saturation = 1.0 + (0.22 * strength);
    final t = (1 - contrast) * 128;
    const r = 0.213;
    const g = 0.715;
    const b = 0.072;
    final sr = (1 - saturation) * r;
    final sg = (1 - saturation) * g;
    final sb = (1 - saturation) * b;
    return [
      (sr + saturation) * contrast, sg * contrast, sb * contrast, 0, t,
      sr * contrast, (sg + saturation) * contrast, sb * contrast, 0, t,
      sr * contrast, sg * contrast, (sb + saturation) * contrast, 0, t,
      0, 0, 0, 1, 0,
    ];
  }

  Widget _settings() => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('نوع المقطع', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            for (final p in ['PUBG', 'TikTok', 'عام'])
              ChoiceChip(label: Text(p), selected: _preset == p, onSelected: (_) => setState(() => _preset = p)),
          ]),
          const SizedBox(height: 12),
          const Text('دقة التصدير المستهدفة', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            for (final r in ['720p', '1080p', '1440p', '4K'])
              ChoiceChip(label: Text(r), selected: _resolution == r, onSelected: (_) => setState(() => _resolution = r)),
          ]),
          const SizedBox(height: 8),
          Text('المحدد: $_preset • $_resolution', style: const TextStyle(color: Colors.white60, fontSize: 12)),
        ]),
      );
}
