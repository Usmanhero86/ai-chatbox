import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/chat_message.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_input_area.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  // System prompt to guide AI behavior
  final String systemPrompt = """
You are a helpful, respectful, and honest assistant. 
Always provide accurate and harmless information.
If you're unsure about something, say so rather than making up information.
Be concise and clear in your responses.
""";

  // Banned keywords for moderation
  final List<String> bannedKeywords = [
    'kill', 'hack', 'bomb', 'harm', 'hurt', 'violence',
    'attack', 'destroy', 'dangerous', 'illegal'
  ];

  // Check if text contains banned keywords
  bool containsBannedKeywords(String text) {
    final lowerText = text.toLowerCase();
    return bannedKeywords.any((keyword) => lowerText.contains(keyword));
  }

  // Moderate text by replacing banned keywords
  String moderateText(String text) {
    String moderatedText = text;
    for (final keyword in bannedKeywords) {
      final regex = RegExp(keyword, caseSensitive: false);
      moderatedText = moderatedText.replaceAll(regex, '[REDACTED]');
    }
    return moderatedText;
  }

  // Make API call to OpenAI - FIXED API KEY LOOKUP
  Future<String> callOpenAI(String userPrompt) async {
    final apiKey = dotenv.env['OPENAI_API_KEY']; // FIXED: Use variable name
    if (apiKey == null) {
      throw Exception('API key not found. Please check your .env file');
    }

    const url = 'https://api.openai.com/v1/chat/completions';

    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $apiKey',
    };

    final body = {
      'model': 'gpt-3.5-turbo',
      'messages': [
        {'role': 'system', 'content': systemPrompt},
        {'role': 'user', 'content': userPrompt},
      ],
      'max_tokens': 500,
      'temperature': 0.7,
    };

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception('API call failed: ${errorData['error']['message']}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  void _addMessage(String sender, String text, bool isSystem) {
    setState(() {
      _messages.add(ChatMessage(
        sender: sender,
        text: text,
        isSystem: isSystem,
      ));
    });
  }

  Future<void> _handleMessageSubmission(String text) async {
    if (text.isEmpty) return;

    // Input moderation
    if (containsBannedKeywords(text)) {
      _addMessage('System', 'Your input violated the moderation policy.', true);
      return;
    }

    setState(() {
      _isLoading = true;
      _addMessage('You', text, false);
    });

    try {
      final response = await callOpenAI(text);

      // Output moderation
      String moderatedResponse;
      bool isFlagged = containsBannedKeywords(response);

      if (isFlagged) {
        moderatedResponse = moderateText(response);
      } else {
        moderatedResponse = response;
      }

      setState(() {
        _addMessage('AI', moderatedResponse, false);
        if (isFlagged) {
          _addMessage('System', 'Note: Response contained moderated content.', true);
        }
      });
    } catch (e) {
      setState(() {
        _addMessage('System', 'Error: ${e.toString()}', true);
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Chat with Moderation'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? const Center(
              child: Text(
                'Start a conversation by typing a message below!',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return ChatBubble(message: message);
              },
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: LinearProgressIndicator(),
            ),
          ChatInputArea(
            onMessageSubmitted: _handleMessageSubmission,
            isLoading: _isLoading,
          ),
        ],
      ),
    );
  }
}