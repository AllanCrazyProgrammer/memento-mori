class StoicQuote {
  final String text;
  final String author;
  final String? source;

  const StoicQuote({
    required this.text,
    required this.author,
    this.source,
  });
}
