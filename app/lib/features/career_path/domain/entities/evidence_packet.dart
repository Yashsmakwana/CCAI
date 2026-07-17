class EvidenceItem {
  final String title;
  final String sourceDomain;
  final String content;

  const EvidenceItem({
    required this.title,
    required this.sourceDomain,
    required this.content,
  });
}

class EvidencePacket {
  final List<EvidenceItem> items;

  const EvidencePacket({required this.items});

  String toIntelligenceBlock() {
    if (items.isEmpty) return '';
    final buffer = StringBuffer();
    buffer.writeln('<MARKET_INTELLIGENCE>');
    for (final item in items) {
      buffer.writeln('Source: ${item.title} (${item.sourceDomain})');
      buffer.writeln(item.content);
      buffer.writeln('---');
    }
    buffer.writeln('</MARKET_INTELLIGENCE>');
    return buffer.toString();
  }
}
