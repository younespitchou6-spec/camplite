
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const CampliteApp());
}


const Color green = Color(0xFF247A55);
const Color darkGreen = Color(0xFF123D2B);
const Color paleGreen = Color(0xFFEAF2EC);
const Color pageBg = Color(0xFFF5F7F5);
const Color orange = Color(0xFFE58A43);

class CampliteApp extends StatelessWidget {
  const CampliteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Camplite',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        scaffoldBackgroundColor: pageBg,
        appBarTheme: const AppBarTheme(
          backgroundColor: pageBg,
          foregroundColor: darkGreen,
          centerTitle: false,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      
class CampliteApp extends StatelessWidget {
  const CampliteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Camplite',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        scaffoldBackgroundColor: pageBg,
        appBarTheme: const AppBarTheme(
          backgroundColor: pageBg,
          foregroundColor: darkGreen,
          centerTitle: false,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const SplashScreen(),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}

}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController controller;
  late Animation<double> fadeAnimation;
  late Animation<double> scaleAnimation;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    fadeAnimation = CurvedAnimation(
      parent: controller,
      curve: Curves.easeIn,
    );

    scaleAnimation = Tween<double>(
      begin: 0.75,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: controller,
        curve: Curves.easeOutBack,
      ),
    );

    controller.forward();

    Future.delayed(const Duration(seconds: 4), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const CampliteShell(),
        ),
      );
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFFFFF),
              Color(0xFFF0F7F1),
              Color(0xFFE2F0E5),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              const Spacer(),

              FadeTransition(
                opacity: fadeAnimation,
                child: ScaleTransition(
                  scale: scaleAnimation,
                  child: Image.asset(
                    'assets/images/camplite_logo.png',
                    width: 310,
                    height: 310,
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'اكتشف الجزائر... وعش المغامرة',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF123D2B),
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'رحلتك، مغامرتك، وذكرياتك تبدأ هنا',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF55836A),
                ),
              ),

              const Spacer(),

              const SizedBox(
                width: 90,
                child: LinearProgressIndicator(
                  backgroundColor: Color(0xFFD6E8DA),
                  color: Color(0xFF247A55),
                  minHeight: 4,
                  borderRadius: BorderRadius.all(
                    Radius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'CAMPLITE',
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 4,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF247A55),
                ),
              ),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}

class CampPost {
  CampPost({
    required this.id,
    required this.username,
    required this.location,
    required this.caption,
    required this.color,
    this.likes = 0,
    this.comments = 0,
    this.isLiked = false,
    this.isSaved = false,
    this.isVideo = false,
  });

  final int id;
  final String username;
  String location;
  String caption;
  final Color color;
  int likes;
  int comments;
  bool isLiked;
  bool isSaved;
  bool isVideo;
}

class CampStory {
  const CampStory(this.name, this.color, {this.isMine = false});
  final String name;
  final Color color;
  final bool isMine;
}

class CampliteShell extends StatefulWidget {
  const CampliteShell({super.key});

  @override
  State<CampliteShell> createState() => _CampliteShellState();
}

class _CampliteShellState extends State<CampliteShell> {
  int selectedTab = 0;
  int nextPostId = 10;
  String profileName = 'مستخدم Camplite';
  String profileBio = 'أحب الطبيعة والمغامرات والتخييم في الجزائر 🌿';
  String profileLocation = 'الجزائر';

  final List<CampPost> posts = [
    CampPost(
      id: 1,
      username: 'مغامر الجزائر',
      location: 'جبال جرجرة، تيزي وزو',
      caption: 'صباح رائع بين قمم جرجرة الخضراء. الطبيعة هنا تمنحك شعوراً لا يوصف! 🌲',
      color: const Color(0xFF78977A),
      likes: 128,
      comments: 18,
    ),
    CampPost(
      id: 2,
      username: 'رحّالة',
      location: 'زيامة منصورية، جيجل',
      caption: 'غروب الشمس وصوت الأمواج. اكتشفوا جمال الساحل الجزائري. 🌊',
      color: const Color(0xFF6C9FA9),
      likes: 86,
      comments: 9,
      isVideo: true,
    ),
    CampPost(
      id: 3,
      username: 'يوميات التخييم',
      location: 'غابة أكفادو، بجاية',
      caption: 'قهوة الصباح وسط الغابة... لحظات بسيطة لكنها لا تنسى.',
      color: const Color(0xFF63856B),
      likes: 203,
      comments: 24,
    ),
  ];

