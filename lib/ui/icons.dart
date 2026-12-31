import 'package:material_ui/material_ui.dart';

import 'common.dart';

/// Icons for lists and activities, stored by name.
const appIcons = {
  'list': Icons.list,
  'filter': Icons.filter_alt_outlined,
  'folder': Icons.folder_outlined,
  'inbox': Icons.inbox_outlined,
  'star': Icons.star_outline,
  'flag': Icons.flag_outlined,
  'home': Icons.home_outlined,
  'work': Icons.work_outline,
  'school': Icons.school_outlined,
  'cart': Icons.shopping_cart_outlined,
  'gift': Icons.card_giftcard,
  'coin': Icons.monetization_on_outlined,
  'gem': Icons.diamond_outlined,
  'bolt': Icons.bolt,
  'fire': Icons.local_fire_department_outlined,
  'trophy': Icons.emoji_events_outlined,
  'brain': Icons.psychology_outlined,
  'movie': Icons.movie_outlined,
  'heart': Icons.favorite_outline,
  'health': Icons.medical_services_outlined,
  'pill': Icons.medication_outlined,
  'run': Icons.directions_run,
  'walk': Icons.directions_walk,
  'bike': Icons.directions_bike,
  'swim': Icons.pool,
  'gym': Icons.fitness_center,
  'yoga': Icons.self_improvement,
  'climb': Icons.terrain,
  'ball': Icons.sports_soccer,
  'sleep': Icons.bedtime_outlined,
  'water': Icons.water_drop_outlined,
  'food': Icons.restaurant,
  'coffee': Icons.local_cafe_outlined,
  'clean': Icons.cleaning_services_outlined,
  'laundry': Icons.local_laundry_service_outlined,
  'trash': Icons.delete_outline,
  'garden': Icons.yard_outlined,
  'pet': Icons.pets,
  'car': Icons.directions_car_outlined,
  'train': Icons.train_outlined,
  'travel': Icons.flight,
  'place': Icons.place_outlined,
  'book': Icons.menu_book,
  'write': Icons.edit_note,
  'code': Icons.code,
  'computer': Icons.computer,
  'game': Icons.sports_esports_outlined,
  'music': Icons.music_note,
  'art': Icons.palette_outlined,
  'camera': Icons.photo_camera_outlined,
  'tools': Icons.build_outlined,
  'money': Icons.euro,
  'mail': Icons.mail_outline,
  'phone': Icons.phone_outlined,
  'people': Icons.people_outline,
  'idea': Icons.lightbulb_outline,
};

const appColors = [
  0xFF0F766E, 0xFF15803D, 0xFF65A30D, 0xFFCA8A04, 0xFFEA580C, 0xFFDC2626, //
  0xFFDB2777, 0xFF9333EA, 0xFF4F46E5, 0xFF0284C7, 0xFF57534E, 0xFF64748B,
];

/// Coloured icon. A long press or right click opens the picker.
class IconBadge extends StatelessWidget {
  const IconBadge(
    this.icon,
    this.color, {
    super.key,
    this.onPick,
    this.radius = 20,
  });

  final String icon;
  final int color;
  final double radius;
  final void Function(String icon, int color)? onPick;

  @override
  Widget build(BuildContext context) {
    final tint = Color(color);
    final pick = onPick == null
        ? null
        : () => _pickIcon(context, icon, color, onPick!);
    return GestureDetector(
      onLongPress: pick,
      onSecondaryTap: pick,
      child: CircleAvatar(
        radius: radius,
        backgroundColor: tint.withValues(alpha: .16),
        foregroundColor: Color.lerp(
          tint,
          Theme.of(context).colorScheme.onSurface,
          .15,
        ),
        child: Icon(
          appIcons[icon] ?? Icons.circle_outlined,
          size: radius * 1.1,
        ),
      ),
    );
  }
}

class ColorChoice extends StatelessWidget {
  const ColorChoice(
    this.color,
    this.onChanged, {
    super.key,
    this.colors = appColors,
  });

  final int color;
  final ValueChanged<int> onChanged;
  final List<int> colors;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 10,
    runSpacing: 10,
    children: [
      for (final c in colors)
        InkWell(
          customBorder: const CircleBorder(),
          onTap: () => onChanged(c),
          child: CircleAvatar(
            radius: 16,
            backgroundColor: Color(c),
            child: c == color
                ? const Icon(Icons.check, size: 18, color: Colors.white)
                : null,
          ),
        ),
    ],
  );
}

/// Both take effect at once. A colour leaves the sheet open, there may be an
/// icon to go with it.
Future<void> _pickIcon(
  BuildContext context,
  String icon,
  int color,
  void Function(String icon, int color) onPick,
) => showSheet<void>(
  context,
  title: 'Symbol und Farbe',
  builder: (context) => StatefulBuilder(
    builder: (context, setState) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ColorChoice(color, (c) {
          setState(() => color = c);
          onPick(icon, c);
        }),
        const SizedBox(height: 16),
        Wrap(
          children: [
            for (final MapEntry(:key, :value) in appIcons.entries)
              IconButton(
                isSelected: key == icon,
                color: Color(color),
                icon: Icon(value),
                onPressed: () {
                  Navigator.pop(context);
                  onPick(key, color);
                },
              ),
          ],
        ),
      ],
    ),
  ),
);
