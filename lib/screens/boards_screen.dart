import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants.dart';
import '../providers/auth_provider.dart';
import '../providers/boards_provider.dart';
import '../providers/shoot_provider.dart';
import '../widgets/board_card.dart';
import '../widgets/leica_red_dot.dart';
import 'shoot_screen.dart';

class BoardsScreen extends StatefulWidget {
  const BoardsScreen({super.key});

  @override
  State<BoardsScreen> createState() => _BoardsScreenState();
}

class _BoardsScreenState extends State<BoardsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BoardsProvider>().loadBoards();
    });
  }

  @override
  Widget build(BuildContext context) {
    final boards = context.watch<BoardsProvider>();
    return Scaffold(
      backgroundColor: const Color(AppConstants.chromeBlack),
      appBar: AppBar(
        backgroundColor: const Color(AppConstants.chromeBlack),
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'MONOPOSE',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: const Color(AppConstants.filmWhite),
                letterSpacing: 4,
              ),
            ),
            const SizedBox(width: 6),
            const LeicaRedDot(size: 6),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout,
                color: Color(AppConstants.rangefinderGray), size: 20),
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      body: _body(boards),
    );
  }

  Widget _body(BoardsProvider boards) {
    if (boards.isLoading && boards.boards.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
                color: Color(AppConstants.filmWhite), strokeWidth: 1.5),
            SizedBox(height: 12),
            Text('Loading boards...',
                style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: Color(AppConstants.rangefinderGray))),
          ],
        ),
      );
    }

    if (boards.error != null && boards.boards.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(boards.error!,
                style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: Color(AppConstants.leicaRed))),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => context.read<BoardsProvider>().loadBoards(),
              child: const Text('Retry',
                  style: TextStyle(
                      fontFamily: 'monospace',
                      color: Color(AppConstants.filmWhite))),
            ),
          ],
        ),
      );
    }

    if (boards.boards.isEmpty) {
      return const Center(
        child: Text('No boards found',
            style: TextStyle(
                fontFamily: 'monospace',
                color: Color(AppConstants.rangefinderGray))),
      );
    }

    return RefreshIndicator(
      color: const Color(AppConstants.filmWhite),
      backgroundColor: const Color(AppConstants.chromeDark),
      onRefresh: () => context.read<BoardsProvider>().refresh(),
      child: Stack(
        children: [
          GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 16,
              childAspectRatio: 0.8,
            ),
            itemCount: boards.boards.length,
            itemBuilder: (context, i) {
              final board = boards.boards[i];
              return GestureDetector(
                onTap: () async {
                  final provider = context.read<BoardsProvider>();
                  final nav = Navigator.of(context);
                  await provider.loadPins(board);
                  if (!mounted) return;
                  final pins = provider.pinsForSelectedBoard;
                  nav.push(
                    MaterialPageRoute(
                      builder: (_) => ChangeNotifierProvider(
                        create: (_) => ShootProvider(pins),
                        child: const ShootScreen(),
                      ),
                    ),
                  );
                },
                child: BoardCard(board: board),
              );
            },
          ),
          if (boards.isLoadingPins)
            const Center(
              child: CircularProgressIndicator(
                  color: Color(AppConstants.filmWhite), strokeWidth: 1.5),
            ),
        ],
      ),
    );
  }
}
