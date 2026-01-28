import 'package:flutter/material.dart';
import 'package:matchmanager/edit_match_screen.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart'; // IMPORTANT: For date formatting
import 'match_provider.dart';
import 'add_match_screen.dart';

class DayScheduleScreen extends StatefulWidget {
  @override
  _DayScheduleScreenState createState() => _DayScheduleScreenState();
}

class _DayScheduleScreenState extends State<DayScheduleScreen> {
  DateTime selectedDate = DateTime.now();
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MatchProvider>(context);
    final hours = List.generate(16, (index) => index + 8); // 8:00 to 23:00

    // Localized Date Format (e.g., "Monday" vs "الإثنين")
    final dateString = DateFormat(
      'EEEE, d MMM',
      provider.languageCode,
    ).format(selectedDate);

    return Scaffold(
      appBar: AppBar(
        title: Text(dateString, style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          // Language Switcher
          TextButton(
            onPressed: () => provider.toggleLanguage(),
            child: Text(
              provider.languageCode == 'en' ? 'عربي' : 'English',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
          IconButton(
            icon: Icon(Icons.calendar_today),
            onPressed: () async {
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: selectedDate,
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
                locale: Locale(provider.languageCode), // Translate Calendar
              );
              if (picked != null) setState(() => selectedDate = picked);
            },
          ),
        ],
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: hours.length,
        itemBuilder: (context, index) {
          final hour = hours[index];
          final matches = provider.getMatchesForDay(selectedDate);

          final match = matches.firstWhere(
            (m) => m.startHour == hour,
            orElse: () => FootballMatch(
              delegateName: "",
              phoneNumber: "",
              date: DateTime(1900),
              startHour: -1,
            ),
          );

          if (match.startHour != -1) {
            return _buildMatchCard(match, provider);
          } else if (provider.isSlotBooked(selectedDate, hour)) {
            return SizedBox.shrink();
          } else {
            return _buildFreeSlot(hour, provider);
          }
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        label: Text(
          provider.t('new_booking'),
          style: TextStyle(fontSize: 18, color: Colors.white),
        ),
        icon: Icon(Icons.add, color: Colors.white),
        backgroundColor: Colors.blue[800],
        onPressed: () => _navigateToAdd(context, startHour: null),
      ),
    );
  }

  Widget _buildFreeSlot(int hour, MatchProvider provider) {
    return GestureDetector(
      onTap: () => _navigateToAdd(context, startHour: hour),
      child: Container(
        margin: EdgeInsets.only(bottom: 12),
        height: 70,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[400]!),
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
        ),
        child: Row(
          children: [
            Container(
              width: 80,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadiusDirectional.horizontal(
                  start: Radius.circular(11),
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                "$hour:00",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: Center(
                child: Text(
                  provider.t('available'),
                  style: TextStyle(color: Colors.grey[600], fontSize: 16),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 16),
              child: Icon(
                Icons.add_circle_outline,
                color: Colors.green,
                size: 30,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchCard(FootballMatch match, MatchProvider provider) {
    final isPaid = match.isPaid;
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      color: isPaid ? Colors.green[100] : Colors.orange[100],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        leading: CircleAvatar(
          backgroundColor: isPaid ? Colors.green : Colors.orange,
          child: Icon(
            isPaid ? Icons.check : Icons.access_time,
            color: Colors.white,
          ),
        ),
        title: Text(
          match.delegateName,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Check if payment is pending to show status text
            Text(
              isPaid ? provider.t('paid') : provider.t('not_paid'),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isPaid ? Colors.green[800] : Colors.deepOrange[800],
              ),
            ),
            Text(
              "${match.startHour}:00 - ${match.startHour + match.durationInHours}:00",
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ],
        ),
        trailing: PopupMenuButton(
          popUpAnimationStyle: AnimationStyle.noAnimation,
          itemBuilder: (context) => [
            PopupMenuItem(value: 'edit', child: Text(provider.t('edit'))),
            PopupMenuItem(
              value: 'pay',
              child: Text(
                isPaid ? provider.t('mark_unpaid') : provider.t('mark_paid'),
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Text(
                provider.t('cancel_match'),
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
          onSelected: (value) async {
            if (value == 'pay') provider.togglePaymentStatus(match.id);
            if (value == 'delete') provider.deleteMatch(match.id);
            
            if (value == 'edit') {
              // Navigate to Add/Edit screen with match data
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditMatchScreen(
                    editingmatch: match, // Pass the existing match
                  ),
                ),
              );
            }
          },
        ),
      ),
    );
  }

  void _navigateToAdd(BuildContext context, {int? startHour}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AddMatchScreen(initialDate: selectedDate, initialHour: startHour),
      ),
    );
  }
}
