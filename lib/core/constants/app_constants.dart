class AppConstants {
  static const String appName = 'شارژ لاله ۲';
  static const String appFullName = 'مدیریت شارژ و هزینه‌های مجتمع مسکونی لاله ۲';

  // Default complex (for now only one, but architecture supports multiple)
  static const String defaultComplexId = 'laleh2';
  static const String defaultComplexName = 'مجتمع لاله ۲';

  // Units count for Laleh 2
  static const int defaultUnitCount = 16;

  // Amounts in the working sheets are stored as "هزار تومان"
  // Print sheet multiplies by 1000
  static const int amountMultiplierForPrint = 1000;

  // Card number shown in the original Excel
  static const String bankCardNumber = '۵۸۵۹-۴۷۱۰-۲۰۹۴-۵۰۰۶';
  static const String bankName = 'بانک خاورمیانه';
  static const String accountHolder = 'جلیلیان';

  // Status
  static const String emptyUnitFlag = '1'; // واحد خالی
  static const String ownerOccupiedFlag = '0'; // مالک ساکن
}
