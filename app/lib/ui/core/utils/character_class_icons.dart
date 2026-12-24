import 'package:flutter/material.dart';

abstract final class CharacterClassIcons {
  static IconData forClass(String characterClass) {
    switch (characterClass) {
      case 'warrior':
        return Icons.shield_outlined;
      case 'scholar':
        return Icons.auto_stories_outlined;
      case 'merchant':
        return Icons.account_balance_wallet_outlined;
      default:
        return Icons.person_outline;
    }
  }
}
