import 'package:flutter/material.dart';

enum WidgetCategory {
  layout('Layout'),
  input('Input'),
  material('Material Components'),
  cupertino('Cupertino'),
  animation('Animation'),
  painting('Painting & Effects'),
  scrolling('Scrolling'),
  styling('Styling'),
  interaction('Interaction'),
  accessibility('Accessibility');

  const WidgetCategory(this.displayName);
  final String displayName;
}

class WidgetInfo {
  final String id;
  final String name;
  final String description;
  final String code;
  final WidgetCategory category;
  final Widget Function() demoBuilder;
  final List<String> tags;

  const WidgetInfo({
    required this.id,
    required this.name,
    required this.description,
    required this.code,
    required this.category,
    required this.demoBuilder,
    this.tags = const [],
  });

  bool matchesSearch(String query) {
    final lowerQuery = query.toLowerCase();
    return name.toLowerCase().contains(lowerQuery) ||
        description.toLowerCase().contains(lowerQuery) ||
        tags.any((tag) => tag.toLowerCase().contains(lowerQuery));
  }

  // JSON support
  factory WidgetInfo.fromJson(Map<String, dynamic> json) {
    return WidgetInfo(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      code: json['code'] ?? '',
      category: WidgetCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => WidgetCategory.layout,
      ),
      demoBuilder: () => Container(
        padding: const EdgeInsets.all(16),
        child: Text('Demo: ${json['name'] ?? 'Widget'}'),
      ),
      tags: List<String>.from(json['tags'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'code': code,
      'category': category.name,
      'tags': tags,
    };
  }
}
