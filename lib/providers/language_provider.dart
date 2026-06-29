import 'package:flutter/material.dart';

class LanguageProvider with ChangeNotifier {
  Locale _locale = const Locale('en');

  Locale get locale => _locale;
  bool get isArabic => _locale.languageCode == 'ar';

  void toggleLanguage() {
    _locale =
        _locale.languageCode == 'en' ? const Locale('ar') : const Locale('en');
    notifyListeners();
  }

  // Simple Localization Map
  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'app_title': 'Eco-Recycle DZ',
      'connect': 'Connect',
      'disconnect': 'Disconnect',
      'total_earnings': 'Total Points',
      'recycled': 'Recycled',
      'system_off': 'System Off',
      'redeem_title': 'Redeem 100 Pts',
      'redeem_subtitle': 'via Algérie Poste',
      'home': 'Home',
      'map': 'Map',
      'impact': 'Impact',
      'shop': 'Shop',
      'wallet': 'Wallet',
      'my_impact': 'My Impact',
      'co2_saved': 'CO2 Saved',
      'energy': 'Energy',
      'plastic': 'Plastic',
      'achievements': 'Achievements',
      'level': 'Level',
      'fun_fact_default': 'Recycle 5 more items to save a turtle!',
      'fun_fact_energy': 'You\'ve saved enough energy to charge a smartphone',
      'times': 'times!',
      'info_title': 'How it Works',
      'info_step_1': '1. Connect to a Smart Bin via Bluetooth.',
      'info_step_2': '2. Deposit your plastic waste.',
      'info_step_3': '3. Earn Points for every item recycled.',
      'info_step_4': '4. Redeem your points via Algérie Poste!',
      'impact_info_title': 'Understanding Your Impact',
      'impact_info_body':
          'We calculate your impact based on standard recycling data:\n\n• 1kg Plastic = 2.5kg CO2 Saved\n• 1kg Plastic = 5.8 kWh Energy Saved\n\nKeep recycling to level up and unlock new badges!',
    },
    'ar': {
      'app_title': 'إيكو-ريسايكل دي زد',
      'connect': 'اتصل',
      'disconnect': 'قطع الاتصال',
      'total_earnings': 'مجموع النقاط',
      'recycled': 'تم تدويرها',
      'system_off': 'النظام مغلق',
      'redeem_title': 'استبدال 100 نقطة',
      'redeem_subtitle': 'عبر بريد الجزائر',
      'home': 'الرئيسية',
      'map': 'الخريطة',
      'impact': 'أثري',
      'shop': 'المتجر',
      'wallet': 'المحفظة',
      'my_impact': 'أثري البيئي',
      'co2_saved': 'CO2 موفر',
      'energy': 'طاقة',
      'plastic': 'بلاستيك',
      'achievements': 'الإنجازات',
      'level': 'مستوى',
      'fun_fact_default': 'قم بتدوير 5 عناصر أخرى لإنقاذ سلحفاة!',
      'fun_fact_energy': 'لقد وفرت طاقة كافية لشحن هاتف ذكي',
      'times': 'مرة!',
      'info_title': 'كيف يعمل التطبيق',
      'info_step_1': '1. اتصل بحاوية ذكية عبر البلوتوث.',
      'info_step_2': '2. ضع نفاياتك البلاستيكية.',
      'info_step_3': '3. اكسب نقاط مقابل كل عنصر.',
      'info_step_4': '4. استبدل نقاطك عبر بريد الجزائر!',
      'impact_info_title': 'فهم أثرك البيئي',
      'impact_info_body':
          'نحسب أثرك بناءً على بيانات التدوير القياسية:\n\n• 1 كغ بلاستيك = 2.5 كغ CO2 موفر\n• 1 كغ بلاستيك = 5.8 كيلو واط ساعي طاقة\n\nاستمر في التدوير لرفع مستواك وفتح شارات جديدة!',
    },
  };

  String getText(String key) {
    return _localizedValues[_locale.languageCode]?[key] ?? key;
  }
}
