import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:youtube_lite/models/video_model.dart';
import 'package:youtube_lite/providers/auth_provider.dart';
import 'package:youtube_lite/services/video_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<VideoModel>> _historyFuture;
  final VideoService _videoService = VideoService();

  @override
  void initState() {
    super.initState();
    final token = context.read<AuthProvider>().accessToken ?? "";

    _historyFuture = _videoService.getWatchHistory(token);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Watch History")),
      body: FutureBuilder<List<VideoModel>>(
        future: _historyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final videos = snapshot.data ?? [];
          if (videos.isEmpty) return Center(child: Text('No history yet'));

          return ListView.builder(
            itemCount: videos.length,
            itemBuilder: (context, index) {
              final video = videos[index];

              return ListTile(
                leading: Image.network(
                  video.thumbnail,
                  width: 80,
                  fit: BoxFit.cover,
                ),
                title: Text(video.title, maxLines: 2),
                subtitle: Text('${video.views} views'),
                onTap: () => context.goNamed(
                  'video',
                  pathParameters: {'videoId': video.id},
                ),
              );
            },
          );
        },
      ),
    );
  }
}
