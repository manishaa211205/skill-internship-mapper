import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key});

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, String>> _messages = [];
  bool _isTyping = false;

  // ⚠️ Paste your OpenRouter API key here
  static const String _apiKey = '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';

  // Dark theme colors
  static const Color _bgColor      = Color(0xFF121212);
  static const Color _surfaceColor = Color(0xFF1E1E1E);
  static const Color _appBarColor  = Color(0xFF1A1A1A);
  static const Color _borderColor  = Color(0xFF2A2A2A);
  static const Color _accentColor  = Color(0xFF7C3AED); // purple
  static const Color _textPrimary  = Color(0xFFE0E0E0);
  static const Color _textMuted    = Color(0xFF888888);

  Future<void> _sendMessage() async {
    final userMsg = _controller.text.trim();
    if (userMsg.isEmpty || _isTyping) return;

    setState(() {
      _messages.add({'role': 'user', 'text': userMsg});
      _isTyping = true;
    });
    _controller.clear();
    _scrollToBottom();

    try {
      final reply = await _callOpenRouterAPI();
      setState(() => _messages.add({'role': 'bot', 'text': reply}));
    } catch (e) {
      String errorMsg = 'Sorry, something went wrong. Please try again.';
      
      // Check for rate limit and use fallback
      if (e.toString().contains('429') || e.toString().contains('rate limit')) {
        final fallbackResponse = _getFallbackResponse(userMsg);
        setState(() => _messages.add({
              'role': 'bot',
              'text': fallbackResponse
            }));
        return;
      }
      
      // Show more detailed error for debugging
      if (e.toString().contains('401')) {
        errorMsg = 'API key invalid. Check your OpenRouter key.';
      } else if (e.toString().contains('timeout')) {
        errorMsg = 'Connection timeout. Check your internet.';
      } else if (e.toString().contains('network')) {
        errorMsg = 'Network error. Check your internet connection.';
      }
      
      setState(() => _messages.add({
            'role': 'bot',
            'text': errorMsg
          }));
    } finally {
      setState(() => _isTyping = false);
      _scrollToBottom();
    }
  }

  Future<String> _callOpenRouterAPI() async {
    // Build full conversation history
    final history = _messages.map((m) => {
      'role': m['role'] == 'user' ? 'user' : 'assistant',
      'content': m['text']!,
    }).toList();

    final response = await http.post(
      Uri.parse('https://openrouter.ai/api/v1/chat/completions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
        'HTTP-Referer': 'https://yourapp.com',  // optional but recommended
        'X-Title': 'AI Chatbot App',             // optional app name
      },
      body: jsonEncode({
        'model': 'meta-llama/llama-3.2-3b-instruct:free', // more reliable free model
        // 'model': 'openai/gpt-4o-mini',  // paid alternative
        'messages': [
          {
            'role': 'system',
            'content': 'You are a helpful career assistant for tech internships and skill development. Be concise and friendly.',
          },
          ...history,
        ],
        'max_tokens': 1024,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'];
    } else {
      throw Exception('OpenRouter Error: ${response.statusCode} - ${response.body}');
    }
  }

  String _getFallbackResponse(String userMessage) {
    final msg = userMessage.toLowerCase();
    
    if (msg.contains('skill') || msg.contains('improve') || msg.contains('learn')) {
      return "Based on current tech trends, focus on:\n\n"
             "1. **Flutter/Dart** - High demand for mobile development\n"
             "2. **Python** - Essential for AI/ML and backend\n"
             "3. **React/JavaScript** - Frontend development\n"
             "4. **SQL** - Database management skills\n"
             "5. **Cloud platforms** (AWS/Azure)\n\n"
             "Start with one that interests you most!";
    }
    
    if (msg.contains('internship') || msg.contains('job') || msg.contains('career')) {
      return "For internships:\n\n"
             "1. Build a strong portfolio with projects\n"
             "2. Practice coding challenges daily\n"
             "3. Network on LinkedIn and GitHub\n"
             "4. Apply to 10+ internships weekly\n"
             "5. Prepare for technical interviews\n\n"
             "Consistency is key!";
    }
    
    if (msg.contains('flutter') || msg.contains('mobile')) {
      return "Flutter development tips:\n\n"
             "1. Learn Dart fundamentals first\n"
             "2. Master widgets and state management\n"
             "3. Build 3+ portfolio apps\n"
             "4. Learn Firebase for backend\n"
             "5. Study Material Design principles\n\n"
             "Check out Flutter's official documentation!";
    }
    
    if (msg.contains('hello') || msg.contains('hi') || msg.contains('hey')) {
      return "Hello! I'm your career assistant. I can help with:\n\n"
             "Skills to improve\n"
             "Internship guidance\n"
             "Career advice\n"
             "Tech recommendations\n\n"
             "What would you like to know?";
    }
    
    return "I'm currently experiencing high traffic, but here's some advice:\n\n"
           "Keep learning and building projects! The tech field rewards continuous learners. "
           "Focus on fundamentals and build practical applications.\n\n"
           "Try again in a few minutes for detailed responses!";
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: _appBarColor,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withOpacity(0.08),
              ),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white70,
              size: 16,
            ),
          ),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: _accentColor,
              child: const Icon(Icons.smart_toy_outlined, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('AI Assistant',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
                Text(
                  _isTyping ? 'Typing...' : '● Online',
                  style: TextStyle(
                    fontSize: 11,
                    color: _isTyping ? Colors.orange : _accentColor,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white54),
            onPressed: () {},
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: _borderColor),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length && _isTyping) {
                  return _buildTypingIndicator();
                }
                final msg = _messages[index];
                return _buildMessageBubble(msg['text']!, msg['role'] == 'user');
              },
            ),
          ),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(String text, bool isUser) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isUser ? _accentColor : _surfaceColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 18),
          ),
          border: isUser ? null : Border.all(color: _borderColor, width: 1),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isUser ? Colors.white : _textPrimary,
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _surfaceColor,
          border: Border.all(color: _borderColor),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(18),
            topRight: Radius.circular(18),
            bottomRight: Radius.circular(18),
            bottomLeft: Radius.circular(4),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) => _AnimatedDot(delay: i * 150)),
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
      decoration: BoxDecoration(
        color: _appBarColor,
        border: Border(top: BorderSide(color: _borderColor)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              maxLines: null,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              onSubmitted: (_) => _sendMessage(),
              decoration: InputDecoration(
                hintText: 'Ask anything...',
                hintStyle: TextStyle(color: _textMuted, fontSize: 14),
                filled: true,
                fillColor: _surfaceColor,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: _borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: _accentColor),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _sendMessage,
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(color: _accentColor, shape: BoxShape.circle),
              child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}

// Separate stateful widget for the bouncing dot animation
class _AnimatedDot extends StatefulWidget {
  final int delay;
  const _AnimatedDot({required this.delay});

  @override
  State<_AnimatedDot> createState() => _AnimatedDotState();
}

class _AnimatedDotState extends State<_AnimatedDot> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat(reverse: true);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        width: 8,
        height: 8 + _anim.value * 4,
        decoration: BoxDecoration(
          color: Color.lerp(const Color(0xFF444444), const Color(0xFF7C3AED), _anim.value),
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}