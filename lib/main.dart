
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:url_launcher/url_launcher.dart';
import 'firebase_options.dart';

// ==========================================
// 1. تشغيل التطبيق
// ==========================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await GoogleSignIn.instance.initialize();

  runApp(const CampliteApp());
}

// ==========================================
// 2. ألوان التطبيق
// ==========================================

const Color green = Color(0xFF247A55);
const Color darkGreen = Color(0xFF123D2B);
const Color paleGreen = Color(0xFFEAF2EC);
const Color pageBg = Color(0xFFF5F7F5);
const Color orange = Color(0xFFE58A43);

// ==========================================
// 3. خدمات تسجيل الدخول
// ==========================================

class AuthService {
  final FirebaseAuth auth = FirebaseAuth.instance;

  Stream<User?> get authChanges => auth.authStateChanges();

  User? get currentUser => auth.currentUser;

  Future<UserCredential> login(
    String email,
    String password,
  ) async {
    return auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> register(
    String name,
    String email,
    String password,
  ) async {
    final result = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    await result.user!.updateDisplayName(name.trim());

    await FirebaseFirestore.instance
        .collection('users')
        .doc(result.user!.uid)
        .set({
      'uid': result.user!.uid,
      'name': name.trim(),
      'email': email.trim(),
      'bio': 'أحب الطبيعة والمغامرات والتخييم 🌿',
      'location': 'الجزائر',
      'photoUrl': '',
      'createdAt': FieldValue.serverTimestamp(),
    });

    return result;
  }

  Future<UserCredential> loginWithGoogle() async {
    final googleUser =
        await GoogleSignIn.instance.authenticate();

    final googleAuth = googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    final result = await auth.signInWithCredential(credential);

    final user = result.user!;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set({
      'uid': user.uid,
      'name': user.displayName ?? 'مستخدم Camplite',
      'email': user.email ?? '',
      'photoUrl': user.photoURL ?? '',
      'bio': 'أحب الطبيعة والمغامرات والتخييم 🌿',
      'location': 'الجزائر',
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    return result;
  }

  Future<void> logout() async {
    await GoogleSignIn.instance.signOut();
    await auth.signOut();
  }
}

// ==========================================
// 4. خدمة رفع الصور والفيديوهات
// ==========================================

class MediaService {
  final ImagePicker picker = ImagePicker();

  Future<XFile?> pickImage() {
    return picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 95,
    );
  }

  Future<XFile?> pickVideo() {
    return picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(minutes: 5),
    );
  }

  Future<String> uploadMedia(
    XFile file,
    String folder,
  ) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final extension = file.name.contains('.')
        ? file.name.split('.').last
        : 'bin';

    final reference = FirebaseStorage.instance
        .ref()
        .child('$folder/$uid/${DateTime.now().millisecondsSinceEpoch}.$extension');

    final metadata = SettableMetadata(
      contentType: folder == 'videos'
          ? 'video/$extension'
          : 'image/$extension',
    );

    final snapshot = await reference.putFile(
      File(file.path),
      metadata,
    );

    return snapshot.ref.getDownloadURL();
  }
}

// ==========================================
// 5. نموذج المنشور
// ==========================================

class CampPost {
  CampPost({
    required this.id,
    required this.userId,
    required this.username,
    required this.location,
    required this.caption,
    required this.mediaUrl,
    required this.mediaType,
    this.userPhoto = '',
    this.likes = 0,
    this.comments = 0,
  });

  final String id;
  final String userId;
  final String username;
  final String location;
  final String caption;
  final String mediaUrl;
  final String mediaType;
  final String userPhoto;
  final int likes;
  final int comments;

  bool get isVideo => mediaType == 'video';

  factory CampPost.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};

    return CampPost(
      id: doc.id,
      userId: data['userId'] ?? '',
      username: data['username'] ?? 'مستخدم Camplite',
      location: data['location'] ?? 'الجزائر',
      caption: data['caption'] ?? '',
      mediaUrl: data['mediaUrl'] ?? '',
      mediaType: data['mediaType'] ?? 'image',
      userPhoto: data['userPhoto'] ?? '',
      likes: data['likes'] ?? 0,
      comments: data['comments'] ?? 0,
    );
  }
}

