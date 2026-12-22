import 'package:flutter/material.dart';
import 'package:second_task/model/post.dart';
import 'package:second_task/model/users.dart';
import 'package:second_task/screen/post_details_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../service/api_service.dart';
import '../widgets/post_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService apiService = ApiService();

  late Future<List<Post>> futurePosts;
  late Future<List<User>> futureUsers;
  final Set<int> likedPosts = {};
  final Set<int> deletedPosts = {};
  final Map<int, String> updatedTitles = {};
  List<Post> displayedPosts = [];

  @override
  void initState() {
    super.initState();

    futurePosts = fetchPostsAfterLoadingDeleted();
    futureUsers = apiService.fetchUsers();

    loadLikes();
  }

  Future<void> loadLikes() async {
    final prefs = await SharedPreferences.getInstance();

    final savedLikes = prefs.getStringList('likedPosts') ?? [];

    if (!mounted) return;

    setState(() {
      likedPosts.addAll(savedLikes.map((id) => int.parse(id)));
    });
  }

  Future<void> loadDeletedPosts() async {
    final prefs = await SharedPreferences.getInstance();

    final savedPosts = prefs.getStringList('deletedPosts') ?? [];

    if (!mounted) return;

    setState(() {
      deletedPosts.addAll(savedPosts.map((id) => int.parse(id)));
    });
  }

  Future<void> saveLikes() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(
      'likedPosts',
      likedPosts.map((id) => id.toString()).toList(),
    );
  }

  Future<void> saveDeletedPosts() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(
      'deletedPosts',
      deletedPosts.map((id) => id.toString()).toList(),
    );
  }

  void toggleLike(int postId) {
    setState(() {
      if (likedPosts.contains(postId)) {
        likedPosts.remove(postId);
      } else {
        likedPosts.add(postId);
      }
    });

    saveLikes();
  }

  Future<void> deletePost(Post post) async {
    try {
      final success = await apiService.deletePost(post.id);

      if (!success || !mounted) return;

      setState(() {
        deletedPosts.add(post.id);

        displayedPosts.removeWhere((item) => item.id == post.id);

        updatedTitles.remove(post.id);
      });

      await saveDeletedPosts();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Post deleted successfully!')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Delete failed: $e')));
    }
  }

  Future<List<Post>> fetchPostsAfterLoadingDeleted() async {
    await loadDeletedPosts();

    return apiService.fetchPosts();
  }

  // Opens post details and receives the updated title.
  Future<void> openPostDetails(Post post, User user) async {
    final updatedTitle = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => PostDetailsScreen(post: post, user: user),
      ),
    );

    if (updatedTitle != null && mounted) {
      setState(() {
        updatedTitles[post.id] = updatedTitle;
      });
    }
  }

  Future<void> editPost(Post post, User user) async {
    final updatedTitle = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            PostDetailsScreen(post: post, user: user, startEditing: true),
      ),
    );

    if (updatedTitle != null && mounted) {
      setState(() {
        updatedTitles[post.id] = updatedTitle;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Social Network'), centerTitle: true),

      body: FutureBuilder<List<Post>>(
        future: futurePosts,
        builder: (context, postSnapshot) {
          if (postSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (postSnapshot.hasError) {
            return Center(child: Text('Error: ${postSnapshot.error}'));
          }

          if (displayedPosts.isEmpty) {
            displayedPosts = (postSnapshot.data ?? [])
                .where((post) => !deletedPosts.contains(post.id))
                .toList();
          }

          final posts = displayedPosts;
          return FutureBuilder<List<User>>(
            future: futureUsers,
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (userSnapshot.hasError) {
                return Center(child: Text('Error: ${userSnapshot.error}'));
              }

              final users = userSnapshot.data ?? [];

              return ListView.builder(
                itemCount: posts.length,
                itemBuilder: (context, index) {
                  final post = posts[index];

                  final user = users.firstWhere(
                    (user) => user.id == post.userId,
                  );

                  final isLiked = likedPosts.contains(post.id);

                  return PostCard(
                    post: post,
                    user: user,

                    // Use edited title if one exists.
                    displayTitle: updatedTitles[post.id] ?? post.title,

                    isLiked: isLiked,

                    onLikePressed: () {
                      toggleLike(post.id);
                    },

                    onTap: () {
                      openPostDetails(post, user);
                    },

                    onEditPressed: () {
                      editPost(post, user);
                    },

                    onDeletePressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Delete Post'),
                          content: const Text(
                            'Are you sure you want to delete this post?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        deletePost(post);
                      }
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
