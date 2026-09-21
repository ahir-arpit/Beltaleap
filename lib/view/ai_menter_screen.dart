import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:salon_app/controller/auth_controller.dart';
import 'package:salon_app/controller/shop_controller.dart';
import 'package:salon_app/services/api_services.dart';
import 'package:salon_app/utils/permission_guard.dart';
import 'package:salon_app/widgets/bottom_navigation.dart';
import 'package:salon_app/widgets/permission_dialogs.dart';
import 'package:salon_app/widgets/voice_commands_sheet.dart';
import 'package:salon_app/view/home_view.dart';
import 'package:salon_app/view/calender_view.dart';
import 'package:salon_app/view/client_view.dart';
import 'package:salon_app/view/shop_screen.dart';
import 'package:salon_app/view/setting_scrreen.dart';

class AiMentorScreen extends StatefulWidget {
  final String salonName;
  final int initialSelectedIndex;

  const AiMentorScreen({
    super.key,
    this.salonName = 'First Impression',
    this.initialSelectedIndex = 3,
  });

  @override
  State<AiMentorScreen> createState() => _AiMentorScreenState();
}

class _AiMentorScreenState extends State<AiMentorScreen> {
  // ── Constants ─────────────────────────────────────────────
  static const _purple = Color(0xFF752FED);
  static const _deepPurple = Color(0xFF9125BF);

  late int _selectedTab;

  // ── State ─────────────────────────────────────────────────
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  final List<_ChatMessage> _messages = [];
  final List<Map<String, String>> _history = []; // API conversation history
  bool _isLoading = false;
  static const String _chatHistoryKey = 'ai_chat_history_cache_v1';

