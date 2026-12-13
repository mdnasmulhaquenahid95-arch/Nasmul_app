import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

const String kBaseUrl = 'https://nasmul.onrender.com';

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

class AppLang {
  final String code;
  final String name;
  final String home;
  final String search;
  final String ai;
  final String profile;
  final String postBtn;
  final String logout;

  const AppLang({
    required this.code,
    required this.name,
    required this.home,
    required this.search,
    required this.ai,
    required this.profile,
    required this.postBtn,
    required this.logout,
  });
}

const List<AppLang> kLanguages = [
  AppLang(code: 'bn', name: 'বাংলা (Bengali)', home: 'হোম', search: 'অনুসন্ধান', ai: 'এআই স্টুডিও', profile: 'প্রোফাইল', postBtn: '+ পোস্ট করুন', logout: 'লগআউট'),
  AppLang(code: 'en', name: 'English', home: 'Home', search: 'Search', ai: 'AI Studio', profile: 'Profile', postBtn: '+ Create Post', logout: 'Log Out'),
  AppLang(code: 'ar', name: 'العربية (Arabic)', home: 'الرئيسية', search: 'بحث', ai: 'الذكاء', profile: 'الملف', postBtn: '+ نشر', logout: 'خروج'),
  AppLang(code: 'hi', name: 'हिन्दी (Hindi)', home: 'होम', search: 'खोजें', ai: 'एआई स्टूडियो', profile: 'प्रोफ़ाइल', postBtn: '+ पोस्ट करें', logout: 'लॉग आउट'),
  AppLang(code: 'ur', name: 'اردو (Urdu)', home: 'ہوم', search: 'تلاش', ai: 'اے آئی', profile: 'پروفائل', postBtn: '+ پوسٹ', logout: 'لاگ آؤٹ'),
  AppLang(code: 'es', name: 'Español (Spanish)', home: 'Inicio', search: 'Buscar', ai: 'IA Studio', profile: 'Perfil', postBtn: '+ Publicar', logout: 'Salir'),
  AppLang(code: 'fr', name: 'Français (French)', home: 'Accueil', search: 'Chercher', ai: 'IA Studio', profile: 'Profil', postBtn: '+ Publier', logout: 'Déconnexion'),
  AppLang(code: 'de', name: 'Deutsch (German)', home: 'Start', search: 'Suche', ai: 'KI Studio', profile: 'Profil', postBtn: '+ Posten', logout: 'Abmelden'),
  AppLang(code: 'zh', name: '中文 (Chinese)', home: '首页', search: '搜索', ai: 'AI 工作室', profile: '个人', postBtn: '+ 发布', logout: '退出'),
  AppLang(code: 'ja', name: '日本語 (Japanese)', home: 'ホーム', search: '検索', ai: 'AIスタジオ', profile: 'プロフィール', postBtn: '+ 投稿', logout: 'ログアウト'),
  AppLang(code: 'ko', name: '한국어 (Korean)', home: '홈', search: '검색', ai: 'AI 스튜디오', profile: '프로필', postBtn: '+ 게시', logout: '로그아웃'),
  AppLang(code: 'tr', name: 'Türkçe (Turkish)', home: 'Ana Sayfa', search: 'Ara', ai: 'AI Stüdyo', profile: 'Profil', postBtn: '+ Paylaş', logout: 'Çıkış'),
  AppLang(code: 'pt', name: 'Português (Portuguese)', home: 'Início', search: 'Buscar', ai: 'IA Estúdio', profile: 'Perfil', postBtn: '+ Postar', logout: 'Sair'),
  AppLang(code: 'ru', name: 'Русский (Russian)', home: 'Главная', search: 'Поиск', ai: 'ИИ Студия', profile: 'Профиль', postBtn: '+ Пост', logout: 'Выйти'),
  AppLang(code: 'id', name: 'Bahasa Indonesia', home: 'Beranda', search: 'Cari', ai: 'AI Studio', profile: 'Profil', postBtn: '+ Posting', logout: 'Keluar'),
];

class AppUser {
  final String id;
  final String name;
  final String handle;
  final String bio;
  final String work;
  final String education;
  final String avatar;
  final String cover;
  final List<String> friends;
  final List<String> requests;

  const AppUser({
    required this.id,
    required this.name,
    required this.handle,
    required this.bio,
    required this.work,
    required this.education,
    required this.avatar,
    required this.cover,
    required this.friends,
    required this.requests,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    String fixUrl(String? u) {
      if (u == null || u.isEmpty) return '';
      return u.startsWith('/') ? '$kBaseUrl$u' : u;
    }

    final rawFriends = (json['friends'] as List<dynamic>?) ?? [];
    final rawReqs = (json['requests'] as List<dynamic>?) ?? [];
    return AppUser(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'ব্যবহারকারী').toString(),
      handle: (json['handle'] ?? '@user').toString(),
      bio: (json['bio'] ?? '').toString(),
      work: (json['work'] ?? '').toString(),
      education: (json['education'] ?? '').toString(),
      avatar: fixUrl(json['avatar']?.toString()),
      cover: fixUrl(json['cover']?.toString()),
      friends: rawFriends.map((e) => e.toString()).toList(),
      requests: rawReqs.map((e) => e.toString()).toList(),
    );
  }
}

class AppNotification {
  final dynamic id;
  final String title;
  final String desc;
  final String time;
  final bool unread;

  const AppNotification({required this.id, required this.title, required this.desc, required this.time, required this.unread});

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'],
      title: (json['title'] ?? '').toString(),
      desc: (json['desc'] ?? '').toString(),
      time: (json['time'] ?? '').toString(),
      unread: json['unread'] == true,
    );
  }
}

class MessengerMsg {
  final dynamic id;
  final String senderId;
  final String senderName;
  final String text;
  final String time;
  final String reaction;

  const MessengerMsg({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.time,
    this.reaction = '',
  });

  factory MessengerMsg.fromJson(Map<String, dynamic> json) {
    return MessengerMsg(
      id: json['id'],
      senderId: (json['senderId'] ?? '').toString(),
      senderName: (json['senderName'] ?? '').toString(),
      text: (json['text'] ?? '').toString(),
      time: (json['time'] ?? '').toString(),
      reaction: (json['reaction'] ?? '').toString(),
    );
  }
}

class PostComment {
  final String author;
  final String text;
  const PostComment({required this.author, required this.text});

  factory PostComment.fromJson(Map<String, dynamic> json) {
    return PostComment(author: (json['author'] ?? 'ব্যবহারকারী').toString(), text: (json['text'] ?? '').toString());
  }
}

class FeedPost {
  final dynamic id;
  final String authorId;
  final String author;
  final String category;
  final String timeAndViews;
  final String title;
  final String body;
  final String? mediaUrl;
  final String? mediaType;
  final List<String> tagged;
  int likes;
  bool isLiked;
  final List<PostComment> comments;

  FeedPost({
    required this.id,
    required this.authorId,
    required this.author,
    required this.category,
    required this.timeAndViews,
    required this.title,
    required this.body,
    this.mediaUrl,
    this.mediaType,
    List<String>? tagged,
    this.likes = 0,
    this.isLiked = false,
    List<PostComment>? comments,
  })  : tagged = tagged ?? [],
        comments = comments ?? [];

