import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:video_player/video_player.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

const String baseUrl = 'https://nasmul.onrender.com';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NasmulApp());
}

class AppUser {
  final String id;
  final String name;
  final String handle;
  final String bio;
  final String avatar;
  final String cover;
  final List<dynamic> friends;
  final List<dynamic> requests;

  AppUser({
    required this.id,
    required this.name,
    required this.handle,
    required this.bio,
    required this.avatar,
    required this.cover,
    required this.friends,
    required this.requests,
  });

  factory AppUser.fromJson(dynamic json) {
    final map = json is Map ? json : {};
    return AppUser(
      id: (map['id'] ?? '1').toString(),
      name: (map['name'] ?? 'নাজমুল ব্যবহারকারী').toString(),
      handle: (map['handle'] ?? '@user').toString(),
      bio: (map['bio'] ?? '').toString(),
      avatar: (map['avatar'] ?? '').toString(),
      cover: (map['cover'] ?? '').toString(),
      friends: map['friends'] is List ? map['friends'] : [],
      requests: map['requests'] is List ? map['requests'] : [],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'handle': handle,
        'bio': bio,
        'avatar': avatar,
        'cover': cover,
        'friends': friends,
        'requests': requests,
      };
}

class FeedPost {
  final String id;
  final String userId;
  final String authorName;
  final String authorAvatar;
  final String text;
  final String mediaUrl;
  final String mediaType;
  final String createdAt;
  final Map<String, dynamic> reactions;
  final List<dynamic> comments;

  FeedPost({
    required this.id,
    required this.userId,
    required this.authorName,
    required this.authorAvatar,
    required this.text,
    required this.mediaUrl,
    required this.mediaType,
    required this.createdAt,
    required this.reactions,
    required this.comments,
  });

  factory FeedPost.fromJson(dynamic json) {
    final m = json is Map ? json : {};
    return FeedPost(
      id: (m['id'] ?? '').toString(),
      userId: (m['user_id'] ?? '').toString(),
      authorName: (m['author_name'] ?? m['name'] ?? 'Nasmul User').toString(),
      authorAvatar: (m['author_avatar'] ?? m['avatar'] ?? '').toString(),
      text: (m['text'] ?? m['content'] ?? '').toString(),
      mediaUrl: (m['media_url'] ?? m['image'] ?? m['video'] ?? '').toString(),
      mediaType: (m['media_type'] ?? '').toString(),
      createdAt: (m['created_at'] ?? m['time'] ?? '').toString(),
      reactions: m['reactions'] is Map ? Map<String, dynamic>.from(m['reactions']) : {},
      comments: m['comments'] is List ? m['comments'] : [],
    );
  }
}

class ChatMessage {
  final String role;
  final String text;
  final String? imageUrl;
  ChatMessage({required this.role, required this.text, this.imageUrl});
}

class MessengerMsg {
  final String id;
  final String senderId;
  final String text;
  final String time;
  MessengerMsg({required this.id, required this.senderId, required this.text, required this.time});
}

String fullMediaUrl(String path) {
  if (path.isEmpty) return '';
  if (path.startsWith('http') || path.startsWith('data:')) return path;
  if (path.startsWith('/')) return '$baseUrl$path';
  return '$baseUrl/$path';
}

class NasmulApp extends StatelessWidget {
  const NasmulApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nasmul',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF0F2F5),
        textTheme: GoogleFonts.hindSiliguriTextTheme(),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB)),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _checking = true;
  AppUser? _user;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedJson = prefs.getString('user_json');
      final savedId = prefs.getString('user_id');
      if (savedJson != null && savedJson.isNotEmpty) {
        _user = AppUser.fromJson(jsonDecode(savedJson));
      }
      if (savedId != null && savedId.isNotEmpty) {
        try {
          final res = await http
              .post(
                Uri.parse('$baseUrl/api/auth/restore'),
                headers: {'Content-Type': 'application/json'},
                body: jsonEncode({'user_id': savedId}),
              )
              .timeout(const Duration(seconds: 25));
          if (res.statusCode == 200) {
            final data = jsonDecode(res.body);
            if (data['ok'] == true && data['user'] != null) {
              _user = AppUser.fromJson(data['user']);
              await prefs.setString('user_json', jsonEncode(_user!.toJson()));
            }
          }
        } catch (_) {}
      }
    } catch (_) {}
    if (mounted) setState(() => _checking = false);
  }

  void _onLoginSuccess(AppUser u) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_id', u.id);
    await prefs.setString('user_json', jsonEncode(u.toJson()));
    if (mounted) setState(() => _user = u);
  }

  void _onLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    await prefs.remove('user_json');
    if (mounted) setState(() => _user = null);
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Nasmul চালু হচ্ছে...', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );
    }
    if (_user == null) {
      return LoginScreen(onLogin: _onLoginSuccess);
    }
    return MainShell(
      user: _user!,
      onUserUpdated: _onLoginSuccess,
      onLogout: _onLogout,
    );
  }
}

