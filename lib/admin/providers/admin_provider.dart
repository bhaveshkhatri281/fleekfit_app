import 'package:flutter/material.dart';

enum AdminTab {
  overview,
  products,
  inventory,
  orders,
  collections,
  media,
}

class AdminProvider extends ChangeNotifier {
  AdminTab _activeTab = AdminTab.overview;
  
  AdminTab get activeTab => _activeTab;

  void setActiveTab(AdminTab tab) {
    _activeTab = tab;
    notifyListeners();
  }
}
