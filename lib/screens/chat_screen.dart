import 'package:flutter/material.dart';
import '../models/mesh_message.dart';
import '../services/mesh_service.dart';
import '../theme/tactical_theme.dart';
import '../widgets/message_bubble.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final MeshService _mesh = MeshService();
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String _filterText = '';

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    _mesh.sendMessage(text: text);
    _textController.clear();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  List<MeshMessage> get _filteredMessages {
    final msgs = _mesh.messages;
    if (_filterText.isEmpty) return msgs;
    final lower = _filterText.toLowerCase();
    return msgs.where((m) {
      return m.senderPseudoName.toLowerCase().contains(lower) ||
          m.payloadText.toLowerCase().contains(lower);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _mesh,
      builder: (context, _) {
        final messages = _filteredMessages;
        return Column(
          children: [
            // Filter bar
            if (_filterText.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: TacticalTheme.surface,
                child: Row(
                  children: [
                    Icon(Icons.search, size: 16, color: TacticalTheme.textSecondary),
                    const SizedBox(width: 8),
                    Text(
                      'Filtering: "$_filterText"',
                      style: TacticalTheme.bodySmall,
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => setState(() => _filterText = ''),
                      child: const Icon(Icons.close, size: 16, color: TacticalTheme.textSecondary),
                    ),
                  ],
                ),
              ),

            // Message list
            Expanded(
              child: messages.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.wifi_tethering,
                            size: 64,
                            color: TacticalTheme.textDim.withOpacity(0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'NO MESSAGES YET',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: TacticalTheme.textDim,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Messages from the mesh network will appear here.\n'
                            'Messages automatically relay through nearby nodes.',
                            textAlign: TextAlign.center,
                            style: TacticalTheme.bodySmall,
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final msg = messages[index];
                        return MessageBubble(
                          message: msg,
                          isOwnMessage: msg.senderDeviceId == _mesh.deviceId,
                        );
                      },
                    ),
            ),

            // Input bar
            Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
              decoration: BoxDecoration(
                color: TacticalTheme.surface,
                border: Border(
                  top: BorderSide(color: TacticalTheme.border),
                ),
              ),
              child: Row(
                children: [
                  // Filter toggle
                  GestureDetector(
                    onTap: () {
                      // Quick filter for SOS messages
                      setState(() {
                        _filterText = _filterText == '🚨' ? '' : '🚨';
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _filterText.contains('🚨')
                            ? TacticalTheme.danger.withOpacity(0.2)
                            : TacticalTheme.surfaceLight,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _filterText.contains('🚨')
                              ? TacticalTheme.danger.withOpacity(0.5)
                              : TacticalTheme.border,
                        ),
                      ),
                      child: Icon(
                        Icons.warning_rounded,
                        size: 20,
                        color: _filterText.contains('🚨')
                            ? TacticalTheme.danger
                            : TacticalTheme.textDim,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Text input
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      style: TacticalTheme.body,
                      decoration: InputDecoration(
                        hintText: 'Type a broadcast message...',
                        hintStyle: TextStyle(color: TacticalTheme.textDim),
                        fillColor: TacticalTheme.surfaceLight,
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: TacticalTheme.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: TacticalTheme.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: TacticalTheme.primary.withOpacity(0.5)),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                      maxLines: 1,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Send button
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: TacticalTheme.primary.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: TacticalTheme.primary.withOpacity(0.4),
                        ),
                      ),
                      child: Icon(
                        Icons.send_rounded,
                        size: 20,
                        color: TacticalTheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
