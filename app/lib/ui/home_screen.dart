import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/learning.dart';
import '../state/app_controller.dart';
import 'scene_canvas.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _promptController = TextEditingController();
  int _phoneTab = 0;

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appControllerProvider);
    final controller = ref.read(appControllerProvider.notifier);
    final wide = MediaQuery.sizeOf(context).width >= 1050;

    if (!state.isReady) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        titleSpacing: wide ? 20 : 16,
        title: const Row(
          children: [
            Icon(Icons.graphic_eq_rounded, color: Color(0xFF63D8E8)),
            SizedBox(width: 10),
            Text('VoxVision AI', style: TextStyle(fontWeight: FontWeight.w700)),
            SizedBox(width: 10),
            _DemoBadge(),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Check backend connection',
            onPressed: controller.checkBackend,
            icon: const Icon(Icons.cloud_outlined),
          ),
          if (wide) const SizedBox(width: 12),
        ],
      ),
      body: wide
          ? _buildDesktop(context, state, controller)
          : _buildPhone(context, state, controller),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _phoneTab,
              onDestinationSelected: (index) => setState(() => _phoneTab = index),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), label: 'Learn'),
                NavigationDestination(icon: Icon(Icons.bookmarks_outlined), label: 'Sessions'),
                NavigationDestination(icon: Icon(Icons.travel_explore), label: 'Research'),
              ],
            ),
    );
  }

  Widget _buildDesktop(BuildContext context, AppState state, AppController controller) {
    return Row(
      children: [
        SizedBox(
          width: 250,
          child: _SessionSidebar(
            sessions: state.sessions,
            selectedId: state.selectedSessionId,
            error: state.error,
            onSelect: controller.selectSession,
            onRename: _renameSession,
            onCreate: controller.createSession,
            onDelete: controller.deleteSession,
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SceneHeader(scene: state.selectedSession.scene),
                const SizedBox(height: 14),
                Expanded(child: SceneCanvas(scene: state.selectedSession.scene)),
                const SizedBox(height: 14),
                _PromptComposer(
                  controller: _promptController,
                  isProcessing: state.isProcessing,
                  onSubmit: _submit,
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          width: 310,
          child: _ConversationPanel(
            messages: state.selectedSession.messages,
            backendStatus: state.backendStatus,
            error: state.error,
          ),
        ),
      ],
    );
  }

  Widget _buildPhone(BuildContext context, AppState state, AppController controller) {
    final session = state.selectedSession;
    switch (_phoneTab) {
      case 1:
        return _SessionLibrary(
          sessions: state.sessions,
          selectedId: state.selectedSessionId,
          error: state.error,
          onSelect: (id) async {
            await controller.selectSession(id);
            if (mounted) setState(() => _phoneTab = 0);
          },
          onRename: _renameSession,
          onCreate: controller.createSession,
          onDelete: controller.deleteSession,
        );
      case 2:
        return _ResearchPanel(
          backendStatus: state.backendStatus,
          error: state.error,
          onCheckBackend: controller.checkBackend,
        );
      default:
        return Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
          child: Column(
            children: [
              _SceneHeader(scene: session.scene),
              const SizedBox(height: 10),
              Expanded(child: SceneCanvas(scene: session.scene)),
              if (session.messages.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: _PhoneConversationPreview(messages: session.messages),
                ),
              const SizedBox(height: 10),
              _PromptComposer(
                controller: _promptController,
                isProcessing: state.isProcessing,
                onSubmit: _submit,
              ),
              if (state.error != null) _ErrorBanner(message: state.error!),
            ],
          ),
        );
    }
  }

  Future<void> _submit() async {
    final prompt = _promptController.text;
    _promptController.clear();
    await ref.read(appControllerProvider.notifier).sendPrompt(prompt);
  }

  Future<void> _renameSession(String id) async {
    final session = ref
        .read(appControllerProvider)
        .sessions
        .firstWhere((session) => session.id == id);
    final title = await showDialog<String>(
      context: context,
      builder: (_) => _RenameSessionDialog(initialTitle: session.title),
    );
    if (title != null) {
      await ref.read(appControllerProvider.notifier).renameSession(id, title);
    }
  }
}

class _RenameSessionDialog extends StatefulWidget {
  const _RenameSessionDialog({required this.initialTitle});

  final String initialTitle;

  @override
  State<_RenameSessionDialog> createState() => _RenameSessionDialogState();
}

class _RenameSessionDialogState extends State<_RenameSessionDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialTitle);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Rename session'),
        content: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (value) => Navigator.of(context).pop(value),
          decoration: const InputDecoration(labelText: 'Session title'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(_controller.text),
            child: const Text('Save'),
          ),
        ],
      );
}

class _PhoneConversationPreview extends StatelessWidget {
  const _PhoneConversationPreview({required this.messages});

  final List<ChatMessage> messages;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(child: _MessageBubble(message: messages.last)),
          IconButton(
            tooltip: 'View conversation',
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (context) => SafeArea(
                child: SizedBox(
                  height: MediaQuery.sizeOf(context).height * .7,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Conversation',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.all(14),
                          children: [
                            for (final message in messages) _MessageBubble(message: message),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            icon: const Icon(Icons.forum_outlined),
          ),
        ],
      );
}

class _DemoBadge extends StatelessWidget {
  const _DemoBadge();

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFF25213E),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          child: Text(
            'DEMO',
            style: TextStyle(fontSize: 10, color: Color(0xFFC7B7FF), letterSpacing: .8),
          ),
        ),
      );
}

