import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Pembungkus halaman utama agar tombol back sistem tidak langsung
/// menutup aplikasi: tekan pertama menampilkan peringatan, tekan kedua
/// dalam 2 detik baru keluar dari aplikasi.
class BackExitGuard extends StatefulWidget {
  const BackExitGuard({super.key, required this.child});

  final Widget child;

  @override
  State<BackExitGuard> createState() => _BackExitGuardState();
}

class _BackExitGuardState extends State<BackExitGuard> {
  DateTime? _lastPressed;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        final now = DateTime.now();
        if (_lastPressed != null &&
            now.difference(_lastPressed!) < const Duration(seconds: 2)) {
          SystemNavigator.pop();
          return;
        }
        _lastPressed = now;
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tekan tombol kembali sekali lagi untuk keluar.'),
            duration: Duration(seconds: 2),
          ),
        );
      },
      child: widget.child,
    );
  }
}