// ==========================================
// 6. خدمة المنشورات والحفظ
// ==========================================

class PostService {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get posts =>
      db.collection('posts');

  Future<void> createPost({
    required String caption,
    required String location,
    required String mediaUrl,
    required String mediaType,
  }) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('يجب تسجيل الدخول أولاً');
    }

    await posts.add({
      'userId': user.uid,
      'username': user.displayName ?? 'مستخدم Camplite',
      'userPhoto': user.photoURL ?? '',
      'caption': caption.trim(),
      'location': location.trim().isEmpty
          ? 'الجزائر'
          : location.trim(),
      'mediaUrl': mediaUrl,
      'mediaType': mediaType,
      'likes': 0,
      'comments': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<CampPost>> getPosts() {
    return posts
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CampPost.fromDocument(doc))
            .toList());
  }

  Future<void> toggleSave(CampPost post) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final reference = db
        .collection('users')
        .doc(uid)
        .collection('saved')
        .doc(post.id);

    final saved = await reference.get();

    if (saved.exists) {
      await reference.delete();
    } else {
      await reference.set({
        'postId': post.id,
        'savedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Stream<List<CampPost>> getSavedPosts() {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return db
        .collection('users')
        .doc(uid)
        .collection('saved')
        .snapshots()
        .asyncMap((snapshot) async {
      final result = <CampPost>[];

      for (final saved in snapshot.docs) {
        final post = await posts.doc(saved.id).get();

        if (post.exists) {
          result.add(CampPost.fromDocument(post));
        }
      }

      return result;
    });
  }

  Future<bool> isSaved(String postId) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final doc = await db
        .collection('users')
        .doc(uid)
        .collection('saved')
        .doc(postId)
        .get();

    return doc.exists;
  }

  Future<void> toggleLike(CampPost post) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final ref = posts.doc(post.id);
    final likeRef = ref.collection('likes').doc(uid);

    await db.runTransaction((transaction) async {
      final like = await transaction.get(likeRef);
      final postDoc = await transaction.get(ref);

      if (!postDoc.exists) return;

      final count = (postDoc.data()?['likes'] ?? 0) as int;

      if (like.exists) {
        transaction.delete(likeRef);
        transaction.update(ref, {
          'likes': count > 0 ? count - 1 : 0,
        });
      } else {
        transaction.set(likeRef, {
          'userId': uid,
          'createdAt': FieldValue.serverTimestamp(),
        });
        transaction.update(ref, {
          'likes': count + 1,
        });
      }
    });
  }
}

// ==========================================
// 7. التطبيق الرئيسي
// ==========================================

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
      home: const AuthGate(),
    );
  }
}

// ==========================================
// 8. التحقق من حالة الحساب
// ==========================================

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService().authChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: green),
            ),
          );
        }

        if (snapshot.hasData) {
          return const SplashScreen();
        }

        return const LoginScreen();
      },
    );
  }
}

