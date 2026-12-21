enum MatchType {
  exact,
  synonym,
  fuzzy,
  partial,
  ambiguous,
  notFound,
}

class HeaderMatch {
  final String requestedHeader;
  final String? matchedHeader;
  final MatchType matchType;
  final double confidence;
  final List<String> alternatives;

  const HeaderMatch({
    required this.requestedHeader,
    required this.matchedHeader,
    required this.matchType,
    required this.confidence,
    this.alternatives = const [],
  });

  bool get isMatched => matchedHeader != null;

  bool get needsConfirmation {
    return matchType == MatchType.ambiguous;
  }
}