  final List<CampStory> stories = const [
    CampStory('قصتك', green, isMine: true),
    CampStory('سارة', Color(0xFFDBA16E)),
    CampStory('ياسين', Color(0xFF6C9FA9)),
    CampStory('رحّالة', Color(0xFF82966D)),
    CampStory('مريم', Color(0xFF9B83A9)),
    CampStory('أمين', Color(0xFFB17B5B)),
  ];

  void toggleLike(CampPost post) {
    setState(() {
      post.isLiked = !post.isLiked;
      post.likes += post.isLiked ? 1 : -1;
    });
  }

  void toggleSave(CampPost post) {
    setState(() => post.isSaved = !post.isSaved);
  }

  void createPost(String caption, String location, bool video) {
    setState(() {
      posts.insert(
        0,
        CampPost(
          id: nextPostId++,
          username: profileName,
          location: location.trim().isEmpty ? profileLocation : location.trim(),
          caption: caption.trim(),
          color: video
              ? const Color(0xFF668A83)
              : const Color(0xFF8BA58A),
          isVideo: video,
        ),
      );
      selectedTab = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(
        posts: posts,
        stories: stories,
        onLike: toggleLike,
        onSave: toggleSave,
        onCreate: () => _openCreatePost(),
        onComments: _openComments,
        onProfile: () => setState(() => selectedTab = 4),
        onMessages: _openMessages,
      ),
      ExploreScreen(onCreate: _openCreatePost),
      ReelsScreen(),
      SavedScreen(
        posts: posts.where((p) => p.isSaved).toList(),
        onSave: toggleSave,
        onLike: toggleLike,
      ),
      ProfileScreen(
        name: profileName,
        bio: profileBio,
        location: profileLocation,
        posts: posts.where((p) => p.username == profileName).toList(),
        onEdit: _editProfile,
        onLike: toggleLike,
        onSave: toggleSave,
        onComments: _openComments,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: selectedTab, children: pages),
      floatingActionButton: selectedTab == 0 || selectedTab == 1
          ? FloatingActionButton(
              heroTag: 'mainCreatePost',
              backgroundColor: green,
              foregroundColor: Colors.white,
              onPressed: _openCreatePost,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        height: 69,
        selectedIndex: selectedTab,
        onDestinationSelected: (index) =>
            setState(() => selectedTab = index),
        backgroundColor: Colors.white,
        indicatorColor: paleGreen,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'استكشف',
          ),
          NavigationDestination(
            icon: Icon(Icons.smart_display_outlined),
            selectedIcon: Icon(Icons.smart_display),
            label: 'Reels',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'المحفوظات',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }

  void _openCreatePost() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CreatePostSheet(onPublish: createPost),
    );
  }

  void _openComments(CampPost post) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CommentsSheet(
        post: post,
        onChanged: () => setState(() {}),
      ),
    );
  }

  void _openMessages() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MessagesScreen()),
    );
  }

  Future<void> _editProfile() async {
    final result = await Navigator.push<ProfileEditResult>(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileEditScreen(
          name: profileName,
          bio: profileBio,
          location: profileLocation,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        profileName = result.name;
        profileBio = result.bio;
        profileLocation = result.location;
      });
    }
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.posts,
    required this.stories,
    required this.onLike,
    required this.onSave,
    required this.onCreate,
    required this.onComments,
    required this.onProfile,
    required this.onMessages,
  });

  final List<CampPost> posts;
  final List<CampStory> stories;
  final ValueChanged<CampPost> onLike;
  final ValueChanged<CampPost> onSave;
  final VoidCallback onCreate;
  final ValueChanged<CampPost> onComments;
  final VoidCallback onProfile;
  final VoidCallback onMessages;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: [
                  const Icon(Icons.terrain, color: green, size: 31),
                  const SizedBox(width: 7),
                  const Text(
                    'Camplite',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                      color: darkGreen,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'الرسائل',
                    onPressed: onMessages,
                    icon: const Icon(Icons.send_outlined),
                  ),
                  IconButton(
                    tooltip: 'الإشعارات',
                    onPressed: () => _showInfo(
                      context,
                      'الإشعارات',
                      'سنربط إشعارات المتابعة والرسائل والتفاعلات لاحقاً.',
                    ),
                    icon: const Icon(Icons.notifications_none),
                  ),
                  IconButton(
                    tooltip: 'الملف الشخصي',
                    onPressed: onProfile,
                    icon: const Icon(Icons.account_circle_outlined),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 105,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 5,
                ),
                scrollDirection: Axis.horizontal,
                itemCount: stories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (context, index) {
                  final story = stories[index];
                  return GestureDetector(
                    onTap: () => _showInfo(
                      context,
                      story.name,
                      story.isMine
                          ? 'أضف قصتك لتشارك لحظاتك مع المجتمع.'
                          : 'ميزة القصص ستدعم الصور والفيديو بعد إضافة رفع الوسائط.',
                    ),
                    child: SizedBox(
                      width: 65,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: story.isMine
                                    ? Colors.grey.shade300
                                    : green,
                                width: 2,
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 27,
                              backgroundColor: story.color.withOpacity(.18),
                              child: Icon(
                                story.isMine ? Icons.add : Icons.person,
                                color: story.color,
                                size: 29,
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            story.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
              child: Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(21),
                  gradient: const LinearGradient(
                    colors: [darkGreen, green],
                  ),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'اكتشف جمال الجزائر',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'شارك مغامراتك واكتشف أماكن جديدة',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.forest,
                      color: Colors.white70,
                      size: 48,
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  const Text(
                    'منشورات المجتمع',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${posts.length} منشور',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (posts.isEmpty)
            const SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.photo_library_outlined,
                title: 'لا توجد منشورات بعد',
                message: 'كن أول من يشارك مغامرته!',
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => PostCard(
                  post: posts[index],
                  onLike: () => onLike(posts[index]),
                  onSave: () => onSave(posts[index]),
                  onComments: () => onComments(posts[index]),
                ),
                childCount: posts.length,
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 90)),
        ],
      ),
    );
  }
}

