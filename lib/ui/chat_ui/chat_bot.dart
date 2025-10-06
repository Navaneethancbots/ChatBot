import 'package:ai_project/repository/ollama_api.dart';
import 'package:ai_project/ui/setting.dart';
import 'package:ai_project/utils/AppColor.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:intl/intl.dart';
import '../../repository/gemini_api.dart';
import '../../utils/loader.dart';
import '../image_ui/image_bot.dart';

class ChatScreen extends StatefulWidget {
  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, String>> _messages = [];
  final GeminiApi _geminiApi = GeminiApi();
  final OllamaApi _ollamaApi = OllamaApi();
  bool _isLoading = false;
  bool _isListening = false;
  late stt.SpeechToText _speech;

  // Text to Speech
  final FlutterTts _flutterTts = FlutterTts();
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();

    _flutterTts.setStartHandler(() {
      setState(() {
        _isSpeaking = true;
      });
    });

    _flutterTts.setCompletionHandler(() {
      setState(() {
        _isSpeaking = false;
      });
    });

    _flutterTts.setErrorHandler((message) {
      setState(() {
        _isSpeaking = false;
      });
    });
  }

  Future _speak(String input) async {
    String text = input.trim();
    if (text.isNotEmpty) {
      await _flutterTts.setLanguage("en-US"); // Set English (US)
      await _flutterTts.setPitch(1.0);
      await _flutterTts.setSpeechRate(0.4);
      await _flutterTts.speak(text);
    }
  }

  Future _stop() async {
    await _flutterTts.stop();
    setState(() {
      _isSpeaking = false;
    });
  }

  void _sendMessage() async {
    final input = _controller.text.trim();
    if (input.isEmpty) return;

    setState(() {
      _messages.add({'role': 'user', 'message': input});
      _isLoading = true;
    });
    _controller.clear();
    _scrollToBottom();

    try {
      var reply;
      if(selectedApi == "gemini-2.0-flash") {
        // reply = await _geminiApi.generateReply(input);
      }else if(selectedApi == "gemma:2b"){
        reply = await _ollamaApi.generateReply(input);
      }
      setState(() {
        _messages.add({'role': 'bot', 'message': reply});
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _messages.add({
          'role': 'bot',
          'message': '❌ Failed to get response. Please try again.'
        });
        _isLoading = false;
      });
    }

    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _toggleListening() async {
    if (!_isListening) {
      bool available = await _speech.initialize(
        onStatus: (val) {
          if (val == 'done') {
            setState(() => _isListening = false);
          }
        },
        onError: (val) {
          setState(() => _isListening = false);
        },
      );

      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (val) {
            setState(() {
              _controller.text = val.recognizedWords;
              _controller.selection = TextSelection.fromPosition(
                TextPosition(offset: _controller.text.length),
              );
            });
          },
          listenMode: stt.ListenMode.dictation,
          pauseFor: Duration(seconds: 10),
          listenFor: Duration(minutes: 5),
          partialResults: true,
          cancelOnError: false,
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  Widget _buildMessage(Map<String, String> message) {
    final isUser = message['role'] == 'user';

    final avatar = CircleAvatar(
      radius: 17,
      backgroundColor: Colors.white,
      child: CircleAvatar(
        radius: 15,
        backgroundColor: isUser ? AppColor.customPrimaryColor ?? AppColor.primaryColor : AppColor.customPrimaryColor2 != null ? AppColor.customPrimaryColor2!.withValues(alpha: 0.7) : AppColor.primaryColor2.withValues(alpha: 0.7),
        child: Icon(
          isUser ? Icons.person : Icons.smart_toy,
          color: Colors.white,
          size: 18,
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser) avatar,
          if (!isUser) SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              decoration: BoxDecoration(
                gradient: isUser
                    ? LinearGradient(
                  colors: [AppColor.customPrimaryColor ?? AppColor.primaryColor, AppColor.customPrimaryColor2 ?? AppColor.primaryColor2 ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
                    : LinearGradient(
                  colors: [AppColor.customSecondaryColor1 ?? AppColor.secondaryColor1, AppColor.customSecondaryColor ?? AppColor.secondaryColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 16),
                ),
                // boxShadow: [
                //   BoxShadow(
                //     color: isUser
                //         ? Colors.deepPurple.shade200.withOpacity(0.3)
                //         : Colors.purple.shade100.withOpacity(0.4),
                //     blurRadius: 6,
                //     offset: Offset(2, 3),
                //   ),
                // ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message['message'] ?? '',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: isUser ? Colors.white : AppColor.customPrimaryColor ?? AppColor.primaryColor,
                      height: 1.35,
                    ),
                  ),
                  SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('h:mm a').format(DateTime.now()),
                        style: TextStyle(
                          fontSize: 11,
                          color: isUser ? Colors.white70 : AppColor.customPrimaryColor != null ? AppColor.customPrimaryColor!.withValues(alpha: 0.7) : AppColor.primaryColor.withValues(alpha: 0.7),
                        ),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          if (_isSpeaking) {
                            _stop();
                          } else {
                            _speak(message['message'].toString());
                          }
                        },
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 200),
                          padding: EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: isUser ? Colors.white24 : AppColor.customPrimaryColor2 != null ? AppColor.customPrimaryColor2!.withValues(alpha: 0.3) : AppColor.primaryColor2.withValues(alpha: 0.3),
                            shape: BoxShape.circle,
                          ),
                          child: _isSpeaking
                              ? SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.redAccent,
                            ),
                          )
                              : Icon(
                            Icons.volume_up,
                            size: 18,
                            color: isUser ? Colors.white : AppColor.customPrimaryColor ?? AppColor.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (isUser) SizedBox(width: 8),
          if (isUser) avatar,
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              style: TextStyle(fontSize: 15, color: Color(0xFF4A148C)),
              maxLines: null,
              keyboardType: TextInputType.multiline,
              decoration: InputDecoration(
                hintText: "Type your message...",
                hintStyle: TextStyle(color: AppColor.customPrimaryColor != null ? AppColor.customPrimaryColor!.withValues(alpha: 0.4) : AppColor.primaryColor.withValues(alpha: 0.4)),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                filled: true,
                fillColor: AppColor.secondaryColor1,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(color: AppColor.customPrimaryColor != null ? AppColor.customPrimaryColor!.withValues(alpha: 0.4) : AppColor.primaryColor.withValues(alpha: 0.4), width: 2),
                ),
              ),
            ),
          ),
          SizedBox(width: 8),
          _buildCircleButton(
            icon: _isListening ? Icons.mic : Icons.mic_none,
            tooltip: _isListening ? "Stop Listening" : "Start Listening",
            backgroundColor: _isListening ? Colors.redAccent : AppColor.customPrimaryColor2 ?? AppColor.primaryColor2,
            onTap: _toggleListening,
          ),
          SizedBox(width: 6),
          _buildCircleButton(
            icon: Icons.send,
            tooltip: "Send Message",
            backgroundColor: _isLoading ? Colors.grey.shade400 : AppColor.customPrimaryColor ?? AppColor.primaryColor,
            onTap: _isLoading ? null : _sendMessage,
          ),
        ],
      ),
    );
  }

  Widget _buildCircleButton({
    required IconData icon,
    required String tooltip,
    required Color backgroundColor,
    required VoidCallback? onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.deepPurple.withOpacity(0.25),
                blurRadius: 6,
                offset: Offset(1, 2),
              ),
            ],
          ),
          child: CircleAvatar(
            radius: 22,
            backgroundColor: backgroundColor,
            child: Icon(
              icon,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }



  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF4F6FA),

      appBar: AppBar(
        centerTitle: true,
        leading: InkWell(onTap: (){Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => Setting()),
        );}, child: Icon(Icons.settings, color: Colors.white,)),
        title: Text(
          "Chatbot",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: AppColor.customPrimaryColor ?? AppColor.primaryColor,
        actions: [
          IconButton(
            icon: Icon(Icons.smart_toy, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => MediaChatScreen()),
              );
            },
          ),
        ],
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: EdgeInsets.only(top: 10),
              itemCount: _messages.length,
              itemBuilder: (_, index) {
                final message = _messages[index];
                return InkWell(
                  onLongPress: () {
                    Clipboard.setData(
                        ClipboardData(text: message['message'] ?? ''));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Message copied to clipboard"),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  child: _buildMessage(message),
                );
              },
            ),
          ),
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TypingIndicator(),
            ),
          _buildInputBar(),
        ],
      ),
    );
  }
}