  // ── Quick questions ───────────────────────────────────────
  final List<Map<String, String>> _quickQuestions = [
    {'icon': '💰', 'label': "Show today's sales"},
    {'icon': '📊', 'label': 'This month performance'},
    {'icon': '⭐', 'label': 'Top selling services'},
    {'icon': '📅', 'label': "Today's bookings"},
    {'icon': '🎂', 'label': 'Birthday clients today'},
    {'icon': '💍', 'label': 'Anniversary clients today'},
    {'icon': '🚀', 'label': 'Business growth tips'},
    {'icon': '📈', 'label': 'How can I increase revenue?'},
  ];

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialSelectedIndex;
    _loadChatHistory();
  }

  Future<void> _loadChatHistory() async {
    setState(() => _isLoading = true);
    try {
      final history = await ApiService.fetchAiChatHistory();

      if (history.isNotEmpty) {
        final List<dynamic> allMessages = [];
        for (final doc in history) {
          if (doc is Map) {
            if (doc['messages'] is List) {
              allMessages.addAll(doc['messages'] as List);
            } else {
              allMessages.add(doc);
            }
          }
        }

        if (allMessages.isNotEmpty) {
          final List<_ChatMessage> loadedBubbles = [];
          final List<Map<String, String>> loadedHistory = [];

          for (final m in allMessages) {
            if (m is Map) {
              final role = m['role']?.toString() ??
                  (m['sender'] == 'user' || m['isUser'] == true
                      ? 'user'
                      : 'assistant');
              final content = m['content']?.toString() ??
                  m['message']?.toString() ??
                  m['text']?.toString() ??
                  m['response']?.toString() ??
                  '';

              if (content.isNotEmpty) {
                final isUser = role == 'user' || m['isUser'] == true;
                final tsStr = m['timestamp']?.toString() ??
                    m['createdAt']?.toString() ??
                    m['time']?.toString() ??
                    '';
                final timestamp =
                    DateTime.tryParse(tsStr) ?? DateTime.now();

                loadedBubbles.add(_ChatMessage(
                  text: content,
                  isUser: isUser,
                  time: _formatTime(timestamp),
                ));
                loadedHistory.add({
                  'role': isUser ? 'user' : 'assistant',
                  'content': content,
                });
              }
            }
          }

          if (loadedBubbles.isNotEmpty) {
            if (mounted) {
              setState(() {
                _messages.clear();
                _history.clear();
                _messages.addAll(loadedBubbles);
                _history.addAll(loadedHistory);
              });
            }
          } else {
            _showWelcomeMessage();
          }
        } else {
          _showWelcomeMessage();
        }
      } else {
        _showWelcomeMessage();
      }
    } catch (e) {
      debugPrint('LOAD CHAT HISTORY ERROR => $e');
      _showWelcomeMessage();
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        _scrollToBottom();
      }
    }
  }

  void _showWelcomeMessage() {
    setState(() {
      _messages.clear();
      _messages.add(
        _ChatMessage(
          text:
              'Namaste! ✨ I\'m your AI Business Mentor. I\'m here to help grow ${widget.salonName}!\n\n'
              'I can help you with:\n'
              '• Marketing strategies & content ideas\n'
              '• Pricing optimization\n'
              '• Client retention tips\n'
              '• Staff training guidance\n'
              '• Festival campaign ideas\n\n'
              'How can I help you today?',
          isUser: false,
          time: _formatTime(DateTime.now()),
        ),
      );
    });
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  // ── Format time ───────────────────────────────────────────
  String _formatTime(DateTime dt) {
    final h = dt.hour > 12
        ? dt.hour - 12
        : dt.hour == 0
        ? 12
        : dt.hour;
    final m = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $ampm';
  }

  // ── Scroll to bottom ──────────────────────────────────────
  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ── Send message ──────────────────────────────────────────
  Future<void> _sendMessage(String text) async {
    final msg = text.trim();
    if (msg.isEmpty || _isLoading) return;

    _inputCtrl.clear();

    // Add user message
    setState(() {
      _messages.add(
        _ChatMessage(
          text: msg,
          isUser: true,
          time: _formatTime(DateTime.now()),
        ),
      );
      _isLoading = true;
    });
    _scrollToBottom();

    // Add to history
    _history.add({'role': 'user', 'content': msg});

    try {
      final reply = await _callClaudeApi(msg);
      if (!mounted) return;

      // Add to history
      _history.add({'role': 'assistant', 'content': reply});

      setState(() {
        _messages.add(
          _ChatMessage(
            text: reply,
            isUser: false,
            time: _formatTime(DateTime.now()),
          ),
        );
        _isLoading = false;
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      debugPrint("AI CHAT ERROR => $e");
      final String rawErr = e.toString().replaceAll('Exception: ', '');
      final String displayErr = rawErr.isNotEmpty
          ? rawErr
          : 'Sorry, something went wrong. Please try again.';

      setState(() {
        _messages.add(
          _ChatMessage(
            text: displayErr,
            isUser: false,
            time: _formatTime(DateTime.now()),
            isError: true,
          ),
        );
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  Future<void> _clearChatHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_chatHistoryKey);
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _messages.clear();
      _history.clear();
      _messages.add(
        _ChatMessage(
          text: 'Namaste! ✨ Chat history reset. How can I help you today?',
          isUser: false,
          time: _formatTime(DateTime.now()),
        ),
      );
    });
  }

  // ── AI Mentor Backend API Call ─────────────────────────────
  Future<String> _callClaudeApi(String userMsg) async {
    final data = await ApiService.sendAiChatMessage(userMsg);

    if (data['response'] != null && data['response'].toString().isNotEmpty) {
      return data['response'].toString();
    }
    if (data['reply'] != null && data['reply'].toString().isNotEmpty) {
      return data['reply'].toString();
    }
    if (data['message'] != null && data['message'].toString().isNotEmpty) {
      return data['message'].toString();
    }
    if (data['text'] != null && data['text'].toString().isNotEmpty) {
      return data['text'].toString();
    }
    if (data['answer'] != null && data['answer'].toString().isNotEmpty) {
      return data['answer'].toString();
    }
    if (data['content'] != null && data['content'].toString().isNotEmpty) {
      return data['content'].toString();
    }
    if (data['data'] != null) {
      final inner = data['data'];
      if (inner is String && inner.isNotEmpty) return inner;
      if (inner is Map) {
        if (inner['reply'] != null) return inner['reply'].toString();
        if (inner['message'] != null) return inner['message'].toString();
        if (inner['response'] != null) return inner['response'].toString();
      }
    }
    throw Exception('Empty response from AI mentor');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFF0EBF8),
      bottomNavigationBar: BottomNav(
        selectedIndex: _selectedTab,
        onTap: (i) {
          switch (i) {
            case 0:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const HomeView()),
              );
              break;
            case 1:
              final user = context.read<AuthController>().user;
              if (user != null) {
                final allowed = checkPermission(
                  context: context,
                  user: user,
                  permission: AppPermissions.canUseCalendarAI,
                  adminControl: AdminControls.calendarAI,
                  deniedMessage: 'You do not have permission to access Calendar AI',
                  disabledMessage: 'Calendar AI features have been disabled',
                );
                if (!allowed) break;
              }
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const CalendarView()),
              );
              break;
            case 2:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const ClientsView()),
              );
              break;
            case 3:
              break;
            case 4:
              final user = context.read<AuthController>().user;
              if (user != null) {
                final allowed = checkPermission(
                  context: context,
                  user: user,
                  permission: AppPermissions.canAccessShop,
                  deniedMessage:
                      'You do not have permission to access the shop',
                  disabledMessage: 'Shop access has been disabled',
                );
                if (!allowed) break;
              }
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => ChangeNotifierProvider(
                    create: (_) => ShopController(),
                    child: const ShopScreen(),
                  ),
                ),
              );
              break;
            case 5:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
              break;
          }
        },
      ),
      body: Column(
        children: [
          // ── Gradient Header ──────────────────────────────
          _buildHeader(context),

          // ── Chat messages ────────────────────────────────
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              itemCount: _messages.length + (_isLoading ? 1 : 0) + 1,
              itemBuilder: (_, i) {
                // Quick questions row (index 1, after first message)
                if (i == 1) return _buildQuickQuestions();

                final msgIndex = i <= 1 ? i : i - 1;

                // Typing indicator
                if (_isLoading && msgIndex == _messages.length) {
                  return _buildTypingIndicator();
                }

                if (msgIndex >= _messages.length) return const SizedBox();
                return _buildMessageBubble(_messages[msgIndex]);
              },
            ),
          ),

          // ── Input bar ────────────────────────────────────
          _buildInputBar(),
        ],
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context) => Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [_purple, _deepPurple],
      ),
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
    ),
    padding: EdgeInsets.fromLTRB(
      16,
      MediaQuery.of(context).padding.top + 12,
      16,
      16,
    ),
    child: Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 16,
            ),
          ),
        ),
        const SizedBox(width: 12),

        // AI avatar
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withOpacity(0.4),
              width: 1.5,
            ),
          ),
          child: const Icon(
            Icons.auto_awesome_rounded,
            color: Colors.white,
            size: 20,
          ),
        ),
        const SizedBox(width: 10),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'AI Business Mentor',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Color(0xFF4ADE80),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Online • Powered by Claude AI',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(
            Icons.delete_outline_rounded,
            color: Colors.white,
            size: 20,
          ),
          tooltip: 'Clear Chat History',
          onPressed: _clearChatHistory,
        ),
      ],
    ),
  );

  // ── Quick Questions ───────────────────────────────────────
  Widget _buildQuickQuestions() => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick questions:',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 3.2,
          children: _quickQuestions.map((q) {
            return GestureDetector(
              onTap: () => _sendMessage(q['label']!),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey[200]!),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Text(q['icon']!, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        q['label']!,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    ),
  );

  // ── Message Bubble ────────────────────────────────────────
  Widget _buildMessageBubble(_ChatMessage msg) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      mainAxisAlignment: msg.isUser
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // AI avatar (left side only)
        if (!msg.isUser) ...[
          Container(
            width: 28,
            height: 28,
            margin: const EdgeInsets.only(right: 6, bottom: 2),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [_purple, _deepPurple]),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: Colors.white,
              size: 14,
            ),
          ),
        ],

        // Bubble
        Flexible(
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.78,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: msg.isUser
                  ? const LinearGradient(colors: [_purple, _deepPurple])
                  : null,
              color: msg.isUser
                  ? null
                  : msg.isError
                  ? Colors.red[50]
                  : Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(msg.isUser ? 16 : 4),
                bottomRight: Radius.circular(msg.isUser ? 4 : 16),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
              border: !msg.isUser ? Border.all(color: Colors.grey[200]!) : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  msg.text,
                  style: TextStyle(
                    fontSize: 12,
                    color: msg.isUser
                        ? Colors.white
                        : msg.isError
                        ? Colors.red[700]
                        : Colors.grey[800],
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  msg.time,
                  style: TextStyle(
                    fontSize: 9,
                    color: msg.isUser
                        ? Colors.white.withOpacity(0.7)
                        : Colors.grey[400],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  // ── Typing Indicator ──────────────────────────────────────
  Widget _buildTypingIndicator() => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        Container(
          width: 28,
          height: 28,
          margin: const EdgeInsets.only(right: 6),
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [_purple, _deepPurple]),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.auto_awesome_rounded,
            color: Colors.white,
            size: 14,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dot(0),
              const SizedBox(width: 4),
              _dot(1),
              const SizedBox(width: 4),
              _dot(2),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _dot(int index) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: Duration(milliseconds: 600 + index * 200),
    builder: (_, v, __) => Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(
        color: _purple.withOpacity(0.3 + v * 0.7),
        shape: BoxShape.circle,
      ),
    ),
  );

  // ── Input Bar ─────────────────────────────────────────────
  Widget _buildInputBar() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    decoration: BoxDecoration(
      color: Colors.white,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.06),
          blurRadius: 12,
          offset: const Offset(0, -4),
        ),
      ],
    ),
    child: Row(
      children: [
        // Mic button
        GestureDetector(
          onTap: () => VoiceCommandsSheet.show(context),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _purple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.mic_rounded, color: _purple, size: 20),
          ),
        ),
        const SizedBox(width: 8),

        // Text input
        Expanded(
          child: TextField(
            controller: _inputCtrl,
            style: const TextStyle(fontSize: 13),
            textInputAction: TextInputAction.send,
            onSubmitted: _sendMessage,
            decoration: InputDecoration(
              hintText: 'Ask me anything...',
              hintStyle: TextStyle(fontSize: 13, color: Colors.grey[400]),
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: _purple, width: 1.5),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(width: 8),

        // Send button
        GestureDetector(
          onTap: _inputCtrl.text.trim().isEmpty || _isLoading
              ? null
              : () => _sendMessage(_inputCtrl.text),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: _inputCtrl.text.trim().isNotEmpty && !_isLoading
                  ? const LinearGradient(colors: [_purple, _deepPurple])
                  : null,
              color: _inputCtrl.text.trim().isEmpty || _isLoading
                  ? Colors.grey[300]
                  : null,
              borderRadius: BorderRadius.circular(10),
              boxShadow: _inputCtrl.text.trim().isNotEmpty && !_isLoading
                  ? [
                      BoxShadow(
                        color: _purple.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: _isLoading
                ? const Padding(
                    padding: EdgeInsets.all(10),
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.send_rounded, color: Colors.white, size: 18),
          ),
        ),
      ],
    ),
  );
}

// ── Message Model ─────────────────────────────────────────────
class _ChatMessage {
  final String text;
  final bool isUser;
  final String time;
  final bool isError;

  _ChatMessage({
    required this.text,
    required this.isUser,
    required this.time,
    this.isError = false,
  });
}
