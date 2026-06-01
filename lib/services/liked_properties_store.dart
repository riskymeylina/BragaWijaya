import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/property_model.dart';

class LikedPropertiesStore {
  LikedPropertiesStore._();

  static final LikedPropertiesStore instance = LikedPropertiesStore._();

  final Map<int, PropertyModel> _likedById = <int, PropertyModel>{};
  final ValueNotifier<int> _version = ValueNotifier<int>(0);

  ValueListenable<int> get listenable => _version;

  List<PropertyModel> get likedProperties {
    final items = _likedById.values.toList();
    items.sort((a, b) => b.id.compareTo(a.id));
    return UnmodifiableListView<PropertyModel>(items);
  }

  bool isLiked(int propertyId) => _likedById.containsKey(propertyId);

  bool toggle(PropertyModel property) {
    if (isLiked(property.id)) {
      _likedById.remove(property.id);
      _notify();
      return false;
    }

    _likedById[property.id] = property;
    _notify();
    return true;
  }

  void _notify() {
    _version.value = _version.value + 1;
  }
}
