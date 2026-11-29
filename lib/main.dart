import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const CampliteApp());
}

const Color green = Color(0xFF247A55);
const Color background = Color(0xFFF6F8F6);

class CampliteApp extends StatelessWidget {
  const CampliteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Camplite',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        fontFamily: 'Roboto',
      ),
      home: const HomePage(),
    );
  }
}

// بيانات المنشورات
class CampPost {
  final String user;
  final String location;
  final String caption;
  final String mediaType;
  final DateTime date;
  int likes;
  bool liked;
  final List<String> comments;

  CampPost({
    required this.user,
    required this.location,
    required this.caption,
    required this.mediaType,
    required this.date,
    this.likes = 0,
    this.liked = false,
    List<String>? comments,
  }) : comments = comments ?? [];
}

// بيانات الوجهات السياحية
class Destination {
  final String name;
  final String wilaya;
  final String description;
  final String category;

  const Destination({
    required this.name,
    required this.wilaya,
    required this.description,
    required this.category,
  });
}

// قاعدة بيانات أولية للأماكن الجزائرية
const List<Destination> destinations = [
  // الغابات
  Destination(
    name: 'غابات القالة',
    wilaya: 'الطارف',
    description: 'منطقة طبيعية تضم غابات وبحيرات جميلة.',
    category: 'الغابات',
  ),
  Destination(
    name: 'غابة الشريعة',
    wilaya: 'البليدة',
    description: 'منطقة جبلية تتميز بالغابات والمناظر الطبيعية.',
    category: 'الغابات',
  ),
  Destination(
    name: 'غابة قوراية',
    wilaya: 'بجاية',
    description: 'منطقة طبيعية جبلية تطل على البحر.',
    category: 'الغابات',
  ),
  Destination(
    name: 'غابة ثنية الحد',
    wilaya: 'تيسمسيلت',
    description: 'غابات الأرز والمناظر الطبيعية.',
    category: 'الغابات',
  ),
  Destination(
    name: 'غابات جيجل',
    wilaya: 'جيجل',
    description: 'مساحات خضراء وغابات ساحلية.',
    category: 'الغابات',
  ),

  // الشواطئ
  Destination(
    name: 'شاطئ تيشي',
    wilaya: 'بجاية',
    description: 'شاطئ معروف على الساحل الجزائري.',
    category: 'الشواطئ',
  ),
  Destination(
    name: 'شاطئ زيامة منصورية',
    wilaya: 'جيجل',
    description: 'مناظر بحرية جميلة وساحل طبيعي.',
    category: 'الشواطئ',
  ),
  Destination(
    name: 'شاطئ القالة',
    wilaya: 'الطارف',
    description: 'وجهة ساحلية في شرق الجزائر.',
    category: 'الشواطئ',
  ),
  Destination(
    name: 'شاطئ سيدي فرج',
    wilaya: 'الجزائر',
    description: 'منطقة ساحلية معروفة.',
    category: 'الشواطئ',
  ),
  Destination(
    name: 'شاطئ وهران',
    wilaya: 'وهران',
    description: 'اكتشف الشواطئ والمناطق الساحلية في وهران.',
    category: 'الشواطئ',
  ),

  // الجبال
  Destination(
    name: 'تيكجدة',
    wilaya: 'البويرة',
    description: 'وجهة جبلية في سلسلة جبال جرجرة.',
    category: 'الجبال',
  ),
  Destination(
    name: 'جبال جرجرة',
    wilaya: 'تيزي وزو',
    description: 'قمم جبلية ومناظر طبيعية رائعة.',
    category: 'الجبال',
  ),
  Destination(
    name: 'جبال الأوراس',
    wilaya: 'باتنة',
    description: 'سلسلة جبلية مميزة في شرق الجزائر.',
    category: 'الجبال',
  ),
  Destination(
    name: 'جبل شيليا',
    wilaya: 'خنشلة',
    description: 'من أعلى القمم الجبلية في الجزائر.',
    category: 'الجبال',
  ),
  Destination(
    name: 'جبل الونشريس',
    wilaya: 'تيسمسيلت',
    description: 'منطقة جبلية ذات طبيعة جميلة.',
    category: 'الجبال',
  ),

  // الأكواخ
  Destination(
    name: 'إقامات وأكواخ تيكجدة',
    wilaya: 'البويرة',
    description: 'ابحث عن أكواخ وإقامات جبلية قريبة من تيكجدة.',
    category: 'الأكواخ',
  ),
  Destination(
    name: 'إقامات وأكواخ الشريعة',
    wilaya: 'البليدة',
    description: 'ابحث عن أماكن إقامة قريبة من غابات الشريعة.',
    category: 'الأكواخ',
  ),
  Destination(
    name: 'إقامات وأكواخ جيجل',
    wilaya: 'جيجل',
    description: 'ابحث عن إقامات وسط الطبيعة.',
    category: 'الأكواخ',
  ),
  Destination(
    name: 'إقامات وأكواخ بجاية',
    wilaya: 'بجاية',
    description: 'ابحث عن إقامات ريفية وسياحية في بجاية.',
    category: 'الأكواخ',
  ),
];

