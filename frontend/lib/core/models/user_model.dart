class UserModel {
  final String id;
  final String email;
  final String nom;
  final String prenom;
  final String role;
  final DateTime dateCreation;

  UserModel({
    required this.id,
    required this.email,
    required this.nom,
    required this.prenom,
    required this.role,
    required this.dateCreation,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      nom: json['nom'] as String,
      prenom: json['prenom'] as String,
      role: json['role'] as String? ?? 'user',
      dateCreation: DateTime.parse(json['dateCreation'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'nom': nom,
      'prenom': prenom,
      'role': role,
      'dateCreation': dateCreation.toIso8601String(),
    };
  }
}
