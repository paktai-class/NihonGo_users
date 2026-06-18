import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/global_background_wrapper.dart';

class CloudScreen extends StatefulWidget {

  final String user_id;

  const CloudScreen({super.key, required this.user_id});

  @override
  State<CloudScreen> createState() => _CloudScreenState();
}

class _CloudScreenState extends State<CloudScreen> {

  List posts = [];
  final post_controller = TextEditingController();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    loadPosts();
  }

  void loadPosts() async {
    final res = await ApiService.getPosts();

    setState(() {
      posts = res['data'] ?? [];
    });
  }

  void addPost() async {

    if (post_controller.text.trim().isEmpty) return;

    final res = await ApiService.addPost(
      user_id: widget.user_id,
      post_content: post_controller.text,
    );

    post_controller.clear();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['message'] ?? 'post_added')),
      );
    }

    loadPosts();
  }

  Widget postCard(Map p) {
    final isOwner = (p['user_id'] ?? '').toString() == widget.user_id;
    final bubbleColor = isOwner ? Colors.redAccent : Colors.white.withOpacity(0.96);
    final textColor = isOwner ? Colors.white : Colors.black87;

    return Container(
      margin: EdgeInsets.only(bottom: 12, left: isOwner ? 60 : 0, right: isOwner ? 0 : 60),
      child: Row(
        mainAxisAlignment: isOwner ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isOwner)
            Container(
              margin: const EdgeInsets.only(right: 10),
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
              ),
              child: Center(
                child: Text(
                  (p['user_name'] ?? 'U').toString().isNotEmpty
                      ? p['user_name'].toString()[0].toUpperCase()
                      : 'U',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),

          Flexible(
            child: Column(
              crossAxisAlignment: isOwner ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                // Name
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    isOwner ? 'you' : (p['user_name'] ?? ''),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isOwner ? Colors.white70 : Colors.white,
                      fontSize: 13,
                    ),
                  ),
                ),

                // Bubble
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: bubbleColor,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(isOwner ? 18 : 4),
                      bottomRight: Radius.circular(isOwner ? 4 : 18),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isOwner ? Colors.redAccent.withOpacity(0.25) : Colors.black12,
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      )
                    ],
                    border: Border.all(
                      color: isOwner ? Colors.redAccent.withOpacity(0.9) : Colors.white.withOpacity(0.18),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    p['post_content'] ?? '',
                    style: TextStyle(fontSize: 14, color: textColor),
                  ),
                ),
              ],
            ),
          ),

          if (isOwner)
            const SizedBox(width: 12),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return GlobalBackgroundWrapper(
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: Colors.transparent,

        body: SafeArea(
          child: Stack(
            children: [

              // ================= CONTENT =================
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 70, 16, 16),
                child: Column(
                  children: [

                    // ================= POST INPUT =================
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [

                          Expanded(
                            child: TextField(
                              controller: post_controller,
                              decoration: const InputDecoration(
                                hintText: "Share something...",
                                border: InputBorder.none,
                              ),
                            ),
                          ),

                          IconButton(
                            icon: const Icon(Icons.send),
                            onPressed: addPost,
                          )
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),

                    // ================= POSTS =================
                    Expanded(
                      child: posts.isEmpty
                          ? const Center(
                              child: Text(
                                "No posts yet",
                                style: TextStyle(color: Colors.white70),
                              ),
                            )
                          : ListView.builder(
                              itemCount: posts.length,
                              itemBuilder: (context, index) {
                                return postCard(posts[index]);
                              },
                            ),
                    ),
                  ],
                ),
              ),

              // ================= HEADER (BACK BUTTON) =================
              Positioned(
                top: 10,
                left: 10,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}