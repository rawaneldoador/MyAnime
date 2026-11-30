
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myanime_1/anime.dart';
import 'package:myanime_1/anime_card.dart';
import 'package:myanime_1/anime_service.dart';
import 'package:myanime_1/api_exception.dart';

import 'auth_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  final List<Anime> animes = [];
  final Set<String> favouriteIds = {};

  int offset = 0;
  int totalCount = 0;

  bool isLoading = false;
  bool hasNext = true;
  bool hasError = false;

  String searchQuery = '';

  Future<void> _loadFavouriteIds() async {
    final ids = await AuthService.getFavouriteIds();

    if (!mounted) return;

    setState(() {
      favouriteIds
        ..clear()
        ..addAll(ids);
    });
  }

  Future<void> _toggleFavourite(Anime anime) async {
    final isFavourite =
        await AuthService.toggleFavourite(anime.id);

    if (!mounted) return;

    setState(() {
      if (isFavourite) {
        favouriteIds.add(anime.id);
      } else {
        favouriteIds.remove(anime.id);
      }
    });
  }

  Future<void> _getData({bool refresh = false}) async {
    if (isLoading) return;
    if (!hasNext && !refresh) return;

    if (refresh) {
      setState(() {
        offset = 0;
        hasNext = true;
        hasError = false;
        totalCount = 0;
        animes.clear();
      });
    }

    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final page = await AnimeService.getAllData(
        offset: offset,
        searchQuery: searchQuery,
      );

      if (!mounted) return;

      setState(() {
        animes.addAll(page.animes);
        hasNext = page.hasNext;
        totalCount = page.totalCount;
        offset += 20;
        isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        hasError = true;
      });

      if (animes.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    }
  }

  Future<void> _search(String value) async {
    searchQuery = value.trim();
    await _getData(refresh: true);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _getData();
    }
  }

  @override
  void initState() {
    super.initState();

    debugPrint("Home: initState");

    _loadFavouriteIds();
    _getData();

    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget body;

    if (animes.isEmpty && isLoading) {
      body = const Center(
        child: CircularProgressIndicator(),
      );
    } else if (animes.isEmpty && hasError) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Failed to load anime."),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _getData,
              child: const Text("Retry"),
            ),
          ],
        ),
      );
    } else if (animes.isEmpty && searchQuery.isNotEmpty) {
      body = Center(
        child: Text('No results for "$searchQuery"'),
      );
    } else if (animes.isEmpty) {
      body = const Center(
        child: Text("No anime found."),
      );
    } else {
      body = RefreshIndicator(
        onRefresh: () => _getData(refresh: true),
        child: GridView.builder(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
          ),
          itemCount: animes.length + (isLoading ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == animes.length) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final anime = animes[index];

            return AnimeCard(
              anime: anime,
              isFavourite: favouriteIds.contains(anime.id),
              onFavouriteTap: () => _toggleFavourite(anime),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('MyAnime'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(65),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: _search,
              decoration: InputDecoration(
                hintText: 'Search anime...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _search('');
                  },
                ),
                border: const OutlineInputBorder(),
                filled: true,
              ),
            ),
          ),
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              child: Text(
                'MyAnime',
                style: TextStyle(fontSize: 24),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context);
                context.go('/home');
              },
            ),
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Favourites'),
              onTap: () {
                context.push('/fav');
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
             onTap: () async {
                 Navigator.pop(context);

                await context.push('/fav');

               if (!mounted) return;

               await _loadFavouriteIds();
},
            ),
          ],
        ),
      ),
      body: body,
    );
  }
}

