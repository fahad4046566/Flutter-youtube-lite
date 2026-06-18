import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:youtube_lite/models/video_model.dart';
import 'package:youtube_lite/providers/auth_provider.dart';
import 'package:youtube_lite/providers/video_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = context.read<AuthProvider>().accessToken ?? '';
      context.read<VideoProvider>().fetchVideos(token);

      _scrollController.addListener(() {
        if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200) {
          final token = context.read<AuthProvider>().accessToken ?? '';
          context.read<VideoProvider>().fetchMoreVideos(token);
        }
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _formatDuration(String seconds) {
    final s = int.tryParse(seconds) ?? 0;
    final m = s ~/ 60;
    final rem = s % 60;
    return '$m:${rem.toString().padLeft(2, '0')}';
  } // is block kee vaise bhi samajh nahi aayi

  @override
  Widget build(BuildContext context) {
    final videoProvider = context.watch<VideoProvider>();
    // video provider liya values ko read karny k liye

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search videos...',
                  hintStyle: TextStyle(color: Colors.grey),
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  Future.delayed(Duration(milliseconds: 500), () {
                    if (_searchController.text == value) {
                      final token =
                          // ignore: duplicate_ignore
                          // ignore: use_build_context_synchronously
                          context.read<AuthProvider>().accessToken ?? '';
                      // ignore: use_build_context_synchronously
                      context.read<VideoProvider>().fetchVideos(
                        token,
                        query: value,
                      );
                    }
                  });
                },
              )
            : Row(
                children: [
                  Image(
                    image: NetworkImage(
                      "https://res.cloudinary.com/dhfgzrc5w/image/upload/v1781271216/my-tube-logo_aedijj.png",
                    ),
                    width: 50,
                    height: 50,
                  ),
                  Text(
                    'YouTube Lite',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  final token = context.read<AuthProvider>().accessToken ?? '';
                  context.read<VideoProvider>().fetchVideos(token);
                }
              });
            },
            icon: Icon(_isSearching ? Icons.close : Icons.search),
          ),
          IconButton(
            onPressed: () {
              context.goNamed('profile');
            },
            icon: Icon(Icons.person),
          ),
        ],
      ),
      body: _buildBody(videoProvider),
    );
  }

  Widget _buildBody(VideoProvider videoProvider) {
    if (videoProvider.status == VideoStatus.loading) {
      return Center(child: CircularProgressIndicator());
    }
    if (videoProvider.status == VideoStatus.error) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(videoProvider.errorMessage ?? 'Something went wron'),
            SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                final token = context.read<AuthProvider>().accessToken ?? '';
                context.read<VideoProvider>().fetchVideos(token);
              },
              child: Text('Retry'),
            ),
          ],
        ),
      );
    }
    if (videoProvider.videos.isEmpty) {
      return Center(child: Text('No videos found'));
    }

    return ListView.builder(
      itemCount: videoProvider.videos.length + 1,
      controller: _scrollController,
      itemBuilder: (BuildContext context, int index) {
        if (index == videoProvider.videos.length) {
          // last item — loader or "no more" text
          return videoProvider.hasMore
              ? Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                )
              : Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: Text(
                      'No more videos',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                );
        }
        final video = videoProvider.videos[index];
        return _VideoCard(video: video, formatDuration: _formatDuration);
      },
    );
  }
}

class _VideoCard extends StatelessWidget {
  final VideoModel video;
  final String Function(String) formatDuration;

  const _VideoCard({required this.video, required this.formatDuration});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () =>
          context.goNamed('video', pathParameters: {'videoId': video.id}),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // thumbnail
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.network(
                  video.thumbnail,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(color: Colors.grey[900]),
                ),
              ),
              Positioned(
                bottom: 6,
                right: 6,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      formatDuration(video.duration),
                      style: TextStyle(fontSize: 12, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.all(12.0),
            child: Row(
              children: [
                // Channel avatar placeholder
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.grey[700],
                  backgroundImage: NetworkImage(video.ownerAvatar),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        video.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '${video.views} views',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
