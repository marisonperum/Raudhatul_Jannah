import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Kembali satu halaman bila ada tumpukan navigasi (hasil [context.push]);
/// bila tidak ada (halaman dibuka langsung/redirect), pulang ke dashboard
/// (router akan mengarahkan ke halaman yang sesuai bila belum login).
void smartBack(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/dashboard');
  }
}
