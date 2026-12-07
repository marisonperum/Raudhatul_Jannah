import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../features/auth/providers/auth_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/nav_helper.dart';
import 'login_screen.dart' show IslamicGeometricPatternPainter;

/// Premium Islamic Onboarding Experience - Register Screen
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen>
    with TickerProviderStateMixin {
  int _currentStep = 0; // 0: Data Akun, 1: Data Domisili & Verifikasi

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();

  final _nameFocusNode = FocusNode();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _addressFocusNode = FocusNode();
  final _phoneFocusNode = FocusNode();

  bool _obscurePassword = true;
  bool _isNameFocused = false;
  bool _isEmailFocused = false;
  bool _isPasswordFocused = false;
  bool _isAddressFocused = false;
  bool _isPhoneFocused = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    ));

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _nameFocusNode.addListener(() => setState(() => _isNameFocused = _nameFocusNode.hasFocus));
    _emailFocusNode.addListener(() => setState(() => _isEmailFocused = _emailFocusNode.hasFocus));
    _passwordFocusNode.addListener(() => setState(() => _isPasswordFocused = _passwordFocusNode.hasFocus));
    _addressFocusNode.addListener(() => setState(() => _isAddressFocused = _addressFocusNode.hasFocus));
    _phoneFocusNode.addListener(() => setState(() => _isPhoneFocused = _phoneFocusNode.hasFocus));

    _animController.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _addressController.dispose();
    _phoneController.dispose();

    _nameFocusNode.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _addressFocusNode.dispose();
    _phoneFocusNode.dispose();

    _animController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  void _validateAndProceedToStep2() {
    FocusScope.of(context).unfocus();
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _showErrorSnackBar('Nama, email, dan kata sandi wajib diisi.');
      return;
    }

    if (password.length < 8) {
      _showErrorSnackBar('Kata sandi minimal 8 karakter.');
      return;
    }

    setState(() {
      _currentStep = 1;
    });
  }

  void _submitRegister() {
    FocusScope.of(context).unfocus();
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final address = _addressController.text.trim();
    final phone = _phoneController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _showErrorSnackBar('Nama, email, dan kata sandi wajib diisi.');
      setState(() => _currentStep = 0);
      return;
    }

    if (password.length < 8) {
      _showErrorSnackBar('Kata sandi minimal 8 karakter.');
      setState(() => _currentStep = 0);
      return;
    }

    ref.read(authStateProvider.notifier).register(
          name: name,
          email: email,
          password: password,
          address: address,
          phone: phone,
        );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info_outline_rounded, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authState = ref.watch(authStateProvider);
    final isLoading = authState.isLoading;

    ref.listen(authStateProvider, (previous, next) {
      if (!next.isLoading && next.hasError) {
        _showErrorSnackBar(AuthController.errorMessage(next.error!));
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
                                // Hero Header & Step Indicator (Immersive edge-to-edge behind status bar)
                                _buildHeroHeader(context, isDark),

                                // Main Onboarding Form Container
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                                    child: _buildOnboardingContainer(context, isDark, isLoading),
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

  /// Header Improvement: Hero Section with Immersive Top Padding & Lighting Depth
  Widget _buildHeroHeader(BuildContext context, bool isDark) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Stack(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(20, topPadding + 14, 24, 28),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [
                      Color(0xFF021B18),
                      Color(0xFF04302A),
                      Color(0xFF07473E),
                      Color(0xFF0A5E52),
                    ]
                  : const [
                      Color(0xFF022B26),
                      Color(0xFF04423A),
                      AppColors.emeraldPrimary,
                      Color(0xFF0D685C),
                    ],
            ),
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(38),
              bottomRight: Radius.circular(38),
            ),
            boxShadow: [
              BoxShadow(
                color: (isDark ? Colors.black : AppColors.emeraldDark)
                    .withValues(alpha: 0.4),
                blurRadius: 30,
                offset: const Offset(0, 15),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar: Back Button & Portal Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            if (_currentStep == 1) {
                              setState(() => _currentStep = 0);
                            } else {
                              smartBack(context);
                            }
                          },
                          borderRadius: BorderRadius.circular(16),
                          splashColor: AppColors.goldLuxury.withValues(alpha: 0.3),
                          child: Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.goldLuxury.withValues(alpha: 0.5),
                              ),
                            ),
                            child: const Icon(
                              Icons.arrow_back_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: AppColors.goldLuxury.withValues(alpha: 0.7),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.goldLuxury.withValues(alpha: 0.25),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.auto_awesome_rounded,
                              color: AppColors.goldSoft,
                              size: 14,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'ONBOARDING JAMAAH',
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
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Integrated Bismillah Calligraphy
              Text(
                'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ',
                style: GoogleFonts.amiri(
                  color: AppColors.goldSoft.withValues(alpha: 0.95),
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                  shadows: [
                    Shadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Title & Subtitle Hierarchy
              Text(
                'Pendaftaran Jamaah Baru',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                  letterSpacing: -0.3,
                  shadows: [
                    Shadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Ahlan wa sahlan • Komunitas Islam Modern & Berkelas',
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.goldSoft,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 18),

              // STEP INDICATOR (Progress Registration)
              _buildStepIndicatorBar(isDark),
            ],
          ),
        ),

        // Islamic Geometric Pattern Overlay
        Positioned.fill(
          child: IgnorePointer(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(38),
                bottomRight: Radius.circular(38),
              ),
              child: CustomPaint(
                painter: IslamicGeometricPatternPainter(
                  color: AppColors.goldLuxury,
                  opacity: 0.1,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Step Indicator Bar under Header
  Widget _buildStepIndicatorBar(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.goldLuxury.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          _buildStepPill(
            stepNumber: 1,
            title: 'Data Akun',
            isActive: _currentStep == 0,
            isCompleted: _currentStep > 0,
          ),
          Expanded(
            child: Container(
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              color: _currentStep > 0
                  ? AppColors.goldLuxury
                  : Colors.white.withValues(alpha: 0.2),
            ),
          ),
          _buildStepPill(
            stepNumber: 2,
            title: 'Domisili & Verifikasi',
            isActive: _currentStep == 1,
            isCompleted: false,
          ),
        ],
      ),
    );
  }

  Widget _buildStepPill({
    required int stepNumber,
    required String title,
    required bool isActive,
    required bool isCompleted,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCompleted || isActive
                ? AppColors.goldLuxury
                : Colors.white.withValues(alpha: 0.15),
            border: Border.all(
              color: isCompleted || isActive
                  ? AppColors.goldSoft
                  : Colors.white.withValues(alpha: 0.3),
            ),
          ),
          child: Center(
            child: isCompleted
                ? const Icon(Icons.check_rounded, size: 14, color: Colors.black87)
                : Text(
                    '$stepNumber',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: isActive ? Colors.black87 : Colors.white,
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.w800 : FontWeight.w500,
            color: isActive ? AppColors.goldSoft : Colors.white70,
          ),
        ),
      ],
    );
  }

  /// Main Onboarding Form Container
  Widget _buildOnboardingContainer(BuildContext context, bool isDark, bool isLoading) {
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
          // 3. Welcome Card (Separated & Warm)
          _buildWelcomeCard(isDark),
          const SizedBox(height: 22),

          // 4. Compact Verification Information Card
          _buildCompactVerificationCard(isDark),
          const SizedBox(height: 24),

          // STEP CONTENT: Step 0 or Step 1
          if (_currentStep == 0)
            _buildStep1DataAkun(isDark)
          else
            _buildStep2DataDomisili(isDark, isLoading),

          const SizedBox(height: 24),

          // Secondary Link to Login
          TextButton(
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/login');
              }
            },
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Sudah punya akun? ',
                  style: GoogleFonts.plusJakartaSans(
                    color: isDark ? const Color(0xFFB5C9C3) : AppColors.textSecondary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'Masuk di sini',
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.emeraldPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Welcome Card: Separated, Warm & Exclusive
  Widget _buildWelcomeCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [const Color(0xFF132B25), const Color(0xFF193B33)]
              : [const Color(0xFFF0F7F4), const Color(0xFFE6F2EE)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.goldLuxury.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.emeraldPrimary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.goldLuxury.withValues(alpha: 0.4),
              ),
            ),
            child: const Icon(
              Icons.mosque_rounded,
              color: AppColors.goldLuxury,
              size: 24,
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
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : AppColors.emeraldPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Selamat datang di keluarga besar Majelis Ta\'lim Raudhatul Jannah.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.goldSoft : const Color(0xFF1E3A34),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Compact Verification Information Card
  Widget _buildCompactVerificationCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF162421) : const Color(0xFFF7FBF9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.emeraldPrimary.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.verified_user_rounded,
            color: AppColors.goldLuxury,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Akun jamaah akan diverifikasi resmi oleh Sekretaris & Pengurus Majelis.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: isDark ? const Color(0xFFC2D9D2) : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// SECTION 1: Data Akun
  Widget _buildStep1DataAkun(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section Header
        _buildSectionHeader(
          title: 'Data Akun & Kredensial',
          icon: Icons.person_pin_rounded,
          isDark: isDark,
        ),
        const SizedBox(height: 18),

        // Nama Lengkap
        _buildLabel('Nama Lengkap', isDark),
        const SizedBox(height: 8),
        _buildAnimatedTextField(
          controller: _nameController,
          focusNode: _nameFocusNode,
          isFocused: _isNameFocused,
          hint: 'Cth: Ahmad Abdullah',
          icon: Icons.person_outline_rounded,
          isDark: isDark,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 18),

        // Email Aktif
        _buildLabel('Email Aktif', isDark),
        const SizedBox(height: 8),
        _buildAnimatedTextField(
          controller: _emailController,
          focusNode: _emailFocusNode,
          isFocused: _isEmailFocused,
          hint: 'Cth: ahmad@domain.com',
          icon: Icons.alternate_email_rounded,
          isDark: isDark,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 18),

        // Kata Sandi
        _buildLabel('Kata Sandi', isDark),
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
            decoration: InputDecoration(
              hintText: 'Minimal 8 karakter',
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
        const SizedBox(height: 28),

        // Next Step Button
        _AnimatedPressButton(
          onPressed: _validateAndProceedToStep2,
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Lanjut ke Data Domisili',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(width: 10),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// SECTION 2: Data Domisili & Submit
  Widget _buildStep2DataDomisili(bool isDark, bool isLoading) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section Header
        _buildSectionHeader(
          title: 'Data Domisili & Kontak',
          icon: Icons.location_on_rounded,
          isDark: isDark,
        ),
        const SizedBox(height: 18),

        // Alamat / Blok Domisili
        _buildLabel('Alamat / Blok Domisili', isDark),
        const SizedBox(height: 8),
        _buildAnimatedTextField(
          controller: _addressController,
          focusNode: _addressFocusNode,
          isFocused: _isAddressFocused,
          hint: 'Cth: Perumahan Marison Blok A No. 12',
          icon: Icons.home_work_outlined,
          isDark: isDark,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 18),

        // Nomor HP / WhatsApp
        _buildLabel('Nomor HP / WhatsApp', isDark),
        const SizedBox(height: 8),
        _buildAnimatedTextField(
          controller: _phoneController,
          focusNode: _phoneFocusNode,
          isFocused: _isPhoneFocused,
          hint: 'Cth: 081234567890',
          icon: Icons.phone_android_rounded,
          isDark: isDark,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: 28),

        // Action Buttons Row (Back & Submit)
        Row(
          children: [
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 56,
                child: OutlinedButton(
                  onPressed: () => setState(() => _currentStep = 0),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    side: BorderSide(
                      color: AppColors.emeraldPrimary.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    'Kembali',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: _buildSubmitButton(isLoading, isDark),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required IconData icon,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: AppColors.emeraldPrimary, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Divider(
          color: isDark ? const Color(0xFF29423C) : const Color(0xFFE2ECE7),
          thickness: 1.2,
        ),
      ],
    );
  }

  Widget _buildLabel(String label, bool isDark) {
    return Text(
      label,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: isDark ? const Color(0xFFD4E5DE) : AppColors.textPrimary,
      ),
    );
  }

  Widget _buildAnimatedTextField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required bool isFocused,
    required String hint,
    required IconData icon,
    required bool isDark,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    TextInputAction? textInputAction,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: isFocused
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
        controller: controller,
        focusNode: focusNode,
        keyboardType: keyboardType,
        textCapitalization: textCapitalization,
        textInputAction: textInputAction,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white : AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: hint,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 18,
          ),
          prefixIcon: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.only(right: 10, left: 6),
            padding: const EdgeInsets.all(8),
            child: Icon(
              icon,
              color: isFocused
                  ? AppColors.emeraldPrimary
                  : (isDark ? Colors.white60 : AppColors.textSecondary),
              size: 21,
            ),
          ),
          filled: true,
          fillColor: isFocused
              ? (isDark
                  ? const Color(0xFF1E3530)
                  : AppColors.emeraldPrimary.withValues(alpha: 0.06))
              : (isDark
                  ? const Color(0xFF172926)
                  : AppColors.emeraldPrimary.withValues(alpha: 0.03)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(
              color: isDark ? const Color(0xFF2B443F) : const Color(0xFFDEE8E3),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(
              color: isDark ? const Color(0xFF2B443F) : const Color(0xFFDEE8E3),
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
    );
  }

  /// CTA Button: Kirim Pendaftaran Jamaah
  Widget _buildSubmitButton(bool isLoading, bool isDark) {
    return _AnimatedPressButton(
      onPressed: isLoading ? null : _submitRegister,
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
                          'Mendaftarkan...',
                          style: GoogleFonts.poppins(
                            color: Colors.white.withValues(alpha: opacity),
                            fontSize: 14.5,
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
                      Icons.how_to_reg_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Kirim Pendaftaran',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 15,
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
