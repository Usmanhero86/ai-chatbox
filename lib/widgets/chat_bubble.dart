import 'package:flutter/material.dart';
import '../models/chat_message.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;

  const ChatBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.sender == 'You';
    final isSystem = message.isSystem;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment:
        isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser && !isSystem)
            CircleAvatar(
              backgroundColor: Colors.blue,
              child: Text(
                message.sender.substring(0, 1),
                style: const TextStyle(color: Colors.white),
              ),
            ),
          const SizedBox(width: 8.0),
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: isSystem
                    ? Colors.orange[100]
                    : isUser
                    ? Colors.blue[100]
                    : Colors.grey[100],
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isUser)
                    Text(
                      message.sender,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isSystem ? Colors.orange[800] : Colors.blue[800],
                      ),
                    ),
                  Text(message.text),
                ],
              ),
            ),
          ),
          if (isUser) const SizedBox(width: 8.0),
          if (isUser)
            const CircleAvatar(
              backgroundColor: Colors.green,
              child: Icon(Icons.person, color: Colors.white),
            ),
        ],
      ),
    );
  }
}