// ==========================================
// 9. شاشة تسجيل الدخول وإنشاء الحساب
// ==========================================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  final name = TextEditingController();

  bool isRegister = false;
  bool loading = false;
  bool obscure = true;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    name.dispose();
    super.dispose();
  }

  Future<void> performLogin() async {
    if (email.text.trim().isEmpty ||
        password.text.isEmpty) {
      showMessage('أدخل البريد الإلكتروني وكلمة المرور');
      return;
    }

    setState(() => loading = true);

    try {
      if (isRegister) {
        if (name.text.trim().isEmpty) {
          throw Exception('أدخل اسمك');
        }

        await AuthService().register(
          name.text,
          email.text,
          password.text,
        );
      } else {
        await AuthService().login(
          email.text,
          password.text,
        );
      }
    } on FirebaseAuthException catch (e) {
      showMessage(e.message ?? 'تعذر تسجيل الدخول');
    } catch (e) {
      showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> googleLogin() async {
    setState(() => loading = true);

    try {
      await AuthService().loginWithGoogle();
    } on FirebaseAuthException catch (e) {
      showMessage(e.message ?? 'فشل تسجيل الدخول بواسطة Google');
    } on PlatformException catch (e) {
      showMessage(e.message ?? 'تعذر الاتصال بحساب Google');
    } catch (e) {
      showMessage('تعذر تسجيل الدخول بواسطة Google: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Image.asset(
                  'assets/images/camplite_logo.png',
                  height: 170,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.terrain,
                    size: 100,
                    color: green,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'اكتشف الجزائر... وعش المغامرة',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: darkGreen,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isRegister
                      ? 'أنشئ حسابك وانضم إلى مجتمع Camplite'
                      : 'مرحباً بعودتك إلى عالم المغامرات',
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 28),
                if (isRegister) ...[
                  TextField(
                    controller: name,
                    decoration: const InputDecoration(
                      labelText: 'الاسم الكامل',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'البريد الإلكتروني',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: password,
                  obscureText: obscure,
                  decoration: InputDecoration(
                    labelText: 'كلمة المرور',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () => setState(
                        () => obscure = !obscure,
                      ),
                      icon: Icon(
                        obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: loading ? null : performLogin,
                    style: FilledButton.styleFrom(
                      backgroundColor: green,
                    ),
                    child: loading
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : Text(
                            isRegister
                                ? 'إنشاء حساب'
                                : 'تسجيل الدخول',
                          ),
                  ),
                ),
                const SizedBox(height: 15),
                OutlinedButton.icon(
                  onPressed: loading ? null : googleLogin,
                  icon: const Icon(Icons.g_mobiledata, size: 30),
                  label: const Text('المتابعة باستخدام Google'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(
                    () => isRegister = !isRegister,
                  ),
                  child: Text(
                    isRegister
                        ? 'لديك حساب؟ تسجيل الدخول'
                        : 'ليس لديك حساب؟ إنشاء حساب جديد',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
// =========================
// القسم الثاني: واجهات Camplite
// =========================

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _scale = Tween<double>(begin: 0.75, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _controller.forward();

    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AuthGate()),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkGreen,
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 130,
                  height: 130,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: Image.asset(
                    'assets/images/camplite_logo.png',
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.park,
                      size: 80,
                      color: green,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Camplite',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'اكتشف الطبيعة... وشارك مغامرتك',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 38),
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// -------------------------
// واجهة التطبيق الرئيسية
// -------------------------

class CampliteShell extends StatefulWidget {
  const CampliteShell({super.key});

  @override
  State<CampliteShell> createState() => _CampliteShellState();
}

class _CampliteShellState extends State<CampliteShell> {
  int selectedTab = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    ExploreScreen(),
    ReelsScreen(),
    SavedScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: selectedTab,
        children: _screens,
      ),
      floatingActionButton: selectedTab == 0 || selectedTab == 1
          ? FloatingActionButton(
              backgroundColor: green,
              foregroundColor: Colors.white,
              onPressed: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => const CreatePostSheet(),
              ),
              child: const Icon(Icons.add_a_photo),
            )
          : null,
      bottomNavigationBar: NavigationBar(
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
            icon: Icon(Icons.play_circle_outline),
            selectedIcon: Icon(Icons.play_circle_fill),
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
}

// -------------------------
// الشاشة الرئيسية
// -------------------------

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Camplite',
          style: TextStyle(
            color: darkGreen,
            fontWeight: FontWeight.bold,
            fontSize: 25,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline, color: darkGreen),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MessagesScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<List<CampPost>>(
        stream: PostService().getPosts(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('حدث خطأ أثناء تحميل المنشورات:\n${snapshot.error}'),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: green),
            );
          }

          final posts = snapshot.data ?? [];

          return RefreshIndicator(
            color: green,
            onRefresh: () async {
              await Future.delayed(const Duration(milliseconds: 500));
            },
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                const StoriesSection(),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 18, 16, 10),
                  child: Text(
                    'آخر المغامرات',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),
                ),
                if (posts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(35),
                    child: Column(
                      children: [
                        Icon(Icons.terrain, size: 55, color: green),
                        SizedBox(height: 12),
                        Text(
                          'لا توجد منشورات حتى الآن',
                          style: TextStyle(fontSize: 16),
                        ),
                        Text('كن أول من يشارك مغامرته!'),
                      ],
                    ),
                  )
                else
                  ...posts.map((post) => PostCard(post: post)),
              ],
            ),
          );
        },
      ),
    );
  }
}

// -------------------------
// القصص
// -------------------------

class StoriesSection extends StatelessWidget {
  const StoriesSection({super.key});

