import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

void main() {
  runApp(const NasmulApp());
}

class NasmulColors {
  static const bg = Color(0xFFF0F2F5);
  static const textDark = Color(0xFF1C1E21);
  static const textMuted = Color(0xFF6B7280);
  static const blue = Color(0xFF2563EB);
  static const indigo = Color(0xFF4F46E5);
  static const purple = Color(0xFF9333EA);
  static const pink = Color(0xFFDB2777);
}

class NasmulApp extends StatelessWidget {
  const NasmulApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'নাজমুল - Nasmul Social, Search & AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: NasmulColors.bg,
        textTheme: GoogleFonts.hindSiliguriTextTheme().apply(
          bodyColor: NasmulColors.textDark,
          displayColor: NasmulColors.textDark,
        ),
        colorScheme: ColorScheme.fromSeed(seedColor: NasmulColors.blue),
        useMaterial3: true,
      ),
      home: const MainShellScreen(),
    );
  }
}

class FeedPost {
  final String id;
  final String author;
  final String category;
  final String timeAndViews;
  final String title;
  final String body;
  final String? videoUrl;
  int likes;
  bool isLiked;
  final List<String> comments;

  FeedPost({
    required this.id,
    required this.author,
    required this.category,
    required this.timeAndViews,
    required this.title,
    required this.body,
    this.videoUrl,
    this.likes = 0,
    this.isLiked = false,
    List<String>? comments,
  }) : comments = comments ?? [];
}

class DownloadedVideo {
  final String title;
  final String filePath;
  DownloadedVideo({required this.title, required this.filePath});
}

