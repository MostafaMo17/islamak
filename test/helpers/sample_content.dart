/// Placeholder content in the documented file formats.
library;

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
