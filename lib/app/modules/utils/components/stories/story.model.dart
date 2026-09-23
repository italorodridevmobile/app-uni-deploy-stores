class Story {
  final int? id;
  final String? title;
  final String? category;
  final String? description;
  final String? type;
  final String? bg;
  final String? time;
  final bool? isLive;
  final bool? emphasis;
  final String? url;
  final String? date;

  Story({
    this.id,
    this.title,
    this.category,
    this.description,
    this.type,
    this.bg,
    this.time,
    this.isLive,
    this.emphasis,
    this.url,
    this.date,
  });

  factory Story.fromJson(Map<String, dynamic> json) {
    return Story(
      id: json['id'],
      title: json['title'],
      category: json['category'],
      description: json['description'],
      type: json['type'],
      bg: json['bg'],
      time: json['time']?.toString(),
      isLive: json['isLive'],
      emphasis: json['emphasis'],
      url: json['url'],
      date: json['date'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'description': description,
      'type': type,
      'bg': bg,
      'time': time,
      'isLive': isLive,
      'emphasis': emphasis,
      'url': url,
      'date': date,
    };
  }
}

/// Deriva quanto tempo um Story deve ficar em tela a partir de [Story.time].
///
/// Aceita segundos ("5", "5.5") ou "mm:ss". Quando ausente/inválido, usa
/// [fallback]. Não se aplica a Stories de vídeo, cuja duração vem do próprio
/// player (ver [StoryVideo]).
extension StoryDurationX on Story {
  Duration displayDuration({Duration fallback = const Duration(seconds: 10)}) {
    final raw = time?.trim();
    if (raw == null || raw.isEmpty) return fallback;

    if (raw.contains(':')) {
      final parts = raw.split(':');
      if (parts.length == 2) {
        final minutes = int.tryParse(parts[0]);
        final seconds = int.tryParse(parts[1]);
        if (minutes != null && seconds != null) {
          final total = Duration(minutes: minutes, seconds: seconds);
          if (total > Duration.zero) return total;
        }
      }
      return fallback;
    }

    final seconds = double.tryParse(raw.replaceAll(',', '.'));
    if (seconds != null && seconds > 0) {
      return Duration(milliseconds: (seconds * 1000).round());
    }
    return fallback;
  }
}
