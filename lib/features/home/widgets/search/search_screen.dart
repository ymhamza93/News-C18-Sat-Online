import 'package:flutter/material.dart';
import 'package:news/features/home/widgets/search/search_view_model.dart';
import 'package:provider/provider.dart';
import '../../views/sources_view/article_item.dart'; // تأكدي أن هذا هو اسم الودجت لديكِ لتعرض الخبر

class SearchScreen extends StatefulWidget {
  static const String routeName = 'search_screen';

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  // 1. إنشاء نسخة من الـ ViewModel والـ ScrollController
  SearchViewModel viewModel = SearchViewModel();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    // 2. إضافة مستمع للسكرول (Listener) لاكتشاف متى وصل المستخدم لآخر القائمة
    _scrollController.addListener(() {
      // إذا كانت المسافة التي سكرولها المستخدم >= أقصى طول للقائمة
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        viewModel.loadMore(); // اطلب من الـ ViewModel تحميل الصفحة التالية
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // 3. استخدام ChangeNotifierProvider لربط الشاشة بالـ ViewModel
    return ChangeNotifierProvider(
      create: (context) => viewModel,
      child: Scaffold(
        appBar: AppBar(
          // 4. وضع الـ TextField في الـ AppBar
          title: TextField(
            autofocus: true, // يفتح الكيبورد تلقائياً عند فتح الشاشة
            onChanged: (text) {
              viewModel.search(text); // نرسل ما يكتبه المستخدم للـ ViewModel فوراً
            },
            style: const TextStyle(color: Colors.white, fontSize: 18),
            decoration: const InputDecoration(
              hintText: 'Search for articles...',
              hintStyle: TextStyle(color: Colors.white70),
              border: InputBorder.none, // إخفاء الخط السفلي الافتراضي
            ),
          ),
        ),
        body: Consumer<SearchViewModel>(
          builder: (context, vm, child) {
            // 5. التعامل مع حالات الشاشة المختلفة (تحميل، بيانات، قائمة فارغة)

            if (vm.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (vm.articles.isEmpty) {
              return const Center(
                child: Text(
                  "No articles found. Try searching for something else!",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              );
            }

            // 6. عرض القائمة باستخدام ListView.builder
            return ListView.builder(
              controller: _scrollController, // ربط الـ Controller بالقائمة (مهم جداً للـ Pagination)
              itemCount: vm.articles.length,
              itemBuilder: (context, index) {
                return ArticleItem(article: vm.articles[index]);
              },
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    // 7. تنظيف الذاكرة عند إغلاق الشاشة
    _scrollController.dispose();
    super.dispose();
  }
}