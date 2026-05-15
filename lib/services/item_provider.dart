import 'package:flutter/material.dart';
import '../models/item_model.dart';
import 'storage_service.dart';

class ItemProvider extends ChangeNotifier {
  List<LentItem> _items = [];

  List<LentItem> get items => _items;
  List<LentItem> get activeItems => _items.where((i) => !i.isReturned).toList();
  List<LentItem> get overdueItems => _items.where((i) => i.isOverdue).toList();
  List<LentItem> get returnedItems => _items.where((i) => i.isReturned).toList();

  Future<void> load() async {
    _items = await StorageService.loadItems();
    notifyListeners();
  }

  Future<void> addItem(LentItem item) async {
    _items.add(item);
    await StorageService.saveItems(_items);
    notifyListeners();
  }

  Future<void> updateItem(LentItem item) async {
    final idx = _items.indexWhere((i) => i.id == item.id);
    if (idx >= 0) {
      _items[idx] = item;
      await StorageService.saveItems(_items);
      notifyListeners();
    }
  }

  Future<void> deleteItem(String id) async {
    _items.removeWhere((i) => i.id == id);
    await StorageService.saveItems(_items);
    notifyListeners();
  }

  Future<void> markReturned(String id) async {
    final idx = _items.indexWhere((i) => i.id == id);
    if (idx >= 0) {
      _items[idx].isReturned = true;
      await StorageService.saveItems(_items);
      notifyListeners();
    }
  }
}
