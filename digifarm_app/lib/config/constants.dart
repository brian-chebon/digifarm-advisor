class ApiPaths {
  static const String health = '/health';
  static const String prices = '/prices';
  static const String weather = '/weather';
  static const String stkPush = '/payments/stk_push';
  static const String paymentCallback = '/payments/callback';
  static const String sendAlert = '/sms/send_alert';
  static const String orders = '/orders';
}

class CropTypes {
  static const List<String> all = [
    'Maize',
    'Beans',
    'Potatoes',
    'Wheat',
    'Rice',
    'Tomatoes',
    'Onions',
    'Cabbage',
    'Tea',
    'Coffee',
    'Sukuma Wiki',
    'Avocado',
    'Mango',
    'Banana',
    'Milk',
  ];
}

class ListingCategory {
  static const String produce = 'produce';
  static const String input = 'input';
}

class OrderStatus {
  static const String pending = 'pending';
  static const String confirmed = 'confirmed';
  static const String failed = 'failed';
}

class KycStatus {
  static const String none = 'none';
  static const String pending = 'pending';
  static const String verified = 'verified';
}

class Units {
  static const List<String> all = [
    'kg',
    'bags (90kg)',
    'bags (50kg)',
    'crates',
    'litres',
    'tonnes',
    'pieces',
    'bundles',
  ];
}

class Defaults {
  static const int priceRefreshMinutes = 60;
  static const int weatherRefreshMinutes = 180;
  static const int maxOfflineQueueSize = 50;
  static const String defaultCounty = 'Nakuru';
  static const String defaultLocale = 'en';
}
