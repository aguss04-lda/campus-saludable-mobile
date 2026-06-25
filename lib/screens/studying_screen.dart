import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

class StudyingScreen extends StatelessWidget {
  const StudyingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final bgColor = isDark ? Colors.black : const Color(0xFF162544);
    final textColor = isDark ? Colors.white : Colors.white;
    final textColor60 = isDark ? Colors.white60 : Colors.white70;
    final cardColor = isDark ? Colors.white.withValues(alpha: 0.03) : Colors.white.withValues(alpha: 0.08);
    final borderColor = isDark ? Colors.white.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.1);
    final fontWeight = isDark ? FontWeight.w300 : FontWeight.bold;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Text(
          'Estudio',
          style: GoogleFonts.inter(
            color: textColor,
            fontWeight: fontWeight,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildStudyCard('⏰', 'Técnica Pomodoro', '25 minutos de estudio + 5 de descanso', cardColor, borderColor, textColor, textColor60, isDark),
            _buildStudyCard('📚', 'Tiempo de Estudio', 'Seguimiento de horas dedicadas', cardColor, borderColor, textColor, textColor60, isDark),
            _buildStudyCard('💡', 'Consejos de Estudio', 'Técnicas efectivas para aprender', cardColor, borderColor, textColor, textColor60, isDark),
            _buildStudyCard('🎵', 'Sonidos de Enfoque', 'Música y sonidos para concentrarte', cardColor, borderColor, textColor, textColor60, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildStudyCard(String icon, String title, String subtitle, Color cardColor, Color borderColor, Color textColor, Color textColor60, bool isDark) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        border: Border.all(
          color: borderColor,
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 30)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    color: textColor,
                    fontWeight: isDark ? FontWeight.w300 : FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    color: textColor60,
                    fontWeight: FontWeight.w300,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios, color: isDark ? Colors.white38 : Colors.white60, size: 16),
        ],
      ),
    );
  }
}