  final List<String> names = const [
    'قصتك',
    'سارة',
    'ياسين',
    'رحّالة',
    'مريم',
    'أمين',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 112,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: names.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: green, width: 2),
                  ),
                  child: CircleAvatar(
                    radius: 29,
                    backgroundColor: paleGreen,
                    child: Icon(
                      index == 0 ? Icons.add : Icons.person,
                      color: green,
                      size: 27,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(names[index], style: const TextStyle(fontSize: 12)),
              ],
            ),
          );
        },
      ),
    );
  }
}

// -------------------------
// بطاقة المنشور
// -------------------------

class PostCard extends StatefulWidget {
  final CampPost post;

  const PostCard({super.key, required this.post});

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool busyLike = false;
  bool busySave = false;
  bool saved = false;

  @override
  void initState() {
    super.initState();
    _checkSaved();
  }

  Future<void> _checkSaved() async {
    try {
      final result = await PostService().isSaved(widget.post.id);
      if (mounted) setState(() => saved = result);
    } catch (_) {}
  }

  Future<void> _like() async {
    if (busyLike) return;
    setState(() => busyLike = true);

    try {
      await PostService().toggleLike(widget.post);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر تسجيل الإعجاب: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => busyLike = false);
    }
  }

  Future<void> _save() async {
    if (busySave) return;
    setState(() => busySave = true);

    try {
      await PostService().toggleSave(widget.post);
      if (mounted) setState(() => saved = !saved);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر حفظ المنشور: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => busySave = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;

    return Card(
      margin: const EdgeInsets.fromLTRB(10, 6, 10, 12),
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: paleGreen,
              child: Icon(Icons.person, color: green),
            ),
            title: Text(
              post.username,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Row(
              children: [
                const Icon(Icons.location_on, size: 14, color: green),
                const SizedBox(width: 3),
                Expanded(child: Text(post.location)),
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.more_horiz),
              onPressed: () {},
            ),
          ),
          PostMedia(post: post),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Row(
              children: [
                IconButton(
                  onPressed: busyLike ? null : _like,
                  icon: const Icon(Icons.favorite_border),
                  color: Colors.red,
                ),
                Text('${post.likes}'),
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CommentsScreen(post: post),
                      ),
                    );
                  },
                  icon: const Icon(Icons.mode_comment_outlined),
                  color: darkGreen,
                ),
                Text('${post.comments}'),
                const Spacer(),
                IconButton(
                  onPressed: busySave ? null : _save,
                  icon: Icon(
                    saved ? Icons.bookmark : Icons.bookmark_border,
                    color: green,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 15),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${post.username}  ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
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

// -------------------------
// عرض الصورة أو الفيديو
// -------------------------

class PostMedia extends StatelessWidget {
  final CampPost post;

  const PostMedia({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    if (post.mediaUrl.isEmpty) {
      return Container(
        height: 280,
        color: paleGreen,
        child: const Center(
          child: Icon(Icons.image_not_supported, size: 55, color: green),
        ),
      );
    }

    if (post.isVideo) {
      return NetworkVideoPlayer(url: post.mediaUrl);
    }

    return AspectRatio(
      aspectRatio: 1,
      child: Image.network(
        post.mediaUrl,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(
            child: CircularProgressIndicator(color: green),
          );
        },
        errorBuilder: (_, __, ___) => Container(
          color: paleGreen,
          child: const Center(
            child: Icon(Icons.broken_image, size: 50, color: green),
          ),
        ),
      ),
    );
  }
}

class NetworkVideoPlayer extends StatefulWidget {
  final String url;

  const NetworkVideoPlayer({super.key, required this.url});

  @override
  State<NetworkVideoPlayer> createState() => _NetworkVideoPlayerState();
}

class _NetworkVideoPlayerState extends State<NetworkVideoPlayer> {
  VideoPlayerController? controller;
  bool initialized = false;
  bool failed = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final video = VideoPlayerController.networkUrl(
        Uri.parse(widget.url),
      );
      controller = video;
      await video.initialize();
      if (!mounted) return;
      setState(() => initialized = true);
    } catch (_) {
      if (mounted) setState(() => failed = true);
    }
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (failed) {
      return Container(
        height: 260,
        color: Colors.black,
        child: const Center(
          child: Icon(Icons.error_outline, color: Colors.white, size: 45),
        ),
      );
    }

    if (!initialized || controller == null) {
      return Container(
        height: 260,
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          controller!.value.isPlaying
              ? controller!.pause()
              : controller!.play();
        });
      },
      child: AspectRatio(
        aspectRatio: controller!.value.aspectRatio > 0
            ? controller!.value.aspectRatio
            : 9 / 16,
        child: Stack(
          alignment: Alignment.center,
          children: [
            VideoPlayer(controller!),
            if (!controller!.value.isPlaying)
              const Icon(
                Icons.play_circle_fill,
                color: Colors.white,
                size: 65,
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: VideoProgressIndicator(
                controller!,
                allowScrubbing: true,
                colors: const VideoProgressColors(
                  playedColor: green,
                  bufferedColor: Colors.white54,
                  backgroundColor: Colors.white24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------------
// الاستكشاف
// -------------------------

class Destination {
  final String name;
  final String region;
  final String description;
  final String category;
  final String searchName;

  const Destination({
    required this.name,
    required this.region,
    required this.description,
    required this.category,
    required this.searchName,
  });
}

const List<Destination> destinations = [
  Destination(
    name: 'غابة أكفادو',
    region: 'بجاية',
    description: 'غابة جبلية جميلة ومساحات طبيعية مناسبة للمغامرات.',
    category: 'الغابات',
    searchName: 'غابة أكفادو بجاية الجزائر',
  ),
  Destination(
    name: 'غابة الشريعة',
    region: 'البليدة',
    description: 'مناظر جبلية وغابات وأجواء رائعة لمحبي الطبيعة.',
    category: 'الغابات',
    searchName: 'غابة الشريعة البليدة الجزائر',
  ),
  Destination(
    name: 'جبال جرجرة',
    region: 'تيزي وزو',
    description: 'وجهة لمحبي المشي الجبلي والمناظر الطبيعية.',
    category: 'الجبال',
    searchName: 'جبال جرجرة تيزي وزو الجزائر',
  ),
  Destination(
    name: 'طاسيلي ناجر',
    region: 'إليزي',
    description: 'تضاريس صحراوية مميزة ومناظر طبيعية استثنائية.',
    category: 'الجبال',
    searchName: 'طاسيلي ناجر إليزي الجزائر',
  ),
  Destination(
    name: 'زيامة منصورية',
    region: 'جيجل',
    description: 'ساحل جميل ومياه البحر ومناظر خلابة.',
    category: 'الشواطئ',
    searchName: 'زيامة منصورية جيجل الجزائر',
  ),
  Destination(
    name: 'شاطئ القالة',
    region: 'الطارف',
    description: 'منطقة ساحلية طبيعية لمحبي البحر والاستكشاف.',
    category: 'الشواطئ',
    searchName: 'شاطئ القالة الطارف الجزائر',
  ),
  Destination(
    name: 'أكواخ تيكجدة',
    region: 'البويرة',
    description: 'إقامة جبلية وأجواء مناسبة للراحة والتخييم.',
    category: 'الأكواخ',
    searchName: 'أكواخ تيكجدة البويرة الجزائر',
  ),
];

Future<void> openGoogleMaps(String place) async {
  final uri = Uri.parse(
    'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(place)}',
  );

  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  final List<String> categories = const [
    'الكل',
    'الغابات',
    'الشواطئ',
    'الجبال',
    'الأكواخ',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        title: const Text('استكشف الجزائر'),
        backgroundColor: Colors.white,
        foregroundColor: darkGreen,
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [darkGreen, green],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'اكتشف أماكن جديدة',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'غابات، شواطئ، جبال وأماكن للتخييم في الجزائر.',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'التصنيفات',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: categories.map((category) {
              return ActionChip(
                label: Text(category),
                backgroundColor: paleGreen,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CategoryPlacesScreen(
                        category: category,
                      ),
                    ),
                  );
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 22),
          const Text(
            'وجهات مقترحة',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ...destinations.map(
            (destination) => DestinationTile(destination: destination),
          ),
        ],
      ),
    );
  }
}

class CategoryPlacesScreen extends StatelessWidget {
  final String category;

  const CategoryPlacesScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final places = category == 'الكل'
        ? destinations
        : destinations.where((d) => d.category == category).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(category),
        backgroundColor: Colors.white,
        foregroundColor: darkGreen,
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: places
            .map((place) => DestinationTile(destination: place))
            .toList(),
      ),
    );
  }
}

class DestinationTile extends StatelessWidget {
  final Destination destination;

  const DestinationTile({super.key, required this.destination});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: paleGreen,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.landscape, color: green, size: 30),
        ),
        title: Text(
          destination.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${destination.region} • ${destination.category}'),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DestinationDetailsScreen(
                destination: destination,
              ),
            ),
          );
        },
      ),
    );
  }
}

