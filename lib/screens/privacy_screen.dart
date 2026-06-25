import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  bool _shareData = true;
  bool _showActivity = true;
  bool _allowNotifications = true;
  bool _allowLocation = false;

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
          'Privacidad',
          style: GoogleFonts.inter(
            color: textColor,
            fontWeight: fontWeight,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Configuración de Privacidad',
              style: GoogleFonts.inter(
                color: textColor,
                fontWeight: fontWeight,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Controla cómo se maneja tu información personal',
              style: GoogleFonts.inter(
                color: textColor60,
                fontWeight: FontWeight.w300,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            // Opciones de privacidad
            _buildPrivacyOption(
              icon: Icons.share,
              title: 'Compartir datos de actividad',
              subtitle: 'Permite compartir tu progreso con otros estudiantes',
              value: _shareData,
              onChanged: (value) {
                setState(() {
                  _shareData = value;
                });
              },
              isDark: isDark,
              cardColor: cardColor,
              borderColor: borderColor,
              textColor: textColor,
              textColor60: textColor60,
            ),
            _buildPrivacyOption(
              icon: Icons.visibility,
              title: 'Mostrar actividad',
              subtitle: 'Permite que otros vean tu actividad en la app',
              value: _showActivity,
              onChanged: (value) {
                setState(() {
                  _showActivity = value;
                });
              },
              isDark: isDark,
              cardColor: cardColor,
              borderColor: borderColor,
              textColor: textColor,
              textColor60: textColor60,
            ),
            _buildPrivacyOption(
              icon: Icons.notifications_active,
              title: 'Notificaciones',
              subtitle: 'Recibe notificaciones sobre tu actividad',
              value: _allowNotifications,
              onChanged: (value) {
                setState(() {
                  _allowNotifications = value;
                });
              },
              isDark: isDark,
              cardColor: cardColor,
              borderColor: borderColor,
              textColor: textColor,
              textColor60: textColor60,
            ),
            _buildPrivacyOption(
              icon: Icons.location_on,
              title: 'Ubicación',
              subtitle: 'Permite acceder a tu ubicación para funciones específicas',
              value: _allowLocation,
              onChanged: (value) {
                setState(() {
                  _allowLocation = value;
                });
              },
              isDark: isDark,
              cardColor: cardColor,
              borderColor: borderColor,
              textColor: textColor,
              textColor60: textColor60,
            ),
            const SizedBox(height: 30),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.05),
                border: Border.all(
                  color: Colors.red.withValues(alpha: 0.2),
                  width: 0.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '⚠️ Datos personales',
                    style: GoogleFonts.inter(
                      color: Colors.red[400],
                      fontWeight: isDark ? FontWeight.w300 : FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tus datos se almacenan de forma segura en tu dispositivo. No compartimos tu información con terceros.',
                    style: GoogleFonts.inter(
                      color: textColor60,
                      fontWeight: FontWeight.w300,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Container(
              width: double.infinity,
              child: TextButton(
                onPressed: () {
                  // Restablecer configuración
                  setState(() {
                    _shareData = true;
                    _showActivity = true;
                    _allowNotifications = true;
                    _allowLocation = false;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Configuración restablecida'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                child: Text(
                  'Restablecer configuración',
                  style: GoogleFonts.inter(
                    color: textColor60,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrivacyOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required bool isDark,
    required Color cardColor,
    required Color borderColor,
    required Color textColor,
    required Color textColor60,
  }) {
    return Container(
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
          Icon(icon, color: textColor60, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    color: textColor,
                    fontWeight: isDark ? FontWeight.w300 : FontWeight.normal,
                    fontSize: 16,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    color: textColor60,
                    fontWeight: FontWeight.w300,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: Colors.blue,
            inactiveThumbColor: Colors.white38,
            inactiveTrackColor: Colors.grey.shade800,
          ),
        ],
      ),
    );
  }
}
