import 'package:flutter/material.dart';
import '../utils/json_helpers.dart';

class CategoryModel {
  final String id;
  final String nom;
  final String type;
  final String couleur;
  final String icone;
  final String? userId;

  CategoryModel({
    required this.id,
    required this.nom,
    required this.type,
    required this.couleur,
    required this.icone,
    this.userId,
  });

  bool get isSystem => userId == null;

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: JsonHelpers.reqString(json, 'id', 'id'),
      nom: JsonHelpers.reqString(json, 'nom', 'nom'),
      type: JsonHelpers.reqString(json, 'type', 'type'),
      couleur: JsonHelpers.reqString(json, 'couleur', 'couleur'),
      icone: JsonHelpers.reqString(json, 'icone', 'icone'),
      userId: JsonHelpers.optString(json, 'userId', 'user_id'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'type': type,
      'couleur': couleur,
      'icone': icone,
      if (userId != null) 'userId': userId,
    };
  }

  Color get color {
    final hexStr = couleur.replaceFirst('#', '0xff');
    return Color(int.parse(hexStr));
  }
}
