import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class FaqPage extends StatefulWidget {
  const FaqPage({super.key});

  @override
  State<FaqPage> createState() => _FaqPageState();
}

class _FaqPageState extends State<FaqPage> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _category;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _setQuery(String value) => setState(() => _query = value.trim().toLowerCase());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final code = Localizations.localeOf(context).languageCode;
    final text = _uiText[code] ?? _uiText['en']!;

    final items = _faqs.where((faq) {
      if (_category != null && faq.category != _category) return false;
      if (_query.isEmpty) return true;
      final question = faq.question.of(code).toLowerCase();
      final answer = faq.answer.of(code).toLowerCase();
      return question.contains(_query) || answer.contains(_query);
    }).toList();

    final children = <Widget>[];
    String? lastCategory;
    for (final faq in items) {
      if (_category == null && faq.category != lastCategory) {
        lastCategory = faq.category;
        children.add(
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: 4,
              top: children.isEmpty ? 0 : 12,
              bottom: 8,
            ),
            child: Text(
              _categories[faq.category]!.label.of(code),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.mutedText,
              ),
            ),
          ),
        );
      }
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _FaqCard(
            key: ValueKey(faq.question.of('en')),
            question: faq.question.of(code),
            answer: faq.answer.of(code),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.landingInk),
        title: Text(
          l10n.helpFaq,
          style: const TextStyle(
            color: AppColors.landingInk,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: TextField(
              controller: _searchController,
              onChanged: _setQuery,
              textInputAction: TextInputAction.search,
              style: const TextStyle(fontSize: 15, color: AppColors.landingInk),
              decoration: InputDecoration(
                hintText: text['search'],
                hintStyle: const TextStyle(color: Color(0xFF6B7A70)),
                prefixIcon: const Icon(Icons.search, color: AppColors.mutedText),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          _setQuery('');
                        },
                      ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                enabledBorder: _border(AppColors.softBorder),
                border: _border(AppColors.softBorder),
                focusedBorder: _border(AppColors.landingForest, 1.5),
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _CategoryChip(
                  label: text['all']!,
                  selected: _category == null,
                  onTap: () => setState(() => _category = null),
                ),
                for (final entry in _categories.entries) ...[
                  const SizedBox(width: 8),
                  _CategoryChip(
                    label: entry.value.label.of(code),
                    icon: entry.value.icon,
                    selected: _category == entry.key,
                    onTap: () => setState(
                      () => _category = _category == entry.key ? null : entry.key,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: items.isEmpty
                ? _EmptyState(title: text['emptyTitle']!, message: text['emptyMessage']!)
                : ListView(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                    children: children,
                  ),
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _border(Color color, [double width = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
}

class _FaqCard extends StatelessWidget {
  final String question;
  final String answer;

  const _FaqCard({super.key, required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140F1F17),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          shape: const Border(),
          collapsedShape: const Border(),
          iconColor: AppColors.landingForest,
          collapsedIconColor: AppColors.landingForest,
          tilePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          title: Text(
            question,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              height: 1.35,
              color: AppColors.landingInk,
            ),
          ),
          children: [
            Text(
              answer,
              style: const TextStyle(
                fontSize: 14,
                height: 1.6,
                color: AppColors.mutedText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.landingText : AppColors.landingForest;
    return Material(
      color: selected ? AppColors.landingForest : Colors.white,
      shape: StadiumBorder(
        side: selected ? BorderSide.none : const BorderSide(color: AppColors.softBorder),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String title;
  final String message;

  const _EmptyState({required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: AppColors.mistChip,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off_rounded,
                size: 32,
                color: AppColors.landingForest,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.landingInk,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: AppColors.mutedText),
            ),
          ],
        ),
      ),
    );
  }
}

class _Text3 {
  final String id;
  final String en;
  final String ar;

  const _Text3({required this.id, required this.en, required this.ar});

  String of(String code) => switch (code) {
        'ar' => ar,
        'id' => id,
        _ => en,
      };
}

class _Faq {
  final String category;
  final _Text3 question;
  final _Text3 answer;

  const _Faq(this.category, this.question, this.answer);
}

class _Category {
  final IconData icon;
  final _Text3 label;

  const _Category(this.icon, this.label);
}

const Map<String, Map<String, String>> _uiText = {
  'id': {
    'search': 'Cari pertanyaan',
    'all': 'Semua',
    'emptyTitle': 'Pertanyaan tidak ditemukan',
    'emptyMessage': 'Coba kata kunci lain.',
  },
  'en': {
    'search': 'Search questions',
    'all': 'All',
    'emptyTitle': 'No questions found',
    'emptyMessage': 'Try a different keyword.',
  },
  'ar': {
    'search': 'ابحث في الأسئلة',
    'all': 'الكل',
    'emptyTitle': 'لم يتم العثور على أسئلة',
    'emptyMessage': 'جرّب كلمة مفتاحية أخرى.',
  },
};

const Map<String, _Category> _categories = {
  'account': _Category(
    Icons.person_outline_rounded,
    _Text3(id: 'Akun', en: 'Account', ar: 'الحساب'),
  ),
  'explore': _Category(
    Icons.explore_outlined,
    _Text3(id: 'Jelajah', en: 'Explore', ar: 'استكشاف'),
  ),
  'halal': _Category(
    Icons.mosque_outlined,
    _Text3(id: 'Halal & Ibadah', en: 'Halal & Prayer', ar: 'الحلال والصلاة'),
  ),
  'hotel': _Category(
    Icons.hotel_outlined,
    _Text3(id: 'Hotel', en: 'Hotels', ar: 'الفنادق'),
  ),
  'support': _Category(
    Icons.support_agent_outlined,
    _Text3(id: 'Bantuan', en: 'Support', ar: 'المساعدة'),
  ),
};

const List<_Faq> _faqs = [
  _Faq(
    'account',
    _Text3(
      id: 'Bagaimana cara masuk atau membuat akun?',
      en: 'How do I sign in or create an account?',
      ar: 'كيف أسجّل الدخول أو أنشئ حساباً؟',
    ),
    _Text3(
      id: 'Di halaman awal, pilih masuk dengan Google, Apple, atau Email. Kamu juga bisa menjelajah sebagai tamu tanpa membuat akun.',
      en: 'On the welcome screen, choose Google, Apple, or Email. You can also browse as a guest without creating an account.',
      ar: 'في الشاشة الأولى اختر Google أو Apple أو البريد الإلكتروني. ويمكنك أيضاً التصفح كزائر دون إنشاء حساب.',
    ),
  ),
  _Faq(
    'account',
    _Text3(
      id: 'Apa bedanya masuk sebagai tamu?',
      en: 'What is different about browsing as a guest?',
      ar: 'ما الفرق عند التصفح كزائر؟',
    ),
    _Text3(
      id: 'Tamu bisa menjelajahi aplikasi tanpa akun. Fitur seperti ubah profil dan langganan hanya tersedia setelah kamu masuk atau mendaftar.',
      en: 'Guests can explore the app without an account. Features such as editing your profile and subscriptions are available after you sign in or sign up.',
      ar: 'يمكن للزائر استكشاف التطبيق دون حساب. أما ميزات مثل تعديل الملف الشخصي والاشتراك فتتوفر بعد تسجيل الدخول أو إنشاء حساب.',
    ),
  ),
  _Faq(
    'account',
    _Text3(
      id: 'Saya lupa kata sandi, apa yang harus dilakukan?',
      en: 'I forgot my password. What should I do?',
      ar: 'نسيت كلمة المرور، ماذا أفعل؟',
    ),
    _Text3(
      id: 'Di halaman masuk, ketuk Lupa kata sandi, masukkan email akunmu, lalu ikuti tautan yang kami kirim ke emailmu.',
      en: 'On the sign-in page, tap Forgot password, enter your account email, then follow the link we send to your inbox.',
      ar: 'في صفحة تسجيل الدخول اضغط على «هل نسيت كلمة المرور؟» وأدخل بريدك الإلكتروني ثم اتبع الرابط الذي نرسله إليك.',
    ),
  ),
  _Faq(
    'account',
    _Text3(
      id: 'Bagaimana cara mengganti bahasa?',
      en: 'How do I change the app language?',
      ar: 'كيف أغيّر لغة التطبيق؟',
    ),
    _Text3(
      id: 'Buka Profil lalu pilih Bahasa. Tersedia Arab, Inggris, dan Indonesia; tampilan akan berbalik ke kanan-ke-kiri saat memilih Arab.',
      en: 'Open Profile and choose Language. Arabic, English, and Indonesian are available, and the layout switches to right-to-left when you pick Arabic.',
      ar: 'افتح الملف الشخصي ثم اختر اللغة. تتوفر العربية والإنجليزية والإندونيسية، ويتحول الاتجاه من اليمين إلى اليسار عند اختيار العربية.',
    ),
  ),
  _Faq(
    'explore',
    _Text3(
      id: 'Bagaimana menemukan tempat wisata di dekat saya?',
      en: 'How do I find attractions near me?',
      ar: 'كيف أجد أماكن سياحية قريبة مني؟',
    ),
    _Text3(
      id: 'Aktifkan lokasi di HP, lalu buka Explore untuk melihat destinasi dan atraksi terdekat dari posisimu.',
      en: 'Turn on location on your phone, then open Explore to see destinations and attractions closest to you.',
      ar: 'فعّل الموقع في هاتفك ثم افتح «استكشف» لعرض الوجهات والمعالم الأقرب إليك.',
    ),
  ),
  _Faq(
    'explore',
    _Text3(
      id: 'Kenapa lokasi atau jarak tidak muncul?',
      en: "Why don't I see my location or distances?",
      ar: 'لماذا لا يظهر موقعي أو المسافات؟',
    ),
    _Text3(
      id: 'Pastikan GPS aktif dan izin lokasi diberikan untuk aplikasi ini. Tanpa lokasi, filter radius tidak diterapkan dan daftar tampil tanpa jarak.',
      en: 'Make sure GPS is on and location permission is granted. Without location, the radius filter is not applied and the list is shown without distances.',
      ar: 'تأكد من تشغيل GPS ومنح التطبيق إذن الموقع. بدون الموقع لا يُطبَّق فلتر المسافة وتظهر القائمة دون مسافات.',
    ),
  ),
  _Faq(
    'halal',
    _Text3(
      id: 'Bagaimana mencari makanan halal dan masjid?',
      en: 'How do I find halal food and mosques?',
      ar: 'كيف أجد الطعام الحلال والمساجد؟',
    ),
    _Text3(
      id: 'Gunakan menu Explore atau peta untuk melihat restoran halal dan masjid di sekitarmu, lalu ketuk tempatnya untuk melihat detail.',
      en: 'Use Explore or the map to see halal restaurants and mosques around you, then tap a place to see its details.',
      ar: 'استخدم «استكشف» أو الخريطة لعرض المطاعم الحلال والمساجد من حولك ثم اضغط على المكان لرؤية تفاصيله.',
    ),
  ),
  _Faq(
    'halal',
    _Text3(
      id: 'Di mana jadwal salat dan arah kiblat?',
      en: 'Where can I see prayer times and the Qibla direction?',
      ar: 'أين أجد مواقيت الصلاة واتجاه القبلة؟',
    ),
    _Text3(
      id: 'Buka menu Prayer untuk melihat waktu salat dan arah kiblat sesuai lokasimu.',
      en: 'Open the Prayer tab to see prayer times and the Qibla direction for your location.',
      ar: 'افتح تبويب «الصلاة» لعرض مواقيت الصلاة واتجاه القبلة بحسب موقعك.',
    ),
  ),
  _Faq(
    'halal',
    _Text3(
      id: 'Apakah semua tempat sudah bersertifikat halal?',
      en: 'Is every place halal-certified?',
      ar: 'هل جميع الأماكن حاصلة على شهادة حلال؟',
    ),
    _Text3(
      id: 'Informasi halal berasal dari data yang dikelola tim aplikasi dan bisa berubah. Untuk memastikan, konfirmasi langsung ke tempat yang dituju.',
      en: 'Halal information comes from data managed by the app team and may change. To be sure, confirm directly with the place.',
      ar: 'تأتي معلومات الحلال من بيانات يديرها فريق التطبيق وقد تتغير. للتأكد، يُرجى التحقق مباشرة من المكان.',
    ),
  ),
  _Faq(
    'hotel',
    _Text3(
      id: 'Bagaimana mencari hotel ramah Muslim?',
      en: 'How do I find Muslim-friendly hotels?',
      ar: 'كيف أجد فنادق ملائمة للمسلمين؟',
    ),
    _Text3(
      id: 'Buka menu Hotels, lalu cari berdasarkan nama atau kota. Gunakan filter untuk radius 10 km, kisaran harga, fasilitas, dan kategori.',
      en: 'Open Hotels, then search by name or city. Use filters for a 10 km radius, price range, facilities, and category.',
      ar: 'افتح «الفنادق» ثم ابحث بالاسم أو المدينة. استخدم المرشحات لنطاق 10 كم ونطاق السعر والمرافق والفئة.',
    ),
  ),
  _Faq(
    'hotel',
    _Text3(
      id: 'Apa arti fasilitas pada kartu hotel?',
      en: 'What do the facilities on hotel cards mean?',
      ar: 'ماذا تعني المرافق في بطاقة الفندق؟',
    ),
    _Text3(
      id: 'Sarapan halal berarti menu sarapan halal tersedia, kamar keluarga cocok untuk keluarga, fasilitas ibadah mencakup mushola, dan arah kiblat menunjukkan arah salat dari hotel.',
      en: 'Halal breakfast means a halal breakfast is offered, family rooms suit families, prayer facilities include a prayer room, and the Qibla direction shows the prayer direction at the hotel.',
      ar: 'الإفطار الحلال يعني توفر إفطار حلال، والغرف العائلية مناسبة للعائلات، ومرافق الصلاة تشمل مصلى، واتجاه القبلة يوضح اتجاه الصلاة في الفندق.',
    ),
  ),
  _Faq(
    'hotel',
    _Text3(
      id: 'Bagaimana menyimpan hotel favorit?',
      en: 'How do I save a favorite hotel?',
      ar: 'كيف أحفظ فندقاً في المفضلة؟',
    ),
    _Text3(
      id: 'Ketuk ikon hati pada kartu atau halaman detail hotel. Ketuk lagi untuk menghapusnya dari favorit.',
      en: 'Tap the heart icon on a hotel card or detail page. Tap it again to remove it from favorites.',
      ar: 'اضغط على أيقونة القلب في بطاقة الفندق أو صفحة التفاصيل. اضغط عليها مرة أخرى لإزالته من المفضلة.',
    ),
  ),
  _Faq(
    'support',
    _Text3(
      id: 'Di mana kontak darurat?',
      en: 'Where can I find emergency contacts?',
      ar: 'أين أجد جهات الاتصال في حالات الطوارئ؟',
    ),
    _Text3(
      id: 'Buka Profil lalu pilih Darurat untuk melihat daftar kontak penting.',
      en: 'Open Profile and choose Emergency to see the list of important contacts.',
      ar: 'افتح الملف الشخصي ثم اختر «الطوارئ» لعرض قائمة جهات الاتصال المهمة.',
    ),
  ),
  _Faq(
    'support',
    _Text3(
      id: 'Bagaimana menghapus cache atau riwayat?',
      en: 'How do I clear the cache or history?',
      ar: 'كيف أمسح الذاكرة المؤقتة أو السجل؟',
    ),
    _Text3(
      id: 'Buka Profil, lalu di bagian Data Aplikasi pilih Hapus Cache atau Hapus Riwayat.',
      en: 'Open Profile, then under App Data choose Clear cache or Clear history.',
      ar: 'افتح الملف الشخصي ثم من «بيانات التطبيق» اختر مسح الذاكرة المؤقتة أو مسح السجل.',
    ),
  ),
  _Faq(
    'support',
    _Text3(
      id: 'Bagaimana data pribadi saya digunakan?',
      en: 'How is my personal data used?',
      ar: 'كيف تُستخدم بياناتي الشخصية؟',
    ),
    _Text3(
      id: 'Data profilmu dipakai untuk akun dan pengalaman di dalam aplikasi. Selengkapnya ada di Tentang Aplikasi & Syarat.',
      en: 'Your profile data is used for your account and in-app experience. See About & Terms for details.',
      ar: 'تُستخدم بيانات ملفك الشخصي لحسابك وتجربتك داخل التطبيق. التفاصيل في «عن التطبيق والشروط».',
    ),
  ),
];