class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.onLike,
    required this.onSave,
    required this.onComments,
  });

  final CampPost post;
  final VoidCallback onLike;
  final VoidCallback onSave;
  final VoidCallback onComments;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 10),
      color: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(19),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            leading: const CircleAvatar(
              backgroundColor: paleGreen,
              child: Icon(Icons.person, color: green),
            ),
            title: Text(
              post.username,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            subtitle: Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: green,
                  size: 13,
                ),
                const SizedBox(width: 2),
                Expanded(
                  child: Text(
                    post.location,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'report') {
                  _showInfo(
                    context,
                    'الإبلاغ',
                    'سيتم تفعيل نظام الإبلاغ والمراجعة عند إعداد خدمات التطبيق.',
                  );
                }
                if (value == 'share') {
                  _showInfo(
                    context,
                    'مشاركة',
                    'مشاركة المنشورات ستضاف في مرحلة لاحقة.',
                  );
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'share',
                  child: Text('مشاركة'),
                ),
                PopupMenuItem(
                  value: 'report',
                  child: Text('الإبلاغ'),
                ),
              ],
            ),
          ),
          Container(
            height: 205,
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  post.color.withOpacity(.65),
                  darkGreen,
                ],
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  post.isVideo
                      ? Icons.play_circle_fill
                      : Icons.landscape,
                  color: Colors.white.withOpacity(.8),
                  size: post.isVideo ? 65 : 82,
                ),
                Positioned(
                  bottom: 10,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      post.isVideo ? 'فيديو تجريبي' : 'صورة تجريبية',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 11, 14, 2),
            child: Text(
              post.caption,
              style: const TextStyle(height: 1.5, fontSize: 13),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(5, 0, 5, 5),
            child: Row(
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: onLike,
                  icon: Icon(
                    post.isLiked
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: post.isLiked ? Colors.red : Colors.black87,
                  ),
                ),
                Text(
                  '${post.likes}',
                  style: const TextStyle(fontSize: 12),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: onComments,
                  icon: const Icon(Icons.mode_comment_outlined),
                ),
                Text(
                  '${post.comments}',
                  style: const TextStyle(fontSize: 12),
                ),
                const Spacer(),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: onSave,
                  icon: Icon(
                    post.isSaved
                        ? Icons.bookmark
                        : Icons.bookmark_border,
                    color: post.isSaved ? green : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, required this.onCreate});
  final VoidCallback onCreate;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final searchController = TextEditingController();
  String query = '';

  static const categories = <ExploreCategory>[
    ExploreCategory('الغابات', Icons.forest, 'غابات ومسارات طبيعية', Color(0xFF4F805B)),
    ExploreCategory('الشواطئ', Icons.beach_access, 'سواحل وأماكن استجمام', Color(0xFF4E9BAA)),
    ExploreCategory('الجبال', Icons.landscape, 'قمم ومسارات جبلية', Color(0xFF8A806D)),
    ExploreCategory('الأكواخ', Icons.cabin, 'إقامة وسط الطبيعة', Color(0xFFB17A4D)),
  ];

  static const places = <Destination>[
    Destination('غابة أكفادو', 'بجاية', 'الغابات', Icons.forest, 'غابة جبلية معروفة بطبيعتها الخضراء ومساراتها.'),
    Destination('غابة الشريعة', 'البليدة', 'الغابات', Icons.park, 'وجهة طبيعية جبلية مناسبة لمحبي الهواء الطلق.'),
    Destination('جبال جرجرة', 'تيزي وزو', 'الجبال', Icons.terrain, 'سلسلة جبلية ومناظر طبيعية مميزة.'),
    Destination('طاسيلي ناجر', 'إليزي', 'الجبال', Icons.landscape, 'مناظر صحراوية وتشكيلات صخرية فريدة.'),
    Destination('زيامة منصورية', 'جيجل', 'الشواطئ', Icons.beach_access, 'منطقة ساحلية ذات خلجان ومناظر بحرية.'),
    Destination('شاطئ القالة', 'الطارف', 'الشواطئ', Icons.waves, 'ساحل جميل في شرق الجزائر.'),
    Destination('أكواخ جبلية', 'تيكجدة، البويرة', 'الأكواخ', Icons.cabin, 'ابحث عن خيارات الإقامة المتاحة محلياً قبل الزيارة.'),
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = places.where((p) =>
      ('${p.name} ${p.wilaya} ${p.category}').contains(query.trim())
    ).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
        children: [
          const Text('استكشف الجزائر', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: darkGreen)),
          const SizedBox(height: 5),
          const Text('اكتشف وجهتك القادمة للمغامرة', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 15),
          TextField(
            controller: searchController,
            onChanged: (value) => setState(() => query = value),
            decoration: const InputDecoration(
              hintText: 'ابحث عن مكان أو ولاية...',
              prefixIcon: Icon(Icons.search, color: green),
            ),
          ),
          const SizedBox(height: 20),
          const Text('التصنيفات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 11,
              crossAxisSpacing: 11,
              childAspectRatio: 1.38,
            ),
            itemBuilder: (context, index) {
              final item = categories[index];
              return InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CategoryPlacesScreen(
                      category: item.title,
                      places: places.where((p) => p.category == item.title).toList(),
                    ),
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: item.color.withOpacity(.12),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: item.color.withOpacity(.22)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(item.icon, color: item.color, size: 32),
                      const SizedBox(height: 7),
                      Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                      Text(item.subtitle, style: const TextStyle(color: Colors.grey, fontSize: 10)),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 22),
          Text(query.isEmpty ? 'وجهات مقترحة' : 'نتائج البحث', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 7),
          if (filtered.isEmpty)
            const EmptyState(icon: Icons.search_off, title: 'لا توجد نتائج', message: 'جرّب كلمة بحث أخرى.')
          else
            ...filtered.map((place) => DestinationTile(place: place)),
        ],
      ),
    );
  }
}

