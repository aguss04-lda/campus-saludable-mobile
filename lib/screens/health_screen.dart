import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../models/health_record.dart';
import '../providers/theme_provider.dart';

class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key});

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  List<HealthRecord> records = [];
  bool _isLoading = true;
  final TextEditingController _sleepController = TextEditingController();
  final TextEditingController _eatingController = TextEditingController();
  final TextEditingController _moodController = TextEditingController();
  final TextEditingController _exerciseController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  @override
  void dispose() {
    _sleepController.dispose();
    _eatingController.dispose();
    _moodController.dispose();
    _exerciseController.dispose();
    super.dispose();
  }

  Future<void> _loadRecords() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    final db = DatabaseService();
    final loadedRecords = await db.getHealthRecordsByWeek(1);
    if (mounted) {
      setState(() {
        records = loadedRecords;
        _isLoading = false;
      });
    }
  }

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
          'Mi Salud',
          style: GoogleFonts.inter(
            color: textColor,
            fontWeight: fontWeight,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: textColor))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildGraphCard(isDark, textColor, textColor60, cardColor, borderColor),
                    const SizedBox(height: 20),
                    _buildStatsCard(isDark, textColor, textColor60, cardColor, borderColor),
                    const SizedBox(height: 20),
                    _buildQuickStatsCard(isDark, textColor, textColor60, cardColor, borderColor),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => _showNewRecordDialog(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: isDark ? Colors.black : const Color(0xFF162544),
                        minimumSize: const Size(double.infinity, 50),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                        ),
                      ),
                      child: Text(
                        'Agregar registro diario',
                        style: GoogleFonts.inter(
                          fontWeight: isDark ? FontWeight.w300 : FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildGraphCard(bool isDark, Color textColor, Color textColor60, Color cardColor, Color borderColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        border: Border.all(
          color: borderColor,
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Horas de sueño (última semana)',
            style: GoogleFonts.inter(
              color: textColor,
              fontWeight: isDark ? FontWeight.w300 : FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: records.isEmpty
                ? Center(
                    child: Text(
                      'No hay datos de sueño',
                      style: GoogleFonts.inter(
                        color: textColor60,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  )
                : BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: 12,
                      barGroups: records.asMap().entries.map((entry) {
                        final index = entry.key;
                        final record = entry.value;
                        return BarChartGroupData(
                          x: index,
                          barRods: [
                            BarChartRodData(
                              toY: record.sleepHours,
                              color: isDark ? Colors.blue.withValues(alpha: 0.6) : Colors.blue.withValues(alpha: 0.7),
                              width: 20,
                              borderRadius: BorderRadius.zero,
                            ),
                          ],
                        );
                      }).toList(),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              if (records.isEmpty || value.toInt() >= records.length) {
                                return const Text('');
                              }
                              try {
                                final date = DateTime.parse(records[value.toInt()].date);
                                return Text(
                                  DateFormat('E').format(date).substring(0, 1),
                                  style: GoogleFonts.inter(
                                    color: textColor60,
                                    fontWeight: FontWeight.w300,
                                    fontSize: 12,
                                  ),
                                );
                              } catch (e) {
                                return const Text('');
                              }
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 2,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                '${value.toInt()}h',
                                style: GoogleFonts.inter(
                                  color: textColor60,
                                  fontWeight: FontWeight.w300,
                                  fontSize: 10,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      gridData: const FlGridData(show: false),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard(bool isDark, Color textColor, Color textColor60, Color cardColor, Color borderColor) {
    double avgSleep = 0;
    if (records.isNotEmpty) {
      avgSleep = records.map((r) => r.sleepHours).reduce((a, b) => a + b) / records.length;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        border: Border.all(
          color: borderColor,
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Estadísticas de sueño',
            style: GoogleFonts.inter(
              color: textColor,
              fontWeight: isDark ? FontWeight.w300 : FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('🎯', 'Meta', '8h', textColor, textColor60),
              _buildStatItem('📊', 'Promedio', '${avgSleep.toStringAsFixed(1)}h', textColor, textColor60),
              _buildStatItem('🏆', 'Registros', '${records.length}', textColor, textColor60),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatsCard(bool isDark, Color textColor, Color textColor60, Color cardColor, Color borderColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        border: Border.all(
          color: borderColor,
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Último registro',
            style: GoogleFonts.inter(
              color: textColor,
              fontWeight: isDark ? FontWeight.w300 : FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          if (records.isNotEmpty) ...[
            Text(
              '📅 ${records.first.date}',
              style: GoogleFonts.inter(
                color: textColor60,
                fontWeight: FontWeight.w300,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '😊 Estado: ${records.first.mood}',
              style: GoogleFonts.inter(
                color: textColor60,
                fontWeight: FontWeight.w300,
                fontSize: 14,
              ),
            ),
            Text(
              '🍽️ Alimentación: ${records.first.eatingHabits}',
              style: GoogleFonts.inter(
                color: textColor60,
                fontWeight: FontWeight.w300,
                fontSize: 14,
              ),
            ),
            Text(
              '🏃 Ejercicio: ${records.first.exercise}',
              style: GoogleFonts.inter(
                color: textColor60,
                fontWeight: FontWeight.w300,
                fontSize: 14,
              ),
            ),
          ] else ...[
            Text(
              'No hay registros aún',
              style: GoogleFonts.inter(
                color: textColor60,
                fontWeight: FontWeight.w300,
                fontSize: 14,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatItem(String icon, String label, String value, Color textColor, Color textColor60) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.inter(
            color: textColor60,
            fontWeight: FontWeight.w300,
            fontSize: 12,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.inter(
            color: textColor,
            fontWeight: FontWeight.w300,
            fontSize: 18,
          ),
        ),
      ],
    );
  }

  void _showNewRecordDialog(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final bgColor = isDark ? Colors.black : const Color(0xFF162544);

    _sleepController.clear();
    _eatingController.clear();
    _moodController.clear();
    _exerciseController.clear();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: bgColor,
        title: Text(
          'Registro diario',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: isDark ? FontWeight.w300 : FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _sleepController,
              keyboardType: TextInputType.number,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontWeight: FontWeight.w300,
              ),
              decoration: InputDecoration(
                hintText: 'Horas de sueño',
                hintStyle: GoogleFonts.inter(
                  color: Colors.white60,
                  fontWeight: FontWeight.w300,
                ),
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _eatingController,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontWeight: FontWeight.w300,
              ),
              decoration: InputDecoration(
                hintText: '¿Qué comiste hoy?',
                hintStyle: GoogleFonts.inter(
                  color: Colors.white60,
                  fontWeight: FontWeight.w300,
                ),
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _moodController,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontWeight: FontWeight.w300,
              ),
              decoration: InputDecoration(
                hintText: 'Estado de ánimo (ej: feliz, cansado)',
                hintStyle: GoogleFonts.inter(
                  color: Colors.white60,
                  fontWeight: FontWeight.w300,
                ),
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _exerciseController,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontWeight: FontWeight.w300,
              ),
              decoration: InputDecoration(
                hintText: '¿Qué ejercicio hiciste?',
                hintStyle: GoogleFonts.inter(
                  color: Colors.white60,
                  fontWeight: FontWeight.w300,
                ),
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancelar',
              style: GoogleFonts.inter(
                color: Colors.white60,
                fontWeight: FontWeight.w300,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_sleepController.text.isNotEmpty) {
                final record = HealthRecord(
                  date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
                  sleepHours: double.tryParse(_sleepController.text) ?? 0,
                  eatingHabits: _eatingController.text.isNotEmpty 
                      ? _eatingController.text 
                      : 'No registrado',
                  mood: _moodController.text.isNotEmpty 
                      ? _moodController.text 
                      : 'No registrado',
                  exercise: _exerciseController.text.isNotEmpty 
                      ? _exerciseController.text 
                      : 'No registrado',
                  studentId: 1,
                );
                final db = DatabaseService();
                await db.insertHealthRecord(record);
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
                if (mounted) {
                  _loadRecords();
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: isDark ? Colors.black : const Color(0xFF162544),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
            ),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}
