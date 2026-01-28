// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

// --- MODEL ---
class FootballMatch {
  
  final String id;
  String delegateName;
  String phoneNumber;
  DateTime date;
  int startHour;
  int durationInHours;
  bool isPaid;

  FootballMatch({
    String? id,
    required this.delegateName,
    required this.phoneNumber,
    required this.date,
    required this.startHour,
    this.durationInHours = 1,
    this.isPaid = false,
  }) : id = id ?? const Uuid().v4();
  
  

  FootballMatch copyWith({
    String? id,
    String? delegateName,
    String? phoneNumber,
    DateTime? date,
    int? startHour,
    int? durationInHours,
    bool? isPaid,
  }) {
    return FootballMatch(
      id: id ?? this.id,
      delegateName: delegateName ?? this.delegateName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      date: date ?? this.date,
      startHour: startHour ?? this.startHour,
      durationInHours: durationInHours ?? this.durationInHours,
      isPaid: isPaid ?? this.isPaid,
    );
  }
}

// --- PROVIDER ---
class MatchProvider with ChangeNotifier {
  List<FootballMatch> _matches = [];
  String _languageCode = 'ar'; // Default to Arabic

  List<FootballMatch> get matches => _matches;
  String get languageCode => _languageCode;

  // Translation Helper
  String t(String key) {
    // If translation missing, fallback to English
    return AppStrings.t[_languageCode]?[key] ?? AppStrings.t['en']![key]!;
  }

  void toggleLanguage() {
    _languageCode = _languageCode == 'en' ? 'ar' : 'en';
    notifyListeners();
  }

  List<FootballMatch> getMatchesForDay(DateTime day) {
    return _matches
        .where(
          (m) =>
              m.date.year == day.year &&
              m.date.month == day.month &&
              m.date.day == day.day,
        )
        .toList();
  }

  bool isSlotBooked(DateTime day, int hour) {
    return getMatchesForDay(day).any(
      (m) => hour >= m.startHour && hour < (m.startHour + m.durationInHours),
    );
  }

  void addMatch(FootballMatch match) {
    _matches.add(match);
    notifyListeners();
  }

  void togglePaymentStatus(String id) {
    final index = _matches.indexWhere((m) => m.id == id);
    if (index != -1) {
      _matches[index].isPaid = !_matches[index].isPaid;
      notifyListeners();
    }
  }

  void deleteMatch(String id) {
    _matches.removeWhere((m) => m.id == id);
    // Defer notifyListeners to avoid deactivated widget errors
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }

  void editMatch(FootballMatch updatedMatch) {
    
    final index = _matches.indexWhere((m) => m.id == updatedMatch.id);
    if (index != -1) {
      _matches[index] = updatedMatch;
      notifyListeners();
    }
  }
}

// Paste the AppStrings class here or import it
class AppStrings {
  static const Map<String, Map<String, String>> t = {
    'en': {
      'app_title': 'Stadium Manager',
      'new_booking': 'New Booking',
      'available': 'Available - Tap to Book',
      'paid': 'Confirmed (Paid)',
      'not_paid': 'Pending (Not Paid)',
      'name': 'Player Name (Delegate)',
      'phone': 'Phone Number',
      'start_time': 'Start Time',
      'duration': 'Duration',
      'hours': 'Hours',
      'save_btn': 'CONFIRM BOOKING',
      'cancel_match': 'Cancel Match',
      'mark_paid': 'Mark as Paid',
      'mark_unpaid': 'Mark as Unpaid',
      'call': 'Call Delegate',
      'error_name': 'Please enter a name',
      'error_phone': 'Please enter a number',
      'whatsapp': 'WhatsApp Delegate',
      'edit': 'Edit Match',
      'edit_title': 'Edit Booking',
    },
    'ar': {
      'app_title': 'مدير الملعب',
      'new_booking': 'حجز جديد',
      'available': 'وقت متاح - إضغط للحجز',
      'paid': 'مؤكد (خالص)',
      'not_paid': 'غير مؤكد (غير خالص)',
      'name': 'إسم المسؤول (اللاعب)',
      'phone': 'رقم الهاتف',
      'start_time': 'وقت البداية',
      'duration': 'مدة اللعب',
      'hours': 'ساعات',
      'save_btn': 'تأكيد الحجز',
      'cancel_match': 'إلغاء الحجز',
      'mark_paid': 'تحديد كـ خالص',
      'mark_unpaid': 'تحديد كـ غير خالص',
      'call': 'إتصال باللاعب',
      'error_name': 'الرجاء إدخال الإسم',
      'error_phone': 'الرجاء إدخال الرقم',
      'whatsapp': 'واتساب اللاعب',
      'edit': 'تعديل الحجز',
      'edit_title': 'تعديل الحجز',
    },
  };
}