class DestinationDetailsScreen extends StatelessWidget {
  final Destination destination;

  const DestinationDetailsScreen({
    super.key,
    required this.destination,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(destination.name),
        backgroundColor: Colors.white,
        foregroundColor: darkGreen,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            height: 190,
            decoration: BoxDecoration(
              color: paleGreen,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.landscape,
              size: 90,
              color: green,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            destination.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            destination.region,
            style: const TextStyle(color: green, fontSize: 16),
          ),
          const SizedBox(height: 14),
          Text(
            destination.description,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: () => openGoogleMaps(destination.searchName),
            icon: const Icon(Icons.map),
            label: const Text('افتح الموقع في Google Maps'),
            style: ElevatedButton.styleFrom(
              backgroundColor: green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(14),
            ),
          ),
        ],
      ),
    );
  }
}

// =========================
// القسم الثالث: بقية وظائف Camplite
// =========================

// -------------------------
// إنشاء منشور ورفع الوسائط
// -------------------------

class CreatePostSheet extends StatefulWidget {
  const CreatePostSheet({super.key});

  @override
  State<CreatePostSheet> createState() => _CreatePostSheetState();
}

class _CreatePostSheetState extends State<CreatePostSheet> {
  final captionController = TextEditingController();
  final locationController = TextEditingController();

