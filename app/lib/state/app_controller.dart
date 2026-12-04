import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/learning.dart';
import '../services/backend_client.dart';
import '../services/session_repository.dart';

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  return SessionRepository();
});

final backendClientProvider = Provider<BackendClient>((ref) {
  final client = BackendClient();
  ref.onDispose(client.close);
  return client;
});

final appControllerProvider =
    StateNotifierProvider<AppController, AppState>((ref) {
  return AppController(
    ref.read(sessionRepositoryProvider),
    ref.read(backendClientProvider),
  )..initialize();
});

class AppState {
  const AppState({
    required this.sessions,
    required this.selectedSessionId,
    this.isReady = false,
    this.isProcessing = false,
    this.backendStatus = 'Not checked',
    this.error,
  });

  final List<LearningSession> sessions;
  final String selectedSessionId;
  final bool isReady;
  final bool isProcessing;
  final String backendStatus;
  final String? error;

  LearningSession get selectedSession =>
      sessions.firstWhere((session) => session.id == selectedSessionId);

  AppState copyWith({
    List<LearningSession>? sessions,
    String? selectedSessionId,
    bool? isReady,
    bool? isProcessing,
    String? backendStatus,
    String? error,
    bool clearError = false,
  }) =>
      AppState(
        sessions: sessions ?? this.sessions,
        selectedSessionId: selectedSessionId ?? this.selectedSessionId,
        isReady: isReady ?? this.isReady,
        isProcessing: isProcessing ?? this.isProcessing,
        backendStatus: backendStatus ?? this.backendStatus,
        error: clearError ? null : error ?? this.error,
      );
}

class AppController extends StateNotifier<AppState> {
  AppController(this._repository, this._backend)
      : super(AppState(sessions: [_initialSession()], selectedSessionId: 'sample-volcano'));

  final SessionRepository _repository;
  final BackendClient _backend;

  Future<void> initialize() async {
    try {
      final saved = await _repository.load();
      if (saved != null && saved.isNotEmpty) {
        state = state.copyWith(
          sessions: saved,
          selectedSessionId: saved.first.id,
          isReady: true,
        );
      } else {
        await _repository.save(state.sessions);
        state = state.copyWith(isReady: true);
      }
    } on Exception catch (error) {
      state = state.copyWith(
        isReady: true,
        error: 'Could not load saved sessions: $error',
      );
    }
  }

  Future<void> checkBackend() async {
    state = state.copyWith(backendStatus: 'Checking…');
    final status = await _backend.checkHealth();
    state = state.copyWith(backendStatus: status);
  }

  Future<void> selectSession(String id) async {
    if (state.sessions.any((session) => session.id == id)) {
      state = state.copyWith(selectedSessionId: id, clearError: true);
    }
  }

  Future<void> createSession() async {
    final now = DateTime.now();
    final session = LearningSession(
      id: '${now.microsecondsSinceEpoch}',
      title: 'New learning session',
      updatedAt: now,
      scene: _genericScene('Start with a topic'),
      messages: const [],
    );
    await _updateSessions([session, ...state.sessions], selectedId: session.id);
  }

  Future<void> renameSession(String id, String rawTitle) async {
    final title = rawTitle.trim();
    if (title.isEmpty) {
      state = state.copyWith(error: 'A session title cannot be empty.');
      return;
    }
    if (!state.sessions.any((session) => session.id == id)) return;
    final sessions = state.sessions
        .map(
          (session) => session.id == id
              ? session.copyWith(title: title, updatedAt: DateTime.now())
              : session,
        )
        .toList();
    await _updateSessions(sessions, selectedId: state.selectedSessionId);
  }

  Future<void> deleteSession(String id) async {
    if (state.sessions.length == 1) {
      state = state.copyWith(error: 'Keep at least one session in your library.');
      return;
    }
    final remaining = state.sessions.where((session) => session.id != id).toList();
    final selectedId =
        state.selectedSessionId == id ? remaining.first.id : state.selectedSessionId;
    await _updateSessions(remaining, selectedId: selectedId);
  }

  Future<void> sendPrompt(String rawPrompt) async {
    final prompt = rawPrompt.trim();
    if (prompt.isEmpty || state.isProcessing) return;
    state = state.copyWith(isProcessing: true, clearError: true);

    final current = state.selectedSession;
    final isFollowUp = _isFollowUp(prompt);
    final scene = _demoSceneFor(prompt, current.scene, isFollowUp);
    final answer = isFollowUp
        ? 'Updated the current demo scene to focus on your follow-up. This local example does not call an AI service.'
        : 'Created a local demo scene for “${_topic(prompt)}”. Connect an AI provider to generate custom explanations.';
    final updated = current.copyWith(
      title: current.messages.isEmpty ? _topic(prompt) : current.title,
      updatedAt: DateTime.now(),
      scene: scene,
      messages: [
        ...current.messages,
        ChatMessage(text: prompt, isUser: true, createdAt: DateTime.now()),
        ChatMessage(text: answer, isUser: false, createdAt: DateTime.now()),
      ],
    );
    await _updateSessions(
      state.sessions.map((session) => session.id == current.id ? updated : session).toList(),
      selectedId: current.id,
    );
    state = state.copyWith(isProcessing: false);
  }

  Future<void> _updateSessions(List<LearningSession> sessions, {required String selectedId}) async {
    state = state.copyWith(sessions: sessions, selectedSessionId: selectedId);
    try {
      await _repository.save(sessions);
    } on Exception catch (error) {
      state = state.copyWith(error: 'Could not save this session: $error');
    }
  }
}

