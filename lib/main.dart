
import 'package:flutter/material.dart';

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

  String formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final y = date.year.toString();
    final h = date.hour.toString().padLeft(2, '0');
    final min = date.minute.toString().padLeft(2, '0');
    return '$d/$m/$y - $h:$min';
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
                  const SnackBar(content: Text('لا توجد إشعارات جديدة')),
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

  Widget homePage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'اكتشف جمال الجزائر 🌲',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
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
        ),
        const SizedBox(height: 25),
        const Text(
          'استكشف حسب النوع',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),
        const Row(
          children: [
            Category(icon: Icons.forest, name: 'الغابات'),
            Category(icon: Icons.beach_access, name: 'الشواطئ'),
            Category(icon: Icons.landscape, name: 'الجبال'),
            Category(icon: Icons.cabin, name: 'الأكواخ'),
          ],
        ),
        const SizedBox(height: 25),
        const Text(
          'أماكن تخييم مميزة',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        campCard('مخيم الغابة الخضراء', 'جيجل', '3500 دج'),
        campCard('مخيم شاطئ البحر', 'بجاية', '4500 دج'),
        campCard('مخيم الجبال', 'تيزي وزو', '3000 دج'),
      ],
    );
  }

  Widget explorePage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'استكشف الجزائر',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(25),
            child: Column(
              children: [
                Icon(Icons.explore, size: 60, color: green),
                SizedBox(height: 10),
                Text('اكتشف أماكن المغامرة والتخييم'),
                Text('ربط خرائط Google سيكون في مرحلة لاحقة'),
              ],
            ),
          ),
        ),
        campCard('مخيم الغابة الخضراء', 'جيجل', '3500 دج'),
        campCard('مخيم شاطئ البحر', 'بجاية', '4500 دج'),
      ],
    );
  }

  Widget postsPage() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Text(
          'مجتمع Camplite 🏕️',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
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
                content: Text('سنضيف اختيار الصور والفيديوهات في المرحلة التالية'),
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
                            .map((comment) => ListTile(
                                  leading: const CircleAvatar(
                                    child: Icon(Icons.person),
                                  ),
                                  title: Text(comment),
                                ))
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

  Widget favoritesPage() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.favorite, size: 65, color: green),
          SizedBox(height: 12),
          Text(
            'أماكنك المفضلة',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          Text('ستظهر هنا الأماكن التي تحفظها'),
        ],
      ),
    );
  }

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
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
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

  Widget campCard(String name, String location, String price) {
    return Card(
      margin: const EdgeInsets.only(top: 14),
      color: Colors.white,
      child: Column(
        children: [
          Container(
            height: 125,
            width: double.infinity,
            color: const Color(0xFFE0EFE5),
            child: const Icon(Icons.forest, size: 65, color: green),
          ),
          ListTile(
            title: Text(
              name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(location),
            trailing: Text(
              price,
              style: const TextStyle(
                color: green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Category extends StatelessWidget {
  final IconData icon;
  final String name;

  const Category({
    super.key,
    required this.icon,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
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
            Text(name, style: const TextStyle(fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