  File? selectedFile;
  bool isVideo = false;
  bool uploading = false;
  double uploadProgress = 0;
  String aspectRatio = '1:1';

  Future<void> _pickImage() async {
    try {
      final file = await MediaService().pickImage();
      if (file == null) return;

      setState(() {
        selectedFile = file;
        isVideo = false;
      });
    } catch (e) {
      _message('تعذر اختيار الصورة: $e');
    }
  }

  Future<void> _pickVideo() async {
    try {
      final file = await MediaService().pickVideo();
      if (file == null) return;

      setState(() {
        selectedFile = file;
        isVideo = true;
      });
    } catch (e) {
      _message('تعذر اختيار الفيديو: $e');
    }
  }

  void _message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  Future<void> _publish() async {
    if (selectedFile == null) {
      _message('اختر صورة أو فيديو أولاً');
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _message('يجب تسجيل الدخول أولاً');
      return;
    }

    if (locationController.text.trim().isEmpty) {
      _message('أدخل موقع المغامرة');
      return;
    }

    setState(() {
      uploading = true;
      uploadProgress = 0.1;
    });

    try {
      final mediaUrl = await MediaService().uploadMedia(
        selectedFile!,
        'posts',
      );

      setState(() => uploadProgress = 0.75);

      await PostService().createPost(
        username: user.displayName ??
            user.email?.split('@').first ??
            'مستخدم Camplite',
        location: locationController.text.trim(),
        caption: captionController.text.trim(),
        mediaUrl: mediaUrl,
        mediaType: isVideo ? 'video' : 'image',
        userPhoto: user.photoURL ?? '',
      );

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم نشر مغامرتك بنجاح 🌿')),
      );
    } catch (e) {
      _message('حدث خطأ أثناء النشر: $e');
    } finally {
      if (mounted) {
        setState(() {
          uploading = false;
          uploadProgress = 0;
        });
      }
    }
  }

  @override
  void dispose() {
    captionController.dispose();
    locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 45,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'شارك مغامرتك',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: uploading ? null : _pickImage,
                      icon: const Icon(Icons.image),
                      label: const Text('اختيار صورة'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: uploading ? null : _pickVideo,
                      icon: const Icon(Icons.video_library),
                      label: const Text('اختيار فيديو'),
                    ),
                  ),
                ],
              ),
              if (selectedFile != null) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: isVideo
                      ? Container(
                          height: 170,
                          color: Colors.black,
                          child: const Center(
                            child: Icon(
                              Icons.play_circle_fill,
                              size: 65,
                              color: Colors.white,
                            ),
                          ),
                        )
                      : Image.file(
                          selectedFile!,
                          height: 190,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                ),
                const SizedBox(height: 12),
                if (!isVideo) ...[
                  const Text(
                    'نسبة أبعاد الصورة',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 7),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: '1:1',
                        label: Text('مربعة 1:1'),
                      ),
                      ButtonSegment(
                        value: '9:16',
                        label: Text('عمودية 9:16'),
                      ),
                    ],
                    selected: {aspectRatio},
                    onSelectionChanged: uploading
                        ? null
                        : (value) {
                            setState(() => aspectRatio = value.first);
                          },
                  ),
                ],
              ],
              const SizedBox(height: 14),
              TextField(
                controller: locationController,
                decoration: const InputDecoration(
                  labelText: 'الموقع',
                  hintText: 'مثال: غابة أكفادو - بجاية',
                  prefixIcon: Icon(Icons.location_on),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: captionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'اكتب وصفاً لمغامرتك',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              if (uploading) ...[
                LinearProgressIndicator(value: uploadProgress),
                const SizedBox(height: 8),
                const Text('جارٍ رفع المنشور...'),
              ],
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: uploading ? null : _publish,
                  icon: const Icon(Icons.publish),
                  label: const Text('نشر'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -------------------------
// المنشورات المحفوظة
// -------------------------

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        title: const Text('المحفوظات'),
        backgroundColor: Colors.white,
        foregroundColor: darkGreen,
      ),
      body: StreamBuilder<List<CampPost>>(
        stream: PostService().getSavedPosts(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('تعذر تحميل المحفوظات'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: green),
            );
          }

          final posts = snapshot.data ?? [];

          if (posts.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bookmark_border, size: 65, color: green),
                  SizedBox(height: 12),
                  Text('لم تحفظ أي منشور بعد'),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: posts.length,
            itemBuilder: (_, index) => PostCard(post: posts[index]),
          );
        },
      ),
    );
  }
}

