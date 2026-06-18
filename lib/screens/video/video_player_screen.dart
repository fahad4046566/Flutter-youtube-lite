import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:better_player_plus/better_player_plus.dart';
import 'package:youtube_lite/models/comment_model.dart';
import 'package:youtube_lite/providers/auth_provider.dart';
import 'package:youtube_lite/services/video_service.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String videoId;
  const VideoPlayerScreen({super.key, required this.videoId});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  // for show more or less description
  bool _isExpanded = false;

  String? _ownerUsername;
  String? _ownerName;
  String? _ownerAvatar;

  String? _description;
  String? _title;
  int? _views;
  String? _createdAt;

  bool _isLiked = false;
  List<CommentModel> _comments = [];
  bool _commentsLoading = true;
  final TextEditingController _commentController = TextEditingController();

  late BetterPlayerController _betterController;
  final VideoService _videoService = VideoService();
  String? _errorMessage;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchVideo();
    _fetchComments();
    _fetchLikeStatus();
  }

  Future<void> _fetchVideo() async {
    try {
      final accessToken = context.read<AuthProvider>().accessToken!;
      final videoData = await _videoService.getVideoByID(
        accessToken,
        widget.videoId,
      );

      final videoUrl = videoData['videoFile'] as String?;
      if (videoUrl == null || videoUrl.isEmpty) {
        throw Exception('Video URL not found');
      }
      final owner = videoData['owner'];
      _ownerUsername = owner['username'];
      _ownerName = owner['fullName'];
      _ownerAvatar = owner['avatar'];

      _description = videoData['description'] ?? "No description founded";
      _title = videoData['title'] as String? ?? 'Untitled';
      _views = videoData['views'] ?? 0;
      _createdAt = videoData['createdAt'] as String?;

      final dataSource = BetterPlayerDataSource(
        BetterPlayerDataSourceType.network,
        videoUrl,
      );

      _betterController = BetterPlayerController(
        const BetterPlayerConfiguration(
          autoPlay: true,
          aspectRatio: 16 / 9,
          controlsConfiguration: BetterPlayerControlsConfiguration(
            enableFullscreen: true,
            enablePlayPause: true,
            enableProgressBar: true,
            enableMute: true,
            enablePlaybackSpeed: true,
          ),
        ),
        betterPlayerDataSource: dataSource,
      );

      if (mounted) setState(() => _isLoading = false);
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _fetchComments() async {
    try {
      final token = context.read<AuthProvider>().accessToken!;
      final comments = await _videoService.getComments(token, widget.videoId);
      if (mounted) {
        setState(() {
          _comments = comments;
          _commentsLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _commentsLoading = false);
    }
  }

  Future<void> _toggleLike() async {
    try {
      final token = context.read<AuthProvider>().accessToken!;
      final result = await _videoService.toggleLike(token, widget.videoId);
      if (mounted) {
        setState(() {
          _isLiked = result['message'] == 'Liked';
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLiked = false);
      // Optionally: print error ya snackbar dikhao
    }
  }

  Future<void> _fetchLikeStatus() async {
    try {
      final token = context.read<AuthProvider>().accessToken!;
      final result = await _videoService.getLikedVideos(token);
      final data = result['data'] as Map<String, dynamic>;

      final List<dynamic> videos = data['videos'] as List<dynamic>;
      setState(() {
        _isLiked = videos.any((v) => v['_id'] == widget.videoId);
      });
    } catch (e) {
      setState(() => _isLiked = false);
    }
  }

  Future<void> _postComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    final token = context.read<AuthProvider>().accessToken!;
    await _videoService.addComment(token, widget.videoId, text);
    _commentController.clear();
    _fetchComments();
  }

  @override
  Widget build(BuildContext context) {
    if (_errorMessage != null) {
      return Scaffold(body: Center(child: Text('Error: $_errorMessage')));
    }
    if (_isLoading) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(top: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: BetterPlayer(controller: _betterController),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _title ?? 'untitled',
                      style: TextStyle(
                        fontSize: 30.3,
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          "$_views"
                          " views",
                          style: TextStyle(color: Colors.grey),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Icon(
                            Icons.circle,
                            size: 5,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          _createdAt != null
                              ? timeago.format(DateTime.parse(_createdAt!))
                              : 'Unknown date',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Description',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _isExpanded = !_isExpanded;
                            });
                          },
                          child: Text(_isExpanded ? 'Show less' : 'Show more'),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 10.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '$_description',
                              softWrap: true,
                              maxLines: _isExpanded ? null : 2,
                              overflow: TextOverflow.visible,
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(padding: const EdgeInsets.all(8.0), child: Divider()),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () {
                        if (_ownerUsername != null) {
                          context.goNamed(
                            'channel',
                            pathParameters: {'username': _ownerUsername!},
                          );
                        }
                      },
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundImage: _ownerAvatar != null
                                ? NetworkImage(_ownerAvatar!)
                                : null,
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _ownerName ?? 'Unknown',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Tap to view channel',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          onPressed: _toggleLike,
                          icon: Icon(
                            _isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
                            color: _isLiked ? Colors.blue : Colors.white,
                          ),
                        ),
                        Text(_isLiked ? 'Liked' : 'Like'),
                      ],
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _commentController,
                        decoration: InputDecoration(
                          hintText: 'Add a comment...',
                          enabled: !_isLoading,
                        ),
                      ),
                    ),
                    IconButton(icon: Icon(Icons.send), onPressed: _postComment),
                  ],
                ),
              ),
              _commentsLoading
                  ? CircularProgressIndicator()
                  : ListView.builder(
                      shrinkWrap: true,
                      physics:
                          NeverScrollableScrollPhysics(), // parent scroll hai
                      itemCount: _comments.length,
                      itemBuilder: (context, index) {
                        final currentUserId = context
                            .read<AuthProvider>()
                            .currentUser?['_id'];
                        final comment = _comments[index];
                        final isOwner = comment.owner.id == currentUserId;
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundImage: NetworkImage(comment.owner.avatar),
                          ),
                          title: Text(comment.owner.fullName),
                          subtitle: Text(comment.content),
                          trailing: isOwner
                              ? IconButton(
                                  icon: Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                                  onPressed: () async {
                                    final token = context
                                        .read<AuthProvider>()
                                        .accessToken!;
                                    await _videoService.deleteComment(
                                      token,
                                      comment.id,
                                    );
                                    _fetchComments();
                                  },
                                )
                              : null,
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _betterController.dispose();
    _commentController.dispose();
    super.dispose();
  }
}
