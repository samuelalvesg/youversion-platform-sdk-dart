/// A Bible licence record (`GET /v1/licenses`).
class YouVersionLicense {
  const YouVersionLicense({
    required this.id,
    required this.name,
    required this.version,
    required this.organizationId,
    required this.html,
    required this.bibleIds,
    required this.contentTypes,
    required this.uri,
    this.agreedAt,
    this.yvpUserId,
  });

  factory YouVersionLicense.fromJson(Map<String, dynamic> json) {
    final agreed = json['agreed_dt'] as String?;
    return YouVersionLicense(
      id: json['id'] as int,
      name: json['name'] as String,
      version: json['version'] as int,
      organizationId: json['organization_id'] as String,
      html: json['html'] as String,
      bibleIds: (json['bible_ids'] as List<dynamic>? ?? const []).cast<int>(),
      contentTypes:
          (json['content_types'] as Map<String, dynamic>? ?? const {}).map((key, value) => MapEntry(key, value as int)),
      uri: json['uri'] as String,
      agreedAt: agreed == null ? null : DateTime.parse(agreed).toUtc(),
      yvpUserId: json['yvp_user_id'] as String?,
    );
  }

  final int id;
  final String name;
  final int version;
  final String organizationId;

  /// Licence text as HTML; rendering it is the caller's job.
  final String html;

  /// For a `bible_id` request, only the requested Bible.
  final List<int> bibleIds;

  /// Content type -> count; keys the SDK does not know are kept.
  final Map<String, int> contentTypes;
  final String uri;

  /// `agreed_dt`, UTC; `null` when nobody has agreed yet.
  final DateTime? agreedAt;
  final String? yvpUserId;
}
