import 'package:flutter/material.dart';
import 'package:news/features/home/widgets/search/search_view_model.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../views/sources_view/article_item.dart';
import 'package:news/core/resources/colors_manager.dart';

class SearchScreen extends StatefulWidget {
  static const String routeName = 'search_screen';

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
   SearchViewModel viewModel = SearchViewModel();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        viewModel.loadMore();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => viewModel,
      child: Scaffold(
        appBar: AppBar(
          title: TextField(
            autofocus: true,
            onChanged: (text) {
              viewModel.search(
                text,
              );
            },
            style: TextStyle(color: ColorsManager.white, fontSize: 18),
            decoration: InputDecoration(
              hintText: 'Search for articles...',
              hintStyle: TextStyle(color: ColorsManager.white),
              border: InputBorder.none,
            ),
          ),
        ),
        body: Consumer<SearchViewModel>(
          builder: (context, vm, child) {
            if (vm.isLoading) {
              return Center(child: CircularProgressIndicator());
            }
            if (vm.articles.isEmpty) {
              return Center(
                child: Text(
                  "No articles found. Try searching for something else!",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              );
            }
            return ListView.builder(
              controller:
                  _scrollController,
              itemCount: vm.articles.length,
              itemBuilder: (context, index) {
                var article = vm.articles[index];
                return InkWell(
                  onTap: () async {
                    final Uri url = Uri.parse(article.url ?? "");
                    if (await canLaunchUrl(url)) {
                      await launchUrl(
                        url,
                        mode: LaunchMode
                            .externalApplication,
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Could not launch this article"),
                        ),
                      );
                    }
                  },
                  child: ArticleItem(article: article),
                );
              },
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
