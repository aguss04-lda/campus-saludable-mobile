import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../providers/theme_provider.dart';
import '../services/database_service.dart';
import '../models/study_session.dart';

class StudyingScreen extends StatefulWidget {
  const StudyingScreen({super.key});

  @override
  State<StudyingScreen> createState() => _StudyingScreenState();
}

class _StudyingScreenState extends State<StudyingScreen> {
  int _selectedOption = 0;

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final bgColor = isDark ? Colors.black : const Color(0xFF162544);
    final textColor = isDark ? Colors.white : Colors.white;
    final fontWeight = isDark ? FontWeight.w300 : FontWeight.bold;

    final List<Widget> _screens = const [
      PomodoroScreen(),
      StudyTimeScreen(),
      StudyTipsScreen(),
      FocusSoundsScreen(),
    ];

    final List<String> _titles = [
      'Técnica Pomodoro',
      'Tiempo de Estudio',
      'Consejos de Estudio',
      'Sonidos de Enfoque',
    ];

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Text(
          _titles[_selectedOption],
          style: GoogleFonts.inter(
            color: textColor,
            fontWeight: fontWeight,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                _buildTab('⏰', 'Pomodoro', 0, isDark),
                _buildTab('📊', 'Tiempo', 1, isDark),
                _buildTab('💡', 'Consejos', 2, isDark),
                _buildTab('🎵', 'Sonidos', 3, isDark),
              ],
            ),
          ),
          const Divider(height: 1, color: Colors.white24),
          Expanded(
            child: _screens[_selectedOption],
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String icon, String label, int index, bool isDark) {
    final isSelected = _selectedOption == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedOption = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected ? Colors.white : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Column(
            children: [
              Text(
                icon,
                style: TextStyle(
                  fontSize: 20,
                  color: isSelected ? Colors.white : Colors.white38,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w300,
                  color: isSelected ? Colors.white : Colors.white38,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// 1. POMODORO SCREEN
// ============================================================
class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> {
  Timer? _timer;
  int _seconds = 25 * 60;
  bool _isRunning = false;
  bool _isWorkMode = true;

  void _startTimer() {
    if (_timer != null) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_seconds > 0) {
          _seconds--;
        } else {
          _timer?.cancel();
          _timer = null;
          _isRunning = false;
          _isWorkMode = !_isWorkMode;
          _seconds = _isWorkMode ? 25 * 60 : 5 * 60;
          _showNotification();
        }
      });
    });
    setState(() => _isRunning = true);
  }

  void _pauseTimer() {
    _timer?.cancel();
    _timer = null;
    setState(() => _isRunning = false);
  }

  void _resetTimer() {
    _timer?.cancel();
    _timer = null;
    setState(() {
      _isRunning = false;
      _isWorkMode = true;
      _seconds = 25 * 60;
    });
  }

  void _showNotification() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isWorkMode ? '🍅 ¡Tiempo de estudiar! 25 minutos' : '☕ ¡Tiempo de descanso! 5 minutos',
        ),
        backgroundColor: _isWorkMode ? Colors.green : Colors.orange,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final textColor = isDark ? Colors.white : Colors.white;
    final textColor60 = isDark ? Colors.white60 : Colors.white70;
    final cardColor = isDark ? Colors.white.withValues(alpha: 0.03) : Colors.white.withValues(alpha: 0.08);
    final borderColor = isDark ? Colors.white.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.1);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: _isWorkMode ? Colors.green.withValues(alpha: 0.2) : Colors.orange.withValues(alpha: 0.2),
                border: Border.all(
                  color: _isWorkMode ? Colors.green : Colors.orange,
                  width: 0.5,
                ),
              ),
              child: Text(
                _isWorkMode ? '📚 Modo Estudio' : '☕ Modo Descanso',
                style: GoogleFonts.inter(
                  color: _isWorkMode ? Colors.green : Colors.orange,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: cardColor,
                border: Border.all(
                  color: borderColor,
                  width: 0.5,
                ),
              ),
              child: Text(
                _formatTime(_seconds),
                style: GoogleFonts.inter(
                  fontSize: 64,
                  fontWeight: FontWeight.w300,
                  color: textColor,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _isWorkMode ? 'Tiempo de estudio' : 'Tiempo de descanso',
              style: GoogleFonts.inter(
                color: textColor60,
                fontWeight: FontWeight.w300,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!_isRunning)
                  ElevatedButton(
                    onPressed: _startTimer,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.zero,
                      ),
                    ),
                    child: const Text('▶ Iniciar'),
                  ),
                if (_isRunning) ...[
                  ElevatedButton(
                    onPressed: _pauseTimer,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.zero,
                      ),
                    ),
                    child: const Text('⏸ Pausar'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _resetTimer,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.zero,
                      ),
                    ),
                    child: const Text('⏹ Reiniciar'),
                  ),
                ],
              ],
            ),
            if (!_isRunning && _seconds < 25 * 60)
              TextButton(
                onPressed: _resetTimer,
                child: Text(
                  'Reiniciar temporizador',
                  style: GoogleFonts.inter(
                    color: textColor60,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// 2. TIEMPO DE ESTUDIO SCREEN
// ============================================================
class StudyTimeScreen extends StatefulWidget {
  const StudyTimeScreen({super.key});

  @override
  State<StudyTimeScreen> createState() => _StudyTimeScreenState();
}

class _StudyTimeScreenState extends State<StudyTimeScreen> {
  int _totalMinutes = 0;
  final TextEditingController _minutesController = TextEditingController();
  final List<Map<String, dynamic>> _studySessions = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() => _isLoading = true);
    try {
      final db = DatabaseService();
      final sessions = await db.getStudySessions(1);
      setState(() {
        _studySessions.clear();
        _studySessions.addAll(sessions.map((s) => {
          'subject': s.subject,
          'duration': s.duration,
          'date': s.date.toString(),
          'completed': s.completed,
        }));
        _totalMinutes = _studySessions.fold(0, (sum, s) => sum + (s['duration'] as int));
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addSession() async {
    if (_minutesController.text.isEmpty) {
      _showError('Por favor, ingresa los minutos');
      return;
    }

    final minutes = int.tryParse(_minutesController.text);
    if (minutes == null || minutes <= 0) {
      _showError('Ingresa un número válido de minutos');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final session = StudySession(
        userId: 1,
        subject: 'Estudio general',
        duration: minutes,
        date: DateTime.now(),
        completed: true,
      );

      final db = DatabaseService();
      await db.insertStudySession(session);
      _minutesController.clear();
      await _loadSessions();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Sesión de estudio guardada'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      _showError('Error al guardar: ${e.toString()}');
    }
    setState(() => _isLoading = false);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  void dispose() {
    _minutesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final textColor = isDark ? Colors.white : Colors.white;
    final textColor60 = isDark ? Colors.white60 : Colors.white70;
    final cardColor = isDark ? Colors.white.withValues(alpha: 0.03) : Colors.white.withValues(alpha: 0.08);
    final borderColor = isDark ? Colors.white.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.1);

    final hours = _totalMinutes ~/ 60;
    final minutes = _totalMinutes % 60;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              border: Border.all(
                color: borderColor,
                width: 0.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Text(
                      '$hours',
                      style: GoogleFonts.inter(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    Text(
                      'Horas',
                      style: GoogleFonts.inter(
                        color: textColor60,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    Text(
                      '$minutes',
                      style: GoogleFonts.inter(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    Text(
                      'Minutos',
                      style: GoogleFonts.inter(
                        color: textColor60,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    Text(
                      '${_studySessions.length}',
                      style: GoogleFonts.inter(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    Text(
                      'Sesiones',
                      style: GoogleFonts.inter(
                        color: textColor60,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _minutesController,
                  keyboardType: TextInputType.number,
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontWeight: FontWeight.w300,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Minutos estudiados',
                    hintStyle: GoogleFonts.inter(
                      color: textColor60,
                      fontWeight: FontWeight.w300,
                    ),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.white24),
                    ),
                    focusedBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.white),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _isLoading ? null : _addSession,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: isDark ? Colors.black : const Color(0xFF162544),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.black,
                        ),
                      )
                    : Text(
                        'Agregar',
                        style: GoogleFonts.inter(
                          fontWeight: isDark ? FontWeight.w300 : FontWeight.bold,
                        ),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.white))
                : _studySessions.isEmpty
                    ? Center(
                        child: Text(
                          'No hay sesiones registradas',
                          style: GoogleFonts.inter(
                            color: textColor60,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _studySessions.length,
                        itemBuilder: (context, index) {
                          final session = _studySessions[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: cardColor,
                              border: Border.all(
                                color: borderColor,
                                width: 0.5,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      session['subject'] as String,
                                      style: GoogleFonts.inter(
                                        color: textColor,
                                        fontWeight: FontWeight.w300,
                                      ),
                                    ),
                                    Text(
                                      session['date'] as String,
                                      style: GoogleFonts.inter(
                                        color: textColor60,
                                        fontWeight: FontWeight.w300,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  '${session['duration']} min',
                                  style: GoogleFonts.inter(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// 3. CONSEJOS DE ESTUDIO SCREEN
// ============================================================
class StudyTipsScreen extends StatelessWidget {
  const StudyTipsScreen({super.key});

  final List<Map<String, String>> _tips = const [
    {
      'icon': '🎯',
      'title': 'Técnica Pomodoro',
      'description': 'Estudia 25 minutos, descansa 5. Repite 4 veces y toma un descanso más largo.',
    },
    {
      'icon': '📝',
      'title': 'Toma apuntes a mano',
      'description': 'Escribir a mano ayuda a retener mejor la información que escribir en computadora.',
    },
    {
      'icon': '🧠',
      'title': 'Estudia con intervalos',
      'description': 'Repasa el material en intervalos regulares para mejorar la retención a largo plazo.',
    },
    {
      'icon': '💡',
      'title': 'Enseña a otros',
      'description': 'Explicar un concepto a otra persona es la mejor manera de confirmar que lo entiendes.',
    },
    {
      'icon': '🌙',
      'title': 'Duerme bien',
      'description': 'Dormir 7-8 horas mejora la memoria y la capacidad de aprendizaje.',
    },
    {
      'icon': '🚫',
      'title': 'Elimina distracciones',
      'description': 'Apaga el teléfono o usa aplicaciones de enfoque durante el estudio.',
    },
    {
      'icon': '🎵',
      'title': 'Música de fondo',
      'description': 'La música clásica o sonidos ambientales ayudan a concentrarse.',
    },
    {
      'icon': '📅',
      'title': 'Planifica tu estudio',
      'description': 'Establece metas diarias y semanales para mantener el enfoque.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final textColor = isDark ? Colors.white : Colors.white;
    final textColor60 = isDark ? Colors.white60 : Colors.white70;
    final cardColor = isDark ? Colors.white.withValues(alpha: 0.03) : Colors.white.withValues(alpha: 0.08);
    final borderColor = isDark ? Colors.white.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.1);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: ListView.builder(
        itemCount: _tips.length,
        itemBuilder: (context, index) {
          final tip = _tips[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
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
                Text(
                  tip['icon']!,
                  style: const TextStyle(fontSize: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tip['title']!,
                        style: GoogleFonts.inter(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tip['description']!,
                        style: GoogleFonts.inter(
                          color: textColor60,
                          fontWeight: FontWeight.w300,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ============================================================
// 4. SONIDOS DE ENFOQUE SCREEN - SOLO VISUAL (SIN AUDIO)
// ============================================================
class FocusSoundsScreen extends StatefulWidget {
  const FocusSoundsScreen({super.key});

  @override
  State<FocusSoundsScreen> createState() => _FocusSoundsScreenState();
}

class _FocusSoundsScreenState extends State<FocusSoundsScreen> {
  int _selectedSound = -1;

  final List<Map<String, dynamic>> _sounds = [
    {
      'icon': '🌧️',
      'title': 'Lluvia',
      'description': 'Sonido de lluvia suave para concentrarse',
      'color': 0xFF4A90D9,
    },
    {
      'icon': '🌊',
      'title': 'Olas del mar',
      'description': 'Sonido relajante de olas rompiendo',
      'color': 0xFF2ECC71,
    },
    {
      'icon': '🔥',
      'title': 'Fuego',
      'description': 'Sonido de chimenea crepitante',
      'color': 0xFFE67E22,
    },
    {
      'icon': '🌿',
      'title': 'Bosque',
      'description': 'Sonidos de la naturaleza para enfocarse',
      'color': 0xFF27AE60,
    },
    {
      'icon': '🎵',
      'title': 'Música clásica',
      'description': 'Melodías clásicas para estudiar',
      'color': 0xFF8E44AD,
    },
    {
      'icon': '🤫',
      'title': 'Silencio',
      'description': 'Sonido blanco para bloquear distracciones',
      'color': 0xFF95A5A6,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final textColor = isDark ? Colors.white : Colors.white;
    final textColor60 = isDark ? Colors.white60 : Colors.white70;
    final cardColor = isDark ? Colors.white.withValues(alpha: 0.03) : Colors.white.withValues(alpha: 0.08);
    final borderColor = isDark ? Colors.white.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.1);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            '🎧 Elige tu sonido de enfoque',
            style: GoogleFonts.inter(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Selecciona un sonido para mejorar tu concentración',
            style: GoogleFonts.inter(
              color: textColor60,
              fontWeight: FontWeight.w300,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.1,
              ),
              itemCount: _sounds.length,
              itemBuilder: (context, index) {
                final sound = _sounds[index];
                final isSelected = _selectedSound == index;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedSound = isSelected ? -1 : index;
                    });
                    if (!isSelected) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('🔊 Seleccionado: ${sound['title']}'),
                          backgroundColor: Color(sound['color']),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('🔇 Sonido deseleccionado'),
                          backgroundColor: Colors.grey,
                          duration: Duration(seconds: 1),
                        ),
                      );
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Color(sound['color']).withValues(alpha: 0.2)
                          : cardColor,
                      border: Border.all(
                        color: isSelected
                            ? Color(sound['color'])
                            : borderColor,
                        width: isSelected ? 2 : 0.5,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            sound['icon'],
                            style: const TextStyle(fontSize: 32),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            sound['title'],
                            style: GoogleFonts.inter(
                              color: textColor,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w300,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            sound['description'],
                            style: GoogleFonts.inter(
                              color: textColor60,
                              fontWeight: FontWeight.w300,
                              fontSize: 10,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (isSelected) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.3),
                                border: Border.all(
                                  color: Colors.green,
                                  width: 0.5,
                                ),
                              ),
                              child: Text(
                                '🔊 Seleccionado',
                                style: GoogleFonts.inter(
                                  color: Colors.green,
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
