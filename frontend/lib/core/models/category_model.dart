import 'package:flutter/material.dart';

class CategoryModel {
  final String id;
  final String nom;
  final String type; // 'income' ou 'expense'
  final String couleur; // Ex: '#FF5A5F'
  final String icone; // Ex: 'shopping_cart'

  CategoryModel({
    required this.id,
    required this.nom,
    required this.type,
    required this.couleur,
    required this.icone,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      nom: json['nom'] as String,
      type: json['type'] as String,
      couleur: json['couleur'] as String,
      icone: json['icone'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'type': type,
      'couleur': couleur,
      'icone': icone,
    };
  }

  // Obtenir la couleur sous forme de classe Color Flutter
  Color get color {
    final hexStr = couleur.replaceFirst('#', '0xff');
    return Color(int.parse(hexStr));
  }
}