  factory FeedPost.fromJson(Map<String, dynamic> json, String currentUserId) {
    final reactions = (json['reactions'] as Map<String, dynamic>?) ?? {};
    int totalReacts = 0;
    for (final v in reactions.values) {
      if (v is int) totalReacts += v;
    }
    final userReacts = (json['userReactions'] as Map<String, dynamic>?) ?? {};
    final rawComments = (json['comments'] as List<dynamic>?) ?? [];
    final rawTagged = (json['tagged'] as List<dynamic>?) ?? [];
    String? rawMedia = json['mediaUrl']?.toString();
    if (rawMedia != null && rawMedia.startsWith('/')) {
      rawMedia = '$kBaseUrl$rawMedia';
    }
    final views = json['views'] ?? 0;
    final time = (json['time'] ?? 'এইমাত্র').toString();

    return FeedPost(
      id: json['id'],
      authorId: (json['authorId'] ?? '').toString(),
      author: (json['name'] ?? 'ব্যবহারকারী').toString(),
      category: (json['category'] ?? 'সাধারণ').toString(),
      timeAndViews: '$time • 👁️ $views ভিউ',
      title: (json['title'] ?? '').toString(),
      body: (json['text'] ?? '').toString(),
      mediaUrl: (rawMedia != null && rawMedia.isNotEmpty) ? rawMedia : null,
      mediaType: json['mediaType']?.toString(),
      tagged: rawTagged.map((e) => e.toString()).toList(),
      likes: totalReacts,
      isLiked: userReacts.containsKey(currentUserId),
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
  final Uint8List? imageBytes;
  const ChatMessage({required this.role, required this.text, this.imageBytes});
}

Future<String?> uploadFileToServer(File file) async {
  try {
    final req = http.MultipartRequest('POST', Uri.parse('$kBaseUrl/api/upload'));
    req.files.add(await http.MultipartFile.fromPath('file', file.path));
    final streamed = await req.send().timeout(const Duration(seconds: 60));
    final res = await http.Response.fromStream(streamed);
    if (res.statusCode == 200) {
      final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      if (data['ok'] == true && data['url'] != null) {
        final u = data['url'].toString();
        return u.startsWith('/') ? '$kBaseUrl$u' : u;
      }
    }
  } catch (_) {}
  return null;
}

class NasmulApp extends StatefulWidget {
  const NasmulApp({super.key});

  @override
  State<NasmulApp> createState() => _NasmulAppState();
}

class _NasmulAppState extends State<NasmulApp> {
  AppUser? _currentUser;
  AppLang _lang = kLanguages[0];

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
      home: _currentUser == null
          ? AuthScreen(onAuthenticated: (u) => setState(() => _currentUser = u))
          : MainShellScreen(
              currentUser: _currentUser!,
              lang: _lang,
              onUserUpdated: (u) => setState(() => _currentUser = u),
              onChangeLang: (l) => setState(() => _lang = l),
              onLogout: () => setState(() => _currentUser = null),
            ),
    );
  }
}

// ==========================================
// LOGIN, SIGN UP & OTP SCREEN
// ==========================================
class AuthScreen extends StatefulWidget {
  final Function(AppUser) onAuthenticated;
  const AuthScreen({super.key, required this.onAuthenticated});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _loading = false;
  String? _error;
  String? _otpNote;
  final _nameCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();

