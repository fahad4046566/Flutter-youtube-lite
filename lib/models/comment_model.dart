import 'package:json_annotation/json_annotation.dart';
part 'comment_model.g.dart';

@JsonSerializable()
class CommentOwner {
  @JsonKey(name: '_id')
  final String id;
  final String username;
  final String fullName;
  final String avatar;

  CommentOwner({
    required this.id,
    required this.username,
    required this.fullName,
    required this.avatar,
  });
  factory CommentOwner.fromJson(Map<String, dynamic> json) =>
      _$CommentOwnerFromJson(json);
  Map<String, dynamic> toJson() => _$CommentOwnerToJson(this);
}

@JsonSerializable()
class CommentModel {
  @JsonKey(name: '_id')
  final String id;
  final String content;
  final CommentOwner owner;
  final String createdAt;

  CommentModel({
    required this.id,
    required this.content,
    required this.owner,
    required this.createdAt,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) =>
      _$CommentModelFromJson(json);
  Map<String, dynamic> toJson() => _$CommentModelToJson(this);
}
