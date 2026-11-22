
class PublicUserModel {
  final String uid;
  final String name;
  final String? photoUrl;

  const PublicUserModel({
    required this.uid,
    required this.name,
    this.photoUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'photoUrl': photoUrl,
    };
  }

  factory PublicUserModel.fromJson(Map<String, dynamic> json) {
    return PublicUserModel(
      uid: json['uid'] as String,
      name: json['name'] as String,
      photoUrl: json['photoUrl'] as String?,
    );
  }
}