  Future<void> _sendOtp() async {
    final contact = _contactCtrl.text.trim();
    if (contact.isEmpty) {
      setState(() => _error = 'আগে ফোন নম্বর বা ইমেইল দিন।');
      return;
    }
    try {
      final res = await http.post(
        Uri.parse('$kBaseUrl/api/auth/send-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'contact': contact, 'channel': 'sms'}),
      );
      final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      if (data['ok'] == true) {
        setState(() {
          _error = null;
          _otpNote = data['demo_otp'] != null
              ? 'ডেমো OTP কোড: ${data['demo_otp']}'
              : 'আপনার নম্বরে OTP পাঠানো হয়েছে।';
        });
      }
    } catch (_) {}
  }

  Future<void> _submit() async {
    final contact = _contactCtrl.text.trim();
    final password = _passwordCtrl.text;
    final name = _nameCtrl.text.trim();

    if (contact.isEmpty || password.length < 8 || (!_isLogin && name.isEmpty)) {
      setState(() => _error = 'সঠিক নাম, নম্বর/ইমেইল ও কমপক্ষে ৮ অক্ষরের পাসওয়ার্ড দিন।');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      if (!_isLogin && _otpCtrl.text.trim().isNotEmpty) {
        await http.post(
          Uri.parse('$kBaseUrl/api/auth/verify-otp'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'contact': contact, 'code': _otpCtrl.text.trim()}),
        );
      }
      final url = _isLogin ? '$kBaseUrl/api/auth/login' : '$kBaseUrl/api/auth/signup';
      final body = _isLogin
          ? {'contact': contact, 'password': password}
          : {'name': name, 'contact': contact, 'password': password};

      final res = await http
          .post(Uri.parse(url), headers: {'Content-Type': 'application/json'}, body: jsonEncode(body))
          .timeout(const Duration(seconds: 45));

      final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      if (res.statusCode == 200 && data['ok'] == true && data['user'] != null) {
        widget.onAuthenticated(AppUser.fromJson(data['user'] as Map<String, dynamic>));
      } else {
        setState(() {
          _error = (data['error'] ?? 'লগইন বা অ্যাকাউন্ট তৈরি করা যায়নি।').toString();
          _loading = false;
        });
      }
    } catch (_) {
      setState(() {
        _error = 'সার্ভার চালু হতে সময় নিচ্ছে। কয়েক সেকেন্ড পর আবার চেষ্টা করুন।';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Card(
            color: Colors.white,
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [NasmulColors.blue, NasmulColors.purple, NasmulColors.pink],
                    ).createShader(bounds),
                    child: const Text('Nasmul', style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                  const Text('নাজমুল • Social, Messenger & AI', style: TextStyle(color: NasmulColors.textMuted)),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => setState(() {
                            _isLogin = true;
                            _error = null;
                          }),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isLogin ? NasmulColors.blue : const Color(0xFFF3F4F6),
                            foregroundColor: _isLogin ? Colors.white : NasmulColors.textDark,
                          ),
                          child: const Text('লগইন'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => setState(() {
                            _isLogin = false;
                            _error = null;
                          }),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: !_isLogin ? NasmulColors.purple : const Color(0xFFF3F4F6),
                            foregroundColor: !_isLogin ? Colors.white : NasmulColors.textDark,
                          ),
                          child: const Text('নতুন অ্যাকাউন্ট'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (!_isLogin) ...[
                    TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'আপনার পুরো নাম', border: OutlineInputBorder())),
                    const SizedBox(height: 12),
                  ],
                  TextField(controller: _contactCtrl, decoration: const InputDecoration(labelText: 'ফোন নম্বর, ইমেইল বা @handle', border: OutlineInputBorder())),
                  const SizedBox(height: 12),
                  TextField(controller: _passwordCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'পাসওয়ার্ড (কমপক্ষে ৮ অক্ষর)', border: OutlineInputBorder())),
                  if (!_isLogin) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(controller: _otpCtrl, decoration: const InputDecoration(labelText: 'OTP কোড (ঐচ্ছিক)', border: OutlineInputBorder())),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(onPressed: _sendOtp, child: const Text('OTP পাঠান')),
                      ],
                    ),
                    if (_otpNote != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(_otpNote!, style: const TextStyle(color: NasmulColors.blue, fontSize: 12))),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 13)),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isLogin ? NasmulColors.blue : NasmulColors.purple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(_loading ? 'অপেক্ষা করুন...' : (_isLogin ? 'প্রবেশ করুন' : 'অ্যাকাউন্ট খুলুন'), style: const TextStyle(fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// MAIN APP SHELL
// ==========================================
class MainShellScreen extends StatefulWidget {
  final AppUser currentUser;
  final AppLang lang;
  final Function(AppUser) onUserUpdated;
  final Function(AppLang) onChangeLang;
  final VoidCallback onLogout;

  const MainShellScreen({
    super.key,
    required this.currentUser,
    required this.lang,
    required this.onUserUpdated,
    required this.onChangeLang,
    required this.onLogout,
  });

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  int _profileInitialTab = 0;
  bool _loadingPosts = true;
  String? _serverNote;
  String _weatherText = 'ঢাকা আবহাওয়া • লোড হচ্ছে...';
  List<FeedPost> _posts = [];
  List<AppUser> _allUsers = [];
  List<AppNotification> _notifications = [];
  final List<DownloadedVideo> _downloads = [];
  Timer? _callPollTimer;

  @override
  void initState() {
    super.initState();
    _fetchWeather();
    _fetchPosts();
    _fetchUsers();
    _fetchNotifications();
    _callPollTimer = Timer.periodic(const Duration(seconds: 6), (_) => _pollIncomingCalls());
  }

  @override
  void dispose() {
    _callPollTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchWeather() async {
    try {
      final res = await http
          .get(Uri.parse('https://api.open-meteo.com/v1/forecast?latitude=23.8103&longitude=90.4125&current=temperature_2m'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final temp = (data['current'] as Map<String, dynamic>?)?['temperature_2m'];
        if (temp != null && mounted) {
          setState(() => _weatherText = 'ঢাকা আবহাওয়া • তাপমাত্রা ${temp.round()}°C');
        }
      }
    } catch (_) {
      if (mounted) setState(() => _weatherText = 'ঢাকা আবহাওয়া • ২৫°C');
    }
  }

  Future<void> _pollIncomingCalls() async {
    try {
      final res = await http.get(Uri.parse('$kBaseUrl/api/call/poll?user_id=${widget.currentUser.id}'));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        final sigs = (data['signals'] as List<dynamic>?) ?? [];
        if (sigs.isNotEmpty && mounted) {
          final first = sigs.first as Map<String, dynamic>;
          final caller = (first['fromName'] ?? 'বন্ধু').toString();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('📞 $caller আপনাকে কল দিয়েছেন! মেসেঞ্জার খুলুন।')),
          );
        }
      }
    } catch (_) {}
  }

  Future<void> _fetchPosts() async {
    setState(() {
      _loadingPosts = true;
      _serverNote = null;
    });
    try {
      final res = await http.get(Uri.parse('$kBaseUrl/api/posts')).timeout(const Duration(seconds: 45));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        final rawList = (data['posts'] as List<dynamic>?) ?? [];
        if (mounted) {
          setState(() {
            _posts = rawList.map((e) => FeedPost.fromJson(e as Map<String, dynamic>, widget.currentUser.id)).toList();
            _loadingPosts = false;
          });
        }
      } else {
        throw Exception();
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadingPosts = false;
          _serverNote = 'সার্ভার চালু হচ্ছে। একটু পর নিচে টেনে Refresh করুন।';
        });
      }
    }
  }

  Future<void> _fetchUsers() async {
    try {
      final res = await http.get(Uri.parse('$kBaseUrl/api/users/list')).timeout(const Duration(seconds: 30));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        final list = (data['users'] as List<dynamic>?) ?? [];
        final users = list.map((e) => AppUser.fromJson(e as Map<String, dynamic>)).toList();
        if (mounted) {
          setState(() => _allUsers = users);
          for (final u in users) {
            if (u.id == widget.currentUser.id) {
              widget.onUserUpdated(u);
              break;
            }
          }
        }
      }
    } catch (_) {}
  }

  Future<void> _fetchNotifications() async {
    try {
      final res = await http
          .get(Uri.parse('$kBaseUrl/api/notifications?user_id=${widget.currentUser.id}'))
          .timeout(const Duration(seconds: 30));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        final list = (data['notifications'] as List<dynamic>?) ?? [];
        if (mounted) {
          setState(() => _notifications = list.map((e) => AppNotification.fromJson(e as Map<String, dynamic>)).toList());
        }
      }
    } catch (_) {}
  }

  Future<void> _friendAction(String action, String targetId) async {
    try {
      final res = await http.post(
        Uri.parse('$kBaseUrl/api/friends/action'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'action': action, 'me_id': widget.currentUser.id, 'target_id': targetId}),
      );
      if (res.statusCode == 200) {
        await _fetchUsers();
        await _fetchNotifications();
      }
    } catch (_) {}
  }

  Future<void> _updateProfilePhoto({required bool isCover}) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked == null) return;
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ছবি আপলোড হচ্ছে...')));
    final uploadedUrl = await uploadFileToServer(File(picked.path));
    if (uploadedUrl == null) return;

    final body = isCover ? {'id': widget.currentUser.id, 'cover': uploadedUrl} : {'id': widget.currentUser.id, 'avatar': uploadedUrl};
    await _updateUserInfo(body);
  }

  Future<void> _updateUserInfo(Map<String, dynamic> fields) async {
    final payload = {'id': widget.currentUser.id, ...fields};
    try {
      final res = await http.post(
        Uri.parse('$kBaseUrl/api/users/update'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        if (data['user'] != null) {
          widget.onUserUpdated(AppUser.fromJson(data['user'] as Map<String, dynamic>));
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('প্রোফাইল আপডেট হয়েছে!')));
        }
      }
    } catch (_) {}
  }

  Future<void> _createPostOnServer(String title, String body, String category, String? mediaUrl, String? mediaType) async {
    final hasMedia = mediaUrl != null && mediaUrl.trim().isNotEmpty;
    final newPost = {
      'id': DateTime.now().millisecondsSinceEpoch,
      'authorId': widget.currentUser.id,
      'name': widget.currentUser.name,
      'time': 'এইমাত্র',
      'category': category,
      'title': title,
      'text': body,
      if (hasMedia) 'mediaUrl': mediaUrl.trim(),
      if (hasMedia) 'mediaType': mediaType ?? 'video',
      'views': 1,
      'tagged': [],
      'reactions': {'like': 0, 'love': 0, 'haha': 0, 'wow': 0, 'sad': 0},
      'userReactions': {},
      'comments': [],
    };
    try {
      final res = await http
          .post(Uri.parse('$kBaseUrl/api/posts'), headers: {'Content-Type': 'application/json'}, body: jsonEncode({'action': 'create', 'post': newPost}))
          .timeout(const Duration(seconds: 35));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        final rawList = (data['posts'] as List<dynamic>?) ?? [];
        setState(() {
          _posts = rawList.map((e) => FeedPost.fromJson(e as Map<String, dynamic>, widget.currentUser.id)).toList();
          _selectedIndex = 0;
        });
      }
    } catch (_) {}
  }

  Future<void> _editPostOnServer(FeedPost post, String newTitle, String newBody) async {
    try {
      final res = await http.post(
        Uri.parse('$kBaseUrl/api/posts'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'action': 'edit', 'id': post.id, 'user_id': widget.currentUser.id, 'title': newTitle, 'text': newBody, 'category': post.category}),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        final rawList = (data['posts'] as List<dynamic>?) ?? [];
        setState(() => _posts = rawList.map((e) => FeedPost.fromJson(e as Map<String, dynamic>, widget.currentUser.id)).toList());
      }
    } catch (_) {}
  }

  Future<void> _deletePostOnServer(FeedPost post) async {
    try {
      final res = await http.post(
        Uri.parse('$kBaseUrl/api/posts'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'action': 'delete', 'id': post.id, 'user_id': widget.currentUser.id}),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        final rawList = (data['posts'] as List<dynamic>?) ?? [];
        setState(() => _posts = rawList.map((e) => FeedPost.fromJson(e as Map<String, dynamic>, widget.currentUser.id)).toList());
      }
    } catch (_) {}
  }

  Future<void> _tagFriendOnServer(FeedPost post, String friendName) async {
    try {
      final res = await http.post(
        Uri.parse('$kBaseUrl/api/posts'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'action': 'tag', 'id': post.id, 'user_id': widget.currentUser.id, 'tag_name': friendName}),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        final rawList = (data['posts'] as List<dynamic>?) ?? [];
        setState(() => _posts = rawList.map((e) => FeedPost.fromJson(e as Map<String, dynamic>, widget.currentUser.id)).toList());
      }
    } catch (_) {}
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
        body: jsonEncode({'action': 'react', 'id': post.id, 'user_id': widget.currentUser.id, 'type': 'like'}),
      );
    } catch (_) {}
  }

  Future<void> _commentPostOnServer(FeedPost post, String text) async {
    setState(() => post.comments.add(PostComment(author: widget.currentUser.name, text: text)));
    try {
      await http.post(
        Uri.parse('$kBaseUrl/api/posts'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'action': 'comment', 'id': post.id, 'author': widget.currentUser.name, 'text': text}),
      );
    } catch (_) {}
  }

  void _openNotificationsSheet() async {
    await _fetchNotifications();
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(16),
        height: 420,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('নোটিফিকেশন', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    TextButton(
                      onPressed: () async {
                        await http.post(Uri.parse('$kBaseUrl/api/notifications'),
                            headers: {'Content-Type': 'application/json'},
                            body: jsonEncode({'user_id': widget.currentUser.id, 'action': 'read_all'}));
                        await _fetchNotifications();
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: const Text('সব পড়া হয়েছে'),
                    ),
                    TextButton(
                      onPressed: () async {
                        await http.post(Uri.parse('$kBaseUrl/api/notifications'),
                            headers: {'Content-Type': 'application/json'},
                            body: jsonEncode({'user_id': widget.currentUser.id, 'action': 'clear'}));
                        setState(() => _notifications = []);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: const Text('মুছুন', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(),
            Expanded(
              child: _notifications.isEmpty
                  ? const Center(child: Text('কোনো নতুন নোটিফিকেশন নেই।'))
                  : ListView.builder(
                      itemCount: _notifications.length,
                      itemBuilder: (_, i) {
                        final n = _notifications[i];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: n.unread ? NasmulColors.blue : Colors.grey.shade300,
                            child: const Icon(Icons.notifications, color: Colors.white, size: 18),
                          ),
                          title: Text(n.title, style: TextStyle(fontWeight: n.unread ? FontWeight.bold : FontWeight.normal)),
                          subtitle: Text('${n.desc} • ${n.time}'),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _openMessenger() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => MessengerUsersScreen(currentUser: widget.currentUser)));
  }

  void _openLanguagePicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SizedBox(
        height: 460,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('ভাষা নির্বাচন করুন (Select Language)', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                itemCount: kLanguages.length,
                itemBuilder: (_, i) {
                  final l = kLanguages[i];
                  return ListTile(
                    title: Text(l.name),
                    trailing: l.code == widget.lang.code ? const Icon(Icons.check_circle, color: NasmulColors.blue) : null,
                    onTap: () {
                      widget.onChangeLang(l);
                      Navigator.pop(ctx);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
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
    final unreadCount = _notifications.where((n) => n.unread).length;
    final pages = [
      HomeFeedScreen(
        currentUser: widget.currentUser,
        weatherText: _weatherText,
        posts: _posts,
        loading: _loadingPosts,
        serverNote: _serverNote,
        onRefresh: () async {
          await _fetchWeather();
          await _fetchPosts();
          await _fetchUsers();
        },
        onReact: _reactPostOnServer,
        onComment: _commentPostOnServer,
        onEditPost: _editPostOnServer,
        onDeletePost: _deletePostOnServer,
        onTagPost: _tagFriendOnServer,
        onDownloaded: _addDownloadedVideo,
        onNavigate: _openTab,
      ),
      SearchScreen(posts: _posts),
      CreatePostScreen(onPublish: _createPostOnServer, postBtnLabel: widget.lang.postBtn),
      const AiStudioScreen(),
      ProfileScreen(
        currentUser: widget.currentUser,
        allUsers: _allUsers,
        posts: _posts,
        downloads: _downloads,
        initialTab: _profileInitialTab,
        postBtnLabel: widget.lang.postBtn,
        logoutLabel: widget.lang.logout,
        onOpenCreatePost: () => _openTab(2),
        onUpdatePhoto: _updateProfilePhoto,
        onUpdateInfo: _updateUserInfo,
        onFriendAction: _friendAction,
        onDeletePost: _deletePostOnServer,
        onLogout: widget.onLogout,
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
                    child: const Text('Nasmul', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                  const SizedBox(width: 6),
                  const Text('নাজমুল', style: TextStyle(fontSize: 11, color: NasmulColors.textMuted)),
                  const Spacer(),
                  GestureDetector(
                    onTap: _openMessenger,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(colors: [NasmulColors.blue, NasmulColors.purple]),
                      ),
                      child: const Center(child: Text('N', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(icon: const Icon(Icons.notifications_outlined, color: Color(0xFF374151)), onPressed: _openNotificationsSheet),
                      if (unreadCount > 0)
                        Positioned(
                          right: 6,
                          top: 6,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                            child: Text('$unreadCount', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => _openTab(4),
                    child: CircleAvatar(
                      radius: 17,
                      backgroundColor: NasmulColors.blue,
                      backgroundImage: widget.currentUser.avatar.isNotEmpty ? NetworkImage(widget.currentUser.avatar) : null,
                      child: widget.currentUser.avatar.isEmpty
                          ? Text(widget.currentUser.name[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
                          : null,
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
          _navItem(0, Icons.home_rounded, widget.lang.home),
          _navItem(1, Icons.search_rounded, widget.lang.search),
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
          _navItem(3, Icons.auto_awesome, widget.lang.ai),
          _navItem(4, Icons.person_outline, widget.lang.profile),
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
                CircleAvatar(
                  radius: 24,
                  backgroundColor: NasmulColors.blue,
                  backgroundImage: widget.currentUser.avatar.isNotEmpty ? NetworkImage(widget.currentUser.avatar) : null,
                  child: widget.currentUser.avatar.isEmpty
                      ? Text(widget.currentUser.name[0], style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold))
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.currentUser.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text(widget.currentUser.handle, style: const TextStyle(fontSize: 12, color: NasmulColors.textMuted)),
                    ],
                  ),
                ),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const Divider(height: 24),
            _drawerTile(Icons.home_rounded, widget.lang.home, NasmulColors.blue, () {
              Navigator.pop(context);
              _openTab(0);
            }),
            _drawerTile(Icons.person, 'Nasmul ${widget.lang.profile}', NasmulColors.purple, () {
              Navigator.pop(context);
              _openTab(4, profileTab: 0);
            }),
            _drawerTile(Icons.people, 'বন্ধু ও রিকোয়েস্ট', NasmulColors.blue, () {
              Navigator.pop(context);
              _openTab(4, profileTab: 1);
            }),
            _drawerTile(Icons.auto_awesome, 'Nasmul ${widget.lang.ai}', NasmulColors.pink, () {
              Navigator.pop(context);
              _openTab(3);
            }),
            _drawerTile(Icons.chat_bubble_outline, 'মেসেজ ও চ্যাট (Messenger)', NasmulColors.indigo, () {
              Navigator.pop(context);
              _openMessenger();
            }),
            _drawerTile(Icons.notifications, 'নোটিফিকেশন', Colors.red, () {
              Navigator.pop(context);
              _openNotificationsSheet();
            }),
            _drawerTile(Icons.download_rounded, 'ডাউনলোড (Downloads)', Colors.teal, () {
              Navigator.pop(context);
              _openTab(4, profileTab: 2);
            }),
            _drawerTile(Icons.language, 'ভাষা পরিবর্তন (${widget.lang.name})', Colors.deepOrange, () {
              Navigator.pop(context);
              _openLanguagePicker();
            }),
            const Divider(),
            _drawerTile(Icons.logout, widget.lang.logout, Colors.red, () {
              Navigator.pop(context);
              widget.onLogout();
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

// ==========================================
// MESSENGER USERS & LIVE CHAT SCREEN
// ==========================================
class MessengerUsersScreen extends StatefulWidget {
  final AppUser currentUser;
  const MessengerUsersScreen({super.key, required this.currentUser});

  @override
  State<MessengerUsersScreen> createState() => _MessengerUsersScreenState();
}

class _MessengerUsersScreenState extends State<MessengerUsersScreen> {
  List<AppUser> _users = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    try {
      final res = await http.get(Uri.parse('$kBaseUrl/api/users/list')).timeout(const Duration(seconds: 35));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        final list = (data['users'] as List<dynamic>?) ?? [];
        if (mounted) {
          setState(() {
            _users = list
                .map((e) => AppUser.fromJson(e as Map<String, dynamic>))
                .where((u) => u.id != widget.currentUser.id)
                .toList();
            _loading = false;
          });
        }
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nasmul মেসেঞ্জার'), backgroundColor: Colors.white),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _users.isEmpty
              ? const Center(child: Text('কোনো বন্ধু পাওয়া যায়নি।'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _users.length,
                  itemBuilder: (_, i) {
                    final u = _users[i];
                    return Card(
                      color: Colors.white,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: NasmulColors.purple,
                          backgroundImage: u.avatar.isNotEmpty ? NetworkImage(u.avatar) : null,
                          child: u.avatar.isEmpty ? Text(u.name[0], style: const TextStyle(color: Colors.white)) : null,
                        ),
                        title: Text(u.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(u.handle),
                        trailing: const Icon(Icons.chat, color: NasmulColors.blue),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => MessengerChatScreen(currentUser: widget.currentUser, peer: u)),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

class MessengerChatScreen extends StatefulWidget {
  final AppUser currentUser;
  final AppUser peer;
  const MessengerChatScreen({super.key, required this.currentUser, required this.peer});

  @override
  State<MessengerChatScreen> createState() => _MessengerChatScreenState();
}

class _MessengerChatScreenState extends State<MessengerChatScreen> {
  final _ctrl = TextEditingController();
  List<MessengerMsg> _messages = [];
  List<String> _typers = [];
  Timer? _timer;

  String get _room {
    final ids = [widget.currentUser.id, widget.peer.id]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  @override
  void initState() {
    super.initState();
    _pollMessages();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      _pollMessages();
      _pollTyping();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _pollMessages() async {
    try {
      final res = await http
          .get(Uri.parse('$kBaseUrl/api/chat/poll?room=$_room&viewer_id=${widget.currentUser.id}'))
          .timeout(const Duration(seconds: 20));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        final list = (data['messages'] as List<dynamic>?) ?? [];
        if (mounted) setState(() => _messages = list.map((e) => MessengerMsg.fromJson(e as Map<String, dynamic>)).toList());
      }
    } catch (_) {}
  }

  Future<void> _pollTyping() async {
    try {
      final res = await http.get(Uri.parse('$kBaseUrl/api/chat/typing?room=$_room&viewer_id=${widget.currentUser.id}'));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        final list = (data['typers'] as List<dynamic>?) ?? [];
        if (mounted) setState(() => _typers = list.map((e) => e.toString()).toList());
      }
    } catch (_) {}
  }

  Future<void> _notifyTyping() async {
    try {
      await http.post(
        Uri.parse('$kBaseUrl/api/chat/typing'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'room': _room, 'user_id': widget.currentUser.id}),
      );
    } catch (_) {}
  }

  Future<void> _reactMsg(dynamic msgId, String emoji) async {
    try {
      final res = await http.post(
        Uri.parse('$kBaseUrl/api/chat/react'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'room': _room, 'msg_id': msgId, 'emoji': emoji}),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        final list = (data['messages'] as List<dynamic>?) ?? [];
        if (mounted) setState(() => _messages = list.map((e) => MessengerMsg.fromJson(e as Map<String, dynamic>)).toList());
      }
    } catch (_) {}
  }

  Future<void> _deleteChat() async {
    try {
      await http.post(
        Uri.parse('$kBaseUrl/api/chat/delete'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'room': _room}),
      );
      if (mounted) setState(() => _messages = []);
    } catch (_) {}
  }

  Future<void> _sendCallSignal(String type) async {
    try {
      await http.post(
        Uri.parse('$kBaseUrl/api/call/signal'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'to': widget.peer.id, 'from': widget.currentUser.id, 'fromName': widget.currentUser.name, 'type': type}),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${widget.peer.name}-কে $type রিং পাঠানো হয়েছে!')));
      }
    } catch (_) {}
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    _ctrl.clear();
    final msg = {'id': DateTime.now().millisecondsSinceEpoch, 'senderId': widget.currentUser.id, 'senderName': widget.currentUser.name, 'text': text, 'time': 'এইমাত্র'};
    setState(() => _messages.add(MessengerMsg(id: msg['id'], senderId: widget.currentUser.id, senderName: widget.currentUser.name, text: text, time: 'এইমাত্র')));
    try {
      await http.post(
        Uri.parse('$kBaseUrl/api/chat/send'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'room': _room, 'to_user': widget.peer.id, 'msg': msg}),
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.peer.name),
        backgroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.call, color: NasmulColors.blue), onPressed: () => _sendCallSignal('অডিও কল')),
          IconButton(icon: const Icon(Icons.videocam, color: NasmulColors.purple), onPressed: () => _sendCallSignal('ভিডিও কল')),
          IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: _deleteChat),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (_, i) {
                final m = _messages[i];
                final isMe = m.senderId == widget.currentUser.id;
                return GestureDetector(
                  onLongPress: () {
                    showModalBottomSheet(
                      context: context,
                      builder: (ctx) => Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: ['👍', '❤️', '😂', '😮'].map((e) {
                            return InkWell(
                              onTap: () {
                                _reactMsg(m.id, e);
                                Navigator.pop(ctx);
                              },
                              child: Text(e, style: const TextStyle(fontSize: 28)),
                            );
                          }).toList(),
                        ),
                      ),
                    );
                  },
                  child: Align(
                    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(color: isMe ? NasmulColors.blue : Colors.white, borderRadius: BorderRadius.circular(16)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(m.text, style: TextStyle(color: isMe ? Colors.white : NasmulColors.textDark)),
                          if (m.reaction.isNotEmpty) Text(m.reaction, style: const TextStyle(fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_typers.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Align(alignment: Alignment.centerLeft, child: Text('${_typers.join(", ")} লিখছেন...', style: const TextStyle(fontSize: 12, color: NasmulColors.textMuted))),
            ),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    onChanged: (_) => _notifyTyping(),
                    decoration: const InputDecoration(hintText: 'মেসেজ লিখুন...', border: InputBorder.none),
                  ),
                ),
                IconButton(icon: const Icon(Icons.send, color: NasmulColors.blue), onPressed: _send),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// HOME FEED SCREEN
// ==========================================
class HomeFeedScreen extends StatefulWidget {
  final AppUser currentUser;
  final String weatherText;
  final List<FeedPost> posts;
  final bool loading;
  final String? serverNote;
  final Future<void> Function() onRefresh;
  final Future<void> Function(FeedPost) onReact;
  final Future<void> Function(FeedPost, String) onComment;
  final Future<void> Function(FeedPost, String, String) onEditPost;
  final Future<void> Function(FeedPost) onDeletePost;
  final Future<void> Function(FeedPost, String) onTagPost;
  final Function(DownloadedVideo) onDownloaded;
  final Function(int, {int profileTab}) onNavigate;

  const HomeFeedScreen({
    super.key,
    required this.currentUser,
    required this.weatherText,
    required this.posts,
    required this.loading,
    required this.serverNote,
    required this.onRefresh,
    required this.onReact,
    required this.onComment,
    required this.onEditPost,
    required this.onDeletePost,
    required this.onTagPost,
    required this.onDownloaded,
    required this.onNavigate,
  });

  @override
  State<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends State<HomeFeedScreen> {
  final Map<String, double> _downloadProgress = {};

  Future<void> _downloadMedia(FeedPost post) async {
    if (post.mediaUrl == null) return;
    final key = post.id.toString();
    try {
      final dir = await getApplicationDocumentsDirectory();
      final savePath = '${dir.path}/nasmul_$key.mp4';
      setState(() => _downloadProgress[key] = 0.01);

      await Dio().download(
        post.mediaUrl!,
        savePath,
        onReceiveProgress: (received, total) {
          if (total > 0) setState(() => _downloadProgress[key] = received / total);
        },
      );

      setState(() => _downloadProgress.remove(key));
      widget.onDownloaded(DownloadedVideo(title: post.title, filePath: savePath));
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ডাউনলোড সম্পন্ন হয়েছে! প্রোফাইলের ডাউনলোড ট্যাবে দেখুন।')));
    } catch (_) {
      setState(() => _downloadProgress.remove(key));
    }
  }

  void _openEditDialog(FeedPost post) {
    final tCtrl = TextEditingController(text: post.title);
    final bCtrl = TextEditingController(text: post.body);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('পোস্ট এডিট করুন'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: tCtrl, decoration: const InputDecoration(labelText: 'শিরোনাম')),
            TextField(controller: bCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'বিবরণ')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('বাতিল')),
          ElevatedButton(onPressed: () { widget.onEditPost(post, tCtrl.text.trim(), bCtrl.text.trim()); Navigator.pop(ctx); }, child: const Text('সেভ করুন')),
        ],
      ),
    );
  }

  void _openTagDialog(FeedPost post) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('বন্ধু ট্যাগ করুন'),
        content: TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'বন্ধুর নাম লিখুন...')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('বাতিল')),
          ElevatedButton(onPressed: () { if (ctrl.text.trim().isNotEmpty) widget.onTagPost(post, ctrl.text.trim()); Navigator.pop(ctx); }, child: const Text('ট্যাগ করুন')),
        ],
      ),
    );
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
                IconButton(icon: const Icon(Icons.send, color: NasmulColors.blue), onPressed: () { if (controller.text.trim().isNotEmpty) { widget.onComment(post, controller.text.trim()); Navigator.pop(ctx); } }),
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
    final videoPosts = widget.posts.where((p) => p.mediaUrl != null && p.mediaType == 'video').toList();
    final shortPosts = widget.posts.where((p) => p.category == 'শর্ট' && p.mediaUrl != null).toList();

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
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('লাইভ আপডেট', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    const Text('ঢাকা, বাংলাদেশ', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
                    Text(widget.weatherText, style: const TextStyle(color: Colors.white, fontSize: 13)),
                  ],
                ),
                const Icon(Icons.wb_sunny_rounded, color: Colors.amberAccent, size: 32),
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
                        ElevatedButton(
                          onPressed: () => widget.onNavigate(1),
                          style: ElevatedButton.styleFrom(backgroundColor: NasmulColors.blue, foregroundColor: Colors.white, shape: const StadiumBorder()),
                          child: const Text('খুঁজুন'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    alignment: WrapAlignment.center,
                    children: [
                      _searchChip('📰 খবর'),
                      _searchChip('🎬 ভিডিও'),
                      _searchChip('🎵 কবিতা ও গান'),
                      _searchChip('💻 প্রযুক্তি'),
                      ActionChip(
                        label: const Text('🌐 অনুবাদ (Translate)', style: TextStyle(color: Color(0xFF1D4ED8), fontSize: 11)),
                        backgroundColor: const Color(0xFFEFF6FF),
                        onPressed: () => widget.onNavigate(1),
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
            child: ListTile(
              onTap: () => widget.onNavigate(2),
              leading: CircleAvatar(
                backgroundColor: NasmulColors.blue,
                backgroundImage: widget.currentUser.avatar.isNotEmpty ? NetworkImage(widget.currentUser.avatar) : null,
                child: widget.currentUser.avatar.isEmpty ? const Icon(Icons.person, color: Colors.white) : null,
              ),
              title: const Text('ছবি, ভিডিও, গান, কবিতা বা স্ট্যাটাস পোস্ট করুন...', style: TextStyle(fontSize: 13, color: NasmulColors.textMuted)),
              trailing: const Icon(Icons.video_library, color: NasmulColors.purple),
            ),
          ),
          const SizedBox(height: 12),
          if (widget.loading)
            const Card(
              color: Colors.white,
              child: Padding(padding: EdgeInsets.all(24), child: Column(children: [CircularProgressIndicator(), SizedBox(height: 12), Text('nasmul.onrender.com থেকে লাইভ পোস্ট লোড হচ্ছে...')])),
            ),
          if (widget.serverNote != null)
            Card(color: Colors.amber.shade50, child: ListTile(title: Text(widget.serverNote!), trailing: IconButton(icon: const Icon(Icons.refresh), onPressed: widget.onRefresh))),
          ...widget.posts.map((post) => _buildPostCard(post)),
          if (videoPosts.isNotEmpty) ...[
            Card(
              color: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(children: [Icon(Icons.play_circle_fill, color: NasmulColors.blue), SizedBox(width: 8), Expanded(child: Text('আপনার জন্য প্রস্তাবিত ভিডিও (Recommended)', style: TextStyle(fontWeight: FontWeight.bold)))]),
                    const SizedBox(height: 10),
                    InlineVideoPlayer(videoUrl: videoPosts.first.mediaUrl!),
                    const SizedBox(height: 6),
                    Text(videoPosts.first.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (shortPosts.isNotEmpty)
            Card(
              color: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(children: [Icon(Icons.bolt, color: Colors.red), SizedBox(width: 6), Text('শর্ট ভিডিও (Shorts)', style: TextStyle(fontWeight: FontWeight.bold))]),
                    const SizedBox(height: 10),
                    Center(
                      child: SizedBox(
                        width: 220,
                        child: Column(
                          children: [
                            InlineVideoPlayer(videoUrl: shortPosts.first.mediaUrl!),
                            const SizedBox(height: 6),
                            Text(shortPosts.first.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _searchChip(String label) {
    return ActionChip(
      label: Text(label, style: const TextStyle(fontSize: 11)),
      backgroundColor: const Color(0xFFF3F4F6),
      onPressed: () => widget.onNavigate(1),
    );
  }

  Widget _buildPostCard(FeedPost post) {
    final key = post.id.toString();
    final progress = _downloadProgress[key];
    final isMine = post.authorId == widget.currentUser.id;
    final isVideo = post.mediaUrl != null && (post.mediaType == 'video' || post.mediaType == 'audio');
    final isImage = post.mediaUrl != null && post.mediaType == 'image';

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
                      Text(post.tagged.isEmpty ? post.author : '${post.author} (সাথে ${post.tagged.join(", ")})', style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('${post.category} • ${post.timeAndViews}', style: const TextStyle(fontSize: 11, color: NasmulColors.textMuted)),
                    ],
                  ),
                ),
                if (isMine)
                  PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'edit') _openEditDialog(post);
                      if (v == 'tag') _openTagDialog(post);
                      if (v == 'delete') widget.onDeletePost(post);
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('এডিট করুন')),
                      PopupMenuItem(value: 'tag', child: Text('বন্ধু ট্যাগ করুন')),
                      PopupMenuItem(value: 'delete', child: Text('ডিলিট করুন', style: TextStyle(color: Colors.red))),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (post.title.isNotEmpty) Text(post.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            if (post.body.isNotEmpty) Text(post.body, style: const TextStyle(fontSize: 14)),
            if (isImage) ...[const SizedBox(height: 10), ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network(post.mediaUrl!, fit: BoxFit.cover))],
            if (isVideo) ...[const SizedBox(height: 10), InlineVideoPlayer(videoUrl: post.mediaUrl!)],
            if (progress != null) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(value: progress),
              Text('ডাউনলোড হচ্ছে: ${(progress * 100).toStringAsFixed(0)}%', style: const TextStyle(fontSize: 12)),
            ],
            const SizedBox(height: 8),
            Text('👍❤️😂 ${post.likes} রিঅ্যাক্ট • ${post.comments.length}টি কমেন্ট', style: const TextStyle(fontSize: 12, color: NasmulColors.textMuted)),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                TextButton.icon(
                  onPressed: () => widget.onReact(post),
                  icon: Icon(post.isLiked ? Icons.thumb_up : Icons.thumb_up_outlined, size: 18, color: post.isLiked ? NasmulColors.blue : NasmulColors.textMuted),
                  label: Text('লাইক', style: TextStyle(fontSize: 12, color: post.isLiked ? NasmulColors.blue : NasmulColors.textDark)),
                ),
                TextButton.icon(
                  onPressed: () => _openCommentSheet(post),
                  icon: const Icon(Icons.comment_outlined, size: 18, color: NasmulColors.textMuted),
                  label: Text('কমেন্ট (${post.comments.length})', style: const TextStyle(fontSize: 12, color: NasmulColors.textDark)),
                ),
                if (isVideo)
                  TextButton.icon(
                    onPressed: progress == null ? () => _downloadMedia(post) : null,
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
          AspectRatio(aspectRatio: _controller.value.aspectRatio > 0 ? _controller.value.aspectRatio : 16 / 9, child: VideoPlayer(_controller)),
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
  String _selectedCat = 'সব';
  String? _aiResult;
  bool _searchingAi = false;

  Future<void> _searchWithAi({String? overrideQuery}) async {
    final q = (overrideQuery ?? _controller.text).trim();
    if (q.isEmpty) return;
    setState(() {
      _searchingAi = true;
      _aiResult = null;
    });
    try {
      final res = await http
          .post(Uri.parse('$kBaseUrl/api/search'), headers: {'Content-Type': 'application/json'}, body: jsonEncode({'query': q}))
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
    final filtered = widget.posts.where((p) {
      final matchQuery = p.title.toLowerCase().contains(_query.toLowerCase()) || p.body.toLowerCase().contains(_query.toLowerCase());
      final matchCat = _selectedCat == 'সব' || p.category == _selectedCat;
      return matchQuery && matchCat;
    }).toList();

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
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ...['সব', 'সাধারণ', 'ভিডিও', 'শর্ট', 'গান'].map((c) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(c),
                      selected: _selectedCat == c,
                      onSelected: (_) => setState(() => _selectedCat = c),
                    ),
                  )),
              ActionChip(
                label: const Text('🌐 বাংলায় অনুবাদ করুন'),
                backgroundColor: const Color(0xFFEFF6FF),
                onPressed: () {
                  if (_controller.text.trim().isNotEmpty) {
                    _searchWithAi(overrideQuery: 'এটি শুদ্ধ বাংলা ও ইংরেজিতে অনুবাদ করে দাও: ${_controller.text.trim()}');
                  }
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (_searchingAi) const Center(child: CircularProgressIndicator()),
        if (_aiResult != null) Card(color: const Color(0xFFEFF6FF), child: Padding(padding: const EdgeInsets.all(14), child: Text(_aiResult!))),
        ...filtered.map((p) => Card(color: Colors.white, child: ListTile(title: Text(p.title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(p.body)))),
      ],
    );
  }
}

class CreatePostScreen extends StatefulWidget {
  final Future<void> Function(String, String, String, String?, String?) onPublish;
  final String postBtnLabel;
  const CreatePostScreen({super.key, required this.onPublish, required this.postBtnLabel});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _mediaController = TextEditingController();
  String _category = 'সাধারণ';
  String _mediaType = 'video';
  bool _posting = false;

  Future<void> _pickAndUpload({required bool isVideo}) async {
    final picker = ImagePicker();
    final picked = isVideo
        ? await picker.pickVideo(source: ImageSource.gallery)
        : await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked == null) return;
    setState(() => _posting = true);
    final url = await uploadFileToServer(File(picked.path));
    setState(() {
      _posting = false;
      if (url != null) {
        _mediaController.text = url;
        _mediaType = isVideo ? 'video' : 'image';
        _category = isVideo ? 'ভিডিও' : 'সাধারণ';
      }
    });
  }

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
          items: ['সাধারণ', 'ভিডিও', 'শর্ট', 'গান'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
          onChanged: (v) => setState(() => _category = v!),
        ),
        const SizedBox(height: 12),
        TextField(controller: _titleController, decoration: const InputDecoration(filled: true, fillColor: Colors.white, hintText: 'পোস্টের শিরোনাম', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(controller: _bodyController, maxLines: 3, decoration: const InputDecoration(filled: true, fillColor: Colors.white, hintText: 'ছবি, ভিডিও, গান, কবিতা বা স্ট্যাটাস লিখুন...', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: OutlinedButton.icon(onPressed: _posting ? null : () => _pickAndUpload(isVideo: false), icon: const Icon(Icons.image, color: Colors.green), label: const Text('গ্যালারি ছবি'))),
            const SizedBox(width: 8),
            Expanded(child: OutlinedButton.icon(onPressed: _posting ? null : () => _pickAndUpload(isVideo: true), icon: const Icon(Icons.video_library, color: NasmulColors.purple), label: const Text('গ্যালারি ভিডিও'))),
          ],
        ),
        const SizedBox(height: 10),
        TextField(controller: _mediaController, decoration: const InputDecoration(filled: true, fillColor: Colors.white, hintText: 'মিডিয়া লিংক (.mp4 / .mp3 / ছবি) — ঐচ্ছিক', border: OutlineInputBorder())),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _posting
              ? null
              : () async {
                  if (_bodyController.text.trim().isNotEmpty || _mediaController.text.trim().isNotEmpty) {
                    setState(() => _posting = true);
                    await widget.onPublish(
                      _titleController.text.trim().isEmpty ? 'নতুন পোস্ট' : _titleController.text.trim(),
                      _bodyController.text.trim(),
                      _category,
                      _mediaController.text,
                      _category == 'গান' ? 'audio' : _mediaType,
                    );
                    if (mounted) setState(() => _posting = false);
                  }
                },
          style: ElevatedButton.styleFrom(backgroundColor: NasmulColors.blue, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
          child: Text(_posting ? 'আপলোড/পোস্ট হচ্ছে...' : widget.postBtnLabel, style: const TextStyle(fontSize: 16)),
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
    const ChatMessage(role: 'ai', text: 'আসসালামু আলাইকুম! আমি Nasmul AI। যেকোনো প্রশ্ন, গান, কবিতা, অঙ্ক বা ছবি এডিটের নির্দেশ দিন।'),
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
          .post(Uri.parse('$kBaseUrl/ask'), headers: {'Content-Type': 'application/json'}, body: jsonEncode({'message': text}))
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

  Future<void> _editImageWithAi() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked == null) return;
    final prompt = _controller.text.trim().isEmpty ? 'Enhance this image cleanly' : _controller.text.trim();
    _controller.clear();
    setState(() {
      _chat.add(ChatMessage(role: 'user', text: 'ছবি এডিট: $prompt'));
      _sending = true;
    });
    try {
      final req = http.MultipartRequest('POST', Uri.parse('$kBaseUrl/api/ai/edit-image'));
      req.fields['prompt'] = prompt;
      req.files.add(await http.MultipartFile.fromPath('file', picked.path));
      final streamed = await req.send().timeout(const Duration(seconds: 60));
      final res = await http.Response.fromStream(streamed);
      final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      if (data['ok'] == true && data['data_url'] != null) {
        final raw = data['data_url'].toString().split(',').last;
        setState(() {
          _chat.add(ChatMessage(role: 'ai', text: 'আপনার ছবিটি এডিট করা হয়েছে:', imageBytes: base64Decode(raw)));
          _sending = false;
        });
      } else {
        setState(() {
          _chat.add(ChatMessage(role: 'ai', text: (data['error'] ?? 'ছবি এডিট করা যায়নি।').toString()));
          _sending = false;
        });
      }
    } catch (_) {
      setState(() {
        _chat.add(const ChatMessage(role: 'ai', text: 'ছবি এডিটে সমস্যা হয়েছে।'));
        _sending = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: const LinearGradient(colors: [NasmulColors.purple, NasmulColors.pink])),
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
              _aiPill('ছোটদের জন্য একটি কার্টুন গল্প লিখো', 'কার্টুন ভিডিও স্ক্রিপ্ট', Colors.indigo.shade50, NasmulColors.indigo),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ActionChip(
                  label: const Text('ছবি এডিট ও ডাউনলোড', style: TextStyle(color: NasmulColors.blue, fontSize: 12, fontWeight: FontWeight.w600)),
                  backgroundColor: Colors.blue.shade50,
                  onPressed: _editImageWithAi,
                ),
              ),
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
                return const Align(alignment: Alignment.centerLeft, child: Padding(padding: EdgeInsets.all(8), child: Text('Nasmul AI কাজ করছে...')));
              }
              final isAi = _chat[i].role == 'ai';
              return Align(
                alignment: isAi ? Alignment.centerLeft : Alignment.centerRight,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  constraints: const BoxConstraints(maxWidth: 300),
                  decoration: BoxDecoration(color: isAi ? const Color(0xFFF3E8FF) : const Color(0xFFDBEAFE), borderRadius: BorderRadius.circular(16)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_chat[i].text),
                      if (_chat[i].imageBytes != null) ...[
                        const SizedBox(height: 8),
                        ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.memory(_chat[i].imageBytes!)),
                      ],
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
              IconButton(icon: const Icon(Icons.image, color: NasmulColors.blue), onPressed: _editImageWithAi),
              Expanded(child: TextField(controller: _controller, decoration: const InputDecoration(hintText: 'Nasmul AI-কে প্রশ্ন করুন...', border: InputBorder.none))),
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
  final AppUser currentUser;
  final List<AppUser> allUsers;
  final List<FeedPost> posts;
  final List<DownloadedVideo> downloads;
  final int initialTab;
  final String postBtnLabel;
  final String logoutLabel;
  final VoidCallback onOpenCreatePost;
  final Future<void> Function({required bool isCover}) onUpdatePhoto;
  final Future<void> Function(Map<String, dynamic>) onUpdateInfo;
  final Future<void> Function(String, String) onFriendAction;
  final Future<void> Function(FeedPost) onDeletePost;
  final VoidCallback onLogout;

  const ProfileScreen({
    super.key,
    required this.currentUser,
    required this.allUsers,
    required this.posts,
    required this.downloads,
    required this.initialTab,
    required this.postBtnLabel,
    required this.logoutLabel,
    required this.onOpenCreatePost,
    required this.onUpdatePhoto,
    required this.onUpdateInfo,
    required this.onFriendAction,
    required this.onDeletePost,
    required this.onLogout,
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

  void _openEditProfileDialog() {
    final nameCtrl = TextEditingController(text: widget.currentUser.name);
    final bioCtrl = TextEditingController(text: widget.currentUser.bio);
    final workCtrl = TextEditingController(text: widget.currentUser.work);
    final eduCtrl = TextEditingController(text: widget.currentUser.education);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('প্রোফাইল তথ্য এডিট'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'নাম')),
              TextField(controller: bioCtrl, decoration: const InputDecoration(labelText: 'বায়ো')),
              TextField(controller: workCtrl, decoration: const InputDecoration(labelText: 'পেশা / কাজ')),
              TextField(controller: eduCtrl, decoration: const InputDecoration(labelText: 'শিক্ষা / ঠিকানা')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('বাতিল')),
          ElevatedButton(
            onPressed: () {
              widget.onUpdateInfo({
                'name': nameCtrl.text.trim(),
                'bio': bioCtrl.text.trim(),
                'work': workCtrl.text.trim(),
                'education': eduCtrl.text.trim(),
              });
              Navigator.pop(ctx);
            },
            child: const Text('সেভ করুন'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final myPosts = widget.posts.where((p) => p.authorId == widget.currentUser.id).toList();
    final others = widget.allUsers.where((u) => u.id != widget.currentUser.id).toList();

    return ListView(
      children: [
        Container(
          height: 150,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [NasmulColors.blue, NasmulColors.purple]),
            image: widget.currentUser.cover.isNotEmpty ? DecorationImage(image: NetworkImage(widget.currentUser.cover), fit: BoxFit.cover) : null,
          ),
          child: Stack(
            children: [
              Positioned(
                right: 12,
                bottom: 12,
                child: ElevatedButton.icon(
                  onPressed: () => widget.onUpdatePhoto(isCover: true),
                  icon: const Icon(Icons.camera_alt, size: 14),
                  label: const Text('কভার ছবি বদলান', style: TextStyle(fontSize: 11)),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.black87, foregroundColor: Colors.white),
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
                  GestureDetector(
                    onTap: () => widget.onUpdatePhoto(isCover: false),
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: NasmulColors.blue,
                          backgroundImage: widget.currentUser.avatar.isNotEmpty ? NetworkImage(widget.currentUser.avatar) : null,
                          child: widget.currentUser.avatar.isEmpty ? Text(widget.currentUser.name[0], style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)) : null,
                        ),
                        const Positioned(
                          right: 0,
                          bottom: 0,
                          child: CircleAvatar(radius: 12, backgroundColor: Colors.black87, child: Icon(Icons.camera_alt, size: 12, color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                  Wrap(
                    spacing: 6,
                    children: [
                      ElevatedButton(onPressed: widget.onOpenCreatePost, style: ElevatedButton.styleFrom(backgroundColor: NasmulColors.blue, foregroundColor: Colors.white), child: Text(widget.postBtnLabel)),
                      OutlinedButton(onPressed: _openEditProfileDialog, child: const Text('এডিট')),
                      OutlinedButton(onPressed: widget.onLogout, child: Text(widget.logoutLabel)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(widget.currentUser.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text(widget.currentUser.handle, style: const TextStyle(color: NasmulColors.textMuted)),
              if (widget.currentUser.bio.isNotEmpty) ...[const SizedBox(height: 6), Text(widget.currentUser.bio)],
              if (widget.currentUser.work.isNotEmpty || widget.currentUser.education.isNotEmpty)
                Text('💼 ${widget.currentUser.work} • 🎓 ${widget.currentUser.education}', style: const TextStyle(fontSize: 13, color: NasmulColors.textMuted)),
              Text('মোট বন্ধু: ${widget.currentUser.friends.length} জন', style: const TextStyle(fontWeight: FontWeight.bold, color: NasmulColors.blue)),
              const SizedBox(height: 14),
              Row(
                children: [
                  _profileTabButton(0, 'আমার পোস্ট'),
                  const SizedBox(width: 8),
                  _profileTabButton(1, 'বন্ধু (${widget.currentUser.requests.length})'),
                  const SizedBox(width: 8),
                  _profileTabButton(2, 'ডাউনলোড (${widget.downloads.length})'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (_tab == 0)
          ...myPosts.map((p) => Card(
                color: Colors.white,
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  title: Text(p.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(p.body),
                  trailing: IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () => widget.onDeletePost(p)),
                ),
              )),
        if (_tab == 1)
          ...others.map((u) {
            final isFriend = widget.currentUser.friends.contains(u.id);
            final hasIncoming = widget.currentUser.requests.contains(u.id);
            final hasSent = u.requests.contains(widget.currentUser.id);
            return Card(
              color: Colors.white,
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: NasmulColors.blue,
                  backgroundImage: u.avatar.isNotEmpty ? NetworkImage(u.avatar) : null,
                  child: u.avatar.isEmpty ? Text(u.name[0], style: const TextStyle(color: Colors.white)) : null,
                ),
                title: Text(u.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(u.handle),
                trailing: isFriend
                    ? const Chip(label: Text('বন্ধু ✓'))
                    : hasIncoming
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ElevatedButton(onPressed: () => widget.onFriendAction('accept', u.id), style: ElevatedButton.styleFrom(backgroundColor: NasmulColors.blue, foregroundColor: Colors.white), child: const Text('Accept', style: TextStyle(fontSize: 12))),
                              const SizedBox(width: 4),
                              TextButton(onPressed: () => widget.onFriendAction('reject', u.id), child: const Text('মুছুন', style: TextStyle(color: Colors.red, fontSize: 12))),
                            ],
                          )
                        : hasSent
                            ? const Chip(label: Text('পাঠানো হয়েছে'))
                            : ElevatedButton(onPressed: () => widget.onFriendAction('request', u.id), child: const Text('রিকোয়েস্ট পাঠান', style: TextStyle(fontSize: 12))),
              ),
            );
          }),
        if (_tab == 2 && widget.downloads.isEmpty)
          const Padding(padding: EdgeInsets.all(20), child: Center(child: Text('এখনো কোনো ভিডিও ডাউনলোড করা হয়নি।'))),
        if (_tab == 2 && widget.downloads.isNotEmpty)
          ...widget.downloads.map((d) => Card(
                color: Colors.white,
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text(d.title, style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 8), InlineVideoPlayer(filePath: d.filePath)],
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
          decoration: BoxDecoration(color: active ? const Color(0xFFEFF6FF) : const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(10)),
          child: Center(child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: active ? const Color(0xFF1D4ED8) : NasmulColors.textDark))),
        ),
      ),
    );
  }
}
