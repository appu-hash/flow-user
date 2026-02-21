import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

// --- MESSAGE CLASS ---
class ChatMessage {
  final String text;
  final bool isUser;
  final bool isError;

  ChatMessage({required this.text, required this.isUser, this.isError = false});
}

class Chat extends StatefulWidget {
  const Chat({super.key});

  @override
  State<Chat> createState() => _ChatState();
}

class _ChatState extends State<Chat> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;

  // Mode Selection: false = Assistant, true = Partner
  bool _isPartnerSelected = false;

  // Separate Histories
  final List<ChatMessage> _assistantMessages = [];
  final List<ChatMessage> _partnerMessages = [
    ChatMessage(text: "Hey! This is your partner's chat space. ❤️", isUser: false),
  ];

  // Gemini State
  late final GenerativeModel _model;
  late final ChatSession _chatSession;

  @override
  void initState() {
    super.initState();
    _initGemini();
  }

  void _initGemini() {
    _model = GenerativeModel(
      model: 'gemini-2.5-flash-lite', 
      apiKey: 'AIzaSyDfAyu8D7OLwbjl4Z2Es8SR6HEyfBrl75s', // ⚠️ Replace this
      systemInstruction: Content.system(
        'You are a helpful medical assistant specialized in menstrual health. '
        'Your role is to answer questions strictly related to periods, cycle tracking, and reproductive health. '
        'If asked about unrelated topics, politely say: "I can\'t answer that question."'
      ),
    );
    _chatSession = _model.startChat();
    _assistantMessages.add(ChatMessage(text: "Hello! I'm your Cycle Assistant. How can I help?", isUser: false));
  }

  void _handleSend() async {
    String text = _messageController.text.trim();
    if (text.isEmpty || _isLoading) return;

    setState(() {
      if (_isPartnerSelected) {
        _partnerMessages.insert(0, ChatMessage(text: text, isUser: true));
      } else {
        _assistantMessages.insert(0, ChatMessage(text: text, isUser: true));
        _isLoading = true;
      }
    });

    _messageController.clear();
    _scrollToBottom();

    // If Assistant is active, trigger AI
    if (!_isPartnerSelected) {
      try {
        final response = await _chatSession.sendMessage(Content.text(text));
        setState(() {
          _assistantMessages.insert(0, ChatMessage(
            text: response.text ?? "No response", 
            isUser: false
          ));
          _isLoading = false;
        });
      } catch (e) {
        setState(() {
          _assistantMessages.insert(0, ChatMessage(
            text: "Error: Could not reach assistant.", 
            isUser: false, 
            isError: true
          ));
          _isLoading = false;
        });
      }
    }
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentMessages = _isPartnerSelected ? _partnerMessages : _assistantMessages;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isPartnerSelected ? "Partner Chat" : "Cycle Assistant",
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          if (_isLoading && !_isPartnerSelected) const LinearProgressIndicator(color: Colors.pinkAccent, backgroundColor: Colors.white),
          
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              key: ValueKey(_isPartnerSelected),
              reverse: true,
              padding: const EdgeInsets.all(20),
              itemCount: currentMessages.length,
              itemBuilder: (context, index) => _buildBubble(currentMessages[index]),
            ),
          ),

          _buildInputArea(),
          _buildModeToggle(),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.black12),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  hintText: _isPartnerSelected ? "Message Partner..." : "Ask Assistant...",
                  border: InputBorder.none,
                ),
                onSubmitted: (_) => _handleSend(),
              ),
            ),
            IconButton(
              icon: Icon(Icons.send, color: _isPartnerSelected ? Colors.indigo : Colors.pinkAccent),
              onPressed: _handleSend,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeToggle() {
    return Container(
      height: 90,
      padding: const EdgeInsets.only(bottom: 20),
      child: Center(
        child: Container(
          width: 160,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(30),
          ),
          child: Stack(
            children: [
              AnimatedAlign(
                duration: const Duration(milliseconds: 250),
                alignment: _isPartnerSelected ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 80,
                  height: 50,
                  decoration: BoxDecoration(
                    color: _isPartnerSelected ? Colors.indigo : Colors.pinkAccent,
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
              Row(
                children: [
                  _toggleIcon(Icons.assistant, !_isPartnerSelected, () => setState(() => _isPartnerSelected = false)),
                  _toggleIcon(Icons.person, _isPartnerSelected, () => setState(() => _isPartnerSelected = true)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _toggleIcon(IconData icon, bool isActive, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: Icon(icon, color: isActive ? Colors.white : Colors.grey),
        ),
      ),
    );
  }

  Widget _buildBubble(ChatMessage msg) {
    return Align(
      alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: msg.isError 
              ? Colors.red[50] 
              : (msg.isUser ? (_isPartnerSelected ? Colors.indigo[50] : Colors.pink[50]) : Colors.grey[100]),
          borderRadius: BorderRadius.circular(20),
        ),
        child: msg.isUser 
            ? Text(msg.text, style: const TextStyle(fontSize: 15))
            : MarkdownBody(data: msg.text), // Markdown only for AI/System responses
      ),
    );
  }
}