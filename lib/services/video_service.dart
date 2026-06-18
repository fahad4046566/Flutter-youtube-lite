import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:youtube_lite/models/comment_model.dart';
import 'package:youtube_lite/models/video_model.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class VideoService {
  static String get _baseUrl => dotenv.env['BASE_URL'] ?? '';

  Future<List<VideoModel>> getVideos(
    String accessToken, {
    int page = 1,
    String query = '',
  }) async {
    final response = await http.get(
      Uri.parse(
        '$_baseUrl/videos?page=$page&limit=10${query.isNotEmpty ? '&query=$query' : ''}',
      ),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      final List videosJson = data['data']['videos'];
      return videosJson.map((v) => VideoModel.fromJson(v)).toList();
    } else {
      throw Exception(data['message'] ?? 'Failed to Fetch Vidoes');
    }
  }

  Future<Map<String, dynamic>> getVideoByID(
    String accessToken,
    String videoId,
  ) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/videos/$videoId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
    );
    final Map<String, dynamic> data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      if (data['data'] == null) {
        throw Exception('Video data not found');
      }
      return Map<String, dynamic>.from(data['data']);
    } else {
      throw Exception(data['message'] ?? 'Failed to Fetch Vidoe');
    }
  }

  Future<Map<String, dynamic>> toggleLike(
    String accessToken,
    String videoId,
  ) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/likes/toggle/v/$videoId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
    );
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> getLikedVideos(String accessToken) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/likes/videos'),
      headers: {'Authorization': 'Bearer $accessToken'},
    );
    return jsonDecode(response.body);
  }

  Future<List<CommentModel>> getComments(
    String accessToken,
    String videoId,
  ) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/comments/$videoId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      final List list = data['data']['comments'];
      return list.map((c) => CommentModel.fromJson(c)).toList();
    }
    throw Exception(data['message'] ?? 'Failed to fetch comments');
  }

  Future<void> addComment(
    String accessToken,
    String videoId,
    String content,
  ) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/comments/$videoId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode({'content': content}),
    );
    if (response.statusCode != 201) {
      final data = jsonDecode(response.body);
      throw Exception(data['message'] ?? 'Failed to add comment');
    }
  }

  Future<List<VideoModel>> getWatchHistory(String accessToken) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/users/history'),
      headers: {'Authorization': 'Bearer $accessToken'},
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      final List list = data['data'];
      return list.map((v) => VideoModel.fromJson(v)).toList();
    }
    throw Exception(data['message'] ?? 'Failed to fetch history');
  }

  Future<void> deleteComment(String accessToken, String commentId) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/comments/c/$commentId'),
      headers: {'Authorization': 'Bearer $accessToken'},
    );
    if (response.statusCode != 200) {
      final data = jsonDecode(response.body);
      throw Exception(data['message'] ?? 'Failed to delete comment');
    }
  }

  Future<Map<String, dynamic>> getChannelProfile(
    String accessToken,
    String username,
  ) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/users/c/$username'),
      headers: {'Authorization': 'Bearer $accessToken'},
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) return data['data'];
    throw Exception(data['message'] ?? 'Failed to fetch channel');
  }

  Future<void> toggleSubscription(String accessToken, String channelId) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/subscriptions/c/$channelId'),
      headers: {'Authorization': 'Bearer $accessToken'},
    );
    if (response.statusCode != 200) {
      final data = jsonDecode(response.body);
      throw Exception(data['message'] ?? 'Failed to toggle subscription');
    }
  }
}