class LoginScreen extends StatefulWidget {
  final Function(AppUser) onLogin;
  const LoginScreen({super.key, required this.onLogin});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _handleCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  bool _isSignup = false;
  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final endpoint = _isSignup ? '/api/auth/signup' : '/api/auth/login';
      final body = _isSignup
          ? {
              'name': _nameCtrl.text.trim(),
              'handle': _handleCtrl.text.trim(),
              'password': _passCtrl.text,
            }
          : {
              'handle': _handleCtrl.text.trim(),
              'password': _passCtrl.text,
            };
      final res = await http
          .post(
            Uri.parse('$baseUrl$endpoint'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 45));
      final data = jsonDecode(res.body);
      if (res.statusCode == 200 && data['ok'] == true && data['user'] != null) {
        widget.onLogin(AppUser.fromJson(data['user']));
      } else {
        setState(() => _error = (data['error'] ?? data['message'] ?? 'লগইন ব্যর্থ হয়েছে').toString());
      }
    } catch (e) {
      setState(() => _error = 'সার্ভারের সাথে সংযোগ হচ্ছে না (Render চালু হতে ৩০ সেকেন্ড লাগতে পারে)। আবার চেষ্টা করুন।');
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFF2563EB), Color(0xFF9333EA), Color(0xFFDB2777)],
                  ).createShader(bounds),
                  child: const Text(
                    'Nasmul নাজমুল',
                    style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
                  ),
                  child: Column(
                    children: [
                      if (_isSignup) ...[
                        TextField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(labelText: 'আপনার নাম', border: OutlineInputBorder()),
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextField(
                        controller: _handleCtrl,
                        decoration: const InputDecoration(labelText: 'হ্যান্ডেল বা ইমেইল (@...)', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _passCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'পাসওয়ার্ড', border: OutlineInputBorder()),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 13)),
                      ],
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _loading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: _loading
                              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : Text(_isSignup ? 'নতুন অ্যাকাউন্ট খুলুন' : 'লগইন করুন', style: const TextStyle(fontSize: 16)),
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _isSignup = !_isSignup),
                        child: Text(_isSignup ? 'আগে থেকেই অ্যাকাউন্ট আছে? লগইন করুন' : 'নতুন অ্যাকাউন্ট তৈরি করুন'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  final AppUser user;
  final Function(AppUser) onUserUpdated;
  final VoidCallback onLogout;

  const MainShell({super.key, required this.user, required this.onUserUpdated, required this.onLogout});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;
  DateTime? _lastBack;
  Timer? _callPollTimer;
  bool _inCallScreen = false;
  int _unreadNotifs = 0;

  @override
  void initState() {
    super.initState();
    _startCallPolling();
    _loadNotifCount();
  }

  @override
  void dispose() {
    _callPollTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadNotifCount() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/api/notifications?user_id=${widget.user.id}')).timeout(const Duration(seconds: 15));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final list = data['notifications'] is List ? data['notifications'] : [];
        int unread = 0;
        for (final n in list) {
          if (n is Map && n['read'] != true) unread++;
        }
        if (mounted) setState(() => _unreadNotifs = unread);
      }
    } catch (_) {}
  }

  void _startCallPolling() {
    _callPollTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      if (_inCallScreen) return;
      try {
        final res = await http.get(Uri.parse('$baseUrl/api/call/poll?user_id=${widget.user.id}')).timeout(const Duration(seconds: 8));
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          final signals = data['signals'] is List ? data['signals'] : [];
          for (final s in signals) {
            if (s is Map && s['type'] == 'offer' && mounted && !_inCallScreen) {
              _inCallScreen = true;
              final callerId = (s['from'] ?? '').toString();
              final isVideo = s['video'] == true || s['is_video'] == true;
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CallScreen(
                    currentUser: widget.user,
                    peerId: callerId,
                    peerName: (s['from_name'] ?? 'কল আসছে...').toString(),
                    isVideo: isVideo,
                    isIncoming: true,
                    initialOffer: s,
                  ),
                ),
              );
              _inCallScreen = false;
              break;
            }
          }
        }
      } catch (_) {}
    });
  }

  void _openCreatePost() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => CreatePostSheet(
        user: widget.user,
        onPosted: () {
          setState(() => _tab = 0);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeFeedTab(
        user: widget.user,
        onGoSearch: () => setState(() => _tab = 1),
      ),
      SearchTab(user: widget.user),
      const SizedBox(),
      AIStudioTab(user: widget.user),
      ProfileTab(
        user: widget.user,
        onUserUpdated: widget.onUserUpdated,
        onLogout: widget.onLogout,
      ),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_tab != 0) {
          setState(() => _tab = 0);
          return;
        }
        final now = DateTime.now();
        if (_lastBack == null || now.difference(_lastBack!) > const Duration(seconds: 2)) {
          _lastBack = now;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('অ্যাপ থেকে বের হতে আবার ব্যাক বাটন চাপুন'), duration: Duration(seconds: 2)),
          );
        } else {
          exit(0);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white.withValues(alpha: 0.96),
          elevation: 0.5,
          title: ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFF2563EB), Color(0xFF9333EA), Color(0xFFDB2777)],
            ).createShader(bounds),
            child: const Text(
              'Nasmul নাজমুল',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'মেসেঞ্জার',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => MessengerScreen(currentUser: widget.user)),
                );
              },
              icon: Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [Color(0xFF2563EB), Color(0xFF9333EA), Color(0xFFDB2777)]),
                ),
                alignment: Alignment.center,
                child: const Text('N', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            Stack(
              children: [
                IconButton(
                  tooltip: 'নোটিফিকেশন',
                  icon: const Icon(Icons.notifications_outlined, color: Color(0xFF1C1E21)),
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => NotificationsScreen(user: widget.user)),
                    );
                    _loadNotifCount();
                  },
                ),
                if (_unreadNotifs > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                      child: Text('$_unreadNotifs', style: const TextStyle(color: Colors.white, fontSize: 10)),
                    ),
                  ),
              ],
            ),
            GestureDetector(
              onTap: () => setState(() => _tab = 4),
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: CircleAvatar(
                  radius: 16,
                  backgroundImage: widget.user.avatar.isNotEmpty ? NetworkImage(fullMediaUrl(widget.user.avatar)) : null,
                  child: widget.user.avatar.isEmpty ? Text(widget.user.name.isNotEmpty ? widget.user.name[0] : 'N') : null,
                ),
              ),
            ),
          ],
        ),
        body: IndexedStack(index: _tab == 2 ? 0 : _tab, children: pages),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _tab,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFF2563EB),
          unselectedItemColor: Colors.grey.shade600,
          onTap: (i) {
            if (i == 2) {
              _openCreatePost();
            } else {
              setState(() => _tab = i);
            }
          },
          items: [
            const BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'হোম'),
            const BottomNavigationBarItem(icon: Icon(Icons.search_rounded), label: 'অনুসন্ধান'),
            BottomNavigationBarItem(
              icon: Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [Color(0xFF2563EB), Color(0xFF9333EA), Color(0xFFDB2777)]),
                ),
                child: const Icon(Icons.add, color: Colors.white),
              ),
              label: '',
            ),
            const BottomNavigationBarItem(icon: Icon(Icons.auto_awesome), label: 'এআই স্টুডিও'),
            const BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'প্রোফাইল'),
          ],
        ),
      ),
    );
  }
}

