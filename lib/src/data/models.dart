import 'package:flutter/material.dart';

import '../core/theme/clay.dart';

/// Content difficulty — FR-14 (A). Beginner = Cyan · Intermediate = Magenta · Advanced = Lime.
enum Difficulty { beginner, intermediate, advanced }

extension DifficultyX on Difficulty {
  String get label => switch (this) {
    Difficulty.beginner => 'Beginner',
    Difficulty.intermediate => 'Intermediate',
    Difficulty.advanced => 'Advanced',
  };

  /// Filter chip / tag key, matches PRD `?difficulty=`.
  String get key => name;

  Color get color => switch (this) {
    Difficulty.beginner => Clay.accent,
    Difficulty.intermediate => Clay.accent2,
    Difficulty.advanced => Clay.accent3,
  };

  Color get deep => switch (this) {
    Difficulty.beginner => Clay.accentDeep,
    Difficulty.intermediate => Clay.accent2Deep,
    Difficulty.advanced => Clay.accent3Deep,
  };

  static Difficulty parse(String? value) => Difficulty.values.firstWhere(
    (d) => d.key == value,
    orElse: () => Difficulty.beginner,
  );
}

class CodeBlock {
  final String title;
  final String code;
  final bool safe;
  const CodeBlock({required this.title, required this.code, this.safe = false});
}

class ModuleStep {
  final String title;
  final String body;
  const ModuleStep(this.title, this.body);
}

class ModuleSection {
  final String? heading;
  final List<String> paragraphs;
  final CodeBlock? code;
  final List<ModuleStep> steps;
  const ModuleSection({
    this.heading,
    this.paragraphs = const [],
    this.code,
    this.steps = const [],
  });
}

class LearningModule {
  final String id;
  final int number;
  final String title;
  final String summary;
  final Difficulty difficulty;

  /// Null bila server tidak menyediakan durasi; UI menyembunyikan chip-nya.
  final int? minutes;
  final List<ModuleSection> sections;
  int readProgress;
  bool markedDone;

  LearningModule({
    required this.id,
    required this.number,
    required this.title,
    required this.summary,
    required this.difficulty,
    this.minutes,
    required this.sections,
    this.readProgress = 0,
    this.markedDone = false,
  });

  bool get done => markedDone || readProgress >= 100;
  int get percent => markedDone ? 100 : readProgress;
}

class SimInfo {
  final String key;
  final String title;
  final String desc;
  final Difficulty difficulty;
  final String meta;
  final String mission;
  final List<ModuleStep> howTo;
  final List<String> insights;
  final String notifMission;
  int progress;
  int? best;

  SimInfo({
    required this.key,
    required this.title,
    required this.desc,
    required this.difficulty,
    required this.meta,
    required this.mission,
    required this.howTo,
    required this.insights,
    required this.notifMission,
    this.progress = 0,
    this.best,
  });
}

class SimResult {
  final String sim;
  final bool correct;
  final int score;
  final String headline;
  final String detail;
  final List<String> insights;

  /// Jawaban mentah untuk backend; server yang menentukan `correct` dan `score`.
  final Map<String, dynamic> answers;
  final int durationSeconds;

  const SimResult({
    required this.sim,
    required this.correct,
    required this.score,
    required this.headline,
    required this.detail,
    required this.insights,
    this.answers = const {},
    this.durationSeconds = 0,
  });

  SimResult withDuration(int seconds) => SimResult(
    sim: sim,
    correct: correct,
    score: score,
    headline: headline,
    detail: detail,
    insights: insights,
    answers: answers,
    durationSeconds: seconds,
  );
}

class BadgeItem {
  final String name;
  final String glyph;
  final String trigger;
  final String shortTrigger;
  final bool lime;
  bool earned;
  String? earnedOn;

  BadgeItem({
    required this.name,
    required this.glyph,
    required this.trigger,
    required this.shortTrigger,
    this.lime = false,
    this.earned = false,
    this.earnedOn,
  });
}

enum ActivityKind { simulation, material, chat }

class ActivityItem {
  final String text;
  final DateTime time;
  final ActivityKind kind;
  const ActivityItem({required this.text, required this.time, required this.kind});
}

class SourceRef {
  final String title;
  final String excerpt;
  final String moduleId;
  const SourceRef({required this.title, required this.excerpt, required this.moduleId});

