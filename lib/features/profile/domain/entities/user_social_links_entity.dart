import 'package:equatable/equatable.dart';

/// Domain entity representing user social media links.
class UserSocialLinksEntity extends Equatable {
  final String? instagram;
  final String? youtube;
  final String? linkedin;

  const UserSocialLinksEntity({
    this.instagram,
    this.youtube,
    this.linkedin,
  });

  @override
  List<Object?> get props => [instagram, youtube, linkedin];

  UserSocialLinksEntity copyWith({
    String? instagram,
    String? youtube,
    String? linkedin,
  }) {
    return UserSocialLinksEntity(
      instagram: instagram ?? this.instagram,
      youtube: youtube ?? this.youtube,
      linkedin: linkedin ?? this.linkedin,
    );
  }
}

