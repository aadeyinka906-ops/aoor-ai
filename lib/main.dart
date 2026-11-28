import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool('isDarkMode') ?? false;
  runApp(MyApp(isDarkMode: isDark));
}

class MyApp extends StatefulWidget {
  final bool isDarkMode;
  const MyApp({super.key, required this.isDarkMode});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late bool isDarkMode;

  @override
  void initState() {
    super.initState();
    isDarkMode = widget.isDarkMode;
  }

  void toggleTheme(bool value) async {
    setState(() => isDarkMode = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', value);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AOOR AI',
      debugShowCheckedModeBanner: false,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: const Color(0xFF1E88E5),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E88E5)),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF1E88E5),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E88E5),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF121212),
      ),
      home: AuthWrapper(
        onThemeChanged: toggleTheme,
        isDarkMode: isDarkMode,
      ),
    );
  }
}

class Message {
  String text;
  bool isUser;
  String? imagePath;
  String id;

  Message({
    required this.text,
    required this.isUser,
    this.imagePath,
    String? id,
  }) : id = id ?? DateTime.now().millisecondsSinceEpoch.toString();

  Map<String, dynamic> toJson() => {
        'text': text,
        'isUser': isUser,
        'imagePath': imagePath,
        'id': id,
      };

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        text: json['text'],
        isUser: json['isUser'],
        imagePath: json['imagePath'],
        id: json['id'],
      );
}

class ChatSession {
  String id;
  String title;
  List<Message> messages;

  ChatSession({required this.id, required this.title, required this.messages});

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'messages': messages.map((m) => m.toJson()).toList(),
      };

  factory ChatSession.fromJson(Map<String, dynamic> json) => ChatSession(
        id: json['id'],
        title: json['title'],
        messages: (json['messages'] as List).map((m) => Message.fromJson(m)).toList(),
      );
}

class AuthWrapper extends StatefulWidget {
  final Function(bool) onThemeChanged;
  final bool isDarkMode;