// -------------------------
// Reels
// -------------------------

class ReelsScreen extends StatelessWidget {
  const ReelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Camplite Reels'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<CampPost>>(
        stream: PostService().getPosts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'تعذر تحميل الفيديوهات',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          final videos = (snapshot.data ?? [])
              .where((post) => post.isVideo)
              .toList();

          if (videos.isEmpty) {
            return const Center(
              child: Text(
                'لا توجد فيديوهات بعد',
                style: TextStyle(color: Colors.white, fontSize: 17),
              ),
            );
          }

          return PageView.builder(
            scrollDirection: Axis.vertical,
            itemCount: videos.length,
            itemBuilder: (context, index) {
              final post = videos[index];

              return Stack(
                fit: StackFit.expand,
                children: [
                  ReelsVideo(url: post.mediaUrl),
                  Positioned(
                    right: 15,
                    left: 15,
                    bottom: 35,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.username,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          post.caption,
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '📍 ${post.location}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class ReelsVideo extends StatefulWidget {
  final String url;

  const ReelsVideo({super.key, required this.url});

  @override
  State<ReelsVideo> createState() => _ReelsVideoState();
}

class _ReelsVideoState extends State<ReelsVideo> {
  late VideoPlayerController controller;
  bool ready = false;

  @override
  void initState() {
    super.initState();
    controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    controller.initialize().then((_) {
      if (!mounted) return;
      controller
        ..setLooping(true)
        ..setVolume(1)
        ..play();
      setState(() => ready = true);
    }).catchError((_) {});
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!ready) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          controller.value.isPlaying
              ? controller.pause()
              : controller.play();
        });
      },
      child: Center(
        child: AspectRatio(
          aspectRatio: controller.value.aspectRatio,
          child: VideoPlayer(controller),
        ),
      ),
    );
  }
}

