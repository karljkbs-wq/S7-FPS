import 'package:flutter/material.dart';

void main() => runApp(const S7FpsApp());

class S7FpsApp extends StatelessWidget {
  const S7FpsApp({super.key});

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFF080D18);
    const panel = Color(0xFF121B2B);
    const cyan = Color(0xFF35D8F2);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'S7 FPS',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(seedColor: cyan, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      home: const StudioHome(),
    );
  }
}

class StudioHome extends StatelessWidget {
  const StudioHome({super.key});

  static const features = <(IconData, String, String)>[
    (Icons.auto_awesome, 'AI 4K Enhance', 'رفع وضوح الفيديو'),
    (Icons.speed, 'FPS & Motion', 'تحسين سلاسة الحركة'),
    (Icons.grain, 'AI Denoise', 'تقليل التشويش'),
    (Icons.hdr_on, 'HDR & Colors', 'تحسين الألوان والإضاءة'),
    (Icons.sports_esports, 'PUBG Presets', 'إعدادات مخصصة لمقاطع PUBG'),
    (Icons.video_library, 'TikTok Studio', 'تجهيز الفيديو للنشر'),
    (Icons.cloud_queue, 'AI Cloud', 'معالجة سحابية — تتطلب خدمة'),
    (Icons.compare, 'Before / After', 'مقارنة النتيجة قبل وبعد'),
  ];

  @override
  Widget build(BuildContext context) {
    const cyan = Color(0xFF35D8F2);
    const panel = Color(0xFF121B2B);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF080D18),
        title: const Text('S7 FPS', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        actions: const [Padding(padding: EdgeInsets.only(right: 16), child: Icon(Icons.account_circle_outlined))],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF153A54), Color(0xFF17213A)]),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: cyan.withValues(alpha: .35)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('S7 NEURAL ENGINE', style: TextStyle(color: cyan, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2)),
                const SizedBox(height: 10),
                const Text('خلّي مقاطعك أوضح', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                const Text('استوديو تحسين فيديوهات PUBG و TikTok', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _showNotice(context),
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: const Text('اختيار فيديو للتجربة'),
                    style: FilledButton.styleFrom(backgroundColor: cyan, foregroundColor: const Color(0xFF06111B), padding: const EdgeInsets.symmetric(vertical: 15)),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 24),
            const Text('أدوات الاستوديو', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: features.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.25),
              itemBuilder: (context, index) {
                final item = features[index];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(17), border: Border.all(color: Colors.white10)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(item.$1, color: cyan, size: 27),
                    const SizedBox(height: 10),
                    Text(item.$2, style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(item.$3, style: const TextStyle(color: Colors.white60, fontSize: 11)),
                  ]),
                );
              },
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(14)),
              child: const Row(children: [
                Icon(Icons.info_outline, color: cyan),
                SizedBox(width: 10),
                Expanded(child: Text('هذه نسخة الواجهة الأولية. ميزات تحسين الفيديو بالذكاء الاصطناعي ستُضاف وتُختبر لاحقاً.', style: TextStyle(color: Colors.white70, fontSize: 12))),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  static void _showNotice(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('اختيار الفيديو والمعالجة الفعلية قيد التطوير في النسخة التجريبية.')),
    );
  }
}
