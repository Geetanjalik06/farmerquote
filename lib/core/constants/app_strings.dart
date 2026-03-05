import 'package:farmer_app/domain/providers/language_provider.dart';

class AppStrings {
  static const appName = 'FarmerQuote';

  static String get(AppLanguage lang, String key) {
    return _strings[key]?[lang] ?? key;
  }

  static const _strings = {
    // ── App General ──
    'app_name': {
      AppLanguage.english: 'FarmerQuote',
      AppLanguage.telugu: 'ఫార్మర్‌క్వోట్',
    },

    // ── Splash ──
    'splash_tagline': {
      AppLanguage.english: 'Fresh from the farm to your door',
      AppLanguage.telugu: 'పొలం నుండి మీ ఇంటి వరకు తాజాగా',
    },

    // ── Auth ──
    'login': {
      AppLanguage.english: 'Login',
      AppLanguage.telugu: 'లాగిన్',
    },
    'register': {
      AppLanguage.english: 'Register',
      AppLanguage.telugu: 'నమోదు చేయండి',
    },
    'email': {
      AppLanguage.english: 'Email',
      AppLanguage.telugu: 'ఇమెయిల్',
    },
    'password': {
      AppLanguage.english: 'Password',
      AppLanguage.telugu: 'పాస్‌వర్డ్',
    },
    'full_name': {
      AppLanguage.english: 'Full Name',
      AppLanguage.telugu: 'పూర్తి పేరు',
    },
    'phone': {
      AppLanguage.english: 'Phone',
      AppLanguage.telugu: 'ఫోన్',
    },
    'address': {
      AppLanguage.english: 'Address',
      AppLanguage.telugu: 'చిరునామా',
    },
    'detect_location': {
      AppLanguage.english: 'Detect my location',
      AppLanguage.telugu: 'నా స్థానాన్ని గుర్తించండి',
    },
    'location_saved': {
      AppLanguage.english: 'Location saved ✓',
      AppLanguage.telugu: 'స్థానం సేవ్ చేయబడింది ✓',
    },
    'create_account': {
      AppLanguage.english: 'Create account',
      AppLanguage.telugu: 'ఖాతా సృష్టించండి',
    },
    'login_button': {
      AppLanguage.english: 'Login to your account',
      AppLanguage.telugu: 'మీ ఖాతాలోకి లాగిన్ చేయండి',
    },
    'no_account': {
      AppLanguage.english: "Don't have an account? Register",
      AppLanguage.telugu: 'ఖాతా లేదా? నమోదు చేయండి',
    },
    'have_account': {
      AppLanguage.english: 'Already have an account? Login',
      AppLanguage.telugu: 'ఇప్పటికే ఖాతా ఉందా? లాగిన్',
    },

    // ── Dashboard ──
    'dashboard': {
      AppLanguage.english: 'Dashboard',
      AppLanguage.telugu: 'డాష్‌బోర్డ్',
    },
    'welcome': {
      AppLanguage.english: 'Welcome',
      AppLanguage.telugu: 'స్వాగతం',
    },
    'total_sales': {
      AppLanguage.english: 'Total Sales',
      AppLanguage.telugu: 'మొత్తం అమ్మకాలు',
    },
    'total_orders': {
      AppLanguage.english: 'Total Orders',
      AppLanguage.telugu: 'మొత్తం ఆర్డర్లు',
    },
    'total_products': {
      AppLanguage.english: 'Total Products',
      AppLanguage.telugu: 'మొత్తం ఉత్పత్తులు',
    },
    'recent_orders': {
      AppLanguage.english: 'Recent Orders',
      AppLanguage.telugu: 'ఇటీవలి ఆర్డర్లు',
    },

    // ── Products ──
    'my_products': {
      AppLanguage.english: 'My Products',
      AppLanguage.telugu: 'నా ఉత్పత్తులు',
    },
    'add_product': {
      AppLanguage.english: 'Add Product',
      AppLanguage.telugu: 'ఉత్పత్తి జోడించండి',
    },
    'product_name': {
      AppLanguage.english: 'Product Name',
      AppLanguage.telugu: 'ఉత్పత్తి పేరు',
    },
    'price': {
      AppLanguage.english: 'Price (₹)',
      AppLanguage.telugu: 'ధర (₹)',
    },
    'quantity': {
      AppLanguage.english: 'Quantity (kg)',
      AppLanguage.telugu: 'పరిమాణం (కిలో)',
    },
    'category': {
      AppLanguage.english: 'Category',
      AppLanguage.telugu: 'వర్గం',
    },
    'description': {
      AppLanguage.english: 'Description',
      AppLanguage.telugu: 'వివరణ',
    },
    'save': {
      AppLanguage.english: 'Save',
      AppLanguage.telugu: 'సేవ్ చేయండి',
    },
    'edit': {
      AppLanguage.english: 'Edit',
      AppLanguage.telugu: 'సవరించు',
    },
    'delete': {
      AppLanguage.english: 'Delete',
      AppLanguage.telugu: 'తొలగించు',
    },
    'no_products': {
      AppLanguage.english: 'No products yet. Add your first product!',
      AppLanguage.telugu: 'ఇంకా ఉత్పత్తులు లేవు. మొదటి ఉత్పత్తి జోడించండి!',
    },

    // ── Orders ──
    'my_orders': {
      AppLanguage.english: 'My Orders',
      AppLanguage.telugu: 'నా ఆర్డర్లు',
    },
    'pending': {
      AppLanguage.english: 'Pending',
      AppLanguage.telugu: 'పెండింగ్',
    },
    'preparing': {
      AppLanguage.english: 'Preparing',
      AppLanguage.telugu: 'సిద్ధం చేస్తున్నారు',
    },
    'ready': {
      AppLanguage.english: 'Ready',
      AppLanguage.telugu: 'సిద్ధంగా ఉంది',
    },
    'delivered': {
      AppLanguage.english: 'Delivered',
      AppLanguage.telugu: 'డెలివరీ అయింది',
    },
    'no_orders': {
      AppLanguage.english: 'No orders yet',
      AppLanguage.telugu: 'ఇంకా ఆర్డర్లు లేవు',
    },

    // ── Profile ──
    'profile': {
      AppLanguage.english: 'Profile',
      AppLanguage.telugu: 'ప్రొఫైల్',
    },
    'edit_profile': {
      AppLanguage.english: 'Edit Profile',
      AppLanguage.telugu: 'ప్రొఫైల్ సవరించు',
    },
    'logout': {
      AppLanguage.english: 'Logout',
      AppLanguage.telugu: 'లాగ్అవుట్',
    },
    'language': {
      AppLanguage.english: 'Language',
      AppLanguage.telugu: 'భాష',
    },

    // ── Bottom Nav ──
    'nav_home': {
      AppLanguage.english: 'Home',
      AppLanguage.telugu: 'హోమ్',
    },
    'nav_orders': {
      AppLanguage.english: 'Orders',
      AppLanguage.telugu: 'ఆర్డర్లు',
    },
    'nav_products': {
      AppLanguage.english: 'Products',
      AppLanguage.telugu: 'ఉత్పత్తులు',
    },
    'nav_videos': {
      AppLanguage.english: 'Videos',
      AppLanguage.telugu: 'వీడియోలు',
    },
    'nav_profile': {
      AppLanguage.english: 'Profile',
      AppLanguage.telugu: 'ప్రొఫైల్',
    },
  };
}
