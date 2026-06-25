import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // Lista de notificaciones reales (vacía al inicio)
  List<Map<String, dynamic>> notifications = [];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    // Aquí se cargarán las notificaciones desde la base de datos o API
    // Por ahora, la lista está vacía
    setState(() {
      notifications = [];
    });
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
          'Notificaciones',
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
        actions: [
          if (notifications.isNotEmpty)
            TextButton(
              onPressed: () {
                // Marcar todas como leídas
                setState(() {
                  for (var notification in notifications) {
                    notification['read'] = true;
                  }
                });
              },
              child: Text(
                'Marcar todas',
                style: GoogleFonts.inter(
                  color: textColor60,
                  fontWeight: FontWeight.w300,
                  fontSize: 14,
                ),
              ),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cardColor,
                      border: Border.all(
                        color: borderColor,
                        width: 0.5,
                      ),
                    ),
                    child: const Text(
                      '🔔',
                      style: TextStyle(fontSize: 48),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No tienes notificaciones',
                    style: GoogleFonts.inter(
                      color: textColor,
                      fontWeight: fontWeight,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Las notificaciones aparecerán aquí cuando lleguen',
                    style: GoogleFonts.inter(
                      color: textColor60,
                      fontWeight: FontWeight.w300,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.1),
                      border: Border.all(
                        color: Colors.blue.withValues(alpha: 0.2),
                        width: 0.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '💡 Las notificaciones llegan cuando:',
                          style: GoogleFonts.inter(
                            color: textColor60,
                            fontWeight: FontWeight.w300,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '• Completas una tarea',
                          style: GoogleFonts.inter(
                            color: textColor60,
                            fontWeight: FontWeight.w300,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '• Alcanzas un logro',
                          style: GoogleFonts.inter(
                            color: textColor60,
                            fontWeight: FontWeight.w300,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '• Recibes un mensaje',
                          style: GoogleFonts.inter(
                            color: textColor60,
                            fontWeight: FontWeight.w300,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notification = notifications[index];
                final isRead = notification['read'] as bool;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardColor,
                    border: Border.all(
                      color: isRead ? borderColor : Colors.blue.withValues(alpha: 0.3),
                      width: isRead ? 0.5 : 1.5,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification['icon'] as String? ?? '📌',
                        style: const TextStyle(fontSize: 30),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notification['title'] as String? ?? 'Sin título',
                              style: GoogleFonts.inter(
                                color: textColor,
                                fontWeight: isRead ? FontWeight.w300 : FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            if (notification['description'] != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                notification['description'] as String,
                                style: GoogleFonts.inter(
                                  color: textColor60,
                                  fontWeight: FontWeight.w300,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                            if (notification['time'] != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                notification['time'] as String,
                                style: GoogleFonts.inter(
                                  color: isDark ? Colors.white38 : Colors.white60,
                                  fontWeight: FontWeight.w300,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (!isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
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
