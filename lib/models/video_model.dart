import 'package:json_annotation/json_annotation.dart';

part 'video_model.g.dart';

@JsonSerializable()
class VideoModel {
  @JsonKey(name: '_id')
  final String id;
  final String videoFile;
  final String thumbnail;
  final String title;
  final String description;
  final String duration;
  final int views;
  final bool isPublished;

  // Owner can be String (from home API) or Map (from history API)
  final dynamic owner;

  final String createdAt;

  VideoModel({
    required this.id,
    required this.videoFile,
    required this.thumbnail,
    required this.title,
    required this.description,
    required this.duration,
    required this.views,
    required this.isPublished,
    required this.owner,
    required this.createdAt,
  });

  // ---------- Helper getters for safe access ----------
  String get ownerId {
    if (owner is String) return owner;
    if (owner is Map) return owner['_id'] ?? '';
    return '';
  }

  String get ownerName {
    if (owner is Map) return owner['fullName'] ?? '';
    return '';
  }

  String get ownerAvatar {
    if (owner is Map) return owner['avatar'] ?? '';
    return 'https://res.cloudinary.com/dhfgzrc5w/image/upload/v1781697720/Gemini_Generated_Image_8hsbn88hsbn88hsb_rh6e2k.png';
  }
  // ----------------------------------------------------

  factory VideoModel.fromJson(Map<String, dynamic> json) =>
      _$VideoModelFromJson(json);
  Map<String, dynamic> toJson() => _$VideoModelToJson(this);
}