class ExploreCategory {
  const ExploreCategory(this.title, this.icon, this.subtitle, this.color);
  final String title;
  final IconData icon;
  final String subtitle;
  final Color color;
}

class Destination {
  const Destination(this.name, this.wilaya, this.category, this.icon, this.description);
  final String name;
  final String wilaya;
  final String category;
  final IconData icon;
  final String description;
}

Future<void> openGoogleMaps(
  BuildContext context,
  Destination place,
) async {
  final query = '${place.name}, ${place.wilaya}, Algeria';

  final uri = Uri.https(
    'www.google.com',
    '/maps/search/',
    {
      'api': '1',
      'query': query,
    },
  );

  try {
    final opened = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر فتح Google Maps')),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('حدث خطأ أثناء فتح الخريطة')),
      );
    }
  }
}

class DestinationTile extends StatelessWidget {
  const DestinationTile({super.key, required this.place});
  final Destination place;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: paleGreen,
          child: Icon(place.icon, color: green),
        ),
        title: Text(place.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${place.wilaya} • ${place.category}'),
        trailing: const Icon(Icons.chevron_left),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DestinationDetailsScreen(place: place),
          ),
        ),
      ),
    );
  }
}

class CategoryPlacesScreen extends StatelessWidget {
  const CategoryPlacesScreen({
    super.key,
    required this.category,
    required this.places,
  });

