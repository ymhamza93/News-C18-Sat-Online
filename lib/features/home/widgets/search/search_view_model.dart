import 'package:flutter/material.dart';
import 'package:news/apis/api_service.dart';
import 'package:news/apis/articlesResponse/Article.dart';


class SearchViewModel extends ChangeNotifier {
  List<Article> articles = [];
  bool isLoading = false;
  int currentPage = 1;
  String currentQuery = "";

  void search(String query) async {
    print("Searching for: $query");
    if (query.isEmpty) {
      articles = [];
      notifyListeners();
      return;
    }
    currentQuery = query;
    currentPage = 1;
    articles.clear();
    isLoading = true;
    notifyListeners();

    var result = await APIService.getArticles(null, query, currentPage);
    articles = result ?? [];
    isLoading = false;
    notifyListeners();
  }
  void loadMore() async {
    currentPage++;
    var newArticles = await APIService.getArticles(null,currentQuery, currentPage);
    if (newArticles != null && newArticles.isNotEmpty) {
      articles.addAll(newArticles);
    }
  }
}