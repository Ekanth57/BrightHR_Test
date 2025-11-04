import 'package:tech_task/features/posts/domain/entities/comment.dart';

// Data model for Comment that handles JSON serialization
// Extends the domain Comment entity to add data layer functionality
class CommentModel extends Comment {
  const CommentModel({
    required super.id,
    required super.postId,
    required super.name,
    required super.email,
    required super.body,
  });

  // Create CommentModel from JSON response (API data)
  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: json['id'] as int,
      postId: json['postId'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      body: json['body'] as String,
    );
  }

  // Convert CommentModel to JSON for API requests or local storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'postId': postId,
      'name': name,
      'email': email,
      'body': body,
    };
  }

  // Create CommentModel from domain Comment entity
  factory CommentModel.fromEntity(Comment comment) {
    return CommentModel(
      id: comment.id,
      postId: comment.postId,
      name: comment.name,
      email: comment.email,
      body: comment.body,
    );
  }
}
