// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comment_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CommentOwner _$CommentOwnerFromJson(Map<String, dynamic> json) => CommentOwner(
  id: json['_id'] as String,
  username: json['username'] as String,
  fullName: json['fullName'] as String,
  avatar: json['avatar'] as String,
);

Map<String, dynamic> _$CommentOwnerToJson(CommentOwner instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'username': instance.username,
      'fullName': instance.fullName,
      'avatar': instance.avatar,
    };

CommentModel _$CommentModelFromJson(Map<String, dynamic> json) => CommentModel(
  id: json['_id'] as String,
  content: json['content'] as String,
  owner: CommentOwner.fromJson(json['owner'] as Map<String, dynamic>),
  createdAt: json['createdAt'] as String,
);

Map<String, dynamic> _$CommentModelToJson(CommentModel instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'content': instance.content,
      'owner': instance.owner,
      'createdAt': instance.createdAt,
    };
