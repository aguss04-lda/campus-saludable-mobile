import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../models/student.dart';
import '../providers/theme_provider.dart';
import 'auth_screen.dart';
import 'edit_profile_screen.dart';
import 'notifications_screen.dart';
import 'privacy_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Student? student;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id');
    if (userId == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    final db = DatabaseService();
    final loadedStudent = await db.getStudent(userId);
    if (mounted) {
      setState(() {
        student = loadedStudent;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final bgColor = isDark ? Colors.black : const Color(0xFF162544);
    final textColor = Colors.white;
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
          'Mi Perfil',
          style: GoogleFonts.inter(
            color: textColor,
            fontWeight: fontWeight,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: textColor))
          : student == null
              ? Center(
                  child: Text(
                    'No se pudo cargar el perfil',
                    style: GoogleFonts.inter(
                      color: textColor60,
                      fontWeight: isDark ? FontWeight.w300 : FontWeight.normal,
                    ),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: cardColor,
                          border: Border.all(
                            color: borderColor,
                            width: 0.5,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            student!.name.isNotEmpty ? student!.name[0].toUpperCase() : '?',
                            style: GoogleFonts.inter(
                              fontSize: 48,
                              color: textColor,
                              fontWeight: isDark ? FontWeight.w300 : FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        student!.name,
                        style: GoogleFonts.inter(
                          color: textColor,
                          fontSize: 24,
                          fontWeight: isDark ? FontWeight.w300 : FontWeight.bold,
                        ),
                      ),
                      Text(
                        student!.career,
                        style: GoogleFonts.inter(
                          color: textColor60,
                          fontSize: 16,
                          fontWeight: isDark ? FontWeight.w300 : FontWeight.normal,
                        ),
                      ),
                      const SizedBox(height: 30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildStatItem('🪙', 'Monedas', '${student!.coins}', textColor, textColor60),
                          _buildStatItem('📚', 'Horas', '${student!.studyHours}h', textColor, textColor60),
                          _buildStatItem('🏆', 'Logros', '${student!.achievements}', textColor, textColor60),
                        ],
                      ),
                      const SizedBox(height: 30),
                      _buildProfileOption(
                        Icons.person,
                        'Editar perfil',
                        textColor,
                        borderColor,
                        cardColor,
                        isDark,
                        context,
                        onTap: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EditProfileScreen(student: student!),
                            ),
                          );
                          if (result == true) {
                            _loadProfile();
                          }
                        },
                      ),
                      _buildProfileOption(
                        Icons.color_lens,
                        'Cambiar tema',
                        textColor,
                        borderColor,
                        cardColor,
                        isDark,
                        context,
                        onTap: () => _showThemeDialog(context),
                      ),
                      _buildProfileOption(
                        Icons.notifications,
                        'Notificaciones',
                        textColor,
                        borderColor,
                        cardColor,
                        isDark,
                        context,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const NotificationsScreen(),
                            ),
                          );
                        },
                      ),
                      _buildProfileOption(
                        Icons.privacy_tip,
                        'Privacidad',
                        textColor,
                        borderColor,
                        cardColor,
                        isDark,
                        context,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const PrivacyScreen(),
                            ),
                          );
                        },
                      ),
                      const Spacer(),
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          border: Border.all(
                            color: Colors.red.withValues(alpha: 0.2),
                            width: 0.5,
                          ),
                        ),
                        child: TextButton(
                          onPressed: () => _showLogoutDialog(context),
                          child: Text(
                            'Cerrar sesión',
                            style: GoogleFonts.inter(
                              color: Colors.red[400],
                              fontWeight: isDark ? FontWeight.w300 : FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildStatItem(String icon, String label, String value, Color textColor, Color textColor60) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 30)),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.inter(
            color: textColor,
            fontSize: 20,
            fontWeight: FontWeight.w300,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            color: textColor60,
            fontSize: 14,
            fontWeight: FontWeight.w300,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileOption(
    IconData icon,
    String title,
    Color textColor,
    Color borderColor,
    Color cardColor,
    bool isDark,
    BuildContext context, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: cardColor,
          border: Border.all(
            color: borderColor,
            width: 0.5,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: textColor.withValues(alpha: 0.6), size: 24),
            const SizedBox(width: 16),
            Text(
              title,
              style: GoogleFonts.inter(
                color: textColor,
                fontSize: 16,
                fontWeight: isDark ? FontWeight.w300 : FontWeight.normal,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.arrow_forward_ios,
              color: textColor.withValues(alpha: 0.3),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  void _showThemeDialog(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final bgColor = isDark ? Colors.black : const Color(0xFF162544);
    final textColor = isDark ? Colors.white : Colors.white;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: bgColor,
        title: Text(
          'Seleccionar Tema',
          style: GoogleFonts.inter(
            color: textColor,
            fontWeight: isDark ? FontWeight.w300 : FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.dark_mode, color: textColor),
              title: Text(
                'Oscuro (estilo dark)',
                style: GoogleFonts.inter(
                  color: textColor,
                  fontWeight: isDark ? FontWeight.w300 : FontWeight.normal,
                ),
              ),
              trailing: isDark ? const Icon(Icons.check, color: Colors.white) : null,
              onTap: () {
                themeProvider.setTheme(true);
                Navigator.pop(dialogContext);
              },
            ),
            ListTile(
              leading: Icon(Icons.brush, color: textColor),
              title: Text(
                'Azul (estilo original)',
                style: GoogleFonts.inter(
                  color: textColor,
                  fontWeight: isDark ? FontWeight.w300 : FontWeight.normal,
                ),
              ),
              trailing: !isDark ? const Icon(Icons.check, color: Colors.white) : null,
              onTap: () {
                themeProvider.setTheme(false);
                Navigator.pop(dialogContext);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancelar',
              style: GoogleFonts.inter(
                color: isDark ? Colors.white60 : Colors.white70,
                fontWeight: isDark ? FontWeight.w300 : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;
    final bgColor = isDark ? Colors.black : const Color(0xFF162544);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: bgColor,
        title: Text(
          '¿Cerrar sesión?',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: isDark ? FontWeight.w300 : FontWeight.bold,
          ),
        ),
        content: Text(
          '¿Estás seguro de que quieres salir?',
          style: GoogleFonts.inter(
            color: Colors.white70,
            fontWeight: isDark ? FontWeight.w300 : FontWeight.normal,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancelar',
              style: GoogleFonts.inter(
                color: Colors.white70,
                fontWeight: isDark ? FontWeight.w300 : FontWeight.normal,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('user_id');
              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const AuthScreen()),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
            ),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
  }
}
