class PlayerCard {
  final String name;
  final String description;
  final String image;
  final String team;

  PlayerCard(this.name, this.description, this.image, this.team);

  factory PlayerCard.fromJson(Map<dynamic, dynamic> json) {
    // print("PlayerCard.fromJson: $json");
    return PlayerCard(
      json['name'] as String,
      json['description'] as String,
      json['image'] as String,
      json['team'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'image': image,
      'team': team,
    };
  }
}