LearningSession _initialSession() => LearningSession(
      id: 'sample-volcano',
      title: 'How volcanoes erupt',
      updatedAt: DateTime(2025, 1, 1),
      scene: _volcanoScene(),
      messages: [
        ChatMessage(
          text: 'Explain how a volcano erupts.',
          isUser: true,
          createdAt: _sampleTime,
        ),
        ChatMessage(
          text: 'Explore this sample diagram. Custom AI explanations are not enabled in demo mode.',
          isUser: false,
          createdAt: _sampleTime,
        ),
      ],
    );

final _sampleTime = DateTime(2025, 1, 1);

bool _isFollowUp(String prompt) {
  final lower = prompt.toLowerCase();
  return [
    'zoom',
    'focus',
    'highlight',
    'explain more',
    'this part',
    'that part',
    'change',
  ].any(lower.contains);
}

String _topic(String prompt) {
  final cleaned = prompt
      .replaceFirst(RegExp(r'^(explain|show|teach me about|what is)\s+', caseSensitive: false), '')
      .replaceAll(RegExp(r'[?.!]+$'), '')
      .trim();
  if (cleaned.isEmpty) return 'Learning session';
  return cleaned[0].toUpperCase() + cleaned.substring(1);
}

LearningScene _demoSceneFor(String prompt, LearningScene current, bool followUp) {
  final lower = prompt.toLowerCase();
  if (followUp) {
    final focus = lower.contains('magma') ? 'Magma chamber' : current.nodes.last.label;
    final nodes = current.nodes
        .map((node) => node.copyWith(highlighted: node.label.toLowerCase() == focus.toLowerCase()))
        .toList();
    return current.copyWith(
      summary: 'Follow-up focus: $focus. This is a local demo update.',
      nodes: nodes,
    );
  }
  if (lower.contains('volcano') || lower.contains('eruption')) return _volcanoScene();
  if (lower.contains('water cycle') || lower.contains('evaporation')) return _waterCycleScene();
  if (lower.contains('solar system') || lower.contains('planet')) return _solarSystemScene();
  if (lower.contains('photosynthesis') || lower.contains('plant')) return _photosynthesisScene();
  return _genericScene(_topic(prompt));
}

LearningScene _volcanoScene() => const LearningScene(
      title: 'How a volcano erupts',
      summary: 'Magma rises through the crust and escapes at the surface.',
      nodes: [
        SceneNode(id: 'magma', label: 'Magma chamber', detail: 'Molten rock below ground', x: .5, y: .79),
        SceneNode(id: 'conduit', label: 'Conduit', detail: 'Magma moves upward', x: .5, y: .52),
        SceneNode(id: 'crater', label: 'Crater', detail: 'Opening at the summit', x: .5, y: .24),
        SceneNode(id: 'ash', label: 'Ash & gas', detail: 'Released during an eruption', x: .78, y: .14),
      ],
      connectors: [
        ['magma', 'conduit'],
        ['conduit', 'crater'],
        ['crater', 'ash'],
      ],
    );

LearningScene _waterCycleScene() => const LearningScene(
      title: 'The water cycle',
      summary: 'Water moves continuously between land, oceans, and atmosphere.',
      nodes: [
        SceneNode(id: 'ocean', label: 'Collection', detail: 'Water gathers in oceans', x: .22, y: .78),
        SceneNode(id: 'sun', label: 'Evaporation', detail: 'Sunlight warms surface water', x: .25, y: .3),
        SceneNode(id: 'cloud', label: 'Condensation', detail: 'Vapor cools into clouds', x: .62, y: .22),
        SceneNode(id: 'rain', label: 'Precipitation', detail: 'Water returns to Earth', x: .76, y: .68),
      ],
      connectors: [
        ['ocean', 'sun'],
        ['sun', 'cloud'],
        ['cloud', 'rain'],
        ['rain', 'ocean'],
      ],
    );

LearningScene _solarSystemScene() => const LearningScene(
      title: 'Our solar system',
      summary: 'Planets orbit the Sun at different distances.',
      nodes: [
        SceneNode(id: 'sun', label: 'Sun', detail: 'Our star', x: .16, y: .5),
        SceneNode(id: 'earth', label: 'Earth', detail: 'Our home planet', x: .48, y: .5),
        SceneNode(id: 'mars', label: 'Mars', detail: 'The red planet', x: .74, y: .5),
      ],
      connectors: [
        ['sun', 'earth'],
        ['earth', 'mars'],
      ],
    );

LearningScene _photosynthesisScene() => const LearningScene(
      title: 'Photosynthesis',
      summary: 'Plants use light, water, and carbon dioxide to make sugars.',
      nodes: [
        SceneNode(id: 'light', label: 'Sunlight', detail: 'Energy input', x: .2, y: .22),
        SceneNode(id: 'water', label: 'Water', detail: 'Absorbed by roots', x: .2, y: .78),
        SceneNode(id: 'leaf', label: 'Leaf', detail: 'Where the process happens', x: .52, y: .5),
        SceneNode(id: 'sugar', label: 'Sugar + oxygen', detail: 'Products of the process', x: .82, y: .5),
      ],
      connectors: [
        ['light', 'leaf'],
        ['water', 'leaf'],
        ['leaf', 'sugar'],
      ],
    );

LearningScene _genericScene(String topic) => LearningScene(
      title: topic,
      summary: 'A starter diagram. Ask about a sample topic such as volcanoes or the water cycle.',
      nodes: [
        SceneNode(id: 'input', label: 'Key idea', detail: topic, x: .22, y: .5),
        const SceneNode(id: 'process', label: 'Process', detail: 'How it works', x: .5, y: .5),
        const SceneNode(id: 'result', label: 'Result', detail: 'What happens next', x: .78, y: .5),
      ],
      connectors: const [
        ['input', 'process'],
        ['process', 'result'],
      ],
    );