class HomeFeedTab extends StatefulWidget {
  final AppUser user;
  final VoidCallback onGoSearch;
  const HomeFeedTab({super.key, required this.user, required this.onGoSearch});
  @override
  State<HomeFeedTab> createState() => _HomeFeedTabState();
}

class _HomeFeedTabState extends State<HomeFeedTab> {
  List<FeedPost> _posts = [];
  bool _loading = true;
  String _tempText = 'ঢাকা: লোড হচ্ছে...';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final wRes = await http
          .get(Uri.parse('https://api.open-meteo.com/v1/forecast?latitude=23.8103&longitude=90.4125&current=temperature_2m'))
          .timeout(const Duration(seconds: 10));
      if (wRes.statusCode == 200) {
        final w = jsonDecode(wRes.body);
        final t = w['current']?['temperature_2m'];
        if (t != null && mounted) setState(() => _tempText = 'ঢাকা • $t°C');
      }
    } catch (_) {}

    try {
      final res = await http.get(Uri.parse('$baseUrl/api/posts')).timeout(const Duration(seconds: 35));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final list = data['posts'] is List ? data['posts'] : (data is List ? data : []);
        if (mounted) {
          setState(() {
            _posts = list.map<FeedPost>((e) => FeedPost.fromJson(e)).toList();
          });
        }
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _reactPost(String postId, String type) async {
    try {
      await http.post(
        Uri.parse('$baseUrl/api/posts'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'action': 'react', 'post_id': postId, 'user_id': widget.user.id, 'reaction': type}),
      );
      _loadData();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFF9333EA)]),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_tempText, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                const Text('Nasmul লাইভ ফিড', style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: widget.onGoSearch,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
              child: const Row(
                children: [
                  Icon(Icons.search, color: Colors.grey),
                  SizedBox(width: 8),
                  Expanded(child: Text('Nasmul Search — যেকোনো কিছু খুঁজুন...', style: TextStyle(color: Colors.grey))),
                  Icon(Icons.mic, color: Color(0xFF2563EB)),
                  SizedBox(width: 10),
                  Icon(Icons.camera_alt_outlined, color: Color(0xFF9333EA)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_loading)
            const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
          else if (_posts.isEmpty)
            const Padding(padding: EdgeInsets.all(32), child: Center(child: Text('কোনো পোস্ট পাওয়া যায়নি')))
          else
            ..._posts.map((p) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  color: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundImage: p.authorAvatar.isNotEmpty ? NetworkImage(fullMediaUrl(p.authorAvatar)) : null,
                              child: p.authorAvatar.isEmpty ? Text(p.authorName.isNotEmpty ? p.authorName[0] : 'N') : null,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p.authorName, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  Text(p.createdAt, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (p.text.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(p.text, style: const TextStyle(fontSize: 15)),
                        ],
                        if (p.mediaUrl.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          if (p.mediaType == 'video' || p.mediaUrl.endsWith('.mp4'))
                            FeedVideoPlayer(url: fullMediaUrl(p.mediaUrl))
                          else
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.network(fullMediaUrl(p.mediaUrl), fit: BoxFit.cover),
                            ),
                        ],
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            TextButton.icon(
                              onPressed: () => _reactPost(p.id, 'like'),
                              icon: const Icon(Icons.thumb_up_alt_outlined, size: 18),
                              label: Text('লাইক (${p.reactions.length})'),
                            ),
                            TextButton.icon(
                              onPressed: () {},
                              icon: const Icon(Icons.comment_outlined, size: 18),
                              label: Text('কমেন্ট (${p.comments.length})'),
                            ),
                            if (p.mediaUrl.isNotEmpty && (p.mediaType == 'video' || p.mediaUrl.endsWith('.mp4')))
                              TextButton.icon(
                                onPressed: () => _downloadVideo(context, fullMediaUrl(p.mediaUrl)),
                                icon: const Icon(Icons.download_rounded, size: 18),
                                label: const Text('সেভ'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }

  Future<void> _downloadVideo(BuildContext ctx, String url) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final savePath = '${dir.path}/nasmul_${DateTime.now().millisecondsSinceEpoch}.mp4';
      await Dio().download(url, savePath);
      if (ctx.mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('ভিডিও ডাউনলোড সম্পন্ন হয়েছে!')));
      }
    } catch (_) {
      if (ctx.mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('ডাউনলোড ব্যর্থ হয়েছে')));
      }
    }
  }
}

