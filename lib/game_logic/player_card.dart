class PlayerCard {
  final String name;
  final String description;
  final String image;
  final String team;

  PlayerCard(this.name, this.description, this.image, this.team);

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'image': image,
      'team': team,
    };
  }
}
