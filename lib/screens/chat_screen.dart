import 'package:flutter/material.dart';
import 'package:whats_app_clone/models/chat_data_model.dart';

class ChatMessage {
  final String text;
  final bool isSentByMe;
  final DateTime timestamp;
  bool isDeletedForEveryone;

  ChatMessage({
    required this.text,
    required this.isSentByMe,
    required this.timestamp,
    this.isDeletedForEveryone = false,
  });
}

class ChatScreen extends StatefulWidget {
  final ChatDataModel chatData;

  const ChatScreen({super.key, required this.chatData});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static List<ChatMessage> sessionDatabase = [
    ChatMessage(
        text: "Hey! How are you doing today?",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 10))),
    ChatMessage(
        text: "I'm doing great! Just working on the WhatsApp clone project.",
        isSentByMe: true,
        timestamp: DateTime.now().subtract(const Duration(minutes: 8))),
    ChatMessage(
        text: "That sounds awesome! Let me know if you need any help.",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 5))),
  ];

  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    setState(() {
      sessionDatabase.add(ChatMessage(
        text: _messageController.text.trim(),
        isSentByMe: true,
        timestamp: DateTime.now(),
      ));
      _messageController.clear();
      _isTyping = false;
    });

    // Auto-scroll to bottom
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

  void _deleteForMe(int index) {
    setState(() {
      sessionDatabase.removeAt(index);
    });
    Navigator.pop(context);
  }

  void _deleteForEveryone(int index) {
    setState(() {
      sessionDatabase[index].isDeletedForEveryone = true;
    });
    Navigator.pop(context);
  }

  void _showDeleteOptions(int index) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.delete),
                title: const Text('Delete for me'),
                onTap: () => _deleteForMe(index),
              ),
              if (sessionDatabase[index].isSentByMe && !sessionDatabase[index].isDeletedForEveryone)
                ListTile(
                  leading: const Icon(Icons.delete_forever),
                  title: const Text('Delete for everyone'),
                  onTap: () => _deleteForEveryone(index),
                ),
            ],
          ),
        );
      },
    );
  }

  void _showCallingDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: const Color(0xFF075E54),
        insetPadding: EdgeInsets.zero,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 60,
                backgroundColor: Colors.white24,
                child: Icon(Icons.person, size: 80, color: Colors.white),
              ),
              const SizedBox(height: 30),
              Text(
                widget.chatData.name,
                style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text("Calling...", style: TextStyle(color: Colors.white70, fontSize: 18)),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 60),
                child: FloatingActionButton(
                  backgroundColor: Colors.red,
                  onPressed: () => Navigator.pop(context),
                  child: const Icon(Icons.call_end, color: Colors.white, size: 30),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFECE5DD),
      appBar: AppBar(
        backgroundColor: const Color(0xFF075E54),
        iconTheme: const IconThemeData(color: Colors.white),
        leadingWidth: 70,
        leading: InkWell(
          onTap: () => Navigator.pop(context),
          child: Row(
            children: [
              const SizedBox(width: 8),
              const Icon(Icons.arrow_back, size: 24),
              const SizedBox(width: 4),
              CircleAvatar(
                radius: 16,
                backgroundImage: AssetImage(widget.chatData.imagePath),
              ),
            ],
          ),
        ),
        title: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ContactInfoScreen(chatData: widget.chatData)),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.chatData.name,
                style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const Text("online", style: TextStyle(fontSize: 12, color: Colors.white70)),
            ],
          ),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.videocam), onPressed: _showCallingDialog),
          IconButton(icon: const Icon(Icons.call), onPressed: _showCallingDialog),
          PopupMenuButton<String>(
            onSelected: (value) {
              // هذا السطر يظهر رسالة صغيرة بالأسفل عند اختيار أي عنصر لتشعر بالتفاعل
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("تم الضغط على: $value")),
              );
            },
            itemBuilder: (BuildContext context) {
              return const [
                PopupMenuItem(value: "View contact", child: Text("View contact")),
                PopupMenuItem(value: "Media, links, and docs", child: Text("Media, links, and docs")),
                PopupMenuItem(value: "Search", child: Text("Search")),
                PopupMenuItem(value: "Mute notifications", child: Text("Mute notifications")),
                PopupMenuItem(value: "Wallpaper", child: Text("Wallpaper")),
                PopupMenuItem(value: "More", child: Text("More")),
              ];
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background pattern (simplified)
          Positioned.fill(
            child: Opacity(
              opacity: 0.05,
              child: Image.network(
                "https://user-images.githubusercontent.com/15075759/28719144-86dc0f70-73b1-11e7-911d-60d70fcded21.png",
                fit: BoxFit.cover,
              ),
            ),
          ),
          Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
                  itemCount: sessionDatabase.length,
                  itemBuilder: (context, index) {
                    final message = sessionDatabase[index];
                    return GestureDetector(
                      onLongPress: () => _showDeleteOptions(index),
                      child: Align(
                        alignment: message.isSentByMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                          decoration: BoxDecoration(
                            color: message.isSentByMe ? const Color(0xFFDCF8C6) : Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(12),
                              topRight: const Radius.circular(12),
                              bottomLeft: message.isSentByMe ? const Radius.circular(12) : Radius.zero,
                              bottomRight: message.isSentByMe ? Radius.zero : const Radius.circular(12),
                            ),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 2, offset: const Offset(0, 1))
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              if (message.isDeletedForEveryone)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(Icons.block, size: 14, color: Colors.grey),
                                    SizedBox(width: 5),
                                    Text(
                                      "You deleted this message",
                                      style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey, fontSize: 14),
                                    ),
                                  ],
                                )
                              else
                                Text(
                                  message.text,
                                  style: const TextStyle(fontSize: 16, color: Colors.black87),
                                ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "${message.timestamp.hour.toString().padLeft(2, '0')}:${message.timestamp.minute.toString().padLeft(2, '0')}",
                                    style: const TextStyle(fontSize: 10, color: Colors.black45),
                                  ),
                                  if (message.isSentByMe && !message.isDeletedForEveryone) ...[
                                    const SizedBox(width: 4),
                                    const Icon(Icons.done_all, size: 14, color: Colors.blue),
                                  ]
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                color: Colors.transparent,
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.emoji_emotions_outlined, color: Colors.grey),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _messageController,
                                onChanged: (val) {
                                  setState(() {
                                    _isTyping = val.trim().isNotEmpty;
                                  });
                                },
                                decoration: const InputDecoration(
                                  hintText: "Message",
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                            const Icon(Icons.attach_file, color: Colors.grey),
                            const SizedBox(width: 10),
                            if (!_isTyping) const Icon(Icons.camera_alt, color: Colors.grey),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    GestureDetector(
                      onTap: () {
                        if (_isTyping) {
                          _sendMessage();
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Voice not available")),
                          );
                        }
                      },
                      child: CircleAvatar(
                        backgroundColor: const Color(0xFF075E54),
                        radius: 24,
                        child: Icon(_isTyping ? Icons.send : Icons.mic, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ContactInfoScreen extends StatelessWidget {
  final ChatDataModel chatData;
  const ContactInfoScreen({super.key, required this.chatData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Contact info", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF075E54),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Center(
              child: Hero(
                tag: 'profile_${chatData.name}',
                child: CircleAvatar(
                  radius: 80,
                  backgroundImage: AssetImage(chatData.imagePath),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              chatData.name,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 5),
            const Text(
              "+1 234 567 8901",
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildActionIcon(Icons.call, "Audio"),
                _buildActionIcon(Icons.videocam, "Video"),
                _buildActionIcon(Icons.search, "Search"),
              ],
            ),
            const Divider(thickness: 1, height: 40),
            const ListTile(
              leading: Icon(Icons.notifications, color: Colors.grey),
              title: Text("Mute notifications"),
              trailing: Switch(value: false, onChanged: null),
            ),
            const ListTile(
              leading: Icon(Icons.music_note, color: Colors.grey),
              title: Text("Custom notifications"),
            ),
            const ListTile(
              leading: Icon(Icons.photo, color: Colors.grey),
              title: Text("Media visibility"),
            ),
            const Divider(thickness: 1),
            const ListTile(
              leading: Icon(Icons.lock, color: Colors.grey),
              title: Text("Encryption"),
              subtitle: Text("Messages and calls are end-to-end encrypted. Tap to verify."),
            ),
            const ListTile(
              leading: Icon(Icons.timer, color: Colors.grey),
              title: Text("Disappearing messages"),
              subtitle: Text("Off"),
            ),
            const Divider(thickness: 1),
            ListTile(
              leading: const Icon(Icons.block, color: Colors.red),
              title: Text("Block ${chatData.name}", style: const TextStyle(color: Colors.red)),
            ),
            ListTile(
              leading: const Icon(Icons.thumb_down, color: Colors.red),
              title: Text("Report ${chatData.name}", style: const TextStyle(color: Colors.red)),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildActionIcon(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF075E54), size: 28),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(color: const Color(0xFF075E54))),
      ],
    );
  }
}
