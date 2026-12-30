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
      'title_ar': 'أذكار الصباح',
      'items': [
        {
          'id': 1,
          'text_ar': 'سبحان الله وبحمده',
          'reference': null,
          'repeat': 3,
        },
      ],
    },
  ],
};

const Map<String, Object?> sampleDuas = {
  'items': [
    {'id': 1, 'category': 'عام', 'text_ar': 'نص تجريبي', 'reference': null},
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
      'name_ar': 'القاهرة',
      'country_code': 'EG',
      'country_name_ar': 'مصر',
      'latitude': 30.0444,
      'longitude': 31.2357,
      'time_zone': 'Africa/Cairo',
      'calc_method': 'egyptian',
    },
    {
      'id': 2,
      'name_ar': 'مكة المكرمة',
      'country_code': 'SA',
      'country_name_ar': 'السعودية',
      'latitude': 21.4225,
      'longitude': 39.8262,
      'time_zone': 'Asia/Riyadh',
      'calc_method': 'umm_al_qura',
    },
  ],
};
