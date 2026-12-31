import 'package:flutter/foundation.dart';

class YeuThich extends ChangeNotifier {
  final List<int> ds = [];

  void doi(int id) {
    ds.contains(id) ? ds.remove(id) : ds.add(id);
  }

  Future<void> tai(Future<List<int>> Function() lay) async {
    ds.addAll(await lay());
    notifyListeners();
  }
}
