import '../utils/json_helpers.dart';

class UserModel {
  final String id;
  final String email;
  final String nom;
  final String prenom;
  final String role;
  final bool actif;
  final DateTime dateCreation;

  UserModel({
    required this.id,
    required this.email,
    required this.nom,
    required this.prenom,
    required this.role,
    required this.actif,
    required this.dateCreation,
  });

  bool get isAdmin => role == 'admin';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: JsonHelpers.reqString(json, 'id', 'id'),
      email: JsonHelpers.reqString(json, 'email', 'email'),
      nom: JsonHelpers.reqString(json, 'nom', 'nom'),
      prenom: JsonHelpers.reqString(json, 'prenom', 'prenom'),
      role: JsonHelpers.optString(json, 'role', 'role') ?? 'user',
      actif: json['actif'] as bool? ?? true,
      dateCreation: JsonHelpers.reqDateTime(json, 'dateCreation', 'date_creation'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'nom': nom,
      'prenom': prenom,
      'role': role,
      'actif': actif,
    };
  }
}
