import 'package:flutter/cupertino.dart';

import '../../ui/widgets/no_internet_view.dart';

abstract class SharedWidgets{
  static const Widget centeredNoInternet= Center(child: NoInternetView());
}