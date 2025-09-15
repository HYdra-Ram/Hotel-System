import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  Locale _locale = const Locale('en', 'US');

  Locale get locale => _locale;

  final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'hotel_management': 'Hotel Management System',
      'login': 'Login',
      'email': 'Email',
      'password': 'Password',
      'dashboard': 'Dashboard',
      'add_customer': 'Add Customer',
      'customer_list': 'Customer List',
      'settings': 'Settings',
      'logout': 'Logout',
      'first_name': 'First Name',
      'last_name': 'Last Name',
      'gender': 'Gender',
      'phone_number': 'Phone Number',
      'address': 'Address',
      'city': 'City',
      'state': 'State',
      'country': 'Country',
      'pincode': 'Pincode',
      'save': 'Save',
      'cancel': 'Cancel',
      'search': 'Search',
      'total_customers': 'Total Customers',
      'checked_in': 'Checked In',
      'checked_out': 'Checked Out',
      'confirmed': 'Confirmed',
      'revenue': 'Revenue',
      'dark_mode': 'Dark Mode',
      'language': 'Language',
      'english': 'English',
      'hindi': 'हिंदी',
      'marathi': 'मराठी',
    },
    'hi': {
      'hotel_management': 'होटल प्रबंधन प्रणाली',
      'login': 'लॉग इन',
      'email': 'ईमेल',
      'password': 'पासवर्ड',
      'dashboard': 'डैशबोर्ड',
      'add_customer': 'ग्राहक जोड़ें',
      'customer_list': 'ग्राहक सूची',
      'settings': 'सेटिंग्स',
      'logout': 'लॉग आउट',
      'first_name': 'पहला नाम',
      'last_name': 'अंतिम नाम',
      'gender': 'लिंग',
      'phone_number': 'फोन नंबर',
      'address': 'पता',
      'city': 'शहर',
      'state': 'राज्य',
      'country': 'देश',
      'pincode': 'पिन कोड',
      'save': 'सेव',
      'cancel': 'रद्द करें',
      'search': 'खोज',
      'total_customers': 'कुल ग्राहक',
      'checked_in': 'चेक इन',
      'checked_out': 'चेक आउट',
      'confirmed': 'पुष्ट',
      'revenue': 'राजस्व',
      'dark_mode': 'डार्क मोड',
      'language': 'भाषा',
      'english': 'English',
      'hindi': 'हिंदी',
      'marathi': 'मराठी',
    },
    'mr': {
      'hotel_management': 'हॉटेल व्यवस्थापन प्रणाली',
      'login': 'लॉग इन',
      'email': 'ईमेल',
      'password': 'पासवर्ड',
      'dashboard': 'डॅशबोर्ड',
      'add_customer': 'ग्राहक जोडा',
      'customer_list': 'ग्राहक यादी',
      'settings': 'सेटिंग्स',
      'logout': 'लॉग आउट',
      'first_name': 'पहिले नाव',
      'last_name': 'आडनाव',
      'gender': 'लिंग',
      'phone_number': 'फोन नंबर',
      'address': 'पत्ता',
      'city': 'शहर',
      'state': 'राज्य',
      'country': 'देश',
      'pincode': 'पिन कोड',
      'save': 'सेव्ह करा',
      'cancel': 'रद्द करा',
      'search': 'शोध',
      'total_customers': 'एकूण ग्राहक',
      'checked_in': 'चेक इन',
      'checked_out': 'चेक आउट',
      'confirmed': 'पुष्ट',
      'revenue': 'महसूल',
      'dark_mode': 'डार्क मोड',
      'language': 'भाषा',
      'english': 'English',
      'hindi': 'हिंदी',
      'marathi': 'मराठी',
    },
  };

  LanguageProvider() {
    _loadLanguage();
  }

  String translate(String key) {
    return _localizedValues[_locale.languageCode]?[key] ?? key;
  }

  void changeLanguage(String languageCode, String countryCode) async {
    _locale = Locale(languageCode, countryCode);
    await _saveLanguage();
    notifyListeners();
  }

  void _loadLanguage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String languageCode = prefs.getString('languageCode') ?? 'en';
    String countryCode = prefs.getString('countryCode') ?? 'US';
    _locale = Locale(languageCode, countryCode);
    notifyListeners();
  }

  _saveLanguage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('languageCode', _locale.languageCode);
    prefs.setString('countryCode', _locale.countryCode ?? '');
  }
}