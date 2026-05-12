import 'package:flutter/material.dart';

class SearchResult {
  final String title;
  final String subtitle;
  final String badge;
  final SearchResultType type;
  final IconData icon;
  final Widget page;

  const SearchResult({
    required this.title,
    required this.icon,
    required this.page,
    this.type = SearchResultType.page,
    this.subtitle = '',
    this.badge = '',
  });
}

enum SearchResultType { page, profile, club, federation }
