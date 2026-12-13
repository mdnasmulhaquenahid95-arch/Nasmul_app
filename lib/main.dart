import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

const String kBaseUrl = 'https://nasmul.onrender.com';
const String kCurrentUserId = '1';
const String kCurrentUserName = 'মো:নাজমুল হক নাহিদ';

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

class PostComment {
  final String author;
  final String text;
  const PostComment({required this.author, required this.text});

  factory PostComment.fromJson(Map<String, dynamic> json) {
    return PostComment(
      author: (json['author'] ?? 'ব্যবহারকারী').toString(),
      text: (json['text'] ?? '').toString(),
    );
  }
}

class FeedPost {
  final dynamic id;
  final String author;
  final String category;
  final String timeAndViews;
  final String title;
  final String body;
  final String? videoUrl;
  int likes;
  bool isLiked;
  final List<PostComment> comments;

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
    List<PostComment>? comments,
  }) : comments = comments ?? [];

  factory FeedPost.fromJson(Map<String, dynamic> json) {
    final reactions = (json['reactions'] as Map<String, dynamic>?) ?? {};
    int totalReacts = 0;
    for (final v in reactions.values) {
      if (v is int) totalReacts += v;
    }
    final userReacts = (json['userReactions'] as Map<String, dynamic>?) ?? {};
    final rawComments = (json['comments'] as List<dynamic>?) ?? [];
    String? rawMedia = json['mediaUrl']?.toString();
    if (rawMedia != null && rawMedia.startsWith('/')) {
      rawMedia = '$kBaseUrl$rawMedia';
    }
    final views = json['views'] ?? 0;
    final time = (json['time'] ?? 'এইমাত্র').toString();

    return FeedPost(
      id: json['id'],
      author: (json['name'] ?? 'ব্যবহারকারী').toString(),
      category: (json['category'] ?? 'সাধারণ').toString(),
      timeAndViews: '$time • 👁️ $views ভিউ',
      title: (json['title'] ?? '').toString(),
      body: (json['text'] ?? '').toString(),
      videoUrl: (rawMedia != null && rawMedia.isNotEmpty && json['mediaType'] == 'video') ? rawMedia : null,
      likes: totalReacts,
      isLiked: userReacts.containsKey(kCurrentUserId),
      comments: rawComments.map((c) => PostComment.fromJson(c as Map<String, dynamic>)).toList(),
    );
  }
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
  bool _loadingPosts = true;
  String? _serverNote;
  List<FeedPost> _posts = [];
  final List<DownloadedVideo> _downloads = [];
  int _notifCount = 1;

  @override
  void initState() {
    super.initState();
    _fetchPosts();
    _fetchNotificationsCount();
  }

  Future<void> _fetchPosts() async {
    setState(() {
      _loadingPosts = true;
      _serverNote = null;
    });
    try {
      final res = await http
          .get(Uri.parse('$kBaseUrl/api/posts'))
          .timeout(const Duration(seconds: 45));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        final rawList = (data['posts'] as List<dynamic>?) ?? [];
        if (mounted) {
          setState(() {
            _posts = rawList.map((e) => FeedPost.fromJson(e as Map<String, dynamic>)).toList();
            _loadingPosts = false;
          });
        }
      } else {
        throw Exception('Status ${res.statusCode}');
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadingPosts = false;
          _serverNote = 'সার্ভার চালু হচ্ছে বা নেটওয়ার্ক ধীর। নিচে টেনে Refresh করুন।';
        });
      }
    }
  }

  Future<void> _fetchNotificationsCount() async {
    try {
      final res = await http
          .get(Uri.parse('$kBaseUrl/api/notifications?user_id=$kCurrentUserId'))
          .timeout(const Duration(seconds: 30));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        final list = (data['notifications'] as List<dynamic>?) ?? [];
        if (mounted) setState(() => _notifCount = list.length);
      }
    } catch (_) {}
  }

  Future<void> _createPostOnServer(String title, String body, String category, String? videoUrl) async {
    final hasVideo = videoUrl != null && videoUrl.trim().isNotEmpty;
    final newPost = {
      'id': DateTime.now().millisecondsSinceEpoch,
      'authorId': kCurrentUserId,
      'name': kCurrentUserName,
      'time': 'এইমাত্র',
      'category': category,
      'title': title,
      'text': body,
      if (hasVideo) 'mediaUrl': videoUrl.trim(),
      if (hasVideo) 'mediaType': 'video',
      'views': 1,
      'tagged': [],
      'reactions': {'like': 0, 'love': 0, 'haha': 0, 'wow': 0, 'sad': 0},
      'userReactions': {},
      'comments': [],
    };
    try {
      final res = await http
          .post(
            Uri.parse('$kBaseUrl/api/posts'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'action': 'create', 'post': newPost}),
          )
          .timeout(const Duration(seconds: 35));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        final rawList = (data['posts'] as List<dynamic>?) ?? [];
        setState(() {
          _posts = rawList.map((e) => FeedPost.fromJson(e as Map<String, dynamic>)).toList();
          _selectedIndex = 0;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('পোস্ট সফলভাবে লাইভ হয়েছে!')),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('সার্ভারে পোস্ট পাঠানো যায়নি, আবার চেষ্টা করুন।')),
        );
      }
    }
  }

  Future<void> _reactPostOnServer(FeedPost post) async {
    setState(() {
      post.isLiked = !post.isLiked;
      post.likes += post.isLiked ? 1 : -1;
    });
    try {
      await http.post(
        Uri.parse('$kBaseUrl/api/posts'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'action': 'react', 'id': post.id, 'user_id': kCurrentUserId, 'type': 'like'}),
      );
    } catch (_) {}
  }

  Future<void> _commentPostOnServer(FeedPost post, String text) async {
    setState(() => post.comments.add(PostComment(author: kCurrentUserName, text: text)));
    try {
      await http.post(
        Uri.parse('$kBaseUrl/api/posts'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'action': 'comment', 'id': post.id, 'author': kCurrentUserName, 'text': text}),
      );
    } catch (_) {}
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
      HomeFeedScreen(
        posts: _posts,
        loading: _loadingPosts,
        serverNote: _serverNote,
        onRefresh: _fetchPosts,
        onReact: _reactPostOnServer,
        onComment: _commentPostOnServer,
        onDownloaded: _addDownloadedVideo,
        onNavigate: _openTab,
      ),
      SearchScreen(posts: _posts),
      CreatePostScreen(onPublish: _createPostOnServer),
      const AiStudioScreen(),
      ProfileScreen(
        posts: _posts,
        downloads: _downloads,
        initialTab: _profileInitialTab,
        onOpenCreatePost: () => _openTab(2),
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
                            SnackBar(content: Text('আপনার $_notifCountটি নোটিফিকেশন রয়েছে')),
                          );
                        },
                      ),
                      if (_notifCount > 0)
                        Positioned(
                          right: 6,
                          top: 6,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                            child: Text('$_notifCount', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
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
                      Text(kCurrentUserName, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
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
            _drawerTile(Icons.refresh, 'লাইভ ডেটা রিফ্রেশ করুন', NasmulColors.indigo, () {
              Navigator.pop(context);
              _fetchPosts();
            }),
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
  final bool loading;
  final String? serverNote;
  final Future<void> Function() onRefresh;
  final Future<void> Function(FeedPost) onReact;
  final Future<void> Function(FeedPost, String) onComment;
  final Function(DownloadedVideo) onDownloaded;
  final Function(int, {int profileTab}) onNavigate;

  const HomeFeedScreen({
    super.key,
    required this.posts,
    required this.loading,
    required this.serverNote,
    required this.onRefresh,
    required this.onReact,
    required this.onComment,
    required this.onDownloaded,
    required this.onNavigate,
  });

  @override
  State<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends State<HomeFeedScreen> {
  final Map<String, double> _downloadProgress = {};

  Future<void> _downloadVideo(FeedPost post) async {
    if (post.videoUrl == null) return;
    final key = post.id.toString();
    try {
      final dir = await getApplicationDocumentsDirectory();
      final savePath = '${dir.path}/nasmul_$key.mp4';
      setState(() => _downloadProgress[key] = 0.01);

      await Dio().download(
        post.videoUrl!,
        savePath,
        onReceiveProgress: (received, total) {
          if (total > 0) setState(() => _downloadProgress[key] = received / total);
        },
      );

      setState(() => _downloadProgress.remove(key));
      widget.onDownloaded(DownloadedVideo(title: post.title, filePath: savePath));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ডাউনলোড সম্পন্ন হয়েছে! প্রোফাইলের ডাউনলোড ট্যাবে দেখুন।')),
        );
      }
    } catch (_) {
      setState(() => _downloadProgress.remove(key));
    }
  }

  void _openCommentSheet(FeedPost post) {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 16, right: 16, top: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('কমেন্টসমূহ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SizedBox(
              height: 180,
              child: post.comments.isEmpty
                  ? const Center(child: Text('এখনো কোনো কমেন্ট নেই।'))
                  : ListView.builder(
                      itemCount: post.comments.length,
                      itemBuilder: (_, i) => ListTile(
                        leading: const CircleAvatar(radius: 14, child: Icon(Icons.person, size: 16)),
                        title: Text(post.comments[i].author, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                        subtitle: Text(post.comments[i].text),
                      ),
                    ),
            ),
            Row(
              children: [
                Expanded(child: TextField(controller: controller, decoration: const InputDecoration(hintText: 'কমেন্ট লিখুন...'))),
                IconButton(
                  icon: const Icon(Icons.send, color: NasmulColors.blue),
                  onPressed: () {
                    if (controller.text.trim().isNotEmpty) {
                      widget.onComment(post, controller.text.trim());
                      Navigator.pop(ctx);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(colors: [Color(0xFF3B82F6), NasmulColors.indigo, NasmulColors.purple]),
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
                    shaderCallback: (bounds) => const LinearGradient(colors: [NasmulColors.blue, Colors.redAccent, Colors.amber]).createShader(bounds),
                    child: const Text('নাজমুল সার্চ', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: NasmulColors.bg, borderRadius: BorderRadius.circular(30)),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => widget.onNavigate(1),
                            child: const Text('খুঁজুন খবর, গান, কবিতা, ভিডিও...', style: TextStyle(color: NasmulColors.textMuted, fontSize: 13)),
                          ),
                        ),
                        const Icon(Icons.mic, color: NasmulColors.textMuted, size: 20),
                        const SizedBox(width: 8),
                        const Icon(Icons.camera_alt, color: NasmulColors.textMuted, size: 20),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () => widget.onNavigate(1),
                          style: ElevatedButton.styleFrom(backgroundColor: NasmulColors.blue, foregroundColor: Colors.white, shape: const StadiumBorder()),
                          child: const Text('খুঁজুন'),
                        ),
                      ],
                    ),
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
            child: ListTile(
              onTap: () => widget.onNavigate(2),
              leading: const CircleAvatar(backgroundColor: NasmulColors.blue, child: Icon(Icons.person, color: Colors.white)),
              title: const Text('ছবি, ভিডিও, গান, কবিতা বা স্ট্যাটাস পোস্ট করুন...', style: TextStyle(fontSize: 13, color: NasmulColors.textMuted)),
              trailing: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [Icon(Icons.image, color: Colors.green), SizedBox(width: 8), Icon(Icons.video_library, color: NasmulColors.purple)],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (widget.loading)
            const Card(
              color: Colors.white,
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('nasmul.onrender.com থেকে লাইভ পোস্ট লোড হচ্ছে...'),
                  ],
                ),
              ),
            ),
          if (widget.serverNote != null)
            Card(
              color: Colors.amber.shade50,
              child: ListTile(
                title: Text(widget.serverNote!),
                trailing: IconButton(icon: const Icon(Icons.refresh), onPressed: widget.onRefresh),
              ),
            ),
          ...widget.posts.map((post) => _buildPostCard(post)),
        ],
      ),
    );
  }

  Widget _buildPostCard(FeedPost post) {
    final key = post.id.toString();
    final progress = _downloadProgress[key];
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
                          Flexible(child: Text(post.author, style: const TextStyle(fontWeight: FontWeight.bold))),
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
              ],
            ),
            const SizedBox(height: 10),
            if (post.title.isNotEmpty) Text(post.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            if (post.body.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(post.body, style: const TextStyle(fontSize: 14)),
            ],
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
                  onPressed: () => widget.onReact(post),
                  icon: Icon(post.isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
                      size: 18, color: post.isLiked ? NasmulColors.blue : NasmulColors.textMuted),
                  label: Text('লাইক', style: TextStyle(fontSize: 12, color: post.isLiked ? NasmulColors.blue : NasmulColors.textDark)),
                ),
                TextButton.icon(
                  onPressed: () => _openCommentSheet(post),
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
  const SearchScreen({super.key, required this.posts});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';
  String? _aiResult;
  bool _searchingAi = false;

  Future<void> _searchWithAi() async {
    final q = _controller.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _searchingAi = true;
      _aiResult = null;
    });
    try {
      final res = await http
          .post(
            Uri.parse('$kBaseUrl/api/search'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'query': q}),
          )
          .timeout(const Duration(seconds: 45));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        setState(() {
          _aiResult = (data['reply'] ?? data['result'] ?? '').toString();
          _searchingAi = false;
        });
      }
    } catch (_) {
      setState(() {
        _aiResult = 'সার্চ করতে সমস্যা হয়েছে, আবার চেষ্টা করুন।';
        _searchingAi = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.posts
        .where((p) => p.title.toLowerCase().contains(_query.toLowerCase()) || p.body.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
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
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: _searchWithAi,
              style: ElevatedButton.styleFrom(backgroundColor: NasmulColors.blue, foregroundColor: Colors.white),
              child: const Text('খুঁজুন'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_searchingAi) const Center(child: CircularProgressIndicator()),
        if (_aiResult != null)
          Card(
            color: const Color(0xFFEFF6FF),
            child: Padding(padding: const EdgeInsets.all(14), child: Text(_aiResult!)),
          ),
        ...filtered.map((p) => Card(
              color: Colors.white,
              child: ListTile(title: Text(p.title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(p.body)),
            )),
      ],
    );
  }
}

class CreatePostScreen extends StatefulWidget {
  final Future<void> Function(String, String, String, String?) onPublish;
  const CreatePostScreen({super.key, required this.onPublish});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _videoController = TextEditingController();
  String _category = 'সাধারণ';
  bool _posting = false;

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
          onPressed: _posting
              ? null
              : () async {
                  if (_bodyController.text.trim().isNotEmpty) {
                    setState(() => _posting = true);
                    await widget.onPublish(
                      _titleController.text.trim().isEmpty ? 'নতুন পোস্ট' : _titleController.text.trim(),
                      _bodyController.text.trim(),
                      _category,
                      _videoController.text,
                    );
                    if (mounted) setState(() => _posting = false);
                  }
                },
          style: ElevatedButton.styleFrom(backgroundColor: NasmulColors.blue, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
          child: Text(_posting ? 'পোস্ট হচ্ছে...' : '+ পোস্ট করুন', style: const TextStyle(fontSize: 16)),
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
  bool _sending = false;
  final List<ChatMessage> _chat = [
    const ChatMessage(
      role: 'ai',
      text: 'আসসালামু আলাইকুম! আমি Nasmul AI। যেকোনো প্রশ্ন, গান, কবিতা বা অঙ্ক লিখুন—সার্ভার থেকে সরাসরি লাইভ উত্তর পাবেন।',
    ),
  ];

  Future<void> _sendPrompt([String? preset]) async {
    final text = (preset ?? _controller.text).trim();
    if (text.isEmpty || _sending) return;
    setState(() {
      _chat.add(ChatMessage(role: 'user', text: text));
      _controller.clear();
      _sending = true;
    });
    try {
      final res = await http
          .post(
            Uri.parse('$kBaseUrl/ask'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'message': text}),
          )
          .timeout(const Duration(seconds: 45));
      final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      final reply = (data['reply'] ?? data['result'] ?? 'উত্তর পাওয়া যায়নি।').toString();
      if (mounted) {
        setState(() {
          _chat.add(ChatMessage(role: 'ai', text: reply));
          _sending = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _chat.add(const ChatMessage(role: 'ai', text: 'সার্ভারের সাথে সংযোগ হতে সময় লাগছে, আবার চেষ্টা করুন।'));
          _sending = false;
        });
      }
    }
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
              TextButton(
                onPressed: () => setState(() => _chat.removeRange(1, _chat.length)),
                style: TextButton.styleFrom(backgroundColor: Colors.white24, foregroundColor: Colors.white),
                child: const Text('+ নতুন চ্যাট', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              _aiPill('একটি সুন্দর বাংলা গান লিখে দাও', 'সুর ও অডিওসহ গান বানান', Colors.pink.shade50, Colors.pink),
              _aiPill('ছোটদের জন্য একটি মজার গল্প বলো', 'কার্টুন গল্প', Colors.indigo.shade50, NasmulColors.indigo),
              _aiPill('বাংলাদেশ নিয়ে একটি কবিতা লিখুন', 'কবিতা লিখুন', Colors.amber.shade50, Colors.amber.shade800),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _chat.length + (_sending ? 1 : 0),
            itemBuilder: (_, i) {
              if (_sending && i == _chat.length) {
                return const Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(padding: EdgeInsets.all(8), child: Text('Nasmul AI লিখছে...')),
                );
              }
              final isAi = _chat[i].role == 'ai';
              return Align(
                alignment: isAi ? Alignment.centerLeft : Alignment.centerRight,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  constraints: const BoxConstraints(maxWidth: 300),
                  decoration: BoxDecoration(
                    color: isAi ? const Color(0xFFF3E8FF) : const Color(0xFFDBEAFE),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(_chat[i].text),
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
                  decoration: const InputDecoration(hintText: 'Nasmul AI-কে যেকোনো প্রশ্ন করুন...', border: InputBorder.none),
                ),
              ),
              ElevatedButton(
                onPressed: _sending ? null : _sendPrompt,
                style: ElevatedButton.styleFrom(backgroundColor: NasmulColors.purple, foregroundColor: Colors.white),
                child: const Text('পাঠান'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _aiPill(String prompt, String label, Color bg, Color fg) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        label: Text(label, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600)),
        backgroundColor: bg,
        side: BorderSide(color: fg.withOpacity(0.3)),
        onPressed: () => _sendPrompt(prompt),
      ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  final List<FeedPost> posts;
  final List<DownloadedVideo> downloads;
  final int initialTab;
  final VoidCallback onOpenCreatePost;

  const ProfileScreen({
    super.key,
    required this.posts,
    required this.downloads,
    required this.initialTab,
    required this.onOpenCreatePost,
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
          decoration: const BoxDecoration(gradient: LinearGradient(colors: [NasmulColors.blue, NasmulColors.purple])),
          child: const Center(child: Text('Nasmul Cover', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold))),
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
              const Text(kCurrentUserName, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const Text('@nasmul_official', style: TextStyle(color: NasmulColors.textMuted)),
              const SizedBox(height: 6),
              const Text('ডিজিটাল ক্রিয়েটর ও ডেভেলপার 🚀'),
              const Text('💼 সফটওয়্যার ডেভেলপার • 🎓 বাংলাদেশ', style: TextStyle(fontSize: 13, color: NasmulColors.textMuted)),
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
