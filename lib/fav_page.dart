
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myanime_1/anime.dart';
import 'package:myanime_1/anime_card.dart';
import 'package:myanime_1/anime_service.dart';
import 'package:myanime_1/api_exception.dart';

import 'auth_service.dart';

class FavPage extends StatefulWidget {
  const FavPage({super.key});

  @override
  State<FavPage> createState() => _FavPageState();
}

class _FavPageState extends State<FavPage> {
  List<Anime> favourites = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadFavourites();
  }

  Future<void> _loadFavourites() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final ids = await AuthService.getFavouriteIds();

      if (!mounted) return;

      if (ids.isEmpty) {
        setState(() {
          favourites = [];
          isLoading = false;
        });
        return;
      }

      // All favourite anime are fetched in one API request.
      final result = await AnimeService.getFavourites(ids);

      if (!mounted) return;

      setState(() {
        favourites = result;
        isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.message;
        isLoading = false;
      });
    }
  }

  Future<void> _removeFavourite(Anime anime) async {
    // Remove immediately from the displayed list.
    setState(() {
      favourites.removeWhere((item) => item.id == anime.id);
    });

    await AuthService.toggleFavourite(anime.id);
  }

  @override
  Widget build(BuildContext context) {
    Widget body;

    if (isLoading) {
      body = const Center(
        child: CircularProgressIndicator(),
      );
    } else if (errorMessage != null) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(errorMessage!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadFavourites,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    } else if (favourites.isEmpty) {
      body = const Center(
        child: Text('No favourites yet'),
      );
    } else {
      body = GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
        ),
        itemCount: favourites.length,
        itemBuilder: (context, index) {
          final anime = favourites[index];

          return AnimeCard(
            anime: anime,
            isFavourite: true,
            onFavouriteTap: () => _removeFavourite(anime),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favourites'),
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
                context.go('/home');
              },
            ),
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Favourites'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () async {
                await AuthService.logout();

                if (!context.mounted) return;

                context.go('/login');
              },
            ),
          ],
        ),
      ),
      body: body,
    );
  }
}
