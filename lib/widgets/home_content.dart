import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../screens/diary_screen.dart';
import '../screens/health_screen.dart';
import '../screens/social_screen.dart';
import '../screens/studying_screen.dart';
import '../screens/games_screen.dart';
import '../screens/profile_screen.dart';

class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF162544), Color(0xFF1a2f4a)],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tablero Principal',
                style: GoogleFonts.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Bienvenido estudiante',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 20),
              // Tarjetas estilo web
              Expanded(
                child: ListView(
                  children: [
                    // Fila 1: Matemáticas y Programación
                    Row(
                      children: [
                        Expanded(
                          child: _buildCourseCard(
                            'Matemáticas',
                            'Curso activo',
                            Icons.calculate,
                            Colors.blue.shade300,
                            'https://picsum.photos/500/300?1',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildCourseCard(
                            'Programación',
                            'Curso activo',
                            Icons.code,
                            Colors.green.shade300,
                            'https://picsum.photos/500/300?2',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Fila 2: Biología
                    _buildCourseCard(
                      'Biología',
                      'Curso activo',
                      Icons.science,
                      Colors.purple.shade300,
                      'https://picsum.photos/500/300?3',
                    ),
                    const SizedBox(height: 12),
                    // Botones rápidos
                    _buildQuickActionCard(
                      '📚 Herramienta de estudio',
                      'Ver materias',
                      () => _navigateTo(context, const StudyingScreen()),
                    ),
                    const SizedBox(height: 12),
                    _buildQuickActionCard(
                      '🎯 Herramienta de concentración',
                      'Ver opciones',
                      () => _navigateTo(context, const DiaryScreen()),
                    ),
                    const SizedBox(height: 12),
                    _buildQuickActionCard(
                      '❤️ Salud general',
                      'Ver estadísticas',
                      () => _navigateTo(context, const HealthScreen()),
                    ),
                    const SizedBox(height: 12),
                    _buildQuickActionCard(
                      '👥 Social',
                      'Ver compañeros',
                      () => _navigateTo(context, const SocialScreen()),
                    ),
                    const SizedBox(height: 12),
                    _buildQuickActionCard(
                      '🐼 Mascota de salud',
                      'Ver mascota',
                      () => _navigateTo(context, const ProfileScreen()),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCourseCard(String title, String subtitle, IconData icon, Color color, String imageUrl) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Image.network(
              imageUrl,
              height: 100,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 100,
                color: color.withValues(alpha: 0.3),
                child: Center(
                  child: Icon(icon, size: 40, color: Colors.white),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.white60,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Ver curso',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.blue.shade300,
                      fontWeight: FontWeight.bold,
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

  Widget _buildQuickActionCard(String title, String action, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.1),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                action,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateTo(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
  }
}
