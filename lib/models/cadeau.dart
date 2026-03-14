class Cadeau {
  int? id;
  String titre;
  String description;
  int prixEnPoints;
  String? imageUrl;
  DateTime dateCreation;
  bool estDisponible;

  Cadeau({
    this.id,
    required this.titre,
    required this.description,
    required this.prixEnPoints,
    this.imageUrl,
    required this.dateCreation,
    this.estDisponible = true,
  });

  // Convert Cadeau instance to JSON
  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'Titre': titre,
      'Description': description,
      'PrixEnPoints': prixEnPoints,
      'DateCreation': dateCreation.toIso8601String(),
      'EstDisponible': estDisponible,
    };
    
    // Only include Id if it's not null
    if (id != null) {
      json['Id'] = id;
    }
    
    // Only include ImageUrl if it's not null
    if (imageUrl != null) {
      json['ImageUrl'] = imageUrl;
    }
    
    return json;
  }

  // Create Cadeau instance from JSON
  factory Cadeau.fromJson(Map<String, dynamic> json) {
    return Cadeau(
      id: (json['Id'] ?? json['id']) as int?,
      titre: (json['Titre'] ?? json['titre']) as String,
      description: (json['Description'] ?? json['description']) as String,
      prixEnPoints: (json['PrixEnPoints'] ?? json['prixEnPoints']) as int,
      imageUrl: (json['ImageUrl'] ?? json['imageUrl']) as String?,
      dateCreation: DateTime.parse((json['DateCreation'] ?? json['dateCreation']) as String),
      estDisponible: (json['EstDisponible'] ?? json['estDisponible'] ?? true) as bool,
    );
  }

  // Create a copy of Cadeau with some fields changed
  Cadeau copyWith({
    int? id,
    String? titre,
    String? description,
    int? prixEnPoints,
    String? imageUrl,
    DateTime? dateCreation,
    bool? estDisponible,
  }) {
    return Cadeau(
      id: id ?? this.id,
      titre: titre ?? this.titre,
      description: description ?? this.description,
      prixEnPoints: prixEnPoints ?? this.prixEnPoints,
      imageUrl: imageUrl ?? this.imageUrl,
      dateCreation: dateCreation ?? this.dateCreation,
      estDisponible: estDisponible ?? this.estDisponible,
    );
  }
}
