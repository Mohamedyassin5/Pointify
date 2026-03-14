import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../models/api.services.dart';
import '../models/cadeau.dart';
import '../models/user_cadeau.dart';
import '../models/users.dart';
import '../ui/auth/auth_service.dart';

class WheelPage extends StatefulWidget {
  final AuthService authService;

  const WheelPage({
    Key? key,
    required this.authService,
  }) : super(key: key);

  @override
  State<WheelPage> createState() => _WheelPageState();
}

class _WheelPageState extends State<WheelPage>
    with TickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  
  List<Cadeau> _availableCadeaux = [];
  User? _currentUser;
  bool _isLoading = false;
  bool _isSpinning = false;
  
  late AnimationController _wheelController;
  late Animation<double> _wheelAnimation;
  
  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadData();
  }
  
  void _initializeAnimations() {
    _wheelController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    
    _wheelAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _wheelController,
      curve: Curves.easeOutQuart,
    ));
  }
  
  @override
  void dispose() {
    _wheelController.dispose();
    super.dispose();
  }
  
  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      // Load current user
      final currentUser = widget.authService.currentUser;
      if (currentUser != null) {
        _currentUser = await _apiService.getUserById(currentUser.id!);
      }
      
      // Load available cadeaux
      _availableCadeaux = await _apiService.getCadeauxDisponibles();
      
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
  
  Future<void> _spinWheel() async {
    if (_isSpinning || _currentUser == null || _availableCadeaux.isEmpty) return;
    
    if (_currentUser!.points < 50) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vous avez besoin de 50 points pour faire tourner la roue!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    
    setState(() => _isSpinning = true);
    
    try {
      // Start wheel animation
      await _wheelController.forward();
      
      // Call API to spin wheel
      final result = await _apiService.spinWheel(_currentUser!.id!);
      
      // Update local user points
      _currentUser!.points -= 50;
      
      // Update AuthService user data to reflect in dashboard
      if (widget.authService.currentUser != null) {
        widget.authService.currentUser!.points = _currentUser!.points;
      }
      
      setState(() {}); // Refresh UI
      
      // Show win dialog
      _showWinDialog(result);
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isSpinning = false);
      _wheelController.reset();
    }
  }
  
  void _showWinDialog(UserCadeau win) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF6A11CB),
                Color(0xFF2575FC),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Celebration icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.celebration,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Title
                const Text(
                  'Félicitations!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                
                const Text(
                  'Vous avez gagné:',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Prize image
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: win.cadeauImageUrl != null && win.cadeauImageUrl!.isNotEmpty
                        ? Image.network(
                            win.cadeauImageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.card_giftcard, size: 60, color: Colors.white),
                          )
                        : const Icon(Icons.card_giftcard, size: 60, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Prize name
                Text(
                  win.cadeauTitle,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                
                // Prize description
                Text(
                  win.cadeauDescription,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.8),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 24),
                
                // Close button
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF6A11CB),
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: const Text(
                    'Fantastique!',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF667eea),
              Color(0xFF764ba2),
            ],
          ),
        ),
        child: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: Colors.white))
              : Column(
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_back, color: Colors.white),
                          ),
                          const Expanded(
                            child: Text(
                              'Roue de la Fortune',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(width: 48), // Balance the back button
                        ],
                      ),
                    ),
                    
                    // Points display
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.white.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.stars, color: Colors.white, size: 24),
                          const SizedBox(width: 8),
                          Text(
                            'Vos points: ${_currentUser?.points ?? 0}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Wheel cost info
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.orange.withOpacity(0.5)),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.info_outline, color: Colors.white, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Coût par tour: 50 points',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const Spacer(),
                    
                    // Wheel
                    Center(
                      child: AnimatedBuilder(
                        animation: _wheelAnimation,
                        builder: (context, child) {
                          return Transform.rotate(
                            angle: _wheelAnimation.value * 8 * math.pi,
                            child: _buildWheel(),
                          );
                        },
                      ),
                    ),
                    
                    const Spacer(),
                    
                    // Spin button
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: ElevatedButton(
                        onPressed: _isSpinning ? null : _spinWheel,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF667eea),
                          padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 8,
                        ),
                        child: _isSpinning
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text(
                                'FAIRE TOURNER LA ROUE',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
  
  Widget _buildWheel() {
    if (_availableCadeaux.isEmpty) {
      return Container(
        width: 280,
        height: 280,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.2),
          border: Border.all(color: Colors.white, width: 4),
        ),
        child: const Center(
          child: Text(
            'Aucun cadeau\ndisponible',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    
    return Container(
      width: 280,
      height: 280,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipOval(
        child: CustomPaint(
          size: const Size(280, 280),
          painter: WheelPainter(_availableCadeaux),
        ),
      ),
    );
  }
}

class WheelPainter extends CustomPainter {
  final List<Cadeau> cadeaux;
  
  WheelPainter(this.cadeaux);
  
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    
    if (cadeaux.isEmpty) return;
    
    final sectionAngle = 2 * math.pi / cadeaux.length;
    
    // Colors for wheel sections
    final colors = [
      const Color(0xFFFF6B6B),
      const Color(0xFF4ECDC4),
      const Color(0xFF45B7D1),
      const Color(0xFF96CEB4),
      const Color(0xFFFECA57),
      const Color(0xFFFF9FF3),
      const Color(0xFF54A0FF),
      const Color(0xFF5F27CD),
    ];
    
    for (int i = 0; i < cadeaux.length; i++) {
      final paint = Paint()
        ..color = colors[i % colors.length]
        ..style = PaintingStyle.fill;
      
      final startAngle = i * sectionAngle - math.pi / 2;
      
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sectionAngle,
        true,
        paint,
      );
      
      // Draw text
      final textAngle = startAngle + sectionAngle / 2;
      final textRadius = radius * 0.7;
      final textX = center.dx + math.cos(textAngle) * textRadius;
      final textY = center.dy + math.sin(textAngle) * textRadius;
      
      final textPainter = TextPainter(
        text: TextSpan(
          text: cadeaux[i].titre.length > 10 
              ? '${cadeaux[i].titre.substring(0, 10)}...'
              : cadeaux[i].titre,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      
      textPainter.layout();
      
      canvas.save();
      canvas.translate(textX, textY);
      canvas.rotate(textAngle + math.pi / 2);
      textPainter.paint(canvas, Offset(-textPainter.width / 2, -textPainter.height / 2));
      canvas.restore();
    }
    
    // Draw center circle
    final centerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(center, 20, centerPaint);
    
    // Draw pointer
    final pointerPaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;
    
    final pointerPath = Path();
    pointerPath.moveTo(center.dx, center.dy - radius - 10);
    pointerPath.lineTo(center.dx - 15, center.dy - radius + 10);
    pointerPath.lineTo(center.dx + 15, center.dy - radius + 10);
    pointerPath.close();
    
    canvas.drawPath(pointerPath, pointerPaint);
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