// الصفحة الرئيسية
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  final List<CampPost> posts = [
    CampPost(
      user: 'عاشق الطبيعة',
      location: 'جيجل، الجزائر',
      caption: 'تجربة رائعة وسط الطبيعة والغابات الخضراء 🌲',
      mediaType: 'صورة',
      date: DateTime.now().subtract(const Duration(hours: 2)),
      likes: 24,
      comments: ['مكان رائع!', 'ما شاء الله'],
    ),
    CampPost(
      user: 'مغامر الجزائر',
      location: 'تيزي وزو',
      caption: 'مغامرة جديدة في أعالي الجبال 🏕️',
      mediaType: 'فيديو',
      date: DateTime.now().subtract(const Duration(days: 1)),
      likes: 13,
    ),
  ];

  final Set<String> favorites = {};

  String formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final y = date.year.toString();
    final h = date.hour.toString().padLeft(2, '0');
    final min = date.minute.toString().padLeft(2, '0');
    return '$d/$m/$y - $h:$min';
  }

  void openCategory(String category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryPage(
          category: category,
          favorites: favorites,
          onFavoriteChanged: () => setState(() {}),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      homePage(),
      explorePage(),
      postsPage(),
      favoritesPage(),
      accountPage(),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: const Row(
            children: [
              Icon(Icons.terrain, color: green, size: 30),
              SizedBox(width: 8),
              Text(
                'Camplite',
                style: TextStyle(
                  color: green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('لا توجد إشعارات جديدة'),
                  ),
                );
              },
              icon: const Icon(Icons.notifications_none),
            ),
          ],
        ),
        body: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) {
            setState(() => selectedIndex = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              label: 'استكشف',
            ),
            NavigationDestination(
              icon: Icon(Icons.video_library_outlined),
              selectedIcon: Icon(Icons.video_library),
              label: 'المنشورات',
            ),
            NavigationDestination(
              icon: Icon(Icons.favorite_border),
              label: 'المفضلة',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: 'حسابي',
            ),
          ],
        ),
      ),
    );
  }

  // الرئيسية
  Widget homePage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'اكتشف جمال الجزائر 🌲',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'اعثر على مكانك المثالي للمغامرة والتخييم',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 20),
        TextField(
          decoration: InputDecoration(
            hintText: 'ابحث عن مكان التخييم أو الولاية',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
          onSubmitted: (value) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SearchPage(query: value),
              ),
            );
          },
        ),
        const SizedBox(height: 25),
        const Text(
          'استكشف حسب النوع',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Category(
              icon: Icons.forest,
              name: 'الغابات',
              onTap: () => openCategory('الغابات'),
            ),
            Category(
              icon: Icons.beach_access,
              name: 'الشواطئ',
              onTap: () => openCategory('الشواطئ'),
            ),
            Category(
              icon: Icons.landscape,
              name: 'الجبال',
              onTap: () => openCategory('الجبال'),
            ),
            Category(
              icon: Icons.cabin,
              name: 'الأكواخ',
              onTap: () => openCategory('الأكواخ'),
            ),
          ],
        ),
        const SizedBox(height: 25),
        const Text(
          'أماكن تخييم مميزة',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        ...destinations.take(5).map(
          (place) => destinationCard(place),
        ),
      ],
    );
  }

  // صفحة الاستكشاف
  Widget explorePage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'استكشف الجزائر 🇩🇿',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        const Text('اختر نوع الوجهة التي تريد اكتشافها'),
        const SizedBox(height: 15),
        ...['الغابات', 'الشواطئ', 'الجبال', 'الأكواخ'].map(
          (category) => Card(
            color: Colors.white,
            child: ListTile(
              leading: Icon(
                category == 'الغابات'
                    ? Icons.forest
                    : category == 'الشواطئ'
                        ? Icons.beach_access
                        : category == 'الجبال'
                            ? Icons.landscape
                            : Icons.cabin,
                color: green,
                size: 30,
              ),
              title: Text(category),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => openCategory(category),
            ),
          ),
        ),
        const SizedBox(height: 15),
        ...destinations.take(6).map(
          (place) => destinationCard(place),
        ),
      ],
    );
  }

  // بطاقة الوجهة
  Widget destinationCard(Destination place) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(top: 12),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFE0EFE5),
          child: Icon(Icons.place, color: green),
        ),
        title: Text(
          place.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${place.wilaya} - ${place.category}'),
        trailing: const Icon(Icons.map_outlined, color: green),
        onTap: () => openGoogleMaps(place),
      ),
    );
  }

  // المنشورات
  Widget postsPage() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Text(
          'مجتمع Camplite 🏕️',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'شارك مغامراتك واكتشف تجارب الآخرين',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 15),
        FilledButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'سنضيف اختيار الصور والفيديوهات في المرحلة التالية',
                ),
              ),
            );
          },
          icon: const Icon(Icons.add_a_photo),
          label: const Text('أنشئ منشوراً جديداً'),
        ),
        const SizedBox(height: 15),
        ...posts.map((post) => postCard(post)),
      ],
    );
  }

  Widget postCard(CampPost post) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 18),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFE0EFE5),
              child: Icon(Icons.person, color: green),
            ),
            title: Text(
              post.user,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(post.location),
            trailing: const Icon(Icons.more_vert),
          ),
          Container(
            height: 220,
            width: double.infinity,
            color: const Color(0xFFE0EFE5),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  post.mediaType == 'فيديو'
                      ? Icons.play_circle_fill
                      : Icons.landscape,
                  size: 75,
                  color: green,
                ),
                const SizedBox(height: 8),
                Text('معاينة ${post.mediaType}'),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(post.caption),
                const SizedBox(height: 10),
                Text(
                  'تاريخ النشر: ${formatDate(post.date)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const Divider(),
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        setState(() {
                          post.liked = !post.liked;
                          post.likes += post.liked ? 1 : -1;
                        });
                      },
                      icon: Icon(
                        post.liked
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: post.liked ? Colors.red : Colors.grey,
                      ),
                    ),
                    Text('${post.likes} إعجاب'),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => openComments(post),
                      icon: const Icon(Icons.comment_outlined),
                      label: Text('${post.comments.length} تعليق'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // التعليقات
  void openComments(CampPost post) {
    final controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, updateSheet) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 20,
              ),
              child: SizedBox(
                height: 380,
                child: Column(
                  children: [
                    const Text(
                      'التعليقات',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(),
                    Expanded(
                      child: ListView(
                        children: post.comments
                            .map(
                              (comment) => ListTile(
                                leading: const CircleAvatar(
                                  child: Icon(Icons.person),
                                ),
                                title: Text(comment),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: controller,
                            decoration: const InputDecoration(
                              hintText: 'اكتب تعليقك...',
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            final value = controller.text.trim();
                            if (value.isEmpty) return;
                            setState(() => post.comments.add(value));
                            updateSheet(() => controller.clear());
                          },
                          icon: const Icon(Icons.send, color: green),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(controller.dispose);
  }

  // المفضلة
  Widget favoritesPage() {
    final saved = destinations
        .where((place) => favorites.contains(place.name))
        .toList();

    if (saved.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite, size: 65, color: green),
            SizedBox(height: 12),
            Text(
              'أماكنك المفضلة',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text('ستظهر هنا الأماكن التي تحفظها'),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'أماكنك المفضلة ❤️',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        ...saved.map(
          (place) => destinationCard(place),
        ),
      ],
    );
  }

  // الحساب
  Widget accountPage() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircleAvatar(
            radius: 42,
            backgroundColor: Color(0xFFE0EFE5),
            child: Icon(Icons.person, color: green, size: 45),
          ),
          const SizedBox(height: 15),
          const Text(
            'حسابي',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text('مرحباً بك في Camplite'),
          const SizedBox(height: 15),
          FilledButton(
            onPressed: () {},
            child: const Text('تسجيل الدخول'),
          ),
        ],
      ),
    );
  }
}

// صفحة القسم
class CategoryPage extends StatelessWidget {
  final String category;
  final Set<String> favorites;
  final VoidCallback onFavoriteChanged;

  const CategoryPage({
    super.key,
    required this.category,
    required this.favorites,
    required this.onFavoriteChanged,
  });

  @override
  Widget build(BuildContext context) {
    final places = destinations
        .where((place) => place.category == category)
        .toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          title: Text(category),
          backgroundColor: Colors.white,
          foregroundColor: green,
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'اكتشف $category في الجزائر 🇩🇿',
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${places.length} وجهات للاستكشاف',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 15),
            ...places.map(
              (place) => DestinationCard(
                place: place,
                isFavorite: favorites.contains(place.name),
                onFavorite: () {
                  if (favorites.contains(place.name)) {
                    favorites.remove(place.name);
                  } else {
                    favorites.add(place.name);
                  }
                  onFavoriteChanged();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// بطاقة الوجهة داخل القسم
class DestinationCard extends StatelessWidget {
  final Destination place;
  final bool isFavorite;
  final VoidCallback onFavorite;

  const DestinationCard({
    super.key,
    required this.place,
    required this.isFavorite,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 15),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.place, color: green, size: 28),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    place.name,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onFavorite,
                  icon: Icon(
                    isFavorite
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: isFavorite ? Colors.red : green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'الولاية: ${place.wilaya}',
              style: const TextStyle(
                color: green,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(place.description),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => openGoogleMaps(place),
                    icon: const Icon(Icons.map_outlined),
                    label: const Text('عرض الخريطة'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => openGoogleDirections(place),
                    icon: const Icon(Icons.directions),
                    label: const Text('الاتجاهات'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// فتح خرائط Google
Future<void> openGoogleMaps(Destination place) async {
  final query = '${place.name}, ${place.wilaya}, Algeria';

  final uri = Uri.https(
    'www.google.com',
    '/maps/search/',
    {
      'api': '1',
      'query': query,
    },
  );

  await openMapUri(uri);
}

// الحصول على الاتجاهات
Future<void> openGoogleDirections(Destination place) async {
  final query = '${place.name}, ${place.wilaya}, Algeria';

  final uri = Uri.https(
    'www.google.com',
    '/maps/dir/',
    {
      'api': '1',
      'destination': query,
    },
  );

  await openMapUri(uri);
}

Future<void> openMapUri(Uri uri) async {
  try {
    final success = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!success) {
      debugPrint('تعذر فتح خرائط Google');
    }
  } catch (e) {
    debugPrint('خطأ في فتح الخرائط: $e');
  }
}

// البحث عن وجهة
class SearchPage extends StatelessWidget {
  final String query;

  const SearchPage({
    super.key,
    required this.query,
  });

  @override
  Widget build(BuildContext context) {
    final results = destinations.where((place) {
      return place.name.contains(query) ||
          place.wilaya.contains(query) ||
          place.category.contains(query);
    }).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          title: const Text('نتائج البحث'),
          backgroundColor: Colors.white,
        ),
        body: results.isEmpty
            ? const Center(
                child: Text('لم يتم العثور على أماكن مطابقة'),
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ...results.map(
                    (place) => DestinationCard(
                      place: place,
                      isFavorite: false,
                      onFavorite: () {},
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

// أزرار الأقسام
class Category extends StatelessWidget {
  final IconData icon;
  final String name;
  final VoidCallback onTap;

  const Category({
    super.key,
    required this.icon,
    required this.name,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 90,
          margin: const EdgeInsets.only(left: 5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: green, size: 28),
              const SizedBox(height: 7),
              Text(
                name,
                style: const TextStyle(fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
