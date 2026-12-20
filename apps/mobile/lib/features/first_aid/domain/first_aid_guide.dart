class FirstAidGuide {
  const FirstAidGuide({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.steps,
    required this.warning,
    required this.reviewedBy,
    required this.reviewedAt,
    required this.sourceName,
    this.redFlags = const [],
    this.doList = const [],
    this.dontList = const [],
    this.tellDispatcher = const [],
    this.itemsToKeepHandy = const [],
    this.whileWaiting = const [],
  });

  final String id;
  final String title;
  final String category;
  final String summary;
  final List<String> steps;
  final String warning;
  final String reviewedBy;
  final String reviewedAt;
  final String sourceName;

  // Extended demo placeholder sections awaiting medical review.
  final List<String> redFlags;
  final List<String> doList;
  final List<String> dontList;
  final List<String> tellDispatcher;
  final List<String> itemsToKeepHandy;
  final List<String> whileWaiting;
}
