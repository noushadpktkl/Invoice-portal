import 'package:algolia_client_search/algolia_client_search.dart';
import 'package:flutter/foundation.dart';

class PanchayathSearchIndex {
  SearchClient client() {
    SearchClient? client;
    client = SearchClient(appId: '734OUEGOMV', apiKey: '21e0cb2eda3859efd9f668cedc693c9e');
    return client;
  }

  final String indexName = 'panchayath_index';

  /// Search across ALL documents in Style Number collection
  Future<Map<String, dynamic>> searchPanchayath({required String query, int page = 0, int hitsPerPage = 10}) async {
    try {
      final response = await client().search(
        searchMethodParams: SearchMethodParams(
          requests: [
            SearchForHits(
              indexName: indexName,
              query: query.trim(),
              page: page,
              hitsPerPage: hitsPerPage,
              // keep other relevance options as needed
              typoTolerance: true,
              ignorePlurals: true,
              removeStopWords: true,
            ),
          ],
        ),
      );

      final result = response.results.first;
      if (result == null) {
        debugPrint("⚠️ No results found from Algolia");
        return {"hits": [], "nbHits": 0, "nbPages": 0, "page": 0};
      }

      final hits = (result["hits"] as List?)?.cast<Map<String, dynamic>>() ?? [];
      final nbHits = result["nbHits"] ?? 0;
      final nbPages = result["nbPages"] ?? 0;
      final currentPage = result["page"] ?? 0;

      return {"hits": hits, "nbHits": nbHits, "nbPages": nbPages, "page": currentPage};
    } catch (e, st) {
      debugPrint("❌ Algolia search error: $e");
      debugPrint("Stack trace: $st");
      return {"hits": [], "nbHits": 0, "nbPages": 0, "page": 0};
    }
  }
}