class ChatMessage {
  final String role;
  final String text;
  const ChatMessage({required this.role, required this.text});
}

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  int _profileInitialTab = 0;
  final List<DownloadedVideo> _downloads = [];

  final List<FeedPost> _posts = [
    FeedPost(
      id: '1',
      author: 'মো:নাজমুল হক নাহিদ',
      category: 'ভিডিও',
      timeAndViews: 'এইমাত্র • 👁️ ১২৪ ভিউ',
      title: 'Nasmul প্ল্যাটফর্ম লঞ্চ',
      body: 'Allah is almighty. আমাদের নতুন Nasmul প্ল্যাটফর্ম এখন আরও শক্তিশালী! 🚀',
      videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
      likes: 24,
      comments: ['অসাধারণ প্ল্যাটফর্ম!', 'খুব সুন্দর ডিজাইন হয়েছে'],
    ),
    FeedPost(
      id: '2',
      author: 'রাফি আহমেদ',
      category: 'সাধারণ',
      timeAndViews: '১ ঘণ্টা আগে • 👁️ ৮৯ ভিউ',
      title: 'নতুন ফিচার আপডেট',
      body: 'নাজমুল সার্চ এবং AI স্টুডিও এখন মোবাইল অ্যাপেও দারুণ কাজ করছে।',
      likes: 15,
    ),
  ];

  void _addNewPost(String title, String body, String category, String? videoUrl) {
    setState(() {
      _posts.insert(
        0,
        FeedPost(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          author: 'মো:নাজমুল হক নাহিদ',
          category: category,
          timeAndViews: 'এইমাত্র • 👁️ ১ ভিউ',
          title: title,
          body: body,
          videoUrl: (videoUrl != null && videoUrl.trim().isNotEmpty) ? videoUrl.trim() : null,
        ),
      );
      _selectedIndex = 0;
    });
  }

  void _addDownloadedVideo(DownloadedVideo video) {
    setState(() {
      _downloads.removeWhere((item) => item.filePath == video.filePath);
      _downloads.insert(0, video);
    });
  }

  void _openTab(int index, {int profileTab = 0}) {
    setState(() {
      _selectedIndex = index;
      _profileInitialTab = profileTab;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeFeedScreen(posts: _posts, onDownloaded: _addDownloadedVideo, onNavigate: _openTab),
      SearchScreen(posts: _posts, onDownloaded: _addDownloadedVideo),
      CreatePostScreen(onPublish: _addNewPost),
      const AiStudioScreen(),
      ProfileScreen(
        posts: _posts,
        downloads: _downloads,
        initialTab: _profileInitialTab,
        onOpenCreatePost: () => _openTab(2),
        onDownloaded: _addDownloadedVideo,
      ),
    ];

    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildSidebarDrawer(),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.95),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.menu, color: Color(0xFF374151)),
                    onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  ),
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [NasmulColors.blue, NasmulColors.purple, NasmulColors.pink],
                    ).createShader(bounds),
                    child: const Text(
                      'Nasmul',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text('নাজমুল', style: TextStyle(fontSize: 11, color: NasmulColors.textMuted)),
                  const Spacer(),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [NasmulColors.blue, NasmulColors.purple]),
                    ),
                    child: const Center(
                      child: Text('N', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.notifications_outlined, color: Color(0xFF374151)),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('আপনার ৩টি নতুন নোটিফিকেশন রয়েছে')),
                          );
                        },
                      ),
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                          child: const Text('৩', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => _openTab(4),
                    child: Stack(
                      children: [
                        const CircleAvatar(
                          radius: 17,
                          backgroundColor: NasmulColors.blue,
                          child: Icon(Icons.person, color: Colors.white, size: 20),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 1.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      height: 68,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, -2))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(0, Icons.home_rounded, 'হোম'),
          _navItem(1, Icons.search_rounded, 'অনুসন্ধান'),
          GestureDetector(
            onTap: () => _openTab(2),
            child: Transform.translate(
              offset: const Offset(0, -10),
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [NasmulColors.blue, NasmulColors.purple]),
                  boxShadow: [BoxShadow(color: NasmulColors.blue.withOpacity(0.35), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 28),
              ),
            ),
          ),
          _navItem(3, Icons.auto_awesome, 'এআই স্টুডিও'),
          _navItem(4, Icons.person_outline, 'প্রোফাইল'),
        ],
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final active = _selectedIndex == index;
    final color = active ? NasmulColors.blue : NasmulColors.textMuted;
    return InkWell(
      onTap: () => _openTab(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: active ? FontWeight.bold : FontWeight.normal)),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebarDrawer() {
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: NasmulColors.blue,
                  child: Icon(Icons.person, color: Colors.white, size: 26),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('মো:নাজমুল হক নাহিদ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text('@nasmul_official', style: TextStyle(fontSize: 12, color: NasmulColors.textMuted)),
                    ],
                  ),
                ),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const Divider(height: 24),
            _drawerTile(Icons.home_rounded, 'হোম পেজ', NasmulColors.blue, () {
              Navigator.pop(context);
              _openTab(0);
            }),
            _drawerTile(Icons.person, 'Nasmul প্রোফাইল', NasmulColors.purple, () {
              Navigator.pop(context);
              _openTab(4, profileTab: 0);
            }),
            _drawerTile(Icons.auto_awesome, 'Nasmul AI স্টুডিও', NasmulColors.pink, () {
              Navigator.pop(context);
              _openTab(3);
            }),
            _drawerTile(Icons.download_rounded, 'ডাউনলোড (Downloads)', Colors.teal, () {
              Navigator.pop(context);
              _openTab(4, profileTab: 2);
            }),
            _drawerTile(Icons.chat_bubble_outline, 'মেসেজ, গ্রুপ ও কল', NasmulColors.indigo, () => Navigator.pop(context)),
            _drawerTile(Icons.notifications, 'নোটিফিকেশন', Colors.red, () => Navigator.pop(context)),
            _drawerTile(Icons.install_mobile, 'অ্যাপ ইনস্টল করুন (Install App)', NasmulColors.textDark, () => Navigator.pop(context)),
            _drawerTile(Icons.settings, 'সেটিংস ও ভাষা (Settings)', NasmulColors.textMuted, () => Navigator.pop(context)),
          ],
        ),
      ),
    );
  }

  Widget _drawerTile(IconData icon, String title, Color color, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}

class HomeFeedScreen extends StatefulWidget {
  final List<FeedPost> posts;
  final Function(DownloadedVideo) onDownloaded;
  final Function(int, {int profileTab}) onNavigate;

  const HomeFeedScreen({super.key, required this.posts, required this.onDownloaded, required this.onNavigate});