// -------------------------
// الملف الشخصي
// -------------------------

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        title: const Text('حسابي'),
        backgroundColor: Colors.white,
        foregroundColor: darkGreen,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService().logout();
            },
          ),
        ],
      ),
      body: ListView(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 45,
                  backgroundColor: paleGreen,
                  backgroundImage: user?.photoURL != null
                      ? NetworkImage(user!.photoURL!)
                      : null,
                  child: user?.photoURL == null
                      ? const Icon(Icons.person, size: 48, color: green)
                      : null,
                ),
                const SizedBox(height: 12),
                Text(
                  user?.displayName ??
                      user?.email?.split('@').first ??
                      'مستخدم Camplite',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 21,
                  ),
                ),
                Text(
                  user?.email ?? '',
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 15),
                const Text(
                  'أحب الطبيعة والمغامرات والتخييم في الجزائر 🌿',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(15),
            child: Text(
              'منشوراتي',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
          ),
          StreamBuilder<List<CampPost>>(
            stream: PostService().getPosts(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: green),
                );
              }

              final myPosts = (snapshot.data ?? [])
                  .where((post) => post.userId == user?.uid)
                  .toList();

              if (myPosts.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: Text('لم تنشر أي مغامرة بعد')),
                );
              }

              return Column(
                children: myPosts.map((post) => PostCard(post: post)).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

// -------------------------
// التعليقات
// -------------------------

class CommentsScreen extends StatefulWidget {
  final CampPost post;

  const CommentsScreen({super.key, required this.post});

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  final controller = TextEditingController();
  bool sending = false;

  CollectionReference<Map<String, dynamic>> get commentsRef =>
      FirebaseFirestore.instance
          .collection('posts')
          .doc(widget.post.id)
          .collection('comments');

  Future<void> _send() async {
    final text = controller.text.trim();
    final user = FirebaseAuth.instance.currentUser;

    if (text.isEmpty || user == null || sending) return;

    setState(() => sending = true);

    try {
      await commentsRef.add({
        'text': text,
        'userId': user.uid,
        'username': user.displayName ??
            user.email?.split('@').first ??
            'مستخدم',
        'createdAt': FieldValue.serverTimestamp(),
      });

      controller.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر إرسال التعليق: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('التعليقات'),
        backgroundColor: Colors.white,
        foregroundColor: darkGreen,
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: commentsRef
                  .orderBy('createdAt', descending: false)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: green),
                  );
                }

                if (snapshot.hasError) {
                  return const Center(
                    child: Text('تعذر تحميل التعليقات'),
                  );
                }

                final comments = snapshot.data?.docs ?? [];

                if (comments.isEmpty) {
                  return const Center(child: Text('كن أول من يعلّق'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: comments.length,
                  itemBuilder: (context, index) {
                    final data = comments[index].data();

                    return ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: paleGreen,
                        child: Icon(Icons.person, color: green),
                      ),
                      title: Text(data['username'] ?? 'مستخدم'),
                      subtitle: Text(data['text'] ?? ''),
                    );
                  },
                );
              },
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
                      decoration: const InputDecoration(
                        hintText: 'اكتب تعليقاً...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: sending ? null : _send,
                    icon: const Icon(Icons.send, color: green),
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

// -------------------------
// الرسائل والمحادثات
// -------------------------

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final names = ['سارة', 'ياسين', 'رحّالة', 'مريم'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('الرسائل'),
        backgroundColor: Colors.white,
        foregroundColor: darkGreen,
      ),
      body: ListView.builder(
        itemCount: names.length,
        itemBuilder: (context, index) {
          return ListTile(
            leading: const CircleAvatar(
              backgroundColor: paleGreen,
              child: Icon(Icons.person, color: green),
            ),
            title: Text(names[index]),
            subtitle: const Text('ابدأ محادثة جديدة'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 15),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ConversationScreen(name: names[index]),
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
  final String name;

  const ConversationScreen({super.key, required this.name});

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final controller = TextEditingController();
  final List<String> messages = [];

  void _send() {
    final value = controller.text.trim();
    if (value.isEmpty) return;

    setState(() {
      messages.add(value);
      controller.clear();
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
      appBar: AppBar(
        title: Text(widget.name),
        backgroundColor: Colors.white,
        foregroundColor: darkGreen,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: paleGreen,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(messages[index]),
                  ),
                );
              },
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
                      decoration: const InputDecoration(
                        hintText: 'اكتب رسالة...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _send,
                    icon: const Icon(Icons.send, color: green),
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

