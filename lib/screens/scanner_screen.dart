import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../services/gemini_service.dart';
import '../theme.dart';
import 'nutrition_detail_screen.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _scanAnim;
  bool _isAnalyzing = false;
  String _statusText = 'Choose how to scan your food';
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _scanAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _scanAnim.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final xFile = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (xFile == null) return;

      setState(() {
        _isAnalyzing = true;
        _statusText = 'Reading ingredients...';
      });

      final bytes = await xFile.readAsBytes();
      final user = context.read<AppState>().user;

      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) setState(() => _statusText = 'Translating complex names...');
      await Future.delayed(const Duration(milliseconds: 600));
      if (mounted) setState(() => _statusText = 'Generating health insights...');

      final result = await GeminiService.analyzeFoodImage(
        imageBytes: bytes,
        user: user,
      );

      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          _statusText = 'Choose how to scan your food';
        });

        // Add to recent scans
        final scan = RecentScan(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          foodName: result.foodName,
          calories: result.calories,
          mealType: _inferMealType(),
          imageUrl: xFile.path,
          scannedAt: DateTime.now(),
          badge: result.nutriScore.startsWith('A') ? 'Excellent Choice' : 'Logged',
          fullInfo: result,
        );
        context.read<AppState>().addRecentScan(scan);

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NutritionDetailScreen(
              info: result,
              imageFile: File(xFile.path),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          _statusText = 'Choose how to scan your food';
        });
        _showError(e.toString());
      }
    }
  }

  String _inferMealType() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'BREAKFAST';
    if (hour < 15) return 'LUNCH';
    if (hour < 20) return 'DINNER';
    return 'SNACK';
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Analysis failed. Please try again.\n${msg.substring(0, msg.length.clamp(0, 100))}',
          style: GoogleFonts.manrope(fontSize: 13),
        ),
        backgroundColor: NutriColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NutriColors.surface,
      body: Stack(
        children: [
          // Background gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topCenter,
                  radius: 1.5,
                  colors: [
                    NutriColors.primaryContainer.withOpacity(0.2),
                    NutriColors.surface,
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // App bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    children: [
                      const SizedBox(width: 48),
                      Expanded(
                        child: Text(
                          'MacroLens',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: NutriColors.primary,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.menu_rounded,
                            color: NutriColors.primary),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const SizedBox(height: 16),

                        // Scanner frame visual
                        _buildScannerFrame(),
                        const SizedBox(height: 28),

                        // Status text
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: Text(
                            _isAnalyzing ? _statusText : 'Center the food within the frame',
                            key: ValueKey(_statusText),
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: NutriColors.onSurface,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _isAnalyzing
                              ? 'Powered by Gemini AI'
                              : 'Scan labels, barcodes, or any food item',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.manrope(
                            fontSize: 13,
                            color: NutriColors.onSurfaceVariant,
                          ),
                        ),

                        const SizedBox(height: 36),

                        if (!_isAnalyzing) ...[
                          // Main scan button
                          _ScanOptionButton(
                            icon: Icons.camera_alt_rounded,
                            title: 'Take a Photo',
                            subtitle: 'Scan meal, label, or barcode with camera',
                            color: NutriColors.primary,
                            textColor: Colors.white,
                            onTap: () => _pickImage(ImageSource.camera),
                          ),
                          const SizedBox(height: 12),
                          _ScanOptionButton(
                            icon: Icons.photo_library_rounded,
                            title: 'Choose from Gallery',
                            subtitle: 'Pick an existing food photo',
                            color: NutriColors.surfaceContainerLowest,
                            textColor: NutriColors.onSurface,
                            onTap: () => _pickImage(ImageSource.gallery),
                          ),
                          const SizedBox(height: 24),

                          // Tip card
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: NutriColors.tertiaryContainer.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: NutriColors.tertiaryContainer,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.lightbulb_rounded,
                                    color: NutriColors.tertiary,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Better Results?',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: NutriColors.onTertiaryContainer,
                                        ),
                                      ),
                                      Text(
                                        'Ensure lighting is bright and avoid reflections on the package.',
                                        style: GoogleFonts.manrope(
                                          fontSize: 11,
                                          color: NutriColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ).animate().fadeIn(delay: 300.ms),

                          const SizedBox(height: 16),

                          // Feature chips
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              _FeatureChip(label: '🔬 Ingredient Decoder'),
                              _FeatureChip(label: '🌱 Healthy Alternatives'),
                              _FeatureChip(label: '📊 Full Nutrition Info'),
                              _FeatureChip(label: '🎯 Goal-Aligned Insights'),
                            ],
                          ),
                        ] else ...[
                          // Loading state
                          const CircularProgressIndicator(
                            color: NutriColors.primary,
                            strokeWidth: 3,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Gemini AI is analyzing your food...',
                            style: GoogleFonts.manrope(
                              fontSize: 14,
                              color: NutriColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScannerFrame() {
    return AnimatedBuilder(
      animation: _scanAnim,
      builder: (_, __) {
        return Container(
          width: 240,
          height: 160,
          decoration: BoxDecoration(
            color: NutriColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: NutriColors.primary.withOpacity(0.1),
                blurRadius: 24,
                spreadRadius: 4,
              ),
            ],
          ),
          child: Stack(
            children: [
              // Corner brackets
              ..._buildCorners(),

              // Scanning line
              if (_isAnalyzing)
                Positioned(
                  top: _scanAnim.value * 140,
                  left: 16,
                  right: 16,
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          NutriColors.primaryContainer,
                          Colors.transparent,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: NutriColors.primary.withOpacity(0.4),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                ),

              // Center icon
              if (!_isAnalyzing)
                Center(
                  child: Icon(
                    Icons.document_scanner_rounded,
                    size: 48,
                    color: NutriColors.onSurfaceVariant.withOpacity(0.3),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildCorners() {
    const size = 20.0;
    const thickness = 3.0;
    const radius = 6.0;

    return [
      // TL
      Positioned(
        top: 8,
        left: 8,
        child: _Corner(size: size, thickness: thickness, radius: radius,
            topLeft: true),
      ),
      // TR
      Positioned(
        top: 8,
        right: 8,
        child: _Corner(size: size, thickness: thickness, radius: radius,
            topRight: true),
      ),
      // BL
      Positioned(
        bottom: 8,
        left: 8,
        child: _Corner(size: size, thickness: thickness, radius: radius,
            bottomLeft: true),
      ),
      // BR
      Positioned(
        bottom: 8,
        right: 8,
        child: _Corner(size: size, thickness: thickness, radius: radius,
            bottomRight: true),
      ),
    ];
  }
}

class _Corner extends StatelessWidget {
  final double size;
  final double thickness;
  final double radius;
  final bool topLeft;
  final bool topRight;
  final bool bottomLeft;
  final bool bottomRight;

  const _Corner({
    required this.size,
    required this.thickness,
    required this.radius,
    this.topLeft = false,
    this.topRight = false,
    this.bottomLeft = false,
    this.bottomRight = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CornerPainter(
          color: NutriColors.primary,
          thickness: thickness,
          topLeft: topLeft,
          topRight: topRight,
          bottomLeft: bottomLeft,
          bottomRight: bottomRight,
        ),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final Color color;
  final double thickness;
  final bool topLeft, topRight, bottomLeft, bottomRight;

  _CornerPainter({
    required this.color,
    required this.thickness,
    required this.topLeft,
    required this.topRight,
    required this.bottomLeft,
    required this.bottomRight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path();
    final w = size.width;
    final h = size.height;

    if (topLeft) {
      path.moveTo(0, h);
      path.lineTo(0, 4);
      path.arcToPoint(const Offset(4, 0), radius: const Radius.circular(4));
      path.lineTo(w, 0);
    } else if (topRight) {
      path.moveTo(0, 0);
      path.lineTo(w - 4, 0);
      path.arcToPoint(Offset(w, 4), radius: const Radius.circular(4));
      path.lineTo(w, h);
    } else if (bottomLeft) {
      path.moveTo(w, h);
      path.lineTo(4, h);
      path.arcToPoint(Offset(0, h - 4), radius: const Radius.circular(4));
      path.lineTo(0, 0);
    } else if (bottomRight) {
      path.moveTo(0, h);
      path.lineTo(w, h - 4);
      path.arcToPoint(Offset(w - 4, h), radius: const Radius.circular(4),
          clockwise: false);
      path.lineTo(w, 0);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ScanOptionButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const _ScanOptionButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color == NutriColors.primary
                    ? Colors.white.withOpacity(0.15)
                    : NutriColors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon,
                  color: color == NutriColors.primary
                      ? Colors.white
                      : NutriColors.primary,
                  size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      color: textColor.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 16, color: textColor.withOpacity(0.5)),
          ],
        ),
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final String label;

  const _FeatureChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: NutriColors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.manrope(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: NutriColors.onSurface,
        ),
      ),
    );
  }
}
