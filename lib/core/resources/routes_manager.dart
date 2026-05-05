import 'package:flutter/cupertino.dart';
import 'package:news/features/home/home_screen.dart';

import '../../features/home/widgets/search/search_screen.dart';

abstract class RoutesManger{
  static const String homeScreen = '/homeScreen';
  static const String searchScreen = '/search_screen';

  static Map<String, WidgetBuilder> routes = {
    homeScreen : (_)=> HomeScreen(),
    searchScreen: (_) => SearchScreen(),
  };
}