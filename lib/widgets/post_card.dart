import 'package:flutter/material.dart';
import 'package:second_task/model/post.dart';
import 'package:second_task/model/users.dart';

class PostCard extends StatelessWidget {
  final Post post;
  final User user;
  final String displayTitle;
  final bool isLiked;
  final VoidCallback onLikePressed;
  final VoidCallback onTap;
  final VoidCallback onDeletePressed;
  final VoidCallback onEditPressed;

  const PostCard({
    super.key,
    required this.post,
    required this.user,
    required this.displayTitle,
    required this.isLiked,
    required this.onLikePressed,
    required this.onTap,
    required this.onDeletePressed,
    required this.onEditPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(15),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User information and three-dot menu
            Row(
              children: [
                const CircleAvatar(child: Icon(Icons.person)),
                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    user.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),

                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  iconSize: 20,
                  child: const Icon(Icons.more_vert, size: 20),
                  onSelected: (value) {
                    if (value == 'edit') {
                      onEditPressed();
                    } else if (value == 'delete') {
                      onDeletePressed();
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 20),
                          SizedBox(width: 10),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: Colors.red, size: 20),
                          SizedBox(width: 10),
                          Text('Delete'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Post title
            Text(
              displayTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),

            const SizedBox(height: 8),

            // Post description
            Text(post.body, maxLines: 2, overflow: TextOverflow.ellipsis),

            const SizedBox(height: 12),

            // Like and Read more row
            Row(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: InkWell(
                    onTap: onLikePressed,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Icon(
                        isLiked ? Icons.favorite : Icons.favorite_border,
                        size: 20,
                        color: isLiked ? Colors.red : Colors.grey,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                Text(isLiked ? '1 Like' : '0 Likes'),

                const Spacer(),

                TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: onTap,
                  child: const Text('Read more…'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
