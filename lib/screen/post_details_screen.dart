import 'package:flutter/material.dart';

import 'package:second_task/model/comment.dart';
import 'package:second_task/model/post.dart';
import 'package:second_task/model/users.dart';

import '../service/api_service.dart';

class PostDetailsScreen extends StatefulWidget {
  final Post post;
  final User user;
  final bool startEditing;

  const PostDetailsScreen({
    super.key,
    required this.post,
    required this.user,
    this.startEditing = false,
  });

  @override
  State<PostDetailsScreen> createState() => _PostDetailsScreenState();
}

class _PostDetailsScreenState extends State<PostDetailsScreen> {
  final ApiService apiService = ApiService();

  late String currentTitle;
  bool isEditing = false;

  final TextEditingController titleController = TextEditingController();

  late Future<List<Comment>> futureComments;

  final TextEditingController commentController = TextEditingController();

  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();

    currentTitle = widget.post.title;
    titleController.text = currentTitle;

    isEditing = widget.startEditing;

    futureComments = apiService.fetchComments(widget.post.id);
  }

  // PATCH: Update post title.
  Future<void> updatePostTitle() async {
    final newTitle = titleController.text.trim();

    if (newTitle.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Title cannot be empty')));
      return;
    }

    try {
      final updatedPost = await apiService.patchPost(
        postId: widget.post.id,
        title: newTitle,
      );

      if (!mounted) return;

      currentTitle = updatedPost.title;

      // Return updated title to HomeScreen.
      Navigator.pop(context, updatedPost.title);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Update failed: $e')));
    }
  }

  // POST: Submit comment.
  Future<void> submitComment() async {
    final text = commentController.text.trim();

    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write a comment first.')),
      );
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      final newComment = await apiService.addComment(
        postId: widget.post.id,
        name: 'Alex',
        email: 'alex@example.com',
        body: text,
      );

      if (!mounted) return;

      setState(() {
        isSubmitting = false;
      });

      commentController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Comment submitted! ID: ${newComment.id}')),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSubmitting = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to submit comment: $e')));
    }
  }

  @override
  void dispose() {
    commentController.dispose();
    titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Post Details')),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              // USER INFORMATION
              Row(
                children: [
                  const CircleAvatar(child: Icon(Icons.person)),

                  const SizedBox(width: 12),

                  Text(
                    widget.user.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // POST TITLE
              if (isEditing)
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Edit post title',
                    border: OutlineInputBorder(),
                  ),
                )
              else
                Text(
                  currentTitle,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

              const SizedBox(height: 10),

              // EDIT, SAVE AND CANCEL
              if (isEditing)
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: updatePostTitle,
                      child: const Text('Save'),
                    ),

                    const SizedBox(width: 10),

                    TextButton(
                      onPressed: () {
                        setState(() {
                          titleController.text = currentTitle;
                          isEditing = false;
                        });
                      },
                      child: const Text('Cancel'),
                    ),
                  ],
                )
              else
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      titleController.text = currentTitle;
                      isEditing = true;
                    });
                  },
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit Title'),
                ),

              const SizedBox(height: 15),

              // POST BODY
              Text(
                widget.post.body,
                style: const TextStyle(fontSize: 16, height: 1.6),
              ),

              const SizedBox(height: 30),

              const Divider(),

              // COMMENTS HEADING
              const Text(
                'Comments',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 15),

              // FETCH COMMENTS
              FutureBuilder<List<Comment>>(
                future: futureComments,

                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}');
                  }

                  final comments = snapshot.data ?? [];

                  if (comments.isEmpty) {
                    return const Text('No comments found.');
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: comments.length,

                    itemBuilder: (context, index) {
                      final comment = comments[index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),

                        child: Padding(
                          padding: const EdgeInsets.all(12),

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              Text(
                                comment.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                comment.email,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),

                              const SizedBox(height: 10),

                              Text(comment.body),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 20),

              const Divider(),

              // WRITE COMMENT
              const Text(
                'Write a Comment',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: commentController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Write your comment...',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 12),

              // SUBMIT COMMENT
              SizedBox(
                width: double.infinity,

                child: ElevatedButton(
                  onPressed: isSubmitting ? null : submitComment,

                  child: isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Submit Comment'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
