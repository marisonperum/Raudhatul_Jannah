import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../features/auth/domain/entities/user_entity.dart';
import '../features/auth/providers/auth_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/majelis_logo_widget.dart';

/// Redesigned Premium Islamic Modern Login Screen
class LoginScreen extends ConsumerStatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDark;

  const LoginScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDark,
  });

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with TickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  bool _obscurePassword = true;
  bool _isEmailFocused = false;
  bool _isPasswordFocused = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  late AnimationController _shimmerController;
  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();

    // Entrance Animation Controller
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    ));

    // Shimmer effect controller for button loading state
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    // Subtle breathing glow animation for logo background
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);

    _emailFocusNode.addListener(() {
      setState(() {
        _isEmailFocused = _emailFocusNode.hasFocus;
      });
    });

    _passwordFocusNode.addListener(() {
      setState(() {
        _isPasswordFocused = _passwordFocusNode.hasFocus;
      });
    });

    _animController.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _animController.dispose();
    _shimmerController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  void _submitLogin() {
    FocusScope.of(context).unfocus();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.info_outline_rounded, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Email dan kata sandi wajib diisi.',
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
      return;
    }
    ref.read(authStateProvider.notifier).login(email: email, password: password);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authState = ref.watch(authStateProvider);
    final isLoading = authState.isLoading;

    ref.listen<AsyncValue<UserEntity?>>(authStateProvider, (previous, next) {
      if (!next.isLoading && next.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline_rounded, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    AuthController.errorMessage(next.error!),
                    style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        );
      }
    });

    final bgGradient = isDark
        ? const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF031916),
              Color(0xFF082622),
              Color(0xFF041815),
            ],
          )
        : const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFEBF3EF),
              Color(0xFFF7FAF8),
              Color(0xFFEDF4F0),
            ],
          );

    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: Container(
          decoration: BoxDecoration(gradient: bgGradient),
          child: AnimatedBuilder(
            animation: _animController,
            builder: (context, child) {
              return FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: IntrinsicHeight(
                            child: Column(
                              children: [
                                // Header Hero Section (Immersive edge-to-edge behind status bar)
                                _buildHeroHeader(context, isDark),

                                // Login Card & Form Area
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                                    child: _buildLoginCard(context, isDark, isLoading),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// 1. Hero Section dengan Gradient Emerald-Teal-Hijau Tua, Custom Geometric Pattern, & Immersive Top Padding
  Widget _buildHeroHeader(BuildContext context, bool isDark) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Stack(
      children: [
        // Background Gradient & Curved Edge Container
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(24, topPadding + 14, 24, 32),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [
                      Color(0xFF03221F),
                      Color(0xFF053B33),
                      Color(0xFF0A584C),
                      Color(0xFF0E7060),
                    ]
                  : const [
                      Color(0xFF032F2A),
                      Color(0xFF054E45),
                      AppColors.emeraldPrimary,
                      Color(0xFF0E695C),
                    ],
            ),
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(36),
              bottomRight: Radius.circular(36),
            ),
            boxShadow: [
              BoxShadow(
                color: (isDark ? Colors.black : AppColors.emeraldDark)
                    .withValues(alpha: 0.35),
                blurRadius: 28,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top Bar: Crescent Moon Badge & Theme Switcher Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Portal Badge dengan Aksen Bulan Sabit Minimalis
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: AppColors.goldLuxury.withValues(alpha: 0.65),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.goldLuxury.withValues(alpha: 0.2),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.nightlight_round,
                          color: AppColors.goldSoft,
                          size: 14,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'PORTAL MAJELIS',
                          style: GoogleFonts.plusJakartaSans(
                            color: AppColors.goldSoft,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Animated Theme Switcher Button
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: widget.onToggleTheme,
                      borderRadius: BorderRadius.circular(20),
                      splashColor: AppColors.goldLuxury.withValues(alpha: 0.3),
                      child: Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.goldLuxury.withValues(alpha: 0.45),
                          ),
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          transitionBuilder: (child, anim) =>
                              ScaleTransition(scale: anim, child: child),
                          child: Icon(
                            isDark
                                ? Icons.light_mode_rounded
                                : Icons.dark_mode_rounded,
                            key: ValueKey<bool>(isDark),
                            color: AppColors.goldSoft,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Bismillah Calligraphy Arabesque Detail
              Text(
                'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ',
                textAlign: TextAlign.center,
                style: GoogleFonts.amiri(
                  color: AppColors.goldSoft.withValues(alpha: 0.95),
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                  shadows: [
                    Shadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 2. Logo Area dengan Card Premium, Gold Border & Animated Soft Light Glow
              AnimatedBuilder(
                animation: _glowController,
                builder: (context, child) {
                  final glowRadius = 16.0 + (_glowController.value * 12.0);
                  final glowOpacity = 0.25 + (_glowController.value * 0.2);

                  return Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.goldLuxury.withValues(alpha: glowOpacity),
                          blurRadius: glowRadius,
                          spreadRadius: 3,
                        ),
                        BoxShadow(
                          color: const Color(0xFF55C4A7).withValues(alpha: glowOpacity * 0.8),
                          blurRadius: glowRadius * 1.5,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Hero(
                      tag: 'majelis_logo',
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.goldLuxury,
                            width: 1.8,
                          ),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.goldSoft,
                              AppColors.goldLuxury,
                            ],
                          ),
                        ),
                        child: const MajelisLogoWidget(
                          size: 84,
                          borderRadius: 42,
                          backgroundColor: Colors.white,
                          borderColor: AppColors.goldLuxury,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),

              // 3. Typography & Hierarchy Focus
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.goldLuxury.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.goldLuxury.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  "MAJELIS TA'LIM",
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.goldSoft,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.6,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Raudhatul Jannah',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                  letterSpacing: -0.3,
                  shadows: [
                    Shadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Islamic Geometric Pattern Overlay (CustomPainter)
        Positioned.fill(
          child: IgnorePointer(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(36),
                bottomRight: Radius.circular(36),
              ),
              child: CustomPaint(
                painter: IslamicGeometricPatternPainter(
                  color: AppColors.goldLuxury,
                  opacity: 0.09,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 4. Welcome Section, 5. Login Card, 6. Text Fields, 7. Login Button & 8. Registration Area
  Widget _buildLoginCard(BuildContext context, bool isDark, bool isLoading) {
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightCard;
    final cardBorder = isDark
        ? AppColors.goldLuxury.withValues(alpha: 0.35)
        : AppColors.goldLuxury.withValues(alpha: 0.45);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: cardBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.emeraldPrimary.withValues(alpha: isDark ? 0.3 : 0.08),
            blurRadius: 36,
            offset: const Offset(0, 16),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.05),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // 4. Welcome Section (Sambutan Hangat & Profesional)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 4.5,
                height: 48,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.goldLuxury, AppColors.emeraldPrimary],
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Assalamu'alaikum",
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : AppColors.emeraldPrimary,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Selamat datang di Portal Majelis Ta\'lim Raudhatul Jannah.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.goldSoft
                            : const Color(0xFF2C4A43),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Akses kajian, informasi, dan layanan majelis dalam satu aplikasi.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        height: 1.35,
                        color: isDark
                            ? const Color(0xFFA5BBB4)
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),

          // 6. Email Text Field dengan Focus State & Smooth Transition Animation
          Text(
            'Email / Alamat Surat Elektronik',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isDark ? const Color(0xFFD4E5DE) : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              boxShadow: _isEmailFocused
                  ? [
                      BoxShadow(
                        color: AppColors.emeraldPrimary.withValues(alpha: 0.18),
                        blurRadius: 12,
                        spreadRadius: 1,
                      ),
                    ]
                  : [],
            ),
            child: TextFormField(
              controller: _emailController,
              focusNode: _emailFocusNode,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : AppColors.textPrimary,
              ),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                hintText: 'nama@domain.com',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 18,
                ),
                prefixIcon: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.only(right: 10, left: 6),
                  padding: const EdgeInsets.all(8),
                  child: Icon(
                    Icons.alternate_email_rounded,
                    color: _isEmailFocused
                        ? AppColors.emeraldPrimary
                        : (isDark ? Colors.white60 : AppColors.textSecondary),
                    size: 21,
                  ),
                ),
                filled: true,
                fillColor: _isEmailFocused
                    ? (isDark
                        ? const Color(0xFF1E3530)
                        : AppColors.emeraldPrimary.withValues(alpha: 0.06))
                    : (isDark
                        ? const Color(0xFF172926)
                        : AppColors.emeraldPrimary.withValues(alpha: 0.03)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(
                    color: isDark
                        ? const Color(0xFF2B443F)
                        : const Color(0xFFDEE8E3),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(
                    color: isDark
                        ? const Color(0xFF2B443F)
                        : const Color(0xFFDEE8E3),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(
                    color: isDark ? const Color(0xFF55C4A7) : AppColors.emeraldPrimary,
                    width: 2.0,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // 6. Password Text Field dengan Focus State & Smooth Transition Animation
          Text(
            'Kata Sandi',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isDark ? const Color(0xFFD4E5DE) : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              boxShadow: _isPasswordFocused
                  ? [
                      BoxShadow(
                        color: AppColors.emeraldPrimary.withValues(alpha: 0.18),
                        blurRadius: 12,
                        spreadRadius: 1,
                      ),
                    ]
                  : [],
            ),
            child: TextFormField(
              controller: _passwordController,
              focusNode: _passwordFocusNode,
              obscureText: _obscurePassword,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : AppColors.textPrimary,
              ),
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submitLogin(),
              decoration: InputDecoration(
                hintText: 'Masukkan kata sandi Anda',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 18,
                ),
                prefixIcon: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.only(right: 10, left: 6),
                  padding: const EdgeInsets.all(8),
                  child: Icon(
                    Icons.lock_outline_rounded,
                    color: _isPasswordFocused
                        ? AppColors.emeraldPrimary
                        : (isDark ? Colors.white60 : AppColors.textSecondary),
                    size: 21,
                  ),
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    color: isDark ? Colors.white60 : AppColors.textSecondary,
                    size: 21,
                  ),
                  onPressed: () => setState(
                    () => _obscurePassword = !_obscurePassword,
                  ),
                ),
                filled: true,
                fillColor: _isPasswordFocused
                    ? (isDark
                        ? const Color(0xFF1E3530)
                        : AppColors.emeraldPrimary.withValues(alpha: 0.06))
                    : (isDark
                        ? const Color(0xFF172926)
                        : AppColors.emeraldPrimary.withValues(alpha: 0.03)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(
                    color: isDark
                        ? const Color(0xFF2B443F)
                        : const Color(0xFFDEE8E3),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(
                    color: isDark
                        ? const Color(0xFF2B443F)
                        : const Color(0xFFDEE8E3),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(
                    color: isDark ? const Color(0xFF55C4A7) : AppColors.emeraldPrimary,
                    width: 2.0,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 26),

          // 7. Tombol Login "Masuk ke Majelis"
          _buildSubmitButton(isLoading, isDark),

          const SizedBox(height: 22),

          // Separator Subtle
          Row(
            children: [
              Expanded(
                child: Divider(
                  color: isDark
                      ? const Color(0xFF29423C)
                      : const Color(0xFFE2ECE7),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  'atau',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: isDark ? Colors.white38 : Colors.grey[500],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                child: Divider(
                  color: isDark
                      ? const Color(0xFF29423C)
                      : const Color(0xFFE2ECE7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 8. Area Registrasi Redesign: "Belum memiliki akun?" & "Daftar sebagai Jamaah"
          _buildRegisterCard(context, isDark),
        ],
      ),
    );
  }

  /// 7. Modern Submit Button: Gradient Emerald, Border Emas Tipis, Scale Animation, & Shimmer Loading
  Widget _buildSubmitButton(bool isLoading, bool isDark) {
    return _AnimatedPressButton(
      onPressed: isLoading ? null : _submitLogin,
      child: Container(
        height: 56,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF042F2C),
              AppColors.emeraldDark,
              AppColors.emeraldPrimary,
              Color(0xFF0F766E),
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.goldLuxury.withValues(alpha: 0.75),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.emeraldPrimary.withValues(alpha: 0.38),
              blurRadius: 20,
              offset: const Offset(0, 9),
            ),
          ],
        ),
        child: Center(
          child: isLoading
              ? AnimatedBuilder(
                  animation: _shimmerController,
                  builder: (context, child) {
                    final opacity = 0.45 + (_shimmerController.value * 0.55);
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white.withValues(alpha: opacity),
                            strokeWidth: 2.5,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Memproses Masuk...',
                          style: GoogleFonts.poppins(
                            color: Colors.white.withValues(alpha: opacity),
                            fontSize: 15.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ],
                    );
                  },
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.login_rounded,
                      color: Colors.white,
                      size: 21,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Masuk ke Majelis',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  /// 8. Area Registrasi Redesign: "Belum memiliki akun?" & "Daftar sebagai Jamaah"
  Widget _buildRegisterCard(BuildContext context, bool isDark) {
    return _AnimatedPressButton(
      onPressed: () => context.push('/register'),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.goldLuxury.withValues(alpha: isDark ? 0.45 : 0.55),
            width: 1.2,
          ),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    const Color(0xFF132724),
                    const Color(0xFF18332E),
                  ]
                : [
                    AppColors.emeraldPrimary.withValues(alpha: 0.05),
                    AppColors.goldLuxury.withValues(alpha: 0.08),
                  ],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.goldLuxury.withValues(alpha: isDark ? 0.1 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppColors.emeraldPrimary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_add_alt_1_rounded,
                size: 17,
                color: AppColors.emeraldPrimary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Belum memiliki akun?',
                    style: GoogleFonts.plusJakartaSans(
                      color: isDark
                          ? const Color(0xFFB5C9C3)
                          : AppColors.textSecondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'Daftar sebagai Jamaah',
                    style: GoogleFonts.plusJakartaSans(
                      color: isDark ? AppColors.goldSoft : AppColors.emeraldPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: isDark ? AppColors.goldSoft : AppColors.emeraldPrimary,
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom Animated Scale Press Button Wrapper for smooth feedback
class _AnimatedPressButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget child;

  const _AnimatedPressButton({
    required this.onPressed,
    required this.child,
  });

  @override
  State<_AnimatedPressButton> createState() => _AnimatedPressButtonState();
}

class _AnimatedPressButtonState extends State<_AnimatedPressButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        if (widget.onPressed != null) {
          setState(() => _isPressed = true);
        }
      },
      onTapUp: (_) {
        if (widget.onPressed != null) {
          setState(() => _isPressed = false);
          widget.onPressed!();
        }
      },
      onTapCancel: () {
        if (widget.onPressed != null) {
          setState(() => _isPressed = false);
        }
      },
      child: AnimatedScale(
        scale: _isPressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

/// 9. Islamic Geometric Pattern Painter (Drawing Transparent Octagram & Lattice)
class IslamicGeometricPatternPainter extends CustomPainter {
  final Color color;
  final double opacity;

  IslamicGeometricPatternPainter({
    required this.color,
    this.opacity = 0.08,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    const double tileSize = 70.0;
    final int cols = (size.width / tileSize).ceil() + 1;
    final int rows = (size.height / tileSize).ceil() + 1;

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final cx = c * tileSize;
        final cy = r * tileSize;
        _drawEightPointStar(canvas, paint, Offset(cx, cy), tileSize * 0.35);
      }
    }
  }

  void _drawEightPointStar(Canvas canvas, Paint paint, Offset center, double radius) {
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final angle1 = i * math.pi / 4;
      final angle2 = (i + 0.5) * math.pi / 4;

      final x1 = center.dx + radius * math.cos(angle1);
      final y1 = center.dy + radius * math.sin(angle1);

      final innerRadius = radius * 0.55;
      final x2 = center.dx + innerRadius * math.cos(angle2);
      final y2 = center.dy + innerRadius * math.sin(angle2);

      if (i == 0) {
        path.moveTo(x1, y1);
      } else {
        path.lineTo(x1, y1);
      }
      path.lineTo(x2, y2);
    }
    path.close();
    canvas.drawPath(path, paint);

    // Outer circle accent
    canvas.drawCircle(center, radius * 0.9, paint);
  }

  @override
  bool shouldRepaint(covariant IslamicGeometricPatternPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.opacity != opacity;
  }
}
