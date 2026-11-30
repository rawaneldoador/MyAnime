
import 'package:dio/dio.dart';
import 'package:myanime_1/anime.dart';
import 'package:myanime_1/api_client.dart';
import 'package:myanime_1/api_exception.dart';

class AnimePage {
  final List<Anime> animes;
  final bool hasNext;
  final int totalCount;

  const AnimePage({
    required this.animes,
    required this.hasNext,
    required this.totalCount,
  });
}

class AnimeService {
  static Future<AnimePage> getAllData({
    int offset = 0,
    String searchQuery = '',
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        "page[offset]": offset,
        "page[limit]": 20,
        "fields[anime]":
            "canonicalTitle,slug,description,averageRating,posterImage",
      };

      if (searchQuery.isNotEmpty) {
        queryParameters["filter[text]"] = searchQuery;
      }

      final response = await ApiClient.dio.get(
        "/anime",
        queryParameters: queryParameters,
      );

      final responseData = response.data as Map<String, dynamic>;
      final data = responseData["data"] as List;
      final links = responseData["links"] as Map<String, dynamic>?;
      final meta = responseData["meta"] as Map<String, dynamic>?;

      final List<Anime> animes = [];

      for (final item in data) {
        if (item is! Map<String, dynamic>) continue;

        try {
          animes.add(Anime.fromJson(item));
        } catch (e) {
          continue;
        }
      }

      return AnimePage(
        animes: animes,
        hasNext: links?["next"] != null,
        totalCount: (meta?["count"] as num?)?.toInt() ?? 0,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw const ApiException(
        "Failed to read data from the server.",
      );
    }
  }

  // Fetch all favourite anime IDs in one API request.
  static Future<List<Anime>> getFavourites(
    List<String> ids,
  ) async {
    if (ids.isEmpty) return [];

    try {
      final response = await ApiClient.dio.get(
        "/anime",
        queryParameters: {
          "filter[id]": ids.join(','),
          "page[limit]": ids.length,
          "fields[anime]":
              "canonicalTitle,slug,description,averageRating,posterImage",
        },
      );

      final data = response.data["data"] as List;

      final List<Anime> animes = [];

      for (final item in data) {
        if (item is! Map<String, dynamic>) continue;

        try {
          animes.add(Anime.fromJson(item));
        } catch (e) {
          continue;
        }
      }

      return animes;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw const ApiException(
        "Failed to load favourites.",
      );
    }
  }
}