class _SceneHeader extends StatelessWidget {
  const _SceneHeader({required this.scene});
  final LearningScene scene;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(scene.title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 3),
                Text(scene.summary, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const Tooltip(
            message: 'Drag to pan; use the wheel or pinch gesture to zoom.',
            child: Icon(Icons.open_with, size: 19, color: Color(0xFF91A8C0)),
          ),
        ],
      );
}

class _PromptComposer extends StatelessWidget {
  const _PromptComposer({
    required this.controller,
    required this.isProcessing,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final bool isProcessing;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSubmit(),
              decoration: const InputDecoration(
                hintText: 'Ask about a topic or follow up…',
                prefixIcon: Icon(Icons.chat_bubble_outline),
                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(
            onPressed: isProcessing ? null : onSubmit,
            style: FilledButton.styleFrom(
              minimumSize: const Size(52, 52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: isProcessing
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.arrow_upward_rounded),
          ),
        ],
      );
}

class _SessionSidebar extends StatelessWidget {
  const _SessionSidebar({
    required this.sessions,
    required this.selectedId,
    required this.error,
    required this.onSelect,
    required this.onRename,
    required this.onCreate,
    required this.onDelete,
  });

  final List<LearningSession> sessions;
  final String selectedId;
  final String? error;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onRename;
  final VoidCallback onCreate;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.add),
                label: const Text('New session'),
              ),
            ),
          ),
          if (error != null) Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _ErrorBanner(message: error!),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(18, 4, 18, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('YOUR LIBRARY', style: TextStyle(fontSize: 11, letterSpacing: 1.2)),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                for (final session in sessions)
                  ListTile(
                    selected: session.id == selectedId,
                    leading: const Icon(Icons.account_tree_outlined, size: 20),
                    title: Text(session.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    onTap: () => onSelect(session.id),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Rename session',
                          onPressed: () => onRename(session.id),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                        ),
                        IconButton(
                          tooltip: 'Delete session',
                          onPressed: () => onDelete(session.id),
                          icon: const Icon(Icons.delete_outline, size: 18),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Saved on this device',
              style: TextStyle(color: Color(0xFF91A8C0), fontSize: 12),
            ),
          ),
        ],
      );
}

class _ConversationPanel extends StatelessWidget {
  const _ConversationPanel({
    required this.messages,
    required this.backendStatus,
    required this.error,
  });

  final List<ChatMessage> messages;
  final String backendStatus;
  final String? error;

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          border: Border(left: BorderSide(color: Color(0xFF243349))),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(18, 18, 18, 8),
              child: Text('Conversation', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(14),
                children: [
                  for (final message in messages) _MessageBubble(message: message),
                  if (error != null) _ErrorBanner(message: error!),
                ],
              ),
            ),
            _ResearchPanel(backendStatus: backendStatus),
          ],
        ),
      );
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) => Align(
        alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.all(12),
          constraints: const BoxConstraints(maxWidth: 270),
          decoration: BoxDecoration(
            color: message.isUser ? const Color(0xFF19364B) : const Color(0xFF152237),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(message.text, style: const TextStyle(fontSize: 13, height: 1.4)),
        ),
      );
}

class _ResearchPanel extends StatelessWidget {
  const _ResearchPanel({required this.backendStatus, this.error, this.onCheckBackend});
  final String backendStatus;
  final String? error;
  final VoidCallback? onCheckBackend;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Research & sources', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
                if (onCheckBackend != null)
                  IconButton(
                    tooltip: 'Check backend',
                    onPressed: onCheckBackend,
                    icon: const Icon(Icons.refresh, size: 18),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'PDF search, web sources, and image search are not connected in this demo. No sources are fabricated.',
              style: TextStyle(fontSize: 12, height: 1.45, color: Color(0xFFAABBD0)),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.circle, size: 8, color: Color(0xFF63D8E8)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    backendStatus,
                    style: const TextStyle(fontSize: 11, color: Color(0xFF91A8C0)),
                  ),
                ),
              ],
            ),
            if (error != null) _ErrorBanner(message: error!),
          ],
        ),
      );
}

class _SessionLibrary extends StatelessWidget {
  const _SessionLibrary({
    required this.sessions,
    required this.selectedId,
    required this.error,
    required this.onSelect,
    required this.onRename,
    required this.onCreate,
    required this.onDelete,
  });
  final List<LearningSession> sessions;
  final String selectedId;
  final String? error;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onRename;
  final VoidCallback onCreate;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(child: Text('Your sessions', style: Theme.of(context).textTheme.titleLarge)),
              IconButton(onPressed: onCreate, icon: const Icon(Icons.add), tooltip: 'New session'),
            ],
          ),
          if (error != null) _ErrorBanner(message: error!),
          for (final session in sessions)
            Card(
              child: ListTile(
                selected: session.id == selectedId,
                leading: const Icon(Icons.account_tree_outlined),
                title: Text(session.title),
                subtitle: const Text('Saved locally'),
                onTap: () => onSelect(session.id),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => onRename(session.id),
                      icon: const Icon(Icons.edit_outlined),
                      tooltip: 'Rename session',
                    ),
                    IconButton(
                      onPressed: () => onDelete(session.id),
                      icon: const Icon(Icons.delete_outline),
                      tooltip: 'Delete session',
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF40252C),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(message, style: const TextStyle(fontSize: 12, color: Color(0xFFFFC0C5))),
      );
}