class FeedVideoPlayer extends StatefulWidget {
  final String url;
  const FeedVideoPlayer({super.key, required this.url});
  @override
  State<FeedVideoPlayer> createState() => _FeedVideoPlayerState();
}

class _FeedVideoPlayerState extends State<FeedVideoPlayer> {
  VideoPlayerController? _ctrl;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _ctrl = VideoPlayerController.networkUrl(Uri.parse(widget.url))
      ..initialize().then((_) {
        if (mounted) setState(() => _ready = true);
      });
  }

  @override
  void dispose() {
    _ctrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready || _ctrl == null) {
      return Container(height: 200, color: Colors.black12, child: const Center(child: CircularProgressIndicator()));
    }
    return AspectRatio(
      aspectRatio: _ctrl!.value.aspectRatio,
      child: Stack(
        alignment: Alignment.center,
        children: [
          VideoPlayer(_ctrl!),
          IconButton(
            icon: Icon(_ctrl!.value.isPlaying ? Icons.pause_circle : Icons.play_circle, size: 48, color: Colors.white),
            onPressed: () {
              setState(() {
                _ctrl!.value.isPlaying ? _ctrl!.pause() : _ctrl!.play();
              });
            },
          ),
        ],
      ),
    );
  }
}

class SearchTab extends StatefulWidget {
  final AppUser user;
  const SearchTab({super.key, required this.user});
  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  final _ctrl = TextEditingController();
  final SpeechToText _speech = SpeechToText();
  final ImagePicker _picker = ImagePicker();
  bool _listening = false;
  bool _loading = false;
  String _result = '';
  File? _pickedImage;