  /// Backend: `{id, judul, halaman}` → `{title: judul, excerpt: halaman ?? '', moduleId: id}`.
  factory SourceRef.fromJson(Map<String, dynamic> json) => SourceRef(
    title: '${json['judul'] ?? 'Materi'}',
    excerpt: json['halaman'] == null ? '' : '${json['halaman']}',
    moduleId: '${json['id'] ?? ''}',
  );
}

class ChatMessage {
  /// ID server; null untuk fallback lokal yang tidak tersimpan di MySQL.
  final int? id;
  final String role; // user | assistant
  final String text;
  final DateTime time;
  final List<SourceRef> sources;
  final bool fallback;

  /// ok | not_found | unsafe | error dari server, atau `offline` untuk fallback lokal.
  final String? status;
  int feedback; // 0 none, 1 like, -1 dislike

  ChatMessage({
    this.id,
    required this.role,
    required this.text,
    required this.time,
    this.sources = const [],
    this.fallback = false,
    this.status,
    this.feedback = 0,
  });

  bool get fromUser => role == 'user';

  factory ChatMessage.fromJson(Map<String, dynamic> json, {String? status}) {
    final fallback = status == 'error' || status == 'offline';
    return ChatMessage(
      id: (json['id'] as num?)?.toInt(),
      role: '${json['role'] ?? 'assistant'}',
      text: '${json['message'] ?? ''}',
      time: DateTime.tryParse('${json['created_at'] ?? ''}')?.toLocal() ?? DateTime.now(),
      sources: [
        for (final s in (json['source_refs'] as List? ?? const []))
          if (s is Map) SourceRef.fromJson(Map<String, dynamic>.from(s)),
      ],
      fallback: fallback,
      status: status,
      feedback: (json['feedback'] as num?)?.toInt() ?? 0,
    );
  }

  ChatMessage withFeedback(int value) => ChatMessage(
    id: id,
    role: role,
    text: text,
    time: time,
    sources: sources,
    fallback: fallback,
    status: status,
    feedback: value,
  );
}

class ChatSession {
  final int id;
  final String title;
  final int messagesCount;
  final DateTime updatedAt;

  const ChatSession({
    required this.id,
    required this.title,
    required this.updatedAt,
    this.messagesCount = 0,
  });

  factory ChatSession.fromJson(Map<String, dynamic> json) => ChatSession(
    id: (json['id'] as num?)?.toInt() ?? 0,
    title: '${json['title'] ?? 'Sesi Baru'}',
    messagesCount: (json['messages_count'] as num?)?.toInt() ?? 0,
    updatedAt: DateTime.tryParse('${json['updated_at'] ?? ''}')?.toLocal() ?? DateTime.now(),
  );
}

/// Respons `POST /chat/sessions/{id}/messages`: satu giliran tanya-jawab.
class ChatTurn {
  final String status;
  final double? distance;
  final ChatSession session;
  final ChatMessage userMessage;
  final ChatMessage assistantMessage;

  const ChatTurn({
    required this.status,
    this.distance,
    required this.session,
    required this.userMessage,
    required this.assistantMessage,
  });

  factory ChatTurn.fromJson(Map<String, dynamic> json) {
    final status = '${json['status'] ?? 'error'}';
    return ChatTurn(
      status: status,
      distance: (json['distance'] as num?)?.toDouble(),
      session: ChatSession.fromJson(
        Map<String, dynamic>.from(json['session'] as Map? ?? const {}),
      ),
      userMessage: ChatMessage.fromJson(
        Map<String, dynamic>.from(json['user_message'] as Map? ?? const {}),
      ),
      assistantMessage: ChatMessage.fromJson(
        Map<String, dynamic>.from(json['assistant_message'] as Map? ?? const {}),
        status: status,
      ),
    );
  }
}

class Profile {
  String name;
  String email;
  int totalXp;

  Profile({required this.name, required this.email, required this.totalXp});

  static const xpPerLevel = 500;

  int get level => totalXp ~/ xpPerLevel + 1;
  int get xpInLevel => totalXp % xpPerLevel;
  int get xpForNext => xpPerLevel;

  String get rank => switch (level) {
    < 5 => 'Novice',
    < 10 => 'Apprentice',
    < 15 => 'Adept',
    < 20 => 'Expert',
    _ => 'Master',
  };

  int get rankIndex => switch (level) {
    < 5 => 1,
    < 10 => 2,
    < 15 => 3,
    < 20 => 4,
    _ => 5,
  };
}
