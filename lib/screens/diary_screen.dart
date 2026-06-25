import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../models/diary_entry.dart';
import '../providers/theme_provider.dart';

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  List<DiaryEntry> entries = [];
  final TextEditingController _contentController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _loadEntries() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    final db = DatabaseService();
    final loadedEntries = await db.getDiaryEntries(1);
    if (mounted) {
      setState(() {
        entries = loadedEntries;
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
          'Mi Diario',
          style: GoogleFonts.inter(
            color: textColor,
            fontWeight: fontWeight,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: textColor),
            onPressed: () => _showNewEntryDialog(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _isLoading
            ? Center(child: CircularProgressIndicator(color: textColor))
            : entries.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('📝', style: TextStyle(fontSize: 64)),
                        const SizedBox(height: 16),
                        Text(
                          'No hay entradas en tu diario',
                          style: GoogleFonts.inter(
                            color: textColor60,
                            fontWeight: FontWeight.w300,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Toca el botón + para crear una',
                          style: GoogleFonts.inter(
                            color: isDark ? Colors.white38 : Colors.white60,
                            fontWeight: FontWeight.w300,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  entry.date,
                                  style: GoogleFonts.inter(
                                    color: textColor60,
                                    fontWeight: FontWeight.w300,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  entry.time,
                                  style: GoogleFonts.inter(
                                    color: textColor60,
                                    fontWeight: FontWeight.w300,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              entry.content,
                              style: GoogleFonts.inter(
                                color: textColor,
                                fontWeight: FontWeight.w300,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    Icons.delete_outline,
                                    color: Colors.red.withValues(alpha: 0.6),
                                    size: 20,
                                  ),
                                  onPressed: () => _deleteEntry(context, entry.id!),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }

  void _showNewEntryDialog(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final bgColor = isDark ? Colors.black : const Color(0xFF162544);

    _contentController.clear();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: bgColor,
        title: Text(
          'Nueva entrada',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: isDark ? FontWeight.w300 : FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _contentController,
              maxLines: 5,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontWeight: FontWeight.w300,
              ),
              decoration: InputDecoration(
                hintText: '¿Qué piensas hoy?',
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
              if (_contentController.text.isNotEmpty) {
                final now = DateTime.now();
                final entry = DiaryEntry(
                  date: DateFormat('yyyy-MM-dd').format(now),
                  time: DateFormat('HH:mm').format(now),
                  content: _contentController.text,
                  studentId: 1,
                );
                final db = DatabaseService();
                await db.insertDiaryEntry(entry);
                _contentController.clear();
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
                if (mounted) {
                  _loadEntries();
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

  Future<void> _deleteEntry(BuildContext context, int id) async {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final bgColor = isDark ? Colors.black : const Color(0xFF162544);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: bgColor,
        title: Text(
          '¿Eliminar entrada?',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: isDark ? FontWeight.w300 : FontWeight.bold,
          ),
        ),
        content: Text(
          'Esta acción no se puede deshacer',
          style: GoogleFonts.inter(
            color: Colors.white60,
            fontWeight: FontWeight.w300,
          ),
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
              final db = DatabaseService();
              await db.deleteDiaryEntry(id);
              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
              if (mounted) {
                _loadEntries();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
