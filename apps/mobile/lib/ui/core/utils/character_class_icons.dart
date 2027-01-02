import 'package:material_ui/material_ui.dart';

import 'app_icons.dart';

abstract final class CharacterClassIcons {
  static IconData forClass(String characterClass) {
    switch (characterClass) {
      case 'warrior':
        return AppIcons.shield;
      case 'scholar':
        return AppIcons.books;
      case 'merchant':
        return AppIcons.wallet;
      default:
        return AppIcons.person;
    }
  }
}
