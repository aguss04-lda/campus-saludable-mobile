import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../models/student.dart';
import '../providers/theme_provider.dart';
import 'diary_screen.dart';
import 'health_screen.dart';
import 'social_screen.dart';
import 'studying_screen.dart';
import 'games_screen.dart';
import 'profile_screen.dart';
import 'auth_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Student? currentStudent;
  int _selectedIndex = 0;
  
  final List<Widget> _screens = const [
    HomeContent(),
    DiaryScreen(),
    HealthScreen(),
    SocialScreen(),
    StudyingScreen(),
    GamesScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _loadStudent();
  }

  Future<void> _loadStudent() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id');
    if (userId == null) return;
    
    final db = DatabaseService();
    final student = await db.getStudent(userId);
    if (mounted) {
      setState(() {
        currentStudent = student;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final bgColor = isDark ? Colors.black : const Color(0xFF162544);

    return Scaffold(
      backgroundColor: bgColor,
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: bgColor,
          border: Border(
            top: BorderSide(
              color: isDark ? Colors.white24 : Colors.white24,
              width: 0.5,
            ),
          ),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 65,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNavItem(Icons.home, 'Inicio', 0),
                _buildNavItem(Icons.book, 'Diario', 1),
                _buildNavItem(Icons.favorite, 'Salud', 2),
                _buildNavItem(Icons.people, 'Social', 3),
                _buildNavItem(Icons.school, 'Estudio', 4),
                _buildNavItem(Icons.games, 'Juegos', 5),
                _buildNavItem(Icons.person, 'Perfil', 6),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final isSelected = _selectedIndex == index;
    final selectedColor = isDark ? Colors.white : Colors.white;
    final unselectedColor = isDark ? Colors.white38 : Colors.white60;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isSelected ? selectedColor : unselectedColor,
            size: 24,
          ),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: isDark ? FontWeight.w300 : FontWeight.normal,
              color: isSelected ? selectedColor : unselectedColor,
            ),
          ),
        ],
      ),
    );
  }
}

class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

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
    final fontWeightLight = isDark ? FontWeight.w300 : FontWeight.normal;

    final homeState = context.findAncestorStateOfType<_HomeScreenState>();
    final student = homeState?.currentStudent;
    final userName = student?.name ?? 'Estudiante';
    final userCoins = student?.coins ?? 0;

    return Container(
      color: bgColor,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Campus',
                        style: GoogleFonts.inter(
                          fontSize: 32,
                          fontWeight: fontWeight,
                          color: textColor,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        'Saludable',
                        style: GoogleFonts.inter(
                          fontSize: 32,
                          fontWeight: fontWeight,
                          color: textColor,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: borderColor,
                        width: 0.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.monetization_on,
                          color: Colors.amber,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$userCoins',
                          style: GoogleFonts.inter(
                            color: textColor,
                            fontWeight: fontWeightLight,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '¡Bienvenido, $userName!',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: fontWeightLight,
                  color: textColor60,
                ),
              ),
              const SizedBox(height: 30),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  childAspectRatio: 1.2,
                  children: [
                    _buildMenuCard('📖', 'Diario', 'Escribe tus pensamientos', context, isDark),
                    _buildMenuCard('❤️', 'Salud', 'Seguimiento de hábitos', context, isDark),
                    _buildMenuCard('👥', 'Social', 'Conecta con otros', context, isDark),
                    _buildMenuCard('📚', 'Estudio', 'Técnicas y herramientas', context, isDark),
                    _buildMenuCard('🎮', 'Juegos', 'Aprende jugando', context, isDark),
                    _buildMenuCard('🏆', 'Logros', 'Desbloquea insignias', context, isDark),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard(String icon, String title, String subtitle, BuildContext context, bool isDark) {
    final cardColor = isDark ? Colors.white.withValues(alpha: 0.03) : Colors.white.withValues(alpha: 0.08);
    final borderColor = isDark ? Colors.white.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.1);
    final textColor = isDark ? Colors.white : Colors.white;
    final textColor60 = isDark ? Colors.white60 : Colors.white70;
    final fontWeight = isDark ? FontWeight.w300 : FontWeight.bold;

    return GestureDetector(
      onTap: () => _navigateTo(context, title),
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          border: Border.all(
            color: borderColor,
            width: 0.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(icon, style: const TextStyle(fontSize: 36)),
              const SizedBox(height: 10),
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: fontWeight,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                  color: textColor60,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateTo(BuildContext context, String title) {
    Widget screen;
    switch (title) {
      case 'Diario':
        screen = const DiaryScreen();
        break;
      case 'Salud':
        screen = const HealthScreen();
        break;
      case 'Social':
        screen = const SocialScreen();
        break;
      case 'Estudio':
        screen = const StudyingScreen();
        break;
      case 'Juegos':
        screen = const GamesScreen();
        break;
      default:
        screen = const ProfileScreen();
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
  }
}
