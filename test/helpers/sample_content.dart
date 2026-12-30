/// Al-Fatihah 1-2 and Al-Ikhlas 1, in the documented asset format. Test data
/// only: the app's text comes from a verified source.
const Map<String, Object?> sampleQuran = {
  'surahs': [
    {
      'id': 1,
      'name_ar': 'الفاتحة',
      'name_en': 'Al-Fatihah',
      'revelation_type': 'meccan',
      'ayahs': [
        {
          'id': 1,
          'number': 1,
          'page': 1,
          'juz': 1,
          'hizb': 1,
          'text_uthmani': 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
          'text_imlaei': 'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ',
        },
        {
          'id': 2,
          'number': 2,
          'page': 1,
          'juz': 1,
          'hizb': 1,
          'text_uthmani': 'ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَـٰلَمِينَ',
          'text_imlaei': 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
        },
      ],
    },
    {
      'id': 112,
      'name_ar': 'الإخلاص',
      'name_en': 'Al-Ikhlas',
      'revelation_type': 'meccan',
      'ayahs': [
        {
          'id': 6222,
          'number': 1,
          'page': 604,
          'juz': 30,
          'hizb': 60,
          'text_uthmani': 'قُلْ هُوَ ٱللَّهُ أَحَدٌ',
          'text_imlaei': 'قُلْ هُوَ اللَّهُ أَحَدٌ',
        },
      ],
    },
  ],
};

const Map<String, Object?> sampleTafsir = {
  'source_id': 'muyassar',
  'entries': [
    {'ayah_id': 1, 'text': 'نص تجريبي'},
  ],
};

const Map<String, Object?> sampleAdhkar = {
  'categories': [
    {
      'id': 1,
      'slug': 'morning',
      'titleAr': 'أذكار الصباح',
      'items': [
        {
          'id': 1,
          'textAr': 'سبحان الله وبحمده',
          'reference': null,
          'repeat': 3,
        },
      ],
    },
  ],
};

const Map<String, Object?> sampleDuas = {
  'items': [
    {'id': 1, 'category': 'عام', 'textAr': 'نص تجريبي', 'reference': null},
  ],
};

const Map<String, Object?> sampleFiqh = {
  'items': [
    {'id': 1, 'category': 'الطهارة', 'title': 'عنوان', 'content': 'محتوى'},
  ],
};

const Map<String, Object?> sampleCities = {
  'items': [
    {
      'id': 1,
      'nameAr': 'القاهرة',
      'countryCode': 'EG',
      'countryNameAr': 'مصر',
      'latitude': 30.0444,
      'longitude': 31.2357,
      'timeZone': 'Africa/Cairo',
      'calcMethod': 'egyptian',
    },
    {
      'id': 2,
      'nameAr': 'مكة المكرمة',
      'countryCode': 'SA',
      'countryNameAr': 'السعودية',
      'latitude': 21.4225,
      'longitude': 39.8262,
      'timeZone': 'Asia/Riyadh',
      'calcMethod': 'umm_al_qura',
    },
  ],
};
