/// Deeplink-Parsing: `/tool/<id>/<member>?feld=wert` (P3, EXT-033).
///
/// Warum eine eigene Funktion? Sie ist ohne UI testbar. Der Router ruft sie nur
/// auf; die Familie bekommt `member` als Wert, alle anderen Query-Parameter
/// werden zu Feldern (z. B. `?input=hello`).
library;

final class DeepLinkTarget {
  final String toolId;
  final String? member;
  final Map<String, Object?> values;

  const DeepLinkTarget(this.toolId, this.member, this.values);
}

/// Liefert `null`, wenn die URL kein Tool-Pfad ist.
DeepLinkTarget? parseToolLink(Uri uri) {
  final segments = uri.pathSegments;
  final index = segments.indexOf('tool');
  if (index < 0 || index + 1 >= segments.length) return null;

  final toolId = segments[index + 1];
  final member = index + 2 < segments.length
      ? segments[index + 2]
      : uri.queryParameters['member'];

  final values = <String, Object?>{
    for (final entry in uri.queryParameters.entries) entry.key: entry.value,
  }..remove('member');

  if (member != null && member.isNotEmpty) values['member'] = member;
  return DeepLinkTarget(toolId, member, values);
}
