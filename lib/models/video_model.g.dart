// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'video_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VideoModel _$VideoModelFromJson(Map<String, dynamic> json) => VideoModel(
  id: json['_id'] as String,
  videoFile: json['videoFile'] as String,
  thumbnail: json['thumbnail'] as String,
  title: json['title'] as String,
  description: json['description'] as String,
  duration: json['duration'] as String,
  views: (json['views'] as num).toInt(),
  isPublished: json['isPublished'] as bool,
  owner: json['owner'],
  createdAt: json['createdAt'] as String,
);

Map<String, dynamic> _$VideoModelToJson(VideoModel instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'videoFile': instance.videoFile,
      'thumbnail': instance.thumbnail,
      'title': instance.title,
      'description': instance.description,
      'duration': instance.duration,
      'views': instance.views,
      'isPublished': instance.isPublished,
      'owner': instance.owner,
      'createdAt': instance.createdAt,
    };
