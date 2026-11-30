class Anime {
  final String id;
  final String name;
  final String desc;
  final String image;
  final String rating;

  const Anime({
    required this.id,
    required this.name,
    required this.desc,
    required this.image,
    required this.rating,
  });

  factory Anime.fromJson(Map<String, dynamic> data) {
    final attributes = data["attributes"] as Map<String, dynamic>? ?? {};

    final id = data["id"]?.toString() ?? "";

    final name = attributes["canonicalTitle"]?.toString()
        ?? attributes["slug"]?.toString()
        ?? "Unknown";

    final description = attributes["description"]?.toString();

    final desc = (description == null || description.trim().isEmpty)
        ? "No description"
        : description;

    final posterImage = attributes["posterImage"];

    final image = posterImage is Map<String, dynamic>
        ? posterImage["medium"]?.toString() ?? ""
        : "";

    final rating = attributes["averageRating"]?.toString() ?? "N/A";

    return Anime(
      id: id,
      name: name,
      desc: desc,
      image: image,
      rating: rating,
    );
  }
}
