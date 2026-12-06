import 'package:flutter/material.dart';

void main() => runApp(const CampliteApp());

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
      home: const CampliteShell(),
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
    setState(() {
      post.isSaved = !post.isSaved;
    });
  }

  void createPost(String caption, String location, bool video) {
    if (caption.trim().isEmpty) return;

    setState(() {
      posts.insert(
        0,
        CampPost(
          id: nextPostId++,
          username: profileName,
          location: location.trim().isEmpty
              ? profileLocation
              : location.trim(),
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
        onCreate: _openCreatePost,
        onComments: _openComments,
        onProfile: () => setState(() => selectedTab = 4),
        onMessages: _openMessages,
      ),
      ExploreScreen(onCreate: _openCreatePost),
      const ReelsScreen(),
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
      body: IndexedStack(
        index: selectedTab,
        children: pages,
      ),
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
        onDestinationSelected: (index) {
          setState(() => selectedTab = index);
        },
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
      builder: (_) => CreatePostSheet(
        onPublish: createPost,
      ),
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
      MaterialPageRoute(
        builder: (_) => const MessagesScreen(),
      ),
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

    if (!mounted) return;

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
          const SliverToBoxAdapter(
            child: SizedBox(height: 90),
          ),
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
                } else if (value == 'share') {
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
          GestureDetector(
            onDoubleTap: onLike,
            child: Container(
              height: 235,
              width: double.infinity,
              color: post.color,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    post.isVideo
                        ? Icons.play_circle_fill
                        : Icons.landscape,
                    color: Colors.white.withOpacity(.65),
                    size: 85,
                  ),
                  Positioned(
                    bottom: 12,
                    right: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(.25),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        post.isVideo
                            ? 'فيديو • Reels'
                            : 'Camplite • الطبيعة',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 7, 12, 0),
            child: Row(
              children: [
                IconButton(
                  onPressed: onLike,
                  icon: Icon(
                    post.isLiked
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: post.isLiked ? Colors.red : darkGreen,
                  ),
                ),
                Text(
                  '${post.likes}',
                  style: const TextStyle(fontSize: 12),
                ),
                IconButton(
                  onPressed: onComments,
                  icon: const Icon(
                    Icons.mode_comment_outlined,
                    color: darkGreen,
                  ),
                ),
                Text(
                  '${post.comments}',
                  style: const TextStyle(fontSize: 12),
                ),
                IconButton(
                  onPressed: () => _showInfo(
                    context,
                    'مشاركة المنشور',
                    'ستتم إضافة المشاركة الخارجية قريباً.',
                  ),
                  icon: const Icon(
                    Icons.share_outlined,
                    color: darkGreen,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: onSave,
                  icon: Icon(
                    post.isSaved
                        ? Icons.bookmark
                        : Icons.bookmark_border,
                    color: post.isSaved ? green : darkGreen,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 0, 15, 15),
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  color: darkGreen,
                  fontSize: 13,
                  height: 1.5,
                ),
                children: [
                  TextSpan(
                    text: '${post.username}  ',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(text: post.caption),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key, required this.onCreate});

  final VoidCallback onCreate;

  static const places = [
    ('جبال جرجرة', 'تيزي وزو', Icons.terrain, Color(0xFF668B72)),
    ('غابة أكفادو', 'بجاية', Icons.forest, Color(0xFF527A60)),
    ('شاطئ زيامة', 'جيجل', Icons.beach_access, Color(0xFF69A5B2)),
    ('طاسيلي ناجر', 'إليزي', Icons.landscape, Color(0xFFB88B5C)),
    ('غابات الشريعة', 'البليدة', Icons.park, Color(0xFF76946D)),
    ('الصحراء الكبرى', 'جنوب الجزائر', Icons.wb_sunny, Color(0xFFC69A65)),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          const SliverAppBar(
            pinned: true,
            title: Text(
              'اكتشف أماكن جديدة',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'ابحث عن مكان أو وجهة...',
                  prefixIcon: const Icon(
                    Icons.search,
                    color: green,
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.tune),
                    onPressed: () => _showInfo(
                      context,
                      'تصفية الأماكن',
                      'ستضاف فلاتر حسب الولاية ونوع الرحلة لاحقاً.',
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 13),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final place = places[index];

                  return GestureDetector(
                    onTap: () => _showInfo(
                      context,
                      place.$1,
                      'اكتشف ${place.$1} في ${place.$2}. يمكنك مشاركة تجربتك من زر إنشاء منشور.',
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: place.$4,
                        borderRadius: BorderRadius.circular(19),
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: Icon(
                              place.$3,
                              color: Colors.white.withOpacity(.65),
                              size: 65,
                            ),
                          ),
                          Positioned(
                            right: 11,
                            bottom: 12,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  place.$1,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  place.$2,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                childCount: places.length,
              ),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.05,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: OutlinedButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.add_a_photo_outlined),
                label: const Text('شارك مغامرتك'),
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: 90),
          ),
        ],
      ),
    );
  }
}

class ReelsScreen extends StatelessWidget {
  const ReelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reels = [
      (
        'مغامرات الجبال',
        'رحلة بين القمم الخضراء',
        const Color(0xFF557C62)
      ),
      (
        'سحر الصحراء',
        'هدوء الرمال تحت النجوم',
        const Color(0xFFB18A5E)
      ),
      (
        'البحر والطبيعة',
        'صوت الأمواج والهواء النقي',
        const Color(0xFF538C9B)
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      body: PageView.builder(
        scrollDirection: Axis.vertical,
        itemCount: reels.length,
        itemBuilder: (context, index) {
          final reel = reels[index];

          return Container(
            color: reel.$3,
            child: Stack(
              children: [
                Center(
                  child: Icon(
                    Icons.play_circle_outline,
                    size: 90,
                    color: Colors.white.withOpacity(.7),
                  ),
                ),
                Positioned(
                  bottom: 35,
                  right: 20,
                  left: 85,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reel.$1,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        reel.$2,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        '🎵 موسيقى Camplite',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 40,
                  left: 14,
                  child: Column(
                    children: [
                      IconButton(
                        onPressed: () => _showInfo(
                          context,
                          'إعجاب',
                          'تمت إضافة التفاعل إلى الواجهة.',
                        ),
                        icon: const Icon(
                          Icons.favorite_border,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      const Text(
                        'إعجاب',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 15),
                      IconButton(
                        onPressed: () => _showInfo(
                          context,
                          'التعليقات',
                          'ستضاف التعليقات الحقيقية مع قاعدة البيانات.',
                        ),
                        icon: const Icon(
                          Icons.comment_outlined,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const Text(
                        'تعليق',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 15),
                      IconButton(
                        onPressed: () => _showInfo(
                          context,
                          'مشاركة',
                          'ستضاف مشاركة الفيديو لاحقاً.',
                        ),
                        icon: const Icon(
                          Icons.share_outlined,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const Text(
                        'مشاركة',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 45,
                  right: 17,
                  child: Text(
                    'Camplite',
                    style: TextStyle(
                      color: Colors.white.withOpacity(.9),
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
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
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          const SliverAppBar(
            pinned: true,
            title: Text('المنشورات المحفوظة'),
          ),
          if (posts.isEmpty)
            const SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.bookmark_border,
                title: 'لا توجد محفوظات',
                message: 'احفظ المنشورات التي تعجبك لتجدها هنا.',
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => PostCard(
                  post: posts[index],
                  onLike: () => onLike(posts[index]),
                  onSave: () => onSave(posts[index]),
                  onComments: () => _showInfo(
                    context,
                    'التعليقات',
                    'افتح المنشور من الصفحة الرئيسية لإضافة تعليق.',
                  ),
                ),
                childCount: posts.length,
              ),
            ),
          const SliverToBoxAdapter(
            child: SizedBox(height: 90),
          ),
        ],
      ),
    );
  }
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
          SliverAppBar(
            pinned: true,
            title: const Text('الملف الشخصي'),
            actions: [
              IconButton(
                onPressed: () => _showInfo(
                  context,
                  'الإعدادات',
                  'سيتم إضافة إعدادات الحساب والخصوصية.',
                ),
                icon: const Icon(Icons.settings_outlined),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 15, 20, 12),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 43,
                    backgroundColor: paleGreen,
                    child: Icon(
                      Icons.person,
                      color: green,
                      size: 48,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    bio,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: green,
                        size: 16,
                      ),
                      Text(
                        location,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _ProfileStat(
                        value: '${posts.length}',
                        label: 'منشور',
                      ),
                      const _ProfileStat(
                        value: '0',
                        label: 'متابع',
                      ),
                      const _ProfileStat(
                        value: '0',
                        label: 'يتابع',
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('تعديل الملف الشخصي'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(15),
              child: Text(
                'منشوراتي',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          if (posts.isEmpty)
            const SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.photo_library_outlined,
                title: 'لا توجد منشورات',
                message: 'ابدأ بمشاركة مغامراتك مع المجتمع.',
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
          const SliverToBoxAdapter(
            child: SizedBox(height: 90),
          ),
        ],
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: darkGreen,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }
}

class ProfileEditResult {
  const ProfileEditResult(
    this.name,
    this.bio,
    this.location,
  );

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
  State<ProfileEditScreen> createState() =>
      _ProfileEditScreenState();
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
    locationController = TextEditingController(
      text: widget.location,
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    bioController.dispose();
    locationController.dispose();
    super.dispose();
  }

  void save() {
    final name = nameController.text.trim();

    if (name.isEmpty) {
      _showInfo(context, 'تنبيه', 'يرجى إدخال اسمك.');
      return;
    }

    Navigator.pop(
      context,
      ProfileEditResult(
        name,
        bioController.text.trim(),
        locationController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تعديل الملف الشخصي'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const CircleAvatar(
            radius: 43,
            backgroundColor: paleGreen,
            child: Icon(
              Icons.person,
              color: green,
              size: 48,
            ),
          ),
          const SizedBox(height: 25),
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'الاسم',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 13),
          TextField(
            controller: bioController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'نبذة عنك',
              prefixIcon: Icon(Icons.edit_note),
            ),
          ),
          const SizedBox(height: 13),
          TextField(
            controller: locationController,
            decoration: const InputDecoration(
              labelText: 'الموقع',
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
          ),
          const SizedBox(height: 25),
          FilledButton(
            onPressed: save,
            child: const Text('حفظ التغييرات'),
          ),
        ],
      ),
    );
  }
}
class CreatePostSheet extends StatefulWidget {
  const CreatePostSheet({
    super.key,
    required this.onPublish,
  });

  final Function(String caption, String location, bool video) onPublish;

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

  void publish() {
    if (captionController.text.trim().isEmpty) {
      _showInfo(
        context,
        'تنبيه',
        'اكتب وصفاً للمنشور أولاً.',
      );
      return;
    }

    widget.onPublish(
      captionController.text,
      locationController.text,
      isVideo,
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 25),
        decoration: const BoxDecoration(
          color: pageBg,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(25),
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'إنشاء منشور جديد',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: captionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'شارك مغامرتك مع مجتمع Camplite...',
                  prefixIcon: Icon(
                    Icons.edit_note,
                    color: green,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: locationController,
                decoration: const InputDecoration(
                  hintText: 'أين التقطت هذه المغامرة؟',
                  prefixIcon: Icon(
                    Icons.location_on_outlined,
                    color: green,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: isVideo,
                  activeColor: green,
                  title: const Text('منشور فيديو / Reels'),
                  secondary: const Icon(
                    Icons.videocam_outlined,
                    color: green,
                  ),
                  onChanged: (value) {
                    setState(() => isVideo = value);
                  },
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: paleGreen,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: green,
                    ),
                    SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'إضافة الصور والفيديوهات من الهاتف وربطها بالتخزين السحابي ستتم في مرحلة لاحقة.',
                        style: TextStyle(
                          fontSize: 12,
                          color: darkGreen,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: publish,
                  icon: const Icon(Icons.publish),
                  label: const Text('نشر'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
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
  final commentController = TextEditingController();

  final List<String> commentsList = [];

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  void addComment() {
    final text = commentController.text.trim();

    if (text.isEmpty) return;

    setState(() {
      commentsList.add(text);
      widget.post.comments++;
      commentController.clear();
    });

    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * .72,
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
      decoration: const BoxDecoration(
        color: pageBg,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade400,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'التعليقات',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
          const Divider(height: 25),
          Expanded(
            child: commentsList.isEmpty
                ? const EmptyState(
                    icon: Icons.mode_comment_outlined,
                    title: 'لا توجد تعليقات بعد',
                    message: 'كن أول من يعلق على هذا المنشور.',
                  )
                : ListView.builder(
                    itemCount: commentsList.length,
                    itemBuilder: (context, index) {
                      return Card(
                        color: Colors.white,
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: paleGreen,
                            child: Icon(
                              Icons.person,
                              color: green,
                            ),
                          ),
                          title: const Text(
                            'مستخدم Camplite',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          subtitle: Text(commentsList[index]),
                        ),
                      );
                    },
                  ),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: commentController,
                  decoration: const InputDecoration(
                    hintText: 'اكتب تعليقاً...',
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: green,
                  foregroundColor: Colors.white,
                ),
                onPressed: addComment,
                icon: const Icon(Icons.send),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  final List<String> users = const [
    'سارة',
    'ياسين',
    'رحّالة',
    'مريم',
    'أمين',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'الرسائل',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView.separated(
        itemCount: users.length,
        separatorBuilder: (_, __) => const Divider(
          height: 1,
          indent: 75,
        ),
        itemBuilder: (context, index) {
          final user = users[index];

          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 6,
            ),
            leading: const CircleAvatar(
              radius: 26,
              backgroundColor: paleGreen,
              child: Icon(
                Icons.person,
                color: green,
                size: 29,
              ),
            ),
            title: Text(
              user,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: const Text('ابدأ محادثة جديدة'),
            trailing: const Icon(
              Icons.chat_bubble_outline,
              color: green,
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ConversationScreen(
                    username: user,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({
    super.key,
    required this.username,
  });

  final String username;

  @override
  State<ConversationScreen> createState() =>
      _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final messageController = TextEditingController();

  final List<String> messages = [];

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  void sendMessage() {
    final text = messageController.text.trim();

    if (text.isEmpty) return;

    setState(() {
      messages.add(text);
      messageController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const CircleAvatar(
              radius: 19,
              backgroundColor: paleGreen,
              child: Icon(
                Icons.person,
                color: green,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              widget.username,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'معلومات المحادثة',
            onPressed: () => _showInfo(
              context,
              'المحادثة',
              'الحظر والخصوصية وإعدادات المحادثة ستضاف عند ربط نظام الرسائل.',
            ),
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? const EmptyState(
                    icon: Icons.chat_outlined,
                    title: 'ابدأ المحادثة',
                    message: 'أرسل أول رسالة إلى هذا المستخدم.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(15),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          constraints: BoxConstraints(
                            maxWidth:
                                MediaQuery.of(context).size.width * .78,
                          ),
                          decoration: BoxDecoration(
                            color: green,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            messages[index],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              color: Colors.white,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => _showInfo(
                      context,
                      'المرفقات',
                      'إرسال الصور والفيديو والموقع والرسائل الصوتية يحتاج إلى ربط خدمات الوسائط.',
                    ),
                    icon: const Icon(
                      Icons.add_circle_outline,
                      color: green,
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => sendMessage(),
                      decoration: const InputDecoration(
                        hintText: 'اكتب رسالة...',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: green,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: sendMessage,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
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
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 25,
        vertical: 45,
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 55,
              color: green.withOpacity(.65),
            ),
            const SizedBox(height: 13),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: darkGreen,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _showInfo(
  BuildContext context,
  String title,
  String message,
) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'حسناً',
              style: TextStyle(color: green),
            ),
          ),
        ],
      );
    },
  );
}
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const CircleAvatar(
                      radius: 43,
                      backgroundColor: Colors.white,
                      child: CircleAvatar(radius: 38, backgroundColor: paleGreen, child: Icon(Icons.person, color: green, size: 48)),
                    ),
                    const Spacer(),
                    OutlinedButton(onPressed: onEdit, child: const Text('تعديل الملف')),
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
                    Row(children: [const Icon(Icons.location_on_outlined, color: green, size: 15), Text(location, style: const TextStyle(color: Colors.grey, fontSize: 12))]),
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
            const SliverToBoxAdapter(child: EmptyState(icon: Icons.photo_library_outlined, title: 'لا توجد منشورات', message: 'عندما تنشر صورك ومغامراتك ستظهر هنا.'))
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
                        builder: (_) => Dialog(child: Padding(padding: const EdgeInsets.all(12), child: PostCard(post: post, onLike: () => onLike(post), onSave: () => onSave(post), onComments: () => onComments(post)))),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: LinearGradient(colors: [post.color, darkGreen]),
                        ),
                        child: Icon(post.isVideo ? Icons.play_arrow : Icons.landscape, color: Colors.white, size: 42),
                      ),
                    );
                  },
                  childCount: posts.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 5, mainAxisSpacing: 5),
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
        Text(value, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: darkGreen)),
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
  const ProfileEditScreen({super.key, required this.name, required this.bio, required this.location});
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
        const Center(child: CircleAvatar(radius: 43, backgroundColor: paleGreen, child: Icon(Icons.person, color: green, size: 48))),
        const SizedBox(height: 20),
        TextField(controller: nameController, decoration: const InputDecoration(labelText: 'الاسم', prefixIcon: Icon(Icons.person_outline))),
        const SizedBox(height: 12),
        TextField(controller: bioController, maxLines: 3, decoration: const InputDecoration(labelText: 'الوصف الشخصي', prefixIcon: Icon(Icons.description_outlined))),
        const SizedBox(height: 12),
        TextField(controller: locationController, decoration: const InputDecoration(labelText: 'الموقع', prefixIcon: Icon(Icons.location_on_outlined))),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () {
            if (nameController.text.trim().isEmpty) {
              _showInfo(context, 'تنبيه', 'يرجى كتابة الاسم أولاً.');
              return;
            }
            Navigator.pop(context, ProfileEditResult(nameController.text.trim(), bioController.text.trim(), locationController.text.trim()));
          },
          child: const Text('حفظ التغييرات'),
        ),
      ],
    ),
  );
}

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  static const people = ['مغامر الجزائر', 'رحّالة', 'محبو التخييم', 'سارة الطبيعة', 'ياسين'];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('الرسائل'), actions: [IconButton(onPressed: () => _showInfo(context, 'رسالة جديدة', 'ستضاف قائمة المستخدمين بعد إعداد الحسابات.'), icon: const Icon(Icons.edit_outlined))]),
    body: ListView(
      children: [
        Padding(
          padding: const EdgeInsets.all(14),
          child: TextField(
            onChanged: (_) {},
            decoration: const InputDecoration(hintText: 'ابحث في المحادثات', prefixIcon: Icon(Icons.search)),
          ),
        ),
        for (final person in people)
          ListTile(
            leading: const CircleAvatar(backgroundColor: paleGreen, child: Icon(Icons.person, color: green)),
            title: Text(person, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('ابدأ محادثة جديدة'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ConversationScreen(person: person))),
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
              ? const EmptyState(icon: Icons.chat_bubble_outline, title: 'ابدأ المحادثة', message: 'اكتب أول رسالة هنا. الرسائل الحالية تجريبية على هذا الجهاز.')
              : ListView(
                  padding: const EdgeInsets.all(14),
                  children: messages.map((message) => Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: paleGreen, borderRadius: BorderRadius.circular(15)),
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
                Expanded(child: TextField(controller: controller, onSubmitted: (_) => send(), decoration: const InputDecoration(hintText: 'اكتب رسالة...'))),
                const SizedBox(width: 7),
                CircleAvatar(backgroundColor: green, child: IconButton(onPressed: send, icon: const Icon(Icons.send, color: Colors.white))),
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
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('إنشاء منشور جديد', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
            const SizedBox(height: 13),
            Container(
              height: 105,
              decoration: BoxDecoration(color: paleGreen, borderRadius: BorderRadius.circular(16)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(isVideo ? Icons.video_library_outlined : Icons.add_photo_alternate_outlined, color: green, size: 32),
                  const SizedBox(height: 5),
                  const Text('منطقة إضافة الصورة أو الفيديو'),
                  const Text('سيتم تفعيل اختيار الوسائط بعد إضافة الحزم المطلوبة', style: TextStyle(fontSize: 10, color: Colors.grey)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('صورة'), icon: Icon(Icons.image_outlined)),
                ButtonSegment(value: true, label: Text('فيديو'), icon: Icon(Icons.videocam_outlined)),
              ],
              selected: {isVideo},
              onSelectionChanged: (value) => setState(() => isVideo = value.first),
            ),
            const SizedBox(height: 12),
            TextField(controller: captionController, maxLines: 3, decoration: const InputDecoration(hintText: 'اكتب وصفاً لمغامرتك...')),
            const SizedBox(height: 10),
            TextField(controller: locationController, decoration: const InputDecoration(hintText: 'الموقع أو الولاية', prefixIcon: Icon(Icons.location_on_outlined))),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () {
                if (captionController.text.trim().isEmpty) {
                  _showInfo(context, 'المنشور فارغ', 'اكتب وصفاً قبل النشر.');
                  return;
                }
                widget.onPublish(captionController.text, locationController.text, isVideo);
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
  const CommentsSheet({super.key, required this.post, required this.onChanged});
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
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * .72),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 15),
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      child: Column(
        children: [
          const Text('التعليقات', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Expanded(
            child: comments.isEmpty
                ? const Center(child: Text('كن أول من يعلّق على هذا المنشور', style: TextStyle(color: Colors.grey)))
                : ListView(
                    children: comments.map((comment) => ListTile(
                      leading: const CircleAvatar(backgroundColor: paleGreen, child: Icon(Icons.person, color: green)),
                      title: const Text('مستخدم Camplite'),
                      subtitle: Text(comment),
                    )).toList(),
                  ),
          ),
          Row(
            children: [
              Expanded(child: TextField(controller: controller, decoration: const InputDecoration(hintText: 'اكتب تعليقاً...'))),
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
  const EmptyState({super.key, required this.icon, required this.title, required this.message});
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
        Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, height: 1.4)),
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
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('حسناً'))],
    ),
  );
}
