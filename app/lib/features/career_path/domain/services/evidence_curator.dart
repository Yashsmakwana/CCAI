import '../entities/evidence_packet.dart';

class EvidenceCurator {
  /// Cleans, deduplicates, and curates raw search results into a clean EvidencePacket.
  EvidencePacket curate(List<Map<String, String>> rawResults) {
    final List<EvidenceItem> items = [];
    final Set<String> seenContent = {};

    for (final raw in rawResults) {
      final title = raw['title'] ?? '';
      final url = raw['url'] ?? '';
      var content = raw['content'] ?? '';

      if (title.isEmpty || content.isEmpty) continue;

      // 1. Extract source domain from URL
      final sourceDomain = _extractDomain(url);

      // 2. Clean content and strip raw URLs to prevent hallucinations
      content = _stripUrls(content);

      // 3. Deduplicate exact or whitespace-ignored content matches
      final contentKey = content.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '');
      if (seenContent.contains(contentKey)) continue;
      seenContent.add(contentKey);

      items.add(EvidenceItem(
        title: title,
        sourceDomain: sourceDomain,
        content: content,
      ));
    }

    return EvidencePacket(items: items);
  }

  String _extractDomain(String url) {
    if (url.isEmpty) return 'unknown';
    try {
      final uri = Uri.parse(url);
      return uri.host.replaceFirst('www.', '');
    } catch (_) {
      final match = RegExp(r'^(?:https?:\/\/)?(?:www\.)?([^\/]+)').firstMatch(url);
      if (match != null && match.groupCount >= 1) {
        return (match.group(1) ?? 'unknown').replaceFirst('www.', '');
      }
    }
    return 'unknown';
  }

  String _stripUrls(String text) {
    var cleaned = text;
    // Strip standard http/https links
    cleaned = cleaned.replaceAll(RegExp(r'https?://[^\s)]+'), '[link]');
    
    // Strip standalone domain patterns
    cleaned = cleaned.replaceAll(RegExp(r'\b[a-zA-Z0-9\-]+\.(com|org|net|edu|gov|io|dev|co)\b'), '[domain]');
    
    return cleaned;
  }
}
