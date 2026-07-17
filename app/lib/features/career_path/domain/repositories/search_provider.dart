abstract class SearchProvider {
  /// Performs a search for the given query and returns a list of results.
  /// Each result map contains:
  /// - 'title': The title of the search result
  /// - 'url': The URL of the search result
  /// - 'content': The text snippet of the search result
  Future<List<Map<String, String>>> search(String query, {int limit = 5});
}
