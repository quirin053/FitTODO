import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';

/// What the user has set up for the shared folders and profiles. Everything
/// here is private and the same on all own devices.
class Roles {
  const Roles([this._settings = const {}]);

  /// Only what concerns spaces, so that nothing else makes a difference.
  factory Roles.of(Map<String, String> settings) => Roles({
    for (final MapEntry(:key, :value) in settings.entries)
      if (_kinds.contains(key.split(':').first)) key: value,
  });

  static const _kinds = {
    'me', 'since', 'purse', 'skill', 'news', 'today', 'times', //
  };

  final Map<String, String> _settings;

  /// The person that the user is in [space].
  String? me(String? space) => _settings['me:$space'];

  /// Whether this person is the user, in whatever space.
  bool isMe(String person) => _people.contains(person);
  Iterable<String> get _people => [
    for (final MapEntry(:key, :value) in _settings.entries)
      if (key.startsWith('me:')) value,
  ];

  /// When the user joined [space]. What was closed before brings nothing.
  int? since(String space) => int.tryParse(_settings['since:$space'] ?? '');

  /// The own account that gets what [standIn] stands for. Empty for none, null
  /// if nothing was chosen.
  String? purse(String standIn) => _settings['purse:$standIn'];

  /// Gets the experience of tasks in [space] that name no other skill.
  String? skill(String? space) => _settings['skill:$space'];

  /// Whether "Heute" and reminders also have what is up to others alone.
  bool sees(String space) => _settings['today:$space'] == '1';

  /// Whether the others see how much time was tracked.
  bool showsTime(String space) => _settings['times:$space'] == '1';

  Set<News> news(String space) => switch (_settings['news:$space']) {
    null => const {News.assigned},
    final s => {
      for (final n in News.values)
        if (s.split(',').contains(n.name)) n,
    },
  };

  @override
  bool operator ==(Object other) =>
      other is Roles &&
      other._settings.length == _settings.length &&
      _settings.entries.every((e) => other._settings[e.key] == e.value);

  @override
  int get hashCode => Object.hashAllUnordered(_settings.values);
}

/// What the app tells of what others do.
enum News {
  assigned('Dir zugewiesen'),
  added('Neue Tasks'),
  done('Erledigte Tasks');

  const News(this.label);
  final String label;
}

final rolesProvider = Provider(
  (ref) => Roles.of(ref.watch(settingsProvider).value ?? const {}),
);