  final String category;
  final List<Destination> places;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(category)),
    body: ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Text('أماكن $category في الجزائر', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        const SizedBox(height: 10),
        if (places.isEmpty)
          const EmptyState(
            icon: Icons.place_outlined,
            title: 'لا توجد أماكن حالياً',
            message: 'ستضاف وجهات جديدة لاحقاً.',
          ),
        ...places.map((place) => DestinationTile(place: place)),
      ],
    ),
  );
}

class DestinationDetailsScreen extends StatelessWidget {
  const DestinationDetailsScreen({super.key, required this.place});
  final Destination place;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(place.name)),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          height: 220,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(colors: [Color(0xFF9AB69A), darkGreen]),
          ),
          child: Icon(place.icon, color: Colors.white, size: 85),
        ),
        const SizedBox(height: 18),
        Text(place.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        Text(place.wilaya, style: const TextStyle(color: green, fontWeight: FontWeight.w600)),
        const SizedBox(height: 14),
        Text(place.description, style: const TextStyle(height: 1.6)),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: () => openGoogleMaps(context, place),
          icon: const Icon(Icons.map_outlined),
          label: const Text('عرض الموقع على الخريطة'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _showInfo(
            context,
            'معلومات الزيارة',
            'تحقق من حالة الطقس، أوقات الزيارة، وإرشادات السلامة من الجهات المحلية قبل الانطلاق.',
          ),
          icon: const Icon(Icons.info_outline),
          label: const Text('نصائح ومعلومات الزيارة'),
        ),
      ],
    ),
  );
}

class ReelsScreen extends StatefulWidget {
  ReelsScreen({super.key});

