import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants.dart';
import '../providers/auth_provider.dart';
import '../widgets/leica_red_dot.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      backgroundColor: const Color(AppConstants.chromeBlack),
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            // Branding
            Column(
              children: [
                const Text(
                  'MONOPOSE',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 28,
                    fontWeight: FontWeight.w300,
                    color: Color(AppConstants.filmWhite),
                    letterSpacing: 8,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: 60,
                  height: 1,
                  color: const Color(AppConstants.rangefinderGray),
                ),
                const SizedBox(height: 16),
                const LeicaRedDot(size: 10),
                const SizedBox(height: 12),
                Text(
                  'rangefinder for your pins',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: const Color(AppConstants.rangefinderGray)
                        .withValues(alpha:0.8),
                  ),
                ),
              ],
            ),
            const Spacer(),
            const Spacer(),
            // Login section
            Column(
              children: [
                ElevatedButton.icon(
                  onPressed: auth.isLoading
                      ? null
                      : () => context.read<AuthProvider>().login(),
                  icon: const Icon(Icons.person_outline,
                      color: Color(AppConstants.chromeBlack)),
                  label: const Text(
                    'Connect Pinterest',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w500,
                      color: Color(AppConstants.chromeBlack),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(AppConstants.filmWhite),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 14),
                    shape: const StadiumBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                if (auth.isLoading)
                  const CircularProgressIndicator(
                    color: Color(AppConstants.filmWhite),
                    strokeWidth: 1.5,
                  ),
                if (auth.error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      auth.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: Color(AppConstants.leicaRed),
                      ),
                    ),
                  ),
              ],
            ),
            const Spacer(),
            Text(
              'v1.0',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 9,
                fontWeight: FontWeight.w300,
                color:
                    const Color(AppConstants.rangefinderGray).withValues(alpha:0.4),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