  @override
  State<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends State<HomeFeedScreen> {
  final Map<String, double> _downloadProgress = {};

  Future<void> _downloadVideo(FeedPost post) async {
    if (post.videoUrl == null) return;
    try {
      final dir = await getApplicationDocumentsDirectory();
      final savePath = '${dir.path}/nasmul_${post.id}.mp4';
      setState(() => _downloadProgress[post.id] = 0.01);

      await Dio().download(
        post.videoUrl!,
        savePath,
        onReceiveProgress: (received, total) {
          if (total > 0) setState(() => _downloadProgress[post.id] = received / total);
        },
      );

      setState(() => _downloadProgress.remove(post.id));
      widget.onDownloaded(DownloadedVideo(title: post.title, filePath: savePath));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ডাউনলোড সম্পন্ন হয়েছে! প্রোফাইলের ডাউনলোড ট্যাবে দেখুন।')),
        );
      }
    } catch (e) {
      setState(() => _downloadProgress.remove(post.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [Color(0xFF3B82F6), NasmulColors.indigo, NasmulColors.purple],
            ),
            boxShadow: [BoxShadow(color: NasmulColors.indigo.withOpacity(0.25), blurRadius: 12, offset: const Offset(0, 6))],
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('লাইভ আপডেট', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  SizedBox(height: 2),
                  Text('ঢাকা, বাংলাদেশ', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text('ঢাকা আবহাওয়া • তাপমাত্রা ২১°C', style: TextStyle(color: Colors.white, fontSize: 13)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Icon(Icons.wb_sunny_rounded, color: Colors.amberAccent, size: 32),
                  SizedBox(height: 6),
                  Text('রবিবার ১৩ ডিসেম্বর', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Card(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [NasmulColors.blue, Colors.redAccent, Colors.amber],
                  ).createShader(bounds),
                  child: const Text('নাজমুল সার্চ', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: NasmulColors.bg,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => widget.onNavigate(1),
                          child: const Text(
                            'খুঁজুন খবর, গান, কবিতা, ভিডিও...',
                            style: TextStyle(color: NasmulColors.textMuted, fontSize: 13),
                          ),
                        ),
                      ),
                      const Icon(Icons.mic, color: NasmulColors.textMuted, size: 20),
                      const SizedBox(width: 8),
                      const Icon(Icons.camera_alt, color: NasmulColors.textMuted, size: 20),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => widget.onNavigate(1),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: NasmulColors.blue,
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                        child: const Text('খুঁজুন'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _filterChip('📰 খবর'),
                    _filterChip('🎬 ভিডিও'),
                    _filterChip('🎵 কবিতা ও গান'),
                    _filterChip('💻 প্রযুক্তি'),
                    Chip(
                      label: const Text('🌐 অনুবাদ (Translate)', style: TextStyle(color: Color(0xFF1D4ED8), fontSize: 12)),
                      backgroundColor: const Color(0xFFEFF6FF),
                      side: const BorderSide(color: Color(0xFFBFDBFE)),
                      shape: const StadiumBorder(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('বন্ধু অনুরোধ ও পরামর্শ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    TextButton(
                      onPressed: () => widget.onNavigate(4, profileTab: 1),
                      child: const Text('সব দেখুন', style: TextStyle(color: NasmulColors.blue)),
                    ),
                  ],
                ),
                const Text('সবাই বন্ধু তালিকায় আছেন।', style: TextStyle(color: NasmulColors.textMuted, fontSize: 13)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: ListTile(
            onTap: () => widget.onNavigate(2),
            leading: const CircleAvatar(backgroundColor: NasmulColors.blue, child: Icon(Icons.person, color: Colors.white)),
            title: const Text('ছবি, ভিডিও, গান, কবিতা বা স্ট্যাটাস পোস্ট করুন...', style: TextStyle(fontSize: 13, color: NasmulColors.textMuted)),
            trailing: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.image, color: Colors.green),
                SizedBox(width: 8),
                Icon(Icons.video_library, color: NasmulColors.purple),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...widget.posts.map((post) => _buildPostCard(post)),
        Card(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: const Padding(
            padding: EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.play_circle_fill, color: NasmulColors.blue),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text('আপনার জন্য প্রস্তাবিত ভিডিও (Recommended)', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                InlineVideoPlayer(videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4'),
                SizedBox(height: 8),
                Text('Big Buck Bunny (Demo)', style: TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.bolt, color: Colors.red),
                    SizedBox(width: 6),
                    Text('শর্ট ভিডিও (Shorts)', style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 10),
                Center(
                  child: Container(
                    width: 210,
                    height: 360,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF1F2937), Colors.black],
                      ),
                    ),
                    child: const Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(Icons.play_circle_outline, color: Colors.white70, size: 56),
                        Positioned(
                          left: 12,
                          bottom: 12,
                          right: 12,
                          child: Text('প্রকৃতির শর্ট ভিডিও', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _filterChip(String label) {
    return Chip(
      label: Text(label, style: const TextStyle(color: Color(0xFF374151), fontSize: 12)),
      backgroundColor: const Color(0xFFF3F4F6),
      side: BorderSide.none,
      shape: const StadiumBorder(),
    );
  }

  Widget _buildPostCard(FeedPost post) {
    final progress = _downloadProgress[post.id];
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(backgroundColor: NasmulColors.blue, child: Icon(Icons.person, color: Colors.white)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(post.author, style: const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(12)),
                            child: Text(post.category, style: const TextStyle(fontSize: 10, color: NasmulColors.blue)),
                          ),
                        ],
                      ),
                      Text(post.timeAndViews, style: const TextStyle(fontSize: 11, color: NasmulColors.textMuted)),
                    ],
                  ),
                ),
                const Icon(Icons.more_horiz, color: NasmulColors.textMuted),
              ],
            ),
            const SizedBox(height: 10),
            Text(post.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 4),
            Text(post.body, style: const TextStyle(fontSize: 14)),
            if (post.videoUrl != null) ...[
              const SizedBox(height: 10),
              InlineVideoPlayer(videoUrl: post.videoUrl!),
            ],
            if (progress != null) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(value: progress),
              Text('ডাউনলোড হচ্ছে: ${(progress * 100).toStringAsFixed(0)}%', style: const TextStyle(fontSize: 12)),
            ],
            const SizedBox(height: 8),
            Text('👍❤️😂 ${post.likes} রিঅ্যাক্ট • ${post.comments.length}টি কমেন্ট',
                style: const TextStyle(fontSize: 12, color: NasmulColors.textMuted)),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      post.isLiked = !post.isLiked;
                      post.likes += post.isLiked ? 1 : -1;
                    });
                  },
                  icon: Icon(post.isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
                      size: 18, color: post.isLiked ? NasmulColors.blue : NasmulColors.textMuted),
                  label: Text('লাইক / রিঅ্যাক্ট', style: TextStyle(fontSize: 12, color: post.isLiked ? NasmulColors.blue : NasmulColors.textDark)),
                ),
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.comment_outlined, size: 18, color: NasmulColors.textMuted),
                  label: Text('কমেন্ট (${post.comments.length})', style: const TextStyle(fontSize: 12, color: NasmulColors.textDark)),
                ),
                if (post.videoUrl != null)
                  TextButton.icon(
                    onPressed: progress == null ? () => _downloadVideo(post) : null,
                    icon: const Icon(Icons.download, size: 18, color: NasmulColors.blue),
                    label: const Text('ডাউনলোড', style: TextStyle(fontSize: 12)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class InlineVideoPlayer extends StatefulWidget {
  final String? videoUrl;
  final String? filePath;
  const InlineVideoPlayer({super.key, this.videoUrl, this.filePath});

  @override
  State<InlineVideoPlayer> createState() => _InlineVideoPlayerState();
}

class _InlineVideoPlayerState extends State<InlineVideoPlayer> {
  late VideoPlayerController _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.filePath != null
        ? VideoPlayerController.file(File(widget.filePath!))
        : VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl!));
    _controller.initialize().then((_) {
      if (mounted) setState(() => _initialized = true);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return Container(
        height: 190,
        decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(12)),
        child: const Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        alignment: Alignment.center,
        children: [
          AspectRatio(aspectRatio: _controller.value.aspectRatio, child: VideoPlayer(_controller)),
          IconButton(
            iconSize: 52,
            color: Colors.white.withOpacity(0.85),
            icon: Icon(_controller.value.isPlaying ? Icons.pause_circle : Icons.play_circle),
            onPressed: () => setState(() => _controller.value.isPlaying ? _controller.pause() : _controller.play()),
          ),
          Positioned(bottom: 0, left: 0, right: 0, child: VideoProgressIndicator(_controller, allowScrubbing: true)),
        ],
      ),
    );
  }
}