  Future<void> _runTextSearch([String? q]) async {
    final query = (q ?? _ctrl.text).trim();
    if (query.isEmpty) return;
    setState(() {
      _loading = true;
      _pickedImage = null;
    });
    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl/api/search'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'query': query}),
          )
          .timeout(const Duration(seconds: 40));
      final data = jsonDecode(res.body);
      setState(() => _result = (data['result'] ?? data['reply'] ?? 'কোনো ফলাফল পাওয়া যায়নি').toString());
    } catch (_) {
      setState(() => _result = 'সার্চ করতে সমস্যা হয়েছে। আবার চেষ্টা করুন।');
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _toggleMic() async {
    if (_listening) {
      await _speech.stop();
      setState(() => _listening = false);
      return;
    }
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ভয়েস সার্চের জন্য মাইক্রোফোন পারমিশন দিন')));
      }
      return;
    }
    final available = await _speech.initialize();
    if (!available) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ডিভাইসে ভয়েস রেকগনিশন চালু নেই')));
      }
      return;
    }
    setState(() => _listening = true);
    await _speech.listen(
      localeId: 'bn_BD',
      onResult: (res) {
        _ctrl.text = res.recognizedWords;
        if (res.finalResult) {
          setState(() => _listening = false);
          _runTextSearch(res.recognizedWords);
        }
      },
    );
  }

  Future<void> _pickCameraOrGallery(ImageSource src) async {
    if (src == ImageSource.camera) {
      final st = await Permission.camera.request();
      if (!st.isGranted) return;
    }
    final xfile = await _picker.pickImage(source: src, imageQuality: 80);
    if (xfile == null) return;
    setState(() {
      _pickedImage = File(xfile.path);
      _loading = true;
      _result = '';
    });
    try {
      final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/ask'));
      req.fields['message'] = _ctrl.text.trim().isEmpty ? 'এই ছবিতে কী আছে তা বিস্তারিত বাংলায় বলো' : _ctrl.text.trim();
      req.files.add(await http.MultipartFile.fromPath('file', xfile.path));
      final streamed = await req.send().timeout(const Duration(seconds: 45));
      final res = await http.Response.fromStream(streamed);
      final data = jsonDecode(res.body);
      setState(() => _result = (data['reply'] ?? data['result'] ?? 'ছবি বিশ্লেষণ করা যায়নি').toString());
    } catch (_) {
      setState(() => _result = 'ছবি পাঠিয়ে সার্চ করতে সমস্যা হয়েছে।');
    }
    if (mounted) setState(() => _loading = false);
  }

  void _showCameraSheet() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFF2563EB)),
              title: const Text('ক্যামেরা দিয়ে ছবি তুলুন'),
              onTap: () {
                Navigator.pop(ctx);
                _pickCameraOrGallery(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xFF9333EA)),
              title: const Text('গ্যালারি থেকে ছবি বাছুন'),
              onTap: () {
                Navigator.pop(ctx);
                _pickCameraOrGallery(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    onSubmitted: _runTextSearch,
                    decoration: const InputDecoration(
                      hintText: 'লিখুন, বলুন বা ছবি দিয়ে খুঁজুন...',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 12),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'ভয়েস সার্চ',
                  onPressed: _toggleMic,
                  icon: Icon(_listening ? Icons.mic : Icons.mic_none, color: _listening ? Colors.red : const Color(0xFF2563EB)),
                ),
                IconButton(
                  tooltip: 'ক্যামেরা সার্চ',
                  onPressed: _showCameraSheet,
                  icon: const Icon(Icons.camera_alt_outlined, color: Color(0xFF9333EA)),
                ),
                IconButton(
                  onPressed: () => _runTextSearch(),
                  icon: const Icon(Icons.search, color: Color(0xFF1C1E21)),
                ),
              ],
            ),
          ),
          if (_listening)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('শুনছি... কথা বলুন', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            ),
          const SizedBox(height: 14),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_pickedImage != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(_pickedImage!, height: 180, width: double.infinity, fit: BoxFit.cover),
                            ),
                          ),
                        if (_result.isNotEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                            child: SelectableText(_result, style: const TextStyle(fontSize: 15, height: 1.5)),
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class AIStudioTab extends StatefulWidget {
  final AppUser user;
  const AIStudioTab({super.key, required this.user});
  @override
  State<AIStudioTab> createState() => _AIStudioTabState();
}

class _AIStudioTabState extends State<AIStudioTab> {
  final _ctrl = TextEditingController();
  final List<ChatMessage> _msgs = [];
  bool _sending = false;

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _ctrl.text).trim();
    if (text.isEmpty) return;
    _ctrl.clear();
    setState(() {
      _msgs.add(ChatMessage(role: 'user', text: text));
      _sending = true;
    });
    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl/ask'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'message': text}),
          )
          .timeout(const Duration(seconds: 45));
      final data = jsonDecode(res.body);
      setState(() {
        _msgs.add(ChatMessage(role: 'ai', text: (data['reply'] ?? data['result'] ?? 'উত্তর পাওয়া যায়নি').toString()));
      });
    } catch (_) {
      setState(() => _msgs.add(ChatMessage(role: 'ai', text: 'সংযোগে সমস্যা হয়েছে। আবার চেষ্টা করুন।')));
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _msgs.length,
            itemBuilder: (_, i) {
              final m = _msgs[i];
              final isMe = m.role == 'user';
              return Align(
                alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isMe ? const Color(0xFF2563EB) : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(m.text, style: TextStyle(color: isMe ? Colors.white : Colors.black87)),
                ),
              );
            },
          ),
        ),
        if (_sending) const LinearProgressIndicator(),
        Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  decoration: InputDecoration(
                    hintText: 'Nasmul AI-কে জিজ্ঞাসা করুন...',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                backgroundColor: const Color(0xFF2563EB),
                child: IconButton(icon: const Icon(Icons.send, color: Colors.white), onPressed: () => _send()),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ProfileTab extends StatefulWidget {
  final AppUser user;
  final Function(AppUser) onUserUpdated;
  final VoidCallback onLogout;
  const ProfileTab({super.key, required this.user, required this.onUserUpdated, required this.onLogout});
  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  final ImagePicker _picker = ImagePicker();
  bool _uploading = false;

  Future<void> _changePhoto({required bool isCover}) async {
    final xfile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (xfile == null) return;
    setState(() => _uploading = true);
    try {
      final upReq = http.MultipartRequest('POST', Uri.parse('$baseUrl/api/upload'));
      upReq.files.add(await http.MultipartFile.fromPath('file', xfile.path));
      final upStream = await upReq.send().timeout(const Duration(seconds: 40));
      final upRes = await http.Response.fromStream(upStream);
      final upData = jsonDecode(upRes.body);
      final url = (upData['url'] ?? '').toString();
      if (url.isNotEmpty) {
        final payload = {
          'user_id': widget.user.id,
          isCover ? 'cover' : 'avatar': url,
        };
        final upd = await http.post(
          Uri.parse('$baseUrl/api/users/update'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(payload),
        );
        final uData = jsonDecode(upd.body);
        if (uData['user'] != null) {
          widget.onUserUpdated(AppUser.fromJson(uData['user']));
        }
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ছবি আপলোড ব্যর্থ হয়েছে')));
    }
    if (mounted) setState(() => _uploading = false);
  }

  void _openEditDialog() {
    final nameCtrl = TextEditingController(text: widget.user.name);
    final bioCtrl = TextEditingController(text: widget.user.bio);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('আইডি / প্রোফাইল এডিট'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'নাম')),
            const SizedBox(height: 10),
            TextField(controller: bioCtrl, decoration: const InputDecoration(labelText: 'বায়ো / পরিচিতি'), maxLines: 2),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('বাতিল')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              setState(() => _uploading = true);
              try {
                final res = await http.post(
                  Uri.parse('$baseUrl/api/users/update'),
                  headers: {'Content-Type': 'application/json'},
                  body: jsonEncode({'user_id': widget.user.id, 'name': nameCtrl.text.trim(), 'bio': bioCtrl.text.trim()}),
                );
                final data = jsonDecode(res.body);
                if (data['user'] != null) widget.onUserUpdated(AppUser.fromJson(data['user']));
              } catch (_) {}
              if (mounted) setState(() => _uploading = false);
            },
            child: const Text('সেভ করুন'),
          ),
        ],
      ),
    );
  }

  void _showThreeDotMenu() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, margin: const EdgeInsets.symmetric(vertical: 10), color: Colors.grey.shade300),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('প্রোফাইল ও আইডি এডিট করুন'),
              onTap: () {
                Navigator.pop(ctx);
                _openEditDialog();
              },
            ),
            ListTile(
              leading: const Icon(Icons.account_circle_outlined),
              title: const Text('প্রোফাইল ফটো পরিবর্তন করুন'),
              onTap: () {
                Navigator.pop(ctx);
                _changePhoto(isCover: false);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_size_select_actual_outlined),
              title: const Text('কভার ফটো পরিবর্তন করুন'),
              onTap: () {
                Navigator.pop(ctx);
                _changePhoto(isCover: true);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('লগআউট (Log Out)', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              onTap: () {
                Navigator.pop(ctx);
                widget.onLogout();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        if (_uploading) const LinearProgressIndicator(),
        Stack(
          clipBehavior: Clip.none,
          children: [
            GestureDetector(
              onTap: () => _changePhoto(isCover: true),
              child: Container(
                height: 170,
                width: double.infinity,
                color: Colors.blueGrey.shade100,
                child: widget.user.cover.isNotEmpty
                    ? Image.network(fullMediaUrl(widget.user.cover), fit: BoxFit.cover)
                    : const Center(child: Icon(Icons.add_a_photo, size: 32, color: Colors.black45)),
              ),
            ),
            Positioned(
              right: 12,
              bottom: 12,
              child: CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white,
                child: IconButton(
                  icon: const Icon(Icons.camera_alt, size: 18),
                  onPressed: () => _changePhoto(isCover: true),
                ),
              ),
            ),
            Positioned(
              left: 16,
              bottom: -44,
              child: GestureDetector(
                onTap: () => _changePhoto(isCover: false),
                child: CircleAvatar(
                  radius: 48,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: 44,
                    backgroundImage: widget.user.avatar.isNotEmpty ? NetworkImage(fullMediaUrl(widget.user.avatar)) : null,
                    child: widget.user.avatar.isEmpty ? Text(widget.user.name[0], style: const TextStyle(fontSize: 28)) : null,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 54),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.user.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              Text(widget.user.handle, style: const TextStyle(color: Colors.grey)),
              if (widget.user.bio.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(widget.user.bio),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _openEditDialog,
                      icon: const Icon(Icons.edit),
                      label: const Text('প্রোফাইল এডিট'),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE4E6EB), foregroundColor: Colors.black),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    decoration: BoxDecoration(color: const Color(0xFFE4E6EB), borderRadius: BorderRadius.circular(10)),
                    child: IconButton(
                      tooltip: 'আরো অপশন',
                      icon: const Icon(Icons.more_horiz),
                      onPressed: _showThreeDotMenu,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class CreatePostSheet extends StatefulWidget {
  final AppUser user;
  final VoidCallback onPosted;
  const CreatePostSheet({super.key, required this.user, required this.onPosted});
  @override
  State<CreatePostSheet> createState() => _CreatePostSheetState();
}

class _CreatePostSheetState extends State<CreatePostSheet> {
  final _ctrl = TextEditingController();
  File? _media;
  bool _posting = false;

  Future<void> _submit() async {
    setState(() => _posting = true);
    String mediaUrl = '';
    try {
      if (_media != null) {
        final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/api/upload'));
        req.files.add(await http.MultipartFile.fromPath('file', _media!.path));
        final res = await http.Response.fromStream(await req.send());
        mediaUrl = (jsonDecode(res.body)['url'] ?? '').toString();
      }
      await http.post(
        Uri.parse('$baseUrl/api/posts'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'action': 'create',
          'user_id': widget.user.id,
          'text': _ctrl.text.trim(),
          'media_url': mediaUrl,
        }),
      );
      if (mounted) {
        Navigator.pop(context);
        widget.onPosted();
      }
    } catch (_) {}
    if (mounted) setState(() => _posting = false);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 16, right: 16, top: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('নতুন পোস্ট লিখুন', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          TextField(controller: _ctrl, maxLines: 4, decoration: const InputDecoration(hintText: 'আপনার মনের কথা লিখুন...', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          Row(
            children: [
              TextButton.icon(
                onPressed: () async {
                  final f = await ImagePicker().pickImage(source: ImageSource.gallery);
                  if (f != null) setState(() => _media = File(f.path));
                },
                icon: const Icon(Icons.photo),
                label: const Text('ছবি যোগ করুন'),
              ),
              const Spacer(),
              ElevatedButton(onPressed: _posting ? null : _submit, child: Text(_posting ? 'পোস্ট হচ্ছে...' : 'পোস্ট করুন')),
            ],
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }
}

class MessengerScreen extends StatefulWidget {
  final AppUser currentUser;
  const MessengerScreen({super.key, required this.currentUser});
  @override
  State<MessengerScreen> createState() => _MessengerScreenState();
}

class _MessengerScreenState extends State<MessengerScreen> {
  List<AppUser> _users = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/api/users/list')).timeout(const Duration(seconds: 25));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final list = data['users'] is List ? data['users'] : [];
        if (mounted) {
          setState(() {
            _users = list.map<AppUser>((u) => AppUser.fromJson(u)).where((u) => u.id != widget.currentUser.id).toList();
          });
        }
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nasmul Messenger')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _users.length,
              itemBuilder: (_, i) {
                final u = _users[i];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: u.avatar.isNotEmpty ? NetworkImage(fullMediaUrl(u.avatar)) : null,
                    child: u.avatar.isEmpty ? Text(u.name[0]) : null,
                  ),
                  title: Text(u.name),
                  subtitle: Text(u.handle),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ChatThreadScreen(currentUser: widget.currentUser, peer: u)),
                    );
                  },
                );
              },
            ),
    );
  }
}

class ChatThreadScreen extends StatefulWidget {
  final AppUser currentUser;
  final AppUser peer;
  const ChatThreadScreen({super.key, required this.currentUser, required this.peer});
  @override
  State<ChatThreadScreen> createState() => _ChatThreadScreenState();
}

class _ChatThreadScreenState extends State<ChatThreadScreen> {
  final _ctrl = TextEditingController();
  List<MessengerMsg> _msgs = [];
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _fetchMessages();
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) => _fetchMessages());
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchMessages() async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/api/chat/poll?user_id=${widget.currentUser.id}&peer_id=${widget.peer.id}'),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final list = data['messages'] is List ? data['messages'] : [];
        if (mounted) {
          setState(() {
            _msgs = list
                .map<MessengerMsg>((m) => MessengerMsg(
                      id: (m['id'] ?? '').toString(),
                      senderId: (m['sender_id'] ?? m['from'] ?? '').toString(),
                      text: (m['text'] ?? m['message'] ?? '').toString(),
                      time: (m['time'] ?? '').toString(),
                    ))
                .toList();
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _send() async {
    final t = _ctrl.text.trim();
    if (t.isEmpty) return;
    _ctrl.clear();
    try {
      await http.post(
        Uri.parse('$baseUrl/api/chat/send'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'from': widget.currentUser.id, 'to': widget.peer.id, 'text': t}),
      );
      _fetchMessages();
    } catch (_) {}
  }

  void _startCall(bool isVideo) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CallScreen(
          currentUser: widget.currentUser,
          peerId: widget.peer.id,
          peerName: widget.peer.name,
          isVideo: isVideo,
          isIncoming: false,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.peer.name),
        actions: [
          IconButton(icon: const Icon(Icons.call, color: Color(0xFF2563EB)), onPressed: () => _startCall(false)),
          IconButton(icon: const Icon(Icons.videocam, color: Color(0xFF9333EA)), onPressed: () => _startCall(true)),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _msgs.length,
              itemBuilder: (_, i) {
                final m = _msgs[i];
                final me = m.senderId == widget.currentUser.id;
                return Align(
                  alignment: me ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: me ? const Color(0xFF2563EB) : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(m.text, style: TextStyle(color: me ? Colors.white : Colors.black87)),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    decoration: const InputDecoration(hintText: 'মেসেজ লিখুন...', filled: true, fillColor: Colors.white, border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(icon: const Icon(Icons.send, color: Color(0xFF2563EB)), onPressed: _send),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CallScreen extends StatefulWidget {
  final AppUser currentUser;
  final String peerId;
  final String peerName;
  final bool isVideo;
  final bool isIncoming;
  final dynamic initialOffer;

  const CallScreen({
    super.key,
    required this.currentUser,
    required this.peerId,
    required this.peerName,
    required this.isVideo,
    required this.isIncoming,
    this.initialOffer,
  });

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  final RTCVideoRenderer _localRenderer = RTCVideoRenderer();
  final RTCVideoRenderer _remoteRenderer = RTCVideoRenderer();
  RTCPeerConnection? _pc;
  MediaStream? _localStream;
  Timer? _signalTimer;
  String _status = 'সংযোগ হচ্ছে...';
  bool _muted = false;
  bool _accepted = false;

  @override
  void initState() {
    super.initState();
    _initWebRTC();
  }

  @override
  void dispose() {
    _signalTimer?.cancel();
    _localStream?.dispose();
    _pc?.close();
    _localRenderer.dispose();
    _remoteRenderer.dispose();
    super.dispose();
  }

  Future<void> _initWebRTC() async {
    await Permission.microphone.request();
    if (widget.isVideo) await Permission.camera.request();

    await _localRenderer.initialize();
    await _remoteRenderer.initialize();

    dynamic iceConfig = {
      'iceServers': [
        {'urls': 'stun:stun.l.google.com:19302'}
      ]
    };
    try {
      final tRes = await http.get(Uri.parse('$baseUrl/api/turn-config')).timeout(const Duration(seconds: 8));
      if (tRes.statusCode == 200) {
        final tData = jsonDecode(tRes.body);
        if (tData['iceServers'] != null) iceConfig = {'iceServers': tData['iceServers']};
      }
    } catch (_) {}

    _pc = await createPeerConnection(iceConfig);
    _localStream = await navigator.mediaDevices.getUserMedia({'audio': true, 'video': widget.isVideo});
    _localRenderer.srcObject = _localStream;
    for (final track in _localStream!.getTracks()) {
      await _pc!.addTrack(track, _localStream!);
    }

    _pc!.onTrack = (RTCTrackEvent event) {
      if (event.streams.isNotEmpty && mounted) {
        setState(() {
          _remoteRenderer.srcObject = event.streams[0];
          _status = 'কল সংযুক্ত হয়েছে';
        });
      }
    };

    _pc!.onIceCandidate = (RTCIceCandidate cand) {
      _sendSignal({'type': 'ice', 'candidate': cand.toMap()});
    };

    if (!widget.isIncoming) {
      _accepted = true;
      setState(() => _status = 'রিং হচ্ছে...');
      final offer = await _pc!.createOffer();
      await _pc!.setLocalDescription(offer);
      await _sendSignal({'type': 'offer', 'sdp': offer.sdp, 'video': widget.isVideo, 'from_name': widget.currentUser.name});
    } else {
      setState(() => _status = 'ইনকামিং কল...');
    }

    _signalTimer = Timer.periodic(const Duration(seconds: 2), (_) => _pollSignals());
  }

  Future<void> _acceptCall() async {
    if (widget.initialOffer == null || _pc == null) return;
    setState(() {
      _accepted = true;
      _status = 'সংযোগ হচ্ছে...';
    });
    await _pc!.setRemoteDescription(RTCSessionDescription(widget.initialOffer['sdp'], 'offer'));
    final answer = await _pc!.createAnswer();
    await _pc!.setLocalDescription(answer);
    await _sendSignal({'type': 'answer', 'sdp': answer.sdp});
  }

  Future<void> _sendSignal(Map<String, dynamic> payload) async {
    try {
      payload['from'] = widget.currentUser.id;
      payload['to'] = widget.peerId;
      await http.post(
        Uri.parse('$baseUrl/api/call/signal'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );
    } catch (_) {}
  }

  Future<void> _pollSignals() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/api/call/poll?user_id=${widget.currentUser.id}'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final list = data['signals'] is List ? data['signals'] : [];
        for (final s in list) {
          if (s is! Map) continue;
          if (s['type'] == 'answer' && _pc != null) {
            await _pc!.setRemoteDescription(RTCSessionDescription(s['sdp'], 'answer'));
            if (mounted) setState(() => _status = 'কল সংযুক্ত হয়েছে');
          } else if (s['type'] == 'ice' && s['candidate'] != null && _pc != null) {
            final c = s['candidate'];
            await _pc!.addCandidate(RTCIceCandidate(c['candidate'], c['sdpMid'], c['sdpMLineIndex']));
          } else if (s['type'] == 'hangup' || s['type'] == 'reject') {
            if (mounted) Navigator.pop(context);
          }
        }
      }
    } catch (_) {}
  }

  Future<void> _hangup() async {
    await _sendSignal({'type': 'hangup'});
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            if (widget.isVideo) Positioned.fill(child: RTCVideoView(_remoteRenderer)),
            if (widget.isVideo)
              Positioned(
                right: 16,
                top: 16,
                width: 110,
                height: 150,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: RTCVideoView(_localRenderer, mirror: true),
                ),
              ),
            Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 60),
                child: Column(
                  children: [
                    Text(widget.peerName, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(_status, style: const TextStyle(color: Colors.white70, fontSize: 15)),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    if (widget.isIncoming && !_accepted)
                      FloatingActionButton(
                        backgroundColor: Colors.green,
                        onPressed: _acceptCall,
                        child: const Icon(Icons.call, color: Colors.white),
                      ),
                    FloatingActionButton(
                      backgroundColor: Colors.white24,
                      onPressed: () {
                        _muted = !_muted;
                        _localStream?.getAudioTracks().forEach((t) => t.enabled = !_muted);
                        setState(() {});
                      },
                      child: Icon(_muted ? Icons.mic_off : Icons.mic, color: Colors.white),
                    ),
                    FloatingActionButton(
                      backgroundColor: Colors.red,
                      onPressed: _hangup,
                      child: const Icon(Icons.call_end, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationsScreen extends StatefulWidget {
  final AppUser user;
  const NotificationsScreen({super.key, required this.user});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<dynamic> _notifs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/api/notifications?user_id=${widget.user.id}'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        _notifs = data['notifications'] is List ? data['notifications'] : [];
      }
      await http.post(
        Uri.parse('$baseUrl/api/notifications'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'action': 'read_all', 'user_id': widget.user.id}),
      );
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('নোটিফিকেশন')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _notifs.isEmpty
              ? const Center(child: Text('কোনো নতুন নোটিফিকেশন নেই'))
              : ListView.builder(
                  itemCount: _notifs.length,
                  itemBuilder: (_, i) {
                    final n = _notifs[i];
                    return ListTile(
                      leading: const Icon(Icons.notifications_active, color: Color(0xFF2563EB)),
                      title: Text((n['text'] ?? n['message'] ?? 'নতুন বার্তা').toString()),
                      subtitle: Text((n['time'] ?? '').toString()),
                    );
                  },
                ),
    );
  }
}
