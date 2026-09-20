class ProfileEntity {
  ProfileEntity(this.id, this.userId, this.name, {this.isSelected = false});

  final String? id;

  final String userId;

  final String name;

  bool isSelected;

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'userId' : userId};
  }

  factory ProfileEntity.toEntity(Map<String, dynamic> json) {
    return ProfileEntity(
      json['id'],
      json['userId'],
      json['name'], 
    );
  }
}
