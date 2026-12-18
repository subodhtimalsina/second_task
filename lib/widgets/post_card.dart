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

  const PostCard({
    super.key,
    required this.post,
    required this.user,
    required this.displayTitle,
    required this.isLiked,
    required this.onLikePressed,
    required this.onTap,
    required this.onDeletePressed,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.all(10),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(child: Icon(Icons.person)),
                  const SizedBox(width: 10),
                  Text(
                    user.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: onDeletePressed,
                    icon: const Icon(Icons.delete, color: Colors.red),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Text(
                displayTitle,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),

              const SizedBox(height: 8),

              Text(post.body),

              const SizedBox(height: 12),

              Row(
                children: [
                  IconButton(
                    onPressed: onLikePressed,
                    icon: Icon(
                      isLiked ? Icons.favorite : Icons.favorite_border,
                      color: isLiked ? Colors.red : Colors.grey,
                    ),
                  ),
                  Text(isLiked ? '1 Like' : '0 Likes'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
