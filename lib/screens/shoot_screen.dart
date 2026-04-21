import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants.dart';
import '../providers/shoot_provider.dart';
import '../widgets/film_grain.dart';
import '../widgets/leica_overlay.dart';

class ShootScreen extends StatelessWidget {
  const ShootScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shoot = context.watch<ShootProvider>();

    if (shoot.pins.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(AppConstants.chromeBlack),
        body: const Center(
          child: Text('No pins in this board',
              style: TextStyle(
                  fontFamily: 'monospace',
                  color: Color(AppConstants.rangefinderGray))),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios,
              color: Color(AppConstants.rangefinderGray), size: 16),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: GestureDetector(
        onTap: () => context.read<ShootProvider>().toggleInfo(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Paged pin viewer
            PageView.builder(
              itemCount: shoot.pins.length,
              onPageChanged: (i) =>
                  context.read<ShootProvider>().onPageChanged(i),
              itemBuilder: (_, i) => _PinPage(url: shoot.pins[i].bestImageUrl),
            ),

            // Leica rangefinder overlay
            const LeicaOverlay(),

            // Film grain
            const FilmGrain(),

            // Pin info overlay
            if (shoot.isInfoVisible && shoot.currentPin != null)
              _PinInfoOverlay(
                title: shoot.currentPin!.title,
                description: shoot.currentPin!.description,
              ),

            // Frame counter — top right
            Positioned(
              top: 52,
              right: 20,
              child: Text(
                shoot.frameCounterText,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                  color: const Color(AppConstants.rangefinderGray)
                      .withValues(alpha:0.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PinPage extends StatelessWidget {
  final String? url;
  const _PinPage({this.url});

  @override
  Widget build(BuildContext context) {
    if (url == null) {
      return Container(color: const Color(AppConstants.chromeBlack));
    }
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix([
        // Desaturate + slight contrast boost
        0.2126, 0.7152, 0.0722, 0, -5,
        0.2126, 0.7152, 0.0722, 0, -5,
        0.2126, 0.7152, 0.0722, 0, -5,
        0,      0,      0,      1,  0,
      ]),
      child: CachedNetworkImage(
        imageUrl: url!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        placeholder: (_, __) =>
            Container(color: const Color(AppConstants.chromeBlack)),
        errorWidget: (_, __, ___) =>
            Container(color: const Color(AppConstants.chromeDark)),
      ),
    );
  }
}

class _PinInfoOverlay extends StatelessWidget {
  final String? title;
  final String? description;

  const _PinInfoOverlay({this.title, this.description});

  @override
  Widget build(BuildContext context) {
    if (title == null && description == null) return const SizedBox.shrink();
    return Positioned(
      bottom: 60,
      left: 20,
      right: 20,
      child: IgnorePointer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null && title!.isNotEmpty)
              Text(
                title!.toUpperCase(),
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Color(AppConstants.filmWhite),
                  letterSpacing: 1.5,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            if (description != null && description!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                description!,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 10,
                  color: const Color(AppConstants.rangefinderGray)
                      .withValues(alpha:0.8),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
