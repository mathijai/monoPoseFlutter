import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../constants.dart';
import '../models/board.dart';

class BoardCard extends StatelessWidget {
  final Board board;
  const BoardCard({super.key, required this.board});

  @override
  Widget build(BuildContext context) {
    final coverUrl = board.imageCoverUrl ?? board.pinThumbnailUrls?.firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: coverUrl != null
                ? CachedNetworkImage(
                    imageUrl: coverUrl,
                    fit: BoxFit.cover,
                    color: Colors.grey,
                    colorBlendMode: BlendMode.saturation,
                    placeholder: (_, __) => Container(
                      color: const Color(AppConstants.chromeDark),
                    ),
                    errorWidget: (_, __, ___) => _placeholder(),
                  )
                : _placeholder(),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          board.name.toUpperCase(),
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: Color(AppConstants.filmWhite),
            letterSpacing: 1.5,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (board.pinCount != null)
          Text(
            '${board.pinCount} pins',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 9,
              color: const Color(AppConstants.rangefinderGray).withValues(alpha:0.6),
            ),
          ),
      ],
    );
  }

  Widget _placeholder() => Container(
        color: const Color(AppConstants.chromeDark),
        child: const Center(
          child: Icon(Icons.photo_outlined,
              color: Color(AppConstants.rangefinderGray), size: 28),
        ),
      );
}
