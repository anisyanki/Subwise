import 'package:flutter/material.dart';

/// Resolves directory/icon-picker keys to Material icons.
IconData subIcon(String key) {
  switch (key) {
    case 'tv': return Icons.tv_rounded;
    case 'play': return Icons.play_circle_outline_rounded;
    case 'music': return Icons.music_note_rounded;
    case 'cloud': return Icons.cloud_outlined;
    case 'work': return Icons.work_outline_rounded;
    case 'design': return Icons.brush_outlined;
    case 'sparkles': return Icons.auto_awesome_rounded;
    case 'code': return Icons.code_rounded;
    case 'game': return Icons.sports_esports_outlined;
    case 'fitness': return Icons.fitness_center_rounded;
    case 'food': return Icons.restaurant_outlined;
    case 'car': return Icons.directions_car_outlined;
    case 'wifi': return Icons.wifi_rounded;
    case 'bolt': return Icons.bolt_rounded;
    case 'phone': return Icons.phone_iphone_rounded;
    case 'book': return Icons.menu_book_outlined;
    case 'news': return Icons.newspaper_rounded;
    case 'cart': return Icons.shopping_cart_outlined;
    case 'shield': return Icons.shield_outlined;
    case 'card': return Icons.credit_card_rounded;
    case 'gift': return Icons.card_giftcard_rounded;
    case 'home': return Icons.home_outlined;
    case 'plane': return Icons.flight_outlined;
    case 'coffee': return Icons.local_cafe_outlined;
    case 'heart': return Icons.favorite_border_rounded;
    case 'camera': return Icons.photo_camera_outlined;
    case 'mic': return Icons.mic_none_rounded;
    case 'globe': return Icons.language_rounded;
    case 'calendar': return Icons.calendar_month_outlined;
    case 'ticket': return Icons.confirmation_number_outlined;
    case 'bag': return Icons.shopping_bag_outlined;
    case 'pill': return Icons.medication_outlined;
    case 'paw': return Icons.pets_rounded;
    case 'leaf': return Icons.eco_outlined;
    case 'bank': return Icons.account_balance_outlined;
    case 'sports': return Icons.sports_soccer_rounded;
    case 'star':
    default: return Icons.star_outline_rounded;
  }
}

class SubAvatar extends StatelessWidget {
  final String iconKey;
  final int colorValue;
  final double size;
  const SubAvatar({super.key, required this.iconKey, required this.colorValue, this.size = 46});

  @override
  Widget build(BuildContext context) {
    final bg = Color(colorValue);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(subIcon(iconKey), color: bg, size: size * 0.52),
    );
  }
}