class SearchScreen extends StatefulWidget {
  final List<FeedPost> posts;
  final Function(DownloadedVideo) onDownloaded;
  const SearchScreen({super.key, required this.posts, required this.onDownloaded});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.posts
        .where((p) => p.title.toLowerCase().contains(_query.toLowerCase()) || p.body.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              hintText: 'খুঁজুন খবর, গান, কবিতা, ভিডিও...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: filtered.length,
            itemBuilder: (_, i) => Card(
              color: Colors.white,
              child: ListTile(
                title: Text(filtered[i].title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(filtered[i].body),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class CreatePostScreen extends StatefulWidget {
  final Function(String, String, String, String?) onPublish;
  const CreatePostScreen({super.key, required this.onPublish});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _videoController = TextEditingController();
  String _category = 'সাধারণ';

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('নতুন পোস্ট তৈরি করুন', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _category,
          decoration: const InputDecoration(filled: true, fillColor: Colors.white, border: OutlineInputBorder()),
          items: ['সাধারণ', 'ভিডিও', 'শর্ট'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
          onChanged: (v) => setState(() => _category = v!),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _titleController,
          decoration: const InputDecoration(filled: true, fillColor: Colors.white, hintText: 'পোস্টের শিরোনাম', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _bodyController,
          maxLines: 3,
          decoration: const InputDecoration(filled: true, fillColor: Colors.white, hintText: 'ছবি, ভিডিও, গান, কবিতা বা স্ট্যাটাস লিখুন...', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _videoController,
          decoration: const InputDecoration(filled: true, fillColor: Colors.white, hintText: 'ভিডিও লিংক (.mp4) — ঐচ্ছিক', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () {
            if (_bodyController.text.trim().isNotEmpty) {
              widget.onPublish(
                _titleController.text.trim().isEmpty ? 'নতুন পোস্ট' : _titleController.text.trim(),
                _bodyController.text.trim(),
                _category,
                _videoController.text,
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: NasmulColors.blue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: const Text('+ পোস্ট করুন', style: TextStyle(fontSize: 16)),
        ),
      ],
    );
  }
}

class AiStudioScreen extends StatefulWidget {
  const AiStudioScreen({super.key});

  @override
  State<AiStudioScreen> createState() => _AiStudioScreenState();
}

class _AiStudioScreenState extends State<AiStudioScreen> {
  final _controller = TextEditingController();
  bool _voiceOn = false;
  final List<ChatMessage> _chat = [
    const ChatMessage(
      role: 'ai',
      text: 'আসসালামু আলাইকুম! একই চ্যাটে আগের কথার রেশ ধরে প্রশ্ন করুন, অথবা গান, কার্টুন ভিডিও ও কবিতা বানিয়ে নিন।',
    ),
  ];

  void _sendPrompt([String? preset]) {
    final text = (preset ?? _controller.text).trim();
    if (text.isEmpty) return;
    setState(() {
      _chat.add(ChatMessage(role: 'user', text: text));
      _chat.add(ChatMessage(
        role: 'ai',
        text: 'আপনার "$text" অনুরোধটি পেয়েছি! https://nasmul.onrender.com সার্ভারের API যুক্ত করলে এখান থেকেই সরাসরি উত্তর তৈরি হবে।',
      ));
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(colors: [NasmulColors.purple, NasmulColors.pink]),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('GEMINI স্টাইল এআই', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
                  Text('Nasmul AI', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                ],
              ),
              Row(
                children: [
                  TextButton(
                    onPressed: () => setState(() => _chat.removeRange(1, _chat.length)),
                    style: TextButton.styleFrom(backgroundColor: Colors.white24, foregroundColor: Colors.white),
                    child: const Text('+ নতুন চ্যাট', style: TextStyle(fontSize: 12)),
                  ),
                  const SizedBox(width: 6),
                  TextButton(
                    onPressed: () => setState(() => _voiceOn = !_voiceOn),
                    style: TextButton.styleFrom(backgroundColor: Colors.white24, foregroundColor: Colors.white),
                    child: Text(_voiceOn ? 'ভয়েস: চালু' : 'ভয়েস: বন্ধ', style: const TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              _aiPill('সুর ও অডিওসহ গান বানান', Colors.pink.shade50, Colors.pink),
              _aiPill('কার্টুন ভিডিও বানান', Colors.indigo.shade50, NasmulColors.indigo),
              _aiPill('ছবি এডিট ও ডাউনলোড', Colors.blue.shade50, NasmulColors.blue),
              _aiPill('কবিতা লিখুন', Colors.amber.shade50, Colors.amber.shade800),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _chat.length,
            itemBuilder: (_, i) {
              final isAi = _chat[i].role == 'ai';
              return Align(
                alignment: isAi ? Alignment.centerLeft : Alignment.centerRight,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  constraints: const BoxConstraints(maxWidth: 290),
                  decoration: BoxDecoration(
                    color: isAi ? const Color(0xFFF3E8FF) : const Color(0xFFDBEAFE),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_chat[i].text),
                      if (isAi)
                        TextButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.volume_up, size: 16),
                          label: const Text('শুনুন', style: TextStyle(fontSize: 12)),
                          style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 28)),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: 'গান/কার্টুন ভিডিও/কবিতা লিখুন...',
                    border: InputBorder.none,
                  ),
                ),
              ),
              IconButton(icon: const Icon(Icons.mic, color: NasmulColors.textMuted), onPressed: () {}),
              ElevatedButton(
                onPressed: _sendPrompt,
                style: ElevatedButton.styleFrom(backgroundColor: NasmulColors.purple, foregroundColor: Colors.white),
                child: const Text('পাঠান'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _aiPill(String text, Color bg, Color fg) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        label: Text(text, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600)),
        backgroundColor: bg,
        side: BorderSide(color: fg.withOpacity(0.3)),
        onPressed: () => _sendPrompt(text),
      ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  final List<FeedPost> posts;
  final List<DownloadedVideo> downloads;
  final int initialTab;
  final VoidCallback onOpenCreatePost;
  final Function(DownloadedVideo) onDownloaded;

  const ProfileScreen({
    super.key,
    required this.posts,
    required this.downloads,
    required this.initialTab,
    required this.onOpenCreatePost,
    required this.onDownloaded,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late int _tab;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Container(
          height: 150,
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [NasmulColors.blue, NasmulColors.purple]),
          ),
          child: Stack(
            children: [
              const Center(child: Text('Nasmul Cover', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold))),
              Positioned(
                right: 12,
                bottom: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: Colors.black.withOpacity(0.7), borderRadius: BorderRadius.circular(8)),
                  child: const Text('গ্যালারি থেকে কভার ছবি', style: TextStyle(color: Colors.white, fontSize: 11)),
                ),
              ),
            ],
          ),
        ),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const CircleAvatar(radius: 36, backgroundColor: NasmulColors.blue, child: Icon(Icons.person, color: Colors.white, size: 38)),
                  ElevatedButton(
                    onPressed: widget.onOpenCreatePost,
                    style: ElevatedButton.styleFrom(backgroundColor: NasmulColors.blue, foregroundColor: Colors.white),
                    child: const Text('+ পোস্ট করুন'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text('মো:নাজমুল হক নাহিদ', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const Text('@nasmul_official', style: TextStyle(color: NasmulColors.textMuted)),
              const SizedBox(height: 6),
              const Text('ডিজিটাল ক্রিয়েটর ও ডেভেলপার 🚀'),
              const Text('💼 সফটওয়্যার ডেভেলপার • 🎓 বাংলাদেশ', style: TextStyle(fontSize: 13, color: NasmulColors.textMuted)),
              const SizedBox(height: 4),
              const Text('মোট বন্ধু: ৩ জন', style: TextStyle(fontWeight: FontWeight.bold, color: NasmulColors.blue)),
              const SizedBox(height: 14),
              Row(
                children: [
                  _profileTabButton(0, 'আমার পোস্ট'),
                  const SizedBox(width: 8),
                  _profileTabButton(1, 'বন্ধু ও রিকোয়েস্ট'),
                  const SizedBox(width: 8),
                  _profileTabButton(2, 'ডাউনলোড (${widget.downloads.length})'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (_tab == 0)
          ...widget.posts.map((p) => Card(
                color: Colors.white,
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(title: Text(p.title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(p.body)),
              )),
        if (_tab == 1)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Card(color: Colors.white, child: ListTile(title: Text('সকল বন্ধু যুক্ত আছেন (৩ জন)'))),
          ),
        if (_tab == 2 && widget.downloads.isEmpty)
          const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: Text('এখনো কোনো ভিডিও ডাউনলোড করা হয়নি।')),
          ),
        if (_tab == 2 && widget.downloads.isNotEmpty)
          ...widget.downloads.map((d) => Card(
                color: Colors.white,
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(d.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      InlineVideoPlayer(filePath: d.filePath),
                    ],
                  ),
                ),
              )),
      ],
    );
  }

  Widget _profileTabButton(int index, String label) {
    final active = _tab == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _tab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? const Color(0xFFEFF6FF) : const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: active ? const Color(0xFF1D4ED8) : NasmulColors.textDark),
            ),
          ),
        ),
      ),
    );
  }
}