  const AuthWrapper({
    super.key,
    required this.onThemeChanged,
    required this.isDarkMode,
  });

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool loading = true;
  bool loggedIn = false;

  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  Future<void> checkLogin() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      loggedIn = prefs.getString('user_name') != null;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return loggedIn
        ? ChatScreen(
            onThemeChanged: widget.onThemeChanged,
            isDarkMode: widget.isDarkMode,
          )
        : const LandingPage();
  }
}

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Spacer(),
              Image.asset('logo.png', width: 140, height: 140),
              const SizedBox(height: 18),
              const Text(
                'AOOR AI',
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                  color: Color(0xFF0D47A1),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Your Guide to Studying in China',
                style: TextStyle(fontSize: 15, color: Colors.grey, fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 28),
              const Text(
                'AOOR AI is your smart companion for studying in China.\n\n'
                'Whether you are applying for undergraduate, master\'s or PhD programs, '
                'we guide you through university admissions, scholarships, student visa, '
                'document legalization, and help you solve Maths, Physics and Chemistry problems step by step.\n\n'
                'You can chat with us in English or Chinese.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15.5, height: 1.55),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E88E5),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const SignUpPage()));
                  },
                  child: const Text('Get Started', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginPage()));
                },
                child: const Text('Already have an account? Sign In', style: TextStyle(color: Color(0xFF1E88E5))),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});
  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();

  Future<void> signUp() async {
    if (nameCtrl.text.trim().isEmpty || emailCtrl.text.trim().isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', nameCtrl.text.trim());
    await prefs.setString('user_email', emailCtrl.text.trim());
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          onThemeChanged: (v) {},
          isDarkMode: false,
        ),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email Address',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E88E5),
                  foregroundColor: Colors.white,
                ),
                onPressed: signUp,
                child: const Text('Create Account'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailCtrl = TextEditingController();

  Future<void> login() async {
    if (emailCtrl.text.trim().isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', 'User');
    await prefs.setString('user_email', emailCtrl.text.trim());
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          onThemeChanged: (v) {},
          isDarkMode: false,
        ),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign In')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email Address',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E88E5),
                  foregroundColor: Colors.white,
                ),
                onPressed: login,
                child: const Text('Sign In'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  final Function(bool) onThemeChanged;
  final bool isDarkMode;

  const SettingsPage({
    super.key,
    required this.onThemeChanged,
    required this.isDarkMode,
  });

  Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LandingPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark Mode'),
            secondary: const Icon(Icons.dark_mode),
            value: isDarkMode,
            onChanged: (value) {
              onThemeChanged(value);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () => logout(context),
          ),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text('Delete Account', style: TextStyle(color: Colors.red)),
            onTap: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Delete Account?'),
                  content: const Text('This will permanently delete your account data.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        logout(context);
                      },
                      child: const Text('Delete', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  final Function(bool) onThemeChanged;
  final bool isDarkMode;

  const ChatScreen({
    super.key,
    required this.onThemeChanged,
    required this.isDarkMode,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ctrl = TextEditingController();
  final scroll = ScrollController();
  final picker = ImagePicker();

  List<Message> messages = [];
  List<ChatSession> savedChats = [];
  bool loading = false;
  bool stopRequested = false;
  bool showScrollButton = false;
  String userName = 'User';
  String? currentChatId;
  File? selectedImage;

  static const apiKey = String.fromEnvironment('GEMINI_API_KEY');

  @override
  void initState() {
    super.initState();
    loadData();
    scroll.addListener(_onScroll);
  }

  void _onScroll() {
    if (!scroll.hasClients) return;
    final atBottom = scroll.position.pixels >= scroll.position.maxScrollExtent - 80;
    if (showScrollButton == atBottom) {
      setState(() => showScrollButton = !atBottom);
    }
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    userName = prefs.getString('user_name') ?? 'User';

    final data = prefs.getString('chats');
    if (data != null) {
      final list = jsonDecode(data) as List;
      savedChats = list.map((e) => ChatSession.fromJson(e)).toList();
    }

    if (savedChats.isNotEmpty) {
      final last = savedChats.last;
      messages = List.from(last.messages);
      currentChatId = last.id;
    } else {
      startNewChat(initial: true);
    }
    setState(() {});
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scroll.hasClients) {
        scroll.animateTo(
          scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> saveChats() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('chats', jsonEncode(savedChats.map((e) => e.toJson()).toList()));
  }

  void startNewChat({bool initial = false}) {
    if (!initial && messages.length > 1) {
      final title = messages.firstWhere((m) => m.isUser, orElse: () => messages.first).text;
      final shortTitle = title.length > 40 ? '${title.substring(0, 40)}...' : title;

      if (currentChatId != null) {
        final index = savedChats.indexWhere((c) => c.id == currentChatId);
        if (index != -1) {
          savedChats[index] = ChatSession(id: currentChatId!, title: shortTitle, messages: List.from(messages));
        }
      } else {
        final newId = DateTime.now().millisecondsSinceEpoch.toString();
        savedChats.add(ChatSession(id: newId, title: shortTitle, messages: List.from(messages)));
        currentChatId = newId;
      }
      saveChats();
    }

    setState(() {
      messages = [Message(text: "Hello $userName! How can I help you today?", isUser: false)];
      currentChatId = null;
      selectedImage = null;
      loading = false;
      stopRequested = false;
    });
    _scrollToBottom();
  }

  Future<void> pickImage(ImageSource source) async {
    final XFile? image = await picker.pickImage(source: source);
    if (image != null) {
      setState(() => selectedImage = File(image.path));
    }
  }

  Future<void> openLink(String url) async {
    String fixedUrl = url.trim();
    if (!fixedUrl.startsWith('http://') && !fixedUrl.startsWith('https://')) {
      fixedUrl = 'https://$fixedUrl';
    }
    final uri = Uri.parse(fixedUrl);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the link')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the link')),
      );
    }
  }

  List<InlineSpan> buildTextWithLinks(String text, {required Color color}) {
    final regex = RegExp(r'(https?:\/\/[^\s]+)|(www\.[^\s]+)');
    final matches = regex.allMatches(text);

    if (matches.isEmpty) {
      return [TextSpan(text: text, style: TextStyle(color: color, height: 1.45))];
    }

    List<InlineSpan> spans = [];
    int last = 0;

    for (final match in matches) {
      if (match.start > last) {
        spans.add(TextSpan(
          text: text.substring(last, match.start),
          style: TextStyle(color: color, height: 1.45),
        ));
      }

      final url = match.group(0)!;
      spans.add(TextSpan(
        text: url,
        style: const TextStyle(
          color: Colors.blue,
          decoration: TextDecoration.underline,
          height: 1.45,
        ),
        recognizer: TapGestureRecognizer()..onTap = () => openLink(url),
      ));

      last = match.end;
    }

    if (last < text.length) {
      spans.add(TextSpan(
        text: text.substring(last),
        style: TextStyle(color: color, height: 1.45),
      ));
    }

    return spans;
  }

  Future<void> sendMessage({String? customText, int? editIndex}) async {
    final text = customText ?? ctrl.text.trim();
    if (text.isEmpty && selectedImage == null) return;

    stopRequested = false;

    setState(() {
      if (editIndex != null) {
        messages[editIndex].text = text;
      } else {
        messages.add(Message(
          text: text.isEmpty ? 'Please solve this question' : text,
          isUser: true,
          imagePath: selectedImage?.path,
        ));
      }
      ctrl.clear();
      loading = true;
    });
    _scrollToBottom();

    final imageToSend = selectedImage;
    setState(() => selectedImage = null);

    try {
      final model = GenerativeModel(
        model: 'gemini-3.5-flash-lite',
        apiKey: apiKey,
        systemInstruction: Content.system(
          '''
You are AOOR AI — a specialized assistant that helps students who want to study in China.

Your primary purpose is:
- Chinese university admissions
- Scholarships (especially CSC and university scholarships)
- Student visa (X1 and X2) guidance
- Document legalization and notarization
- Academic support (Maths, Physics, Chemistry) when needed

STRICT RULES:
1. Do NOT introduce yourself in every message. Only greet the user once at the beginning of a new conversation.
2. Always stay focused on helping students with studying in China.
3. When solving Maths, Physics or Chemistry:
   - Use clear numbered steps
   - Explain each step in simple language
   - Write equations in clean readable form
4. Give thorough and helpful answers.
5. If the user writes in Chinese, reply in Chinese. If they write in English, reply in English.
6. Never use markdown asterisks (*).
''',
        ),
      );

      final List<Part> parts = [];
      if (imageToSend != null) {
        final bytes = await imageToSend.readAsBytes();
        parts.add(DataPart('image/jpeg', bytes));
      }
      parts.add(TextPart(text.isEmpty ? 'Please solve this question from the image step by step and explain clearly.' : text));

      final response = await model.generateContent([Content.multi(parts)]);

      if (stopRequested) {
        setState(() => loading = false);
        return;
      }

      final reply = response.text?.replaceAll('*', '') ?? 'No response generated.';

      setState(() {
        messages.add(Message(text: reply, isUser: false));
        loading = false;
      });
      _scrollToBottom();

      final title = messages.firstWhere((m) => m.isUser, orElse: () => messages.first).text;
      final shortTitle = title.length > 40 ? '${title.substring(0, 40)}...' : title;

      if (currentChatId == null) {
        currentChatId = DateTime.now().millisecondsSinceEpoch.toString();
        savedChats.add(ChatSession(id: currentChatId!, title: shortTitle, messages: List.from(messages)));
      } else {
        final index = savedChats.indexWhere((c) => c.id == currentChatId);
        if (index != -1) {
          savedChats[index] = ChatSession(id: currentChatId!, title: shortTitle, messages: List.from(messages));
        }
      }
      saveChats();
    } catch (e) {
      if (stopRequested) {
        setState(() => loading = false);
        return;
      }

      String friendlyError = 'Something went wrong. Please try again.';
      if (e.toString().contains('SocketException') ||
          e.toString().contains('ClientException') ||
          e.toString().contains('Failed host lookup') ||
          e.toString().contains('Network is unreachable')) {
        friendlyError = 'Network error. Please check your internet connection and try again.';
      }

      setState(() {
        messages.add(Message(text: friendlyError, isUser: false));
        loading = false;
      });
      _scrollToBottom();
    }
  }

  void stopResponse() {
    setState(() {
      stopRequested = true;
      loading = false;
    });
  }

  void deleteMessage(String messageId) {
    setState(() {
      messages.removeWhere((m) => m.id == messageId);
    });
    saveChats();
  }

  void showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        title: Row(
          children: [
            Image.asset('logo.png', height: 32),
            const SizedBox(width: 10),
            const Text('AOOR AI', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: () => startNewChat()),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SettingsPage(
                    onThemeChanged: widget.onThemeChanged,
                    isDarkMode: widget.isDarkMode,
                  ),
                ),
              ).then((_) => setState(() {}));
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF1E88E5)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Chat History', style: TextStyle(color: Colors.white, fontSize: 20)),
                  const SizedBox(height: 8),
                  Text(userName, style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('New Chat'),
              onTap: () {
                Navigator.pop(context);
                startNewChat();
              },
            ),
            const Divider(),
            ...savedChats.map((chat) {
              return ListTile(
                title: Text(chat.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: () {
                    setState(() {
                      savedChats.removeWhere((c) => c.id == chat.id);
                      if (currentChatId == chat.id) startNewChat(initial: true);
                    });
                    saveChats();
                  },
                ),
                onTap: () {
                  setState(() {
                    messages = List.from(chat.messages);
                    currentChatId = chat.id;
                  });
                  Navigator.pop(context);
                  _scrollToBottom();
                },
              );
            }),
          ],
        ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: scroll,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final m = messages[index];

                    // Image messages
                    if (m.isUser && m.imagePath != null) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                File(m.imagePath!),
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                            if (m.text.isNotEmpty && m.text != 'Please solve this question')
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: SelectableText(
                                  m.text,
                                  style: TextStyle(
                                    fontSize: 15,
                                    height: 1.4,
                                    color: isDark ? Colors.white : Colors.black87,
                                  ),
                                ),
                              ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TextButton(
                                    onPressed: () {
                                      final editCtrl = TextEditingController(text: m.text);
                                      showDialog(
                                        context: context,
                                        builder: (_) => AlertDialog(
                                          title: const Text('Edit Message'),
                                          content: TextField(controller: editCtrl, maxLines: 3),
                                          actions: [
                                            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                                            ElevatedButton(
                                              onPressed: () {
                                                Navigator.pop(context);
                                                sendMessage(customText: editCtrl.text.trim(), editIndex: index);
                                              },
                                              child: const Text('Update'),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                    child: const Text('Edit', style: TextStyle(fontSize: 12)),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                                    onPressed: () => deleteMessage(m.id),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    // Normal messages
                    return Align(
                      alignment: m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(14),
                        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
                        decoration: BoxDecoration(
                          color: m.isUser
                              ? const Color(0xFF1E88E5)
                              : (isDark ? Colors.grey.shade800 : Colors.grey.shade100),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            m.isUser
                                ? Text(
                                    m.text,
                                    style: const TextStyle(color: Colors.white, height: 1.45),
                                  )
                                : SelectableText.rich(
                                    TextSpan(
                                      children: buildTextWithLinks(
                                        m.text,
                                        color: isDark ? Colors.white : Colors.black87,
                                      ),
                                    ),
                                  ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (m.isUser)
                                  TextButton(
                                    onPressed: () {
                                      final editCtrl = TextEditingController(text: m.text);
                                      showDialog(
                                        context: context,
                                        builder: (_) => AlertDialog(
                                          title: const Text('Edit Message'),
                                          content: TextField(controller: editCtrl, maxLines: 3),
                                          actions: [
                                            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                                            ElevatedButton(
                                              onPressed: () {
                                                Navigator.pop(context);
                                                sendMessage(customText: editCtrl.text.trim(), editIndex: index);
                                              },
                                              child: const Text('Update'),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                    child: const Text('Edit', style: TextStyle(fontSize: 12, color: Colors.white70)),
                                  ),
                                if (!m.isUser)
                                  IconButton(
                                    icon: const Icon(Icons.copy, size: 18),
                                    onPressed: () {
                                      Clipboard.setData(ClipboardData(text: m.text));
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Message copied')),
                                      );
                                    },
                                  ),
                                IconButton(
                                  icon: Icon(
                                    Icons.delete_outline,
                                    size: 18,
                                    color: m.isUser ? Colors.white70 : Colors.red,
                                  ),
                                  onPressed: () => deleteMessage(m.id),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              if (selectedImage != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(selectedImage!, height: 60, width: 60, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(child: Text('Image selected')),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => selectedImage = null),
                      ),
                    ],
                  ),
                ),

              if (loading)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('AOOR AI is thinking...'),
                      const SizedBox(width: 16),
                      TextButton(
                        onPressed: stopResponse,
                        child: const Text('Stop', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                ),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey.shade900 : Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.image, color: Color(0xFF1E88E5)),
                      onPressed: showImageSourceDialog,
                    ),
                    Expanded(
                      child: TextField(
                        controller: ctrl,
                        decoration: const InputDecoration(
                          hintText: 'Ask anything or upload a question...',
                          border: InputBorder.none,
                        ),
                        maxLines: 4,
                        minLines: 1,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.send, color: Color(0xFF1E88E5)),
                      onPressed: loading ? null : () => sendMessage(),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Floating Go to latest button
          if (showScrollButton)
            Positioned(
              bottom: 90,
              right: 16,
              child: FloatingActionButton(
                mini: true,
                backgroundColor: const Color(0xFF1E88E5),
                onPressed: _scrollToBottom,
                child: const Icon(Icons.arrow_downward, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}
