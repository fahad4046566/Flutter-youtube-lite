import 'package:flutter/widgets.dart';
import 'package:youtube_lite/models/video_model.dart';
import 'package:youtube_lite/services/video_service.dart';

enum VideoStatus { idle, loading, success, error }

class VideoProvider extends ChangeNotifier {
  final VideoService _videoService = VideoService();

  VideoStatus status = VideoStatus.idle; // enum se status nikala
  List<VideoModel> videos = [];
  String? errorMessage;

  int _currentPage = 1;
  bool _hasMore = true;
  bool get hasMore => _hasMore;
  String _currentQuery = '';

  Future<void> fetchVideos(String accessToken, {String query = ''}) async {
    _currentPage = 1;
    _hasMore = true;
    _currentQuery = query;

    status = VideoStatus.loading;
    errorMessage = null;

    notifyListeners();

    try {
      final result = await _videoService.getVideos(
        accessToken,
        page: _currentPage,
        query: query,
      );

      videos = result;
      _hasMore = result.length == 10;
      status = VideoStatus.success;
    } catch (e) {
      status = VideoStatus.error;
      errorMessage = e.toString().replaceAll('Exception: ', '');
    }
    notifyListeners();
  }

  Future<void> fetchMoreVideos(String accessToken) async {
    if (!_hasMore || status == VideoStatus.loading) return;

    _currentPage++;
    notifyListeners();
    try {
      final result = await _videoService.getVideos(
        accessToken,
        page: _currentPage,
        query: _currentQuery,
      );
      videos.addAll(result);
      _hasMore = result.length == 10;
    } catch (e) {
      _currentPage--;
    }
    notifyListeners();
  }
}