  @override
  State<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends State<ReelsScreen> {
  int current = 0;
  final liked = <int>{};

  final clips = const [
    ('مغامرة في غابات الجزائر', 'مغامر الجزائر', 'غابة أكفادو، بجاية', Color(0xFF547E5E)),
    ('غروب الشمس على شاطئ جيجل', 'رحّالة', 'زيامة منصورية، جيجل', Color(0xFF548F9B)),
    ('التخييم بين الجبال', 'يوميات التخييم', 'تيكجدة، البويرة', Color(0xFF83765E)),
  ];

  @override
  Widget build(BuildContext context) => SafeArea(
    child: PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: clips.length,
      onPageChanged: (value) => setState(() => current = value),
      itemBuilder: (context, index) {
        final clip = clips[index];
        final isLiked = liked.contains(index);

        return Container(
          margin: const EdgeInsets.fromLTRB(10, 8, 10, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [clip.$4, darkGreen],
            ),
          ),
          child: Stack(
            children: [
              const Center(
                child: Icon(Icons.play_circle_fill, color: Colors.white70, size: 82),
              ),
              Positioned(
                top: 18,
                right: 18,
                child: Text(
                  'Reels',
                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
              Positioned(
                right: 17,
                left: 78,
                bottom: 25,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(clip.$2, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 5),
                    Text(clip.$1, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 5),
                    Text('📍 ${clip.$3}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    const SizedBox(height: 8),
                    const Text(
                      'معاينة فيديو — سيتم تشغيل المقاطع الحقيقية بعد إضافة خدمة الفيديو.',
                      style: TextStyle(color: Colors.white70, fontSize: 10),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 10,
                bottom: 30,
                child: Column(
                  children: [
                    IconButton(
                      onPressed: () => setState(
                        () => isLiked ? liked.remove(index) : liked.add(index),
                      ),
                      icon: Icon(
                        isLiked ? Icons.favorite : Icons.favorite_border,
                        color: isLiked ? Colors.redAccent : Colors.white,
                        size: 30,
                      ),
                    ),
                    const Text('إعجاب', style: TextStyle(color: Colors.white, fontSize: 10)),
                    const SizedBox(height: 12),
                    IconButton(
                      onPressed: () => _showInfo(
                        context,
                        'التعليقات',
                        'ستضاف التعليقات الحقيقية عند ربط Firebase.',
                      ),
                      icon: const Icon(Icons.mode_comment_outlined, color: Colors.white, size: 28),
                    ),
                    const Text('تعليق', style: TextStyle(color: Colors.white, fontSize: 10)),
                    const SizedBox(height: 12),
                    IconButton(
                      onPressed: () => _showInfo(
                        context,
                        'مشاركة',
                        'ستضاف مشاركة الفيديو لاحقاً.',
                      ),
                      icon: const Icon(Icons.share_outlined, color: Colors.white, size: 28),
                    ),
                    const Text('مشاركة', style: TextStyle(color: Colors.white, fontSize: 10)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

class SavedScreen extends StatelessWidget {
  const SavedScreen({
    super.key,
    required this.posts,
    required this.onSave,
    required this.onLike,
  });

  final List<CampPost> posts;
  final ValueChanged<CampPost> onSave;
  final ValueChanged<CampPost> onLike;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(
      padding: const EdgeInsets.fromLTRB(14, 15, 14, 80),
      children: [
        const Text('المحفوظات', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        if (posts.isEmpty)
          const EmptyState(
            icon: Icons.bookmark_border,
            title: 'لا توجد منشورات محفوظة',
            message: 'اضغط علامة الحفظ في أي منشور لإضافته هنا.',
          )
        else
          ...posts.map(
            (p) => PostCard(
              post: p,
              onLike: () => onLike(p),
              onSave: () => onSave(p),
              onComments: () => _showInfo(
                context,
                'التعليقات',
                'افتح المنشور من الرئيسية لعرض التعليقات.',
              ),
            ),
          ),
      ],
    ),
  );
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.name,
    required this.bio,
    required this.location,
    required this.posts,
    required this.onEdit,
    required this.onLike,
    required this.onSave,
    required this.onComments,
  });

  final String name;
  final String bio;
  final String location;
  final List<CampPost> posts;
  final VoidCallback onEdit;
  final ValueChanged<CampPost> onLike;
  final ValueChanged<CampPost> onSave;
  final ValueChanged<CampPost> onComments;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Row(
                children: [
                  const Text('الملف الشخصي', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
                  const Spacer(),
                  IconButton(onPressed: onEdit, icon: const Icon(Icons.edit_outlined)),
                  IconButton(
                    onPressed: () => _showInfo(
                      context,
                      'الإعدادات',
                      'ستضاف إعدادات الحساب والخصوصية لاحقاً.',
                    ),
                    icon: const Icon(Icons.menu),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Container(
                height: 145,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(colors: [darkGreen, green]),
                ),
                child: const Center(
                  child: Icon(Icons.landscape, color: Colors.white54, size: 76),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Transform.translate(
                offset: const Offset(0, -35),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const CircleAvatar(
                      radius: 43,
                      backgroundColor: Colors.white,
                      child: CircleAvatar(
                        radius: 38,
                        backgroundColor: paleGreen,
                        child: Icon(Icons.person, color: green, size: 48),
                      ),
                    ),
                    const Spacer(),
                    OutlinedButton(
                      onPressed: onEdit,
                      child: const Text('تعديل الملف'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Transform.translate(
                offset: const Offset(0, -25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
                    Text(bio, style: const TextStyle(height: 1.5)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, color: green, size: 15),
                        Text(location, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 17),
                    Row(
                      children: [
                        _ProfileStat(value: '${posts.length}', label: 'منشور'),
                        const _ProfileStat(value: '0', label: 'متابع'),
                        const _ProfileStat(value: '0', label: 'يتابع'),
                        const _ProfileStat(value: '0', label: 'إعجاب'),
                      ],
                    ),
                    const SizedBox(height: 17),
                    const Divider(),
                    const Row(
                      children: [
                        Icon(Icons.grid_on, color: green),
                        SizedBox(width: 8),
                        Text('المنشورات', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (posts.isEmpty)
            const SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.photo_library_outlined,
                title: 'لا توجد منشورات',
                message: 'عندما تنشر صورك ومغامراتك ستظهر هنا.',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final post = posts[index];
                    return InkWell(
                      onTap: () => showDialog<void>(
                        context: context,
                        builder: (_) => Dialog(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: PostCard(
                              post: post,
                              onLike: () => onLike(post),
                              onSave: () => onSave(post),
                              onComments: () => onComments(post),
                            ),
                          ),
                        ),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: LinearGradient(
                            colors: [post.color, darkGreen],
                          ),
                        ),
                        child: Icon(
                          post.isVideo ? Icons.play_arrow : Icons.landscape,
                          color: Colors.white,
                          size: 42,
                        ),
                      ),
                    );
                  },
                  childCount: posts.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 5,
                  mainAxisSpacing: 5,
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 90)),
        ],
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: darkGreen,
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    ),
  );
}

class ProfileEditResult {
  const ProfileEditResult(this.name, this.bio, this.location);
  final String name;
  final String bio;
  final String location;
}

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({
    super.key,
    required this.name,
    required this.bio,
    required this.location,
  });

  final String name;
  final String bio;
  final String location;

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  late final TextEditingController nameController;
  late final TextEditingController bioController;
  late final TextEditingController locationController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.name);
    bioController = TextEditingController(text: widget.bio);
    locationController = TextEditingController(text: widget.location);
  }

  @override
  void dispose() {
    nameController.dispose();
    bioController.dispose();
    locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('تعديل الملف الشخصي')),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Center(
          child: CircleAvatar(
            radius: 43,
            backgroundColor: paleGreen,
            child: Icon(Icons.person, color: green, size: 48),
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'الاسم',
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: bioController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'الوصف الشخصي',
            prefixIcon: Icon(Icons.description_outlined),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: locationController,
          decoration: const InputDecoration(
            labelText: 'الموقع',
            prefixIcon: Icon(Icons.location_on_outlined),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () {
            if (nameController.text.trim().isEmpty) {
              _showInfo(context, 'تنبيه', 'يرجى كتابة الاسم أولاً.');
              return;
            }

            Navigator.pop(
              context,
              ProfileEditResult(
                nameController.text.trim(),
                bioController.text.trim(),
                locationController.text.trim(),
              ),
            );
          },
          child: const Text('حفظ التغييرات'),
        ),
      ],
    ),
  );
}

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  static const people = [
    'مغامر الجزائر',
    'رحّالة',
    'محبو التخييم',
    'سارة الطبيعة',
    'ياسين',
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('الرسائل'),
      actions: [
        IconButton(
          onPressed: () => _showInfo(
            context,
            'رسالة جديدة',
            'ستضاف قائمة المستخدمين بعد إعداد الحسابات.',
          ),
          icon: const Icon(Icons.edit_outlined),
        ),
      ],
    ),
    body: ListView(
      children: [
        Padding(
          padding: const EdgeInsets.all(14),
          child: TextField(
            onChanged: (_) {},
            decoration: const InputDecoration(
              hintText: 'ابحث في المحادثات',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        for (final person in people)
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: paleGreen,
              child: Icon(Icons.person, color: green),
            ),
            title: Text(person, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('ابدأ محادثة جديدة'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ConversationScreen(person: person),
              ),
            ),
          ),
      ],
    ),
  );
}

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key, required this.person});
  final String person;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final controller = TextEditingController();
  final messages = <String>[];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void send() {
    final text = controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add(text);
      controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.person)),
    body: Column(
      children: [
        Expanded(
          child: messages.isEmpty
              ? const EmptyState(
                  icon: Icons.chat_bubble_outline,
                  title: 'ابدأ المحادثة',
                  message: 'اكتب أول رسالة هنا. الرسائل الحالية تجريبية على هذا الجهاز.',
                )
              : ListView(
                  padding: const EdgeInsets.all(14),
                  children: messages.map((message) => Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: paleGreen,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(message),
                    ),
                  )).toList(),
                ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    onSubmitted: (_) => send(),
                    decoration: const InputDecoration(hintText: 'اكتب رسالة...'),
                  ),
                ),
                const SizedBox(width: 7),
                CircleAvatar(
                  backgroundColor: green,
                  child: IconButton(
                    onPressed: send,
                    icon: const Icon(Icons.send, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class CreatePostSheet extends StatefulWidget {
  const CreatePostSheet({super.key, required this.onPublish});
  final void Function(String caption, String location, bool isVideo) onPublish;

  @override
  State<CreatePostSheet> createState() => _CreatePostSheetState();
}

class _CreatePostSheetState extends State<CreatePostSheet> {
  final captionController = TextEditingController();
  final locationController = TextEditingController();
  bool isVideo = false;

  @override
  void dispose() {
    captionController.dispose();
    locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
    child: Container(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 22),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'إنشاء منشور جديد',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 13),
            Container(
              height: 105,
              decoration: BoxDecoration(
                color: paleGreen,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isVideo
                        ? Icons.video_library_outlined
                        : Icons.add_photo_alternate_outlined,
                    color: green,
                    size: 32,
                  ),
                  const SizedBox(height: 5),
                  const Text('منطقة إضافة الصورة أو الفيديو'),
                  const Text(
                    'سيتم تفعيل اختيار الوسائط بعد إضافة الحزم المطلوبة',
                    style: TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  label: Text('صورة'),
                  icon: Icon(Icons.image_outlined),
                ),
                ButtonSegment(
                  value: true,
                  label: Text('فيديو'),
                  icon: Icon(Icons.videocam_outlined),
                ),
              ],
              selected: {isVideo},
              onSelectionChanged: (value) =>
                  setState(() => isVideo = value.first),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: captionController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'اكتب وصفاً لمغامرتك...',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: locationController,
              decoration: const InputDecoration(
                hintText: 'الموقع أو الولاية',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () {
                if (captionController.text.trim().isEmpty) {
                  _showInfo(context, 'المنشور فارغ', 'اكتب وصفاً قبل النشر.');
                  return;
                }

                widget.onPublish(
                  captionController.text,
                  locationController.text,
                  isVideo,
                );
                Navigator.pop(context);
              },
              child: const Text('نشر'),
            ),
          ],
        ),
      ),
    ),
  );
}

class CommentsSheet extends StatefulWidget {
  const CommentsSheet({
    super.key,
    required this.post,
    required this.onChanged,
  });

  final CampPost post;
  final VoidCallback onChanged;

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  final controller = TextEditingController();
  final comments = <String>[];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
    child: Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * .72,
      ),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 15),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const Text(
            'التعليقات',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: comments.isEmpty
                ? const Center(
                    child: Text(
                      'كن أول من يعلّق على هذا المنشور',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView(
                    children: comments.map((comment) => ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: paleGreen,
                        child: Icon(Icons.person, color: green),
                      ),
                      title: const Text('مستخدم Camplite'),
                      subtitle: Text(comment),
                    )).toList(),
                  ),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  decoration: const InputDecoration(hintText: 'اكتب تعليقاً...'),
                ),
              ),
              IconButton(
                onPressed: () {
                  if (controller.text.trim().isEmpty) return;

                  setState(() {
                    comments.add(controller.text.trim());
                    widget.post.comments++;
                    controller.clear();
                  });

                  widget.onChanged();
                },
                icon: const Icon(Icons.send, color: green),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 20),
    child: Column(
      children: [
        Icon(icon, size: 55, color: Colors.grey.shade400),
        const SizedBox(height: 12),
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        const SizedBox(height: 5),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.grey, height: 1.4),
        ),
      ],
    ),
  );
}

void _showInfo(BuildContext context, String title, String message) {
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('حسناً'),
        ),
      ],
    ),
  );
}
