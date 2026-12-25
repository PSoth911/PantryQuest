import 'package:flutter/material.dart';
import 'package:pantry_quest/shared/widgets/app_button.dart';
import 'package:pantry_quest/shared/widgets/info_card.dart';

import '../../../model/cookingRecord.dart';

class CookAgainButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isAvailable;
  final String label;

  const CookAgainButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
    this.isAvailable = true,
    this.label = 'Cook Again',
  });

  @override
  Widget build(BuildContext context) {
    final enabled = isAvailable && !isLoading && onPressed != null;

    return AppButton(
      label: isAvailable ? label : 'Unavailable',
      compact: true,
      isLoading: isLoading,
      onPressed: enabled ? onPressed : null,
    );
  }
}

class CookingRecordCard extends StatelessWidget {
  final CookingRecord record;
  final String? imageUrl;
  final bool isAvailable;
  final bool isCooking;
  final VoidCallback? onCookAgain;
  final String Function(DateTime date)? dateFormatter;

  const CookingRecordCard({
    super.key,
    required this.record,
    this.imageUrl,
    this.isAvailable = true,
    this.isCooking = false,
    this.onCookAgain,
    this.dateFormatter,
  });

  String _formatDate(DateTime date) {
    if (dateFormatter != null) return dateFormatter!(date);
    final local = date.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      radius: 22,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          _MealThumbnail(imageUrl: imageUrl),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  record.recipeName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  _formatDate(record.cookedAt),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF4ADE80),
                  ),
                ),
                if (!isAvailable) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Unavailable',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          CookAgainButton(
            key: Key('cook_again_${record.id}'),
            isLoading: isCooking,
            isAvailable: isAvailable,
            onPressed: onCookAgain,
          ),
        ],
      ),
    );
  }
}

class _MealThumbnail extends StatelessWidget {
  final String? imageUrl;

  const _MealThumbnail({this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      key: const Key('cooking_record_image_placeholder'),
      width: 78,
      height: 78,
      decoration: BoxDecoration(
        color: const Color(0xFFB3B3B3),
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Icon(
        Icons.restaurant_menu_outlined,
        color: Colors.white,
        size: 30,
      ),
    );

    final path = imageUrl?.trim() ?? '';
    if (path.isEmpty) return placeholder;

    final isNetwork =
        path.startsWith('http://') || path.startsWith('https://');
    final image = isNetwork
        ? Image.network(
            path,
            width: 78,
            height: 78,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => placeholder,
          )
        : Image.asset(
            path,
            width: 78,
            height: 78,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => placeholder,
          );

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: image,
    );
  }
}