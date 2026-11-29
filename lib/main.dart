import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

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
        scaffoldBackgroundColor: background,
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
  final File? mediaFile;
  final bool isVideo;
  final DateTime date;
  int likes;
  bool liked;
  final List<String> comments;

  CampPost({
    required this.user,
    required this.location,
    required this.caption,
    required this.mediaFile,
    required this.isVideo,
    required this.date,
    this.likes = 0,
    this.liked = false,
    List<String>? comments,
  }) : comments = comments ?? [];
}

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

const List<Destination> destinations = [
  Destination(name: 'غابات القالة', wilaya: 'الطارف', description: 'منطقة طبيعية تضم غابات وبحيرات جميلة.', category: 'الغابات'),
  Destination(name: 'غابة الشريعة', wilaya: 'البليدة', description: 'منطقة جبلية تتميز بالغابات والمناظر الطبيعية.', category: 'الغابات'),
  Destination(name: 'غابة قوراية', wilaya: 'بجاية', description: 'منطقة طبيعية جبلية تطل على البحر.', category: 'الغابات'),
  Destination(name: 'غابة ثنية الحد', wilaya: 'تيسمسيلت', description: 'غابات الأرز والمناظر الطبيعية.', category: 'الغابات'),
  Destination(name: 'غابات جيجل', wilaya: 'جيجل', description: 'مساحات خضراء وغابات ساحلية.', category: 'الغابات'),
  Destination(name: 'شاطئ تيشي', wilaya: 'بجاية', description: 'شاطئ معروف على الساحل الجزائري.', category: 'الشواطئ'),
  Destination(name: 'شاطئ زيامة منصورية', wilaya: 'جيجل', description: 'مناظر بحرية جميلة وساحل طبيعي.', category: 'الشواطئ'),
  Destination(name: 'شاطئ القالة', wilaya: 'الطارف', description: 'وجهة ساحلية في شرق الجزائر.', category: 'الشواطئ'),
  Destination(name: 'شاطئ سيدي فرج', wilaya: 'الجزائر', description: 'منطقة ساحلية معروفة.', category: 'الشواطئ'),
  Destination(name: 'شاطئ وهران', wilaya: 'وهران', description: 'اكتشف الشواطئ والمناطق الساحلية في وهران.', category: 'الشواطئ'),
  Destination(name: 'تيكجدة', wilaya: 'البويرة', description: 'وجهة جبلية في سلسلة جبال جرجرة.', category: 'الجبال'),
  Destination(name: 'جبال جرجرة', wilaya: 'تيزي وزو', description: 'قمم جبلية ومناظر طبيعية رائعة.', category: 'الجبال'),
  Destination(name: 'جبال الأوراس', wilaya: 'باتنة', description: 'سلسلة جبلية مميزة في شرق الجزائر.', category: 'الجبال'),
  Destination(name: 'جبل شيليا', wilaya: 'خنشلة', description: 'من أعلى القمم الجبلية في الجزائر.', category: 'الجبال'),
  Destination(name: 'جبل الونشريس', wilaya: 'تيسمسيلت', description: 'منطقة جبلية ذات طبيعة جميلة.', category: 'الجبال'),
  Destination(name: 'إقامات وأكواخ تيكجدة', wilaya: 'البويرة', description: 'ابحث عن أكواخ وإقامات جبلية قريبة من تيكجدة.', category: 'الأكواخ'),
  Destination(name: 'إقامات وأكواخ الشريعة', wilaya: 'البليدة', description: 'ابحث عن أماكن إقامة قريبة من غابات الشريعة.', category: 'الأكواخ'),
  Destination(name: 'إقامات وأكواخ جيجل', wilaya: 'جيجل', description: 'ابحث عن إقامات وسط الطبيعة.', category: 'الأكواخ'),
  Destination(name: 'إقامات وأكواخ بجاية', wilaya: 'بجاية', description: 'ابحث عن إقامات ريفية وسياحية في بجاية.', category: 'الأكواخ'),
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;
  final ImagePicker picker = ImagePicker();

  String profileName = 'مستخدم Camplite';
  String bio = 'أحب الطبيعة والمغامرات واكتشاف الجزائر 🌲';
  File? profileImage;
  File? coverImage;

  final Set<String> favorites = {};
  final Map<String, String> favoriteEmojis = {};

  final List<CampPost> posts = [
    CampPost(
      user: 'عاشق الطبيعة',
      location: 'جيجل، الجزائر',
      caption: 'تجربة رائعة وسط الطبيعة والغابات الخضراء 🌲',
      mediaFile: null,
      isVideo: false,
      date: DateTime.now().subtract(const Duration(hours: 2)),
      likes: 24,
      comments: ['مكان رائع!', 'ما شاء الله'],
    ),
    CampPost(
      user: 'مغامر الجزائر',
      location: 'تيزي وزو، الجزائر',
      caption: 'مغامرة جديدة في أعالي الجبال 🏕️',
      mediaFile: null,
      isVideo: true,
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

  Future<void> chooseProfileImage({required bool cover}) async {
    final XFile? picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null) return;
    setState(() {
      if (cover) {
        coverImage = File(picked.path);
      } else {
        profileImage = File(picked.path);
      }
    });
  }

  Future<void> createPost() async {
    final result = await showModalBottomSheet<CampPost>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (_) => CreatePostSheet(userName: profileName),
    );
    if (result != null) {
      setState(() => posts.insert(0, result));
      setState(() => selectedIndex = 2);
    }
  }

  void openCategory(String category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryPage(
          category: category,
          favorites: favorites,
          favoriteEmojis: favoriteEmojis,
          onFavoriteChanged: () => setState(() {}),
        ),
      ),
    );
  } 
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
              Text('Camplite', style: TextStyle(color: green, fontWeight: FontWeight.bold)),
            ],
          ),
          actions: [
            IconButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('لا توجد إشعارات جديدة')),
              ),
              icon: const Icon(Icons.notifications_none),
            ),
          ],
        ),
        body: IndexedStack(index: selectedIndex, children: pages),
        floatingActionButton: selectedIndex == 2
            ? FloatingActionButton(
                backgroundColor: green,
                foregroundColor: Colors.white,
                onPressed: createPost,
                child: const Icon(Icons.add),
              )
            : null,
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) => setState(() => selectedIndex = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.explore_outlined), label: 'استكشف'),
            NavigationDestination(icon: Icon(Icons.dynamic_feed_outlined), selectedIcon: Icon(Icons.dynamic_feed), label: 'المنشورات'),
            NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'المفضلة'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حسابي'),
          ],
        ),
      ),
    );
  }

  Widget homePage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('اكتشف جمال الجزائر 🌲', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('اعثر على مكانك المثالي للمغامرة والتخييم', style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 20),
        TextField(
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'ابحث عن مكان أو ولاية في الجزائر',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: IconButton(
              tooltip: 'البحث في Google Maps',
              icon: const Icon(Icons.map, color: green),
              onPressed: () => openGoogleMapsSearch('الجزائر'),
            ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          ),
          onSubmitted: (value) {
            if (value.trim().isNotEmpty) {
              Navigator.push(context, MaterialPageRoute(builder: (_) => SearchPage(query: value)));
            }
          },
        ),
        const SizedBox(height: 25),
        const Text('استكشف حسب النوع', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 15),
        Row(children: [
          Category(icon: Icons.forest, name: 'الغابات', onTap: () => openCategory('الغابات')),
          Category(icon: Icons.beach_access, name: 'الشواطئ', onTap: () => openCategory('الشواطئ')),
          Category(icon: Icons.landscape, name: 'الجبال', onTap: () => openCategory('الجبال')),
          Category(icon: Icons.cabin, name: 'الأكواخ', onTap: () => openCategory('الأكواخ')),
        ]),
        const SizedBox(height: 25),
        const Text('أماكن تخييم مميزة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ...destinations.take(5).map(destinationCard),
        const SizedBox(height: 12),
        const Text('من مجتمع Camplite', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ...posts.take(2).map(postCard),
      ],
    );
  }

  Widget explorePage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('استكشف الجزائر 🇩🇿', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 15),
        const Text('اختر نوع الوجهة التي تريد اكتشافها'),
        const SizedBox(height: 15),
        ...['الغابات', 'الشواطئ', 'الجبال', 'الأكواخ'].map((category) => Card(
          color: Colors.white,
          child: ListTile(
            leading: Icon(category == 'الغابات' ? Icons.forest : category == 'الشواطئ' ? Icons.beach_access : category == 'الجبال' ? Icons.landscape : Icons.cabin, color: green, size: 30),
            title: Text(category),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () => openCategory(category),
          ),
        )),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => openGoogleMapsSearch('أماكن سياحية وتخييم في الجزائر'),
          icon: const Icon(Icons.map),
          label: const Text('ابحث في Google Maps'),
        ),
        ...destinations.take(8).map(destinationCard),
      ],
    );
  }

  Widget destinationCard(Destination place) {
    final isSaved = favorites.contains(place.name);
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(top: 12),
      child: ListTile(
        leading: const CircleAvatar(backgroundColor: Color(0xFFE0EFE5), child: Icon(Icons.place, color: green)),
        title: Text(place.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${place.wilaya} - ${place.category}'),
        trailing: Wrap(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSaved) Text(favoriteEmojis[place.name] ?? '❤️'),
            IconButton(
              tooltip: 'حفظ في المفضلة',
              onPressed: () => showFavoriteEmojiPicker(place),
              icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border, color: green),
            ),
            IconButton(icon: const Icon(Icons.map_outlined, color: green), onPressed: () => openGoogleMaps(place)),
          ],
        ),
        onTap: () => openGoogleMaps(place),
      ),
    );
  }

  Widget postsPage() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Text('مجتمع Camplite 🏕️', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('شارك مغامراتك واكتشف تجارب الآخرين', style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 15),
        Card(
          color: Colors.white,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: const Color(0xFFE0EFE5),
              backgroundImage: profileImage == null ? null : FileImage(profileImage!),
              child: profileImage == null ? const Icon(Icons.person, color: green) : null,
            ),
            title: const Text('شارك مغامرتك مع المجتمع...'),
            trailing: IconButton(onPressed: createPost, icon: const Icon(Icons.add_circle, color: green, size: 32)),
            onTap: createPost,
          ),
        ),
        const SizedBox(height: 10),
        ...posts.map(postCard),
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
            leading: CircleAvatar(backgroundColor: const Color(0xFFE0EFE5), child: const Icon(Icons.person, color: green)),
            title: Text(post.user, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: InkWell(onTap: () => openGoogleMapsSearch(post.location), child: Row(children: [const Icon(Icons.location_on, size: 14, color: green), const SizedBox(width: 3), Text(post.location)])),
            trailing: IconButton(onPressed: () => sharePost(post), icon: const Icon(Icons.more_horiz)),
          ),
          if (post.mediaFile != null)
            post.isVideo
                ? VideoPostPlayer(file: post.mediaFile!)
                : Image.file(post.mediaFile!, width: double.infinity, height: 270, fit: BoxFit.cover)
          else
            Container(
              height: 220,
              width: double.infinity,
              color: const Color(0xFFE0EFE5),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(post.isVideo ? Icons.play_circle_fill : Icons.landscape, size: 75, color: green),
                  const SizedBox(height: 8),
                  Text(post.isVideo ? 'معاينة فيديو تجريبي' : 'منشور صورة تجريبي'),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(post.caption, style: const TextStyle(fontSize: 15)),
                const SizedBox(height: 9),
                Text('تاريخ النشر: ${formatDate(post.date)}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                const Divider(),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => setState(() { post.liked = !post.liked; post.likes += post.liked ? 1 : -1; }),
                      icon: Icon(post.liked ? Icons.favorite : Icons.favorite_border, color: post.liked ? Colors.red : Colors.grey),
                    ),
                    Text('${post.likes} إعجاب'),
                    const Spacer(),
                    TextButton.icon(onPressed: () => openComments(post), icon: const Icon(Icons.mode_comment_outlined), label: Text('${post.comments.length}')),
                    IconButton(onPressed: () => sharePost(post), icon: const Icon(Icons.share_outlined)),
                    IconButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تمت إضافة المنشور إلى المحفوظات المحلية'))), icon: const Icon(Icons.bookmark_border)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void sharePost(CampPost post) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ميزة المشاركة الخارجية ستُربط في المرحلة التالية.')));
  }

  void openComments(CampPost post) {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, updateSheet) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 16, right: 16, top: 20),
          child: SizedBox(
            height: 380,
            child: Column(
              children: [
                const Text('التعليقات', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
                const Divider(),
                Expanded(child: ListView(children: post.comments.map((comment) => ListTile(leading: const CircleAvatar(child: Icon(Icons.person)), title: Text(comment))).toList())),
                Row(children: [
                  Expanded(child: TextField(controller: controller, decoration: const InputDecoration(hintText: 'اكتب تعليقك...'))),
                  IconButton(
                    onPressed: () {
                      final value = controller.text.trim();
                      if (value.isEmpty) return;
                      setState(() => post.comments.add(value));
                      updateSheet(() => controller.clear());
                    },
                    icon: const Icon(Icons.send, color: green),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    ).whenComplete(controller.dispose);
  }

  void showFavoriteEmojiPicker(Destination place) {
    const emojis = ['❤️', '⭐', '🏕️', '🌲', '🏖️', '⛰️', '📍', '😍'];
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(favorites.contains(place.name) ? 'تعديل رمز ${place.name}' : 'أضف ${place.name} إلى خزانة المفضلة', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            const SizedBox(height: 15),
            Wrap(spacing: 14, runSpacing: 12, children: [
              ...emojis.map((emoji) => InkWell(
                onTap: () {
                  setState(() {
                    favorites.add(place.name);
                    favoriteEmojis[place.name] = emoji;
                  });
                  Navigator.pop(ctx);
                },
                child: Padding(padding: const EdgeInsets.all(5), child: Text(emoji, style: const TextStyle(fontSize: 30))),
              )),
              TextButton(
                onPressed: () { setState(() { favorites.remove(place.name); favoriteEmojis.remove(place.name); }); Navigator.pop(ctx); },
                child: const Text('إزالة من المفضلة'),
              ),
            ]),
          ],
        ),
      ),
    );
  }
