import 'dart:async';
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
import 'package:url_launcher/url_launcher.dart' as url_launcher;
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:geolocator/geolocator.dart';
import 'package:path_provider/path_provider.dart';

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
// 3. أدوات مساعدة
// ==========================================

void showAppMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}

String currentUserName(User user) {
  return user.displayName ??
      user.email?.split('@').first ??
      'مستخدم Camplite';
}

String makeChatId(String first, String second) {
  final ids = [first, second]..sort();
  return '${ids[0]}_${ids[1]}';
}

// ==========================================
// 4. خدمة تسجيل الدخول
// ==========================================

class AuthService {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore db = FirebaseFirestore.instance;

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

    final user = result.user!;

    await user.updateDisplayName(name.trim());

    await db.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'name': name.trim(),
      'nameLower': name.trim().toLowerCase(),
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

    await db.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'name': user.displayName ?? 'مستخدم Camplite',
      'nameLower': (user.displayName ?? '').toLowerCase(),
      'email': user.email ?? '',
      'photoUrl': user.photoURL ?? '',
      'bio': 'أحب الطبيعة والمغامرات والتخييم 🌿',
      'location': 'الجزائر',
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    return result;
  }

  Future<void> logout() async {
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}

    await auth.signOut();
  }
}

// ==========================================
// 5. خدمة المستخدمين
// ==========================================

class UserService {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  Future<Map<String, dynamic>?> getUser(String uid) async {
    final doc = await db.collection('users').doc(uid).get();

    return doc.data();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> searchUsers(
    String query,
  ) {
    final value = query.trim().toLowerCase();

    if (value.isEmpty) {
      return db.collection('users').limit(0).snapshots();
    }

    return db.collection('users')
        .orderBy('nameLower')
        .startAt([value])
        .endAt(['$value\uf8ff'])
        .limit(20)
        .snapshots();
  }

  Future<void> updateProfile({
    required String name,
    required String bio,
    required String location,
    String? photoUrl,
  }) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) throw Exception('يجب تسجيل الدخول');

    await user.updateDisplayName(name.trim());

    final data = <String, dynamic>{
      'name': name.trim(),
      'nameLower': name.trim().toLowerCase(),
      'bio': bio.trim(),
      'location': location.trim(),
    };

    if (photoUrl != null) {
      data['photoUrl'] = photoUrl;
      await user.updatePhotoURL(photoUrl);
    }

    await db.collection('users').doc(user.uid).update(data);
  }
}

// ==========================================
// 6. خدمة اختيار ورفع الصور والفيديو والصوت
// ==========================================

class MediaService {
  final ImagePicker picker = ImagePicker();

  Future<XFile?> pickImage() {
    return picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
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
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('يجب تسجيل الدخول أولاً');
    }

    final extension = file.name.contains('.')
        ? file.name.split('.').last.toLowerCase()
        : 'bin';

    final reference = FirebaseStorage.instance
        .ref()
        .child('$folder/${user.uid}/${DateTime.now().microsecondsSinceEpoch}.$extension');

    final contentType = folder == 'videos'
        ? 'video/$extension'
        : folder == 'audio'
            ? 'audio/$extension'
            : 'image/$extension';

    final metadata = SettableMetadata(
      contentType: contentType,
    );

    final snapshot = await reference.putFile(
      File(file.path),
      metadata,
    );

    return snapshot.ref.getDownloadURL();
  }

  Future<String> uploadMessageFile(
    XFile file,
    String chatId,
    String type,
  ) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('يجب تسجيل الدخول');
    }

    final extension = file.name.contains('.')
        ? file.name.split('.').last.toLowerCase()
        : 'bin';

    final ref = FirebaseStorage.instance
        .ref()
        .child('messages/$chatId/${user.uid}/${DateTime.now().microsecondsSinceEpoch}.$extension');

    final contentType = type == 'video'
        ? 'video/$extension'
        : type == 'audio'
            ? 'audio/$extension'
            : 'image/$extension';

    final snapshot = await ref.putFile(
      File(file.path),
      SettableMetadata(contentType: contentType),
    );

    return snapshot.ref.getDownloadURL();
  }
}

// ==========================================
// 7. نموذج المنشور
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
      likes: (data['likes'] as num?)?.toInt() ?? 0,
      comments: (data['comments'] as num?)?.toInt() ?? 0,
    );
  }
}

// ==========================================
// 8. خدمة المنشورات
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
    String? username,
    String? userPhoto,
  }) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('يجب تسجيل الدخول أولاً');
    }

    await posts.add({
      'userId': user.uid,
      'username': username ?? currentUserName(user),
      'userPhoto': userPhoto ?? user.photoURL ?? '',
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
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) throw Exception('يجب تسجيل الدخول');

    final reference = db
        .collection('users')
        .doc(user.uid)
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

  Future<void> toggleLike(CampPost post) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final postRef = posts.doc(post.id);
    final likeRef = postRef.collection('likes').doc(uid);

    await db.runTransaction((transaction) async {
      final like = await transaction.get(likeRef);
      final postDoc = await transaction.get(postRef);

      if (!postDoc.exists) return;

      final count =
          (postDoc.data()?['likes'] as num?)?.toInt() ?? 0;

      if (like.exists) {
        transaction.delete(likeRef);
        transaction.update(postRef, {
          'likes': count > 0 ? count - 1 : 0,
        });
      } else {
        transaction.set(likeRef, {
          'userId': uid,
          'createdAt': FieldValue.serverTimestamp(),
        });

        transaction.update(postRef, {
          'likes': count + 1,
        });
      }
    });
  }
}

// ==========================================
// 9. نموذج الرسالة
// ==========================================

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.senderId,
    required this.type,
    required this.text,
    required this.mediaUrl,
    required this.status,
    required this.createdAt,
    this.latitude,
    this.longitude,
  });

  final String id;
  final String senderId;
  final String type;
  final String text;
  final String mediaUrl;
  final String status;
  final DateTime? createdAt;
  final double? latitude;
  final double? longitude;

  factory ChatMessage.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};

    return ChatMessage(
      id: doc.id,
      senderId: data['senderId'] ?? '',
      type: data['type'] ?? 'text',
      text: data['text'] ?? '',
      mediaUrl: data['mediaUrl'] ?? '',
      status: data['status'] ?? 'sent',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
    );
  }
}

// ==========================================
// 10. خدمة الرسائل الحقيقية
// ==========================================

class MessageService {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  User get user {
    final value = FirebaseAuth.instance.currentUser;
    if (value == null) throw Exception('يجب تسجيل الدخول');
    return value;
  }

  CollectionReference<Map<String, dynamic>> get conversations =>
      db.collection('conversations');

  String chatId(String otherUserId) {
    return makeChatId(user.uid, otherUserId);
  }

  DocumentReference<Map<String, dynamic>> conversationRef(
    String otherUserId,
  ) {
    return conversations.doc(chatId(otherUserId));
  }

  CollectionReference<Map<String, dynamic>> messagesRef(
    String otherUserId,
  ) {
    return conversationRef(otherUserId).collection('messages');
  }

  Future<bool> isBlocked(String otherUserId) async {
    final doc = await db
        .collection('users')
        .doc(otherUserId)
        .collection('blocked')
        .doc(user.uid)
        .get();

    final iBlocked = await db
        .collection('users')
        .doc(user.uid)
        .collection('blocked')
        .doc(otherUserId)
        .get();

    return doc.exists || iBlocked.exists;
  }

  Future<void> sendMessage({
    required String otherUserId,
    required String otherName,
    required String otherPhoto,
    required String type,
    String text = '',
    String mediaUrl = '',
    double? latitude,
    double? longitude,
  }) async {
    if (otherUserId == user.uid) {
      throw Exception('لا يمكنك مراسلة نفسك');
    }

    if (await isBlocked(otherUserId)) {
      throw Exception('لا يمكن إرسال الرسالة بسبب الحظر');
    }

    final id = chatId(otherUserId);
    final conversation = conversations.doc(id);

    final batch = db.batch();

    final message = messagesRef(otherUserId).doc();

    final lastText = type == 'text'
        ? text
        : type == 'image'
            ? '📷 صورة'
            : type == 'video'
                ? '🎬 فيديو'
                : type == 'audio'
                    ? '🎤 رسالة صوتية'
                    : '📍 الموقع';

    batch.set(conversation, {
      'participants': [user.uid, otherUserId],
      'userNames': {
        user.uid: currentUserName(user),
        otherUserId: otherName,
      },
      'userPhotos': {
        user.uid: user.photoURL ?? '',
        otherUserId: otherPhoto,
      },
      'lastMessage': lastText,
      'lastSenderId': user.uid,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'unread_$otherUserId': FieldValue.increment(1),
      'unread_${user.uid}': 0,
    }, SetOptions(merge: true));

    batch.set(message, {
      'senderId': user.uid,
      'receiverId': otherUserId,
      'type': type,
      'text': text,
      'mediaUrl': mediaUrl,
      'latitude': latitude,
      'longitude': longitude,
      'status': 'sent',
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getInbox() {
    return conversations
        .where('participants', arrayContains: user.uid)
        .orderBy('lastMessageAt', descending: true)
        .snapshots();
  }

  Stream<List<ChatMessage>> getMessages(String otherUserId) {
    return messagesRef(otherUserId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatMessage.fromDocument(doc))
            .toList());
  }

  Future<void> markDelivered(String otherUserId) async {
    final snapshot = await messagesRef(otherUserId)
        .where('receiverId', isEqualTo: user.uid)
        .where('status', isEqualTo: 'sent')
        .get();

    final batch = db.batch();

    for (final doc in snapshot.docs) {
      batch.update(doc.reference, {'status': 'delivered'});
    }

    await batch.commit();
  }

  Future<void> markRead(String otherUserId) async {
    final snapshot = await messagesRef(otherUserId)
        .where('receiverId', isEqualTo: user.uid)
        .where('status', whereIn: ['sent', 'delivered'])
        .get();

    final batch = db.batch();

    for (final doc in snapshot.docs) {
      batch.update(doc.reference, {'status': 'read'});
    }

    batch.set(conversationRef(otherUserId), {
      'unread_${user.uid}': 0,
    }, SetOptions(merge: true));

    await batch.commit();
  }

  Future<void> blockUser(String otherUserId) async {
    await db
        .collection('users')
        .doc(user.uid)
        .collection('blocked')
        .doc(otherUserId)
        .set({
      'blockedUserId': otherUserId,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> unblockUser(String otherUserId) async {
    await db
        .collection('users')
        .doc(user.uid)
        .collection('blocked')
        .doc(otherUserId)
        .delete();
  }

  Future<bool> hasBlocked(String otherUserId) async {
    final doc = await db
        .collection('users')
        .doc(user.uid)
        .collection('blocked')
        .doc(otherUserId)
        .get();

    return doc.exists;
  }
}

// ==========================================
// 11. الموقع الجغرافي
// ==========================================

class LocationService {
  Future<Position> getCurrentPosition() async {
    final enabled = await Geolocator.isLocationServiceEnabled();

    if (!enabled) {
      throw Exception('يرجى تشغيل خدمة الموقع');
    }

    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw Exception('لم يتم السماح بالوصول إلى الموقع');
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }
}

// ==========================================
// 12. إعدادات التطبيق الرئيسية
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
// 13. التحقق من الحساب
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
          return const CampliteShell();
        }

        return const LoginScreen();
      },
    );
  }
}

// ==========================================
// 14. تسجيل الدخول وإنشاء الحساب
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
    if (email.text.trim().isEmpty || password.text.isEmpty) {
      showAppMessage(context, 'أدخل البريد الإلكتروني وكلمة المرور');
      return;
    }

    if (isRegister && name.text.trim().isEmpty) {
      showAppMessage(context, 'أدخل اسمك');
      return;
    }

    setState(() => loading = true);

    try {
      if (isRegister) {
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
      showAppMessage(context, e.message ?? 'تعذر تسجيل الدخول');
    } catch (e) {
      showAppMessage(context, '$e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> googleLogin() async {
    setState(() => loading = true);

    try {
      await AuthService().loginWithGoogle();
    } on FirebaseAuthException catch (e) {
      showAppMessage(context, e.message ?? 'فشل تسجيل Google');
    } on PlatformException catch (e) {
      showAppMessage(context, e.message ?? 'تعذر الاتصال بـ Google');
    } catch (e) {
      showAppMessage(context, 'تعذر تسجيل الدخول: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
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
                  height: 150,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.terrain,
                    size: 100,
                    color: green,
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  'اكتشف الجزائر... وعش المغامرة',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),
                const SizedBox(height: 25),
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
                      onPressed: () {
                        setState(() => obscure = !obscure);
                      },
                      icon: Icon(
                        obscure
                            ? Icons.visibility
                            : Icons.visibility_off,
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
                        : Text(isRegister ? 'إنشاء حساب' : 'تسجيل الدخول'),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: loading ? null : googleLogin,
                  icon: const Icon(Icons.g_mobiledata, size: 30),
                  label: const Text('المتابعة باستخدام Google'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
                TextButton(
                  onPressed: loading
                      ? null
                      : () => setState(() => isRegister = !isRegister),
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
// ==========================================
// 15. واجهة التطبيق الرئيسية
// ==========================================

class CampliteShell extends StatefulWidget {
  const CampliteShell({super.key});

  @override
  State<CampliteShell> createState() => _CampliteShellState();
}

class _CampliteShellState extends State<CampliteShell> {
  int selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      const HomeScreen(),
      const ExploreScreen(),
      const ReelsScreen(),
      const SavedScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: selectedTab,
        children: screens,
      ),
      floatingActionButton: selectedTab == 0 || selectedTab == 1
          ? FloatingActionButton(
              backgroundColor: green,
              foregroundColor: Colors.white,
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => const CreatePostSheet(),
                );
              },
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

// ==========================================
// 16. الصفحة الرئيسية
// ==========================================

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'Camplite 🌿',
          style: TextStyle(
            color: darkGreen,
            fontWeight: FontWeight.bold,
            fontSize: 24,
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
          IconButton(
            icon: const Icon(Icons.notifications_none, color: darkGreen),
            onPressed: () {
              showAppMessage(context, 'مرحباً بك في Camplite');
            },
          ),
        ],
      ),
      body: StreamBuilder<List<CampPost>>(
        stream: PostService().getPosts(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('تعذر تحميل المنشورات: ${snapshot.error}'),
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
              await Future.delayed(const Duration(milliseconds: 300));
            },
            child: ListView(
              padding: const EdgeInsets.only(bottom: 25),
              children: [
                const StoriesSection(),
                Container(
                  margin: const EdgeInsets.all(14),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [darkGreen, green],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'اكتشف جمال الجزائر 🌲',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'شارك مغامراتك واكتشف أماكن جديدة',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'آخر المغامرات',
                    style: TextStyle(
                      fontSize: 21,
                      color: darkGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                if (posts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(35),
                    child: Column(
                      children: [
                        Icon(Icons.terrain, size: 60, color: green),
                        SizedBox(height: 12),
                        Text('لا توجد منشورات حتى الآن'),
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

// ==========================================
// 17. القصص
// ==========================================

class StoriesSection extends StatelessWidget {
  const StoriesSection({super.key});

  static const names = [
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

// ==========================================
// 18. بطاقة المنشور
// ==========================================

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
  bool liked = false;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final results = await Future.wait([
        PostService().isSaved(widget.post.id),
        FirebaseFirestore.instance
            .collection('posts')
            .doc(widget.post.id)
            .collection('likes')
            .doc(user.uid)
            .get(),
      ]);

      if (!mounted) return;

      setState(() {
        saved = results[0] as bool;
        liked = (results[1] as DocumentSnapshot).exists;
      });
    } catch (_) {}
  }

  Future<void> _like() async {
    if (busyLike) return;

    setState(() => busyLike = true);

    try {
      await PostService().toggleLike(widget.post);
      if (mounted) setState(() => liked = !liked);
    } catch (e) {
      if (mounted) showAppMessage(context, 'تعذر تسجيل الإعجاب: $e');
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
      if (mounted) showAppMessage(context, 'تعذر الحفظ: $e');
    } finally {
      if (mounted) setState(() => busySave = false);
    }
  }

  Future<void> _share() async {
    final url = widget.post.mediaUrl;

    if (url.isEmpty) {
      showAppMessage(context, 'لا يوجد رابط للوسائط');
      return;
    }

    await Clipboard.setData(ClipboardData(text: url));
    if (mounted) {
      showAppMessage(context, 'تم نسخ رابط المنشور');
    }
  }

  Future<void> _deletePost() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user?.uid != widget.post.userId) {
      showAppMessage(context, 'لا يمكنك حذف منشور شخص آخر');
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف المنشور'),
        content: const Text('هل تريد حذف هذا المنشور نهائياً؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await FirebaseFirestore.instance
          .collection('posts')
          .doc(widget.post.id)
          .delete();

      if (widget.post.mediaUrl.isNotEmpty) {
        try {
          await FirebaseStorage.instance
              .refFromURL(widget.post.mediaUrl)
              .delete();
        } catch (_) {}
      }

      if (mounted) showAppMessage(context, 'تم حذف المنشور');
    } catch (e) {
      if (mounted) showAppMessage(context, 'تعذر الحذف: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final user = FirebaseAuth.instance.currentUser;
    final mine = user?.uid == post.userId;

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
            leading: CircleAvatar(
              backgroundColor: paleGreen,
              backgroundImage: post.userPhoto.isNotEmpty
                  ? NetworkImage(post.userPhoto)
                  : null,
              child: post.userPhoto.isEmpty
                  ? const Icon(Icons.person, color: green)
                  : null,
            ),
            title: Text(
              post.username,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Row(
              children: [
                const Icon(Icons.location_on, size: 14, color: green),
                Expanded(child: Text(post.location)),
              ],
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'delete') _deletePost();
                if (value == 'share') _share();
                if (value == 'report') {
                  showAppMessage(context, 'تم تسجيل طلب الإبلاغ');
                }
              },
              itemBuilder: (_) => [
                if (mine)
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('حذف المنشور'),
                  ),
                const PopupMenuItem(
                  value: 'share',
                  child: Text('نسخ رابط المنشور'),
                ),
                const PopupMenuItem(
                  value: 'report',
                  child: Text('إبلاغ'),
                ),
              ],
            ),
          ),
          PostMedia(post: post),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: Row(
              children: [
                IconButton(
                  onPressed: busyLike ? null : _like,
                  icon: Icon(
                    liked ? Icons.favorite : Icons.favorite_border,
                    color: Colors.red,
                  ),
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
                  icon: const Icon(
                    Icons.mode_comment_outlined,
                    color: darkGreen,
                  ),
                ),
                Text('${post.comments}'),
                IconButton(
                  onPressed: _share,
                  icon: const Icon(Icons.share_outlined),
                ),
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

// ==========================================
// 19. عرض الصورة أو الفيديو
// ==========================================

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
        errorBuilder: (_, __, ___) => const Center(
          child: Icon(Icons.broken_image, size: 50, color: green),
        ),
      ),
    );
  }
}

// ==========================================
// 20. مشغل الفيديو
// ==========================================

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

// ==========================================
// 21. الوجهات الجزائرية
// ==========================================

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
    description: 'غابة جبلية جميلة لمحبي الطبيعة والمغامرات.',
    category: 'الغابات',
    searchName: 'غابة أكفادو بجاية الجزائر',
  ),
  Destination(
    name: 'غابة الشريعة',
    region: 'البليدة',
    description: 'مناظر جبلية وغابات وأجواء رائعة.',
    category: 'الغابات',
    searchName: 'غابة الشريعة البليدة الجزائر',
  ),
  Destination(
    name: 'جبال جرجرة',
    region: 'تيزي وزو',
    description: 'وجهة لمحبي المشي الجبلي.',
    category: 'الجبال',
    searchName: 'جبال جرجرة تيزي وزو الجزائر',
  ),
  Destination(
    name: 'طاسيلي ناجر',
    region: 'إليزي',
    description: 'تضاريس صحراوية ومناظر استثنائية.',
    category: 'الجبال',
    searchName: 'طاسيلي ناجر إليزي الجزائر',
  ),
  Destination(
    name: 'زيامة منصورية',
    region: 'جيجل',
    description: 'ساحل جميل ومياه البحر.',
    category: 'الشواطئ',
    searchName: 'زيامة منصورية جيجل الجزائر',
  ),
  Destination(
    name: 'شاطئ القالة',
    region: 'الطارف',
    description: 'منطقة ساحلية لمحبي البحر.',
    category: 'الشواطئ',
    searchName: 'شاطئ القالة الطارف الجزائر',
  ),
  Destination(
    name: 'أكواخ تيكجدة',
    region: 'البويرة',
    description: 'إقامة جبلية وأجواء مناسبة للراحة.',
    category: 'الأكواخ',
    searchName: 'أكواخ تيكجدة البويرة الجزائر',
  ),
];

Future<void> openGoogleMaps(String place) async {
  final uri = Uri.parse(
    'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(place)}',
  );

  if (!await launchUrl(
    uri,
    mode: LaunchMode.externalApplication,
  )) {
    throw Exception('تعذر فتح Google Maps');
  }
}

// ==========================================
// 22. شاشة الاستكشاف
// ==========================================

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  static const categories = [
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
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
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
                  'اكتشف أماكن جديدة 🌍',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'غابات وشواطئ وجبال وأماكن للتخييم في الجزائر.',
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

// ==========================================
// 23. تصنيفات الوجهات
// ==========================================

class CategoryPlacesScreen extends StatelessWidget {
  final String category;

  const CategoryPlacesScreen({
    super.key,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    final places = category == 'الكل'
        ? destinations
        : destinations.where((d) => d.category == category).toList();

    return Scaffold(
      appBar: AppBar(title: Text(category)),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: places
            .map((place) => DestinationTile(destination: place))
            .toList(),
      ),
    );
  }
}

// ==========================================
// 24. بطاقة الوجهة
// ==========================================

class DestinationTile extends StatelessWidget {
  final Destination destination;

  const DestinationTile({
    super.key,
    required this.destination,
  });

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
        subtitle: Text(
          '${destination.region} • ${destination.category}',
        ),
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

// ==========================================
// 25. تفاصيل الوجهة
// ==========================================

class DestinationDetailsScreen extends StatelessWidget {
  final Destination destination;

  const DestinationDetailsScreen({
    super.key,
    required this.destination,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(destination.name)),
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
            onPressed: () async {
              try {
                await openGoogleMaps(destination.searchName);
              } catch (e) {
                if (context.mounted) {
                  showAppMessage(context, '$e');
                }
              }
            },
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
// ==========================================
// 26. إنشاء منشور
// ==========================================

class CreatePostSheet extends StatefulWidget {
  const CreatePostSheet({super.key});

  @override
  State<CreatePostSheet> createState() => _CreatePostSheetState();
}

class _CreatePostSheetState extends State<CreatePostSheet> {
  final captionController = TextEditingController();
  final locationController = TextEditingController();

  XFile? selectedFile;
  bool isVideo = false;
  bool uploading = false;

  Future<void> _pickImage() async {
    try {
      final file = await MediaService().pickImage();

      if (file == null || !mounted) return;

      setState(() {
        selectedFile = file;
        isVideo = false;
      });
    } catch (e) {
      if (mounted) showAppMessage(context, 'تعذر اختيار الصورة: $e');
    }
  }

  Future<void> _pickVideo() async {
    try {
      final file = await MediaService().pickVideo();

      if (file == null || !mounted) return;

      setState(() {
        selectedFile = file;
        isVideo = true;
      });
    } catch (e) {
      if (mounted) showAppMessage(context, 'تعذر اختيار الفيديو: $e');
    }
  }

  Future<void> _publish() async {
    if (selectedFile == null) {
      showAppMessage(context, 'اختر صورة أو فيديو أولاً');
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      showAppMessage(context, 'يجب تسجيل الدخول');
      return;
    }

    setState(() => uploading = true);

    try {
      final mediaUrl = await MediaService().uploadMedia(
        selectedFile!,
        isVideo ? 'videos' : 'images',
      );

      await PostService().createPost(
        username: currentUserName(user),
        userPhoto: user.photoURL ?? '',
        location: locationController.text.trim(),
        caption: captionController.text.trim(),
        mediaUrl: mediaUrl,
        mediaType: isVideo ? 'video' : 'image',
      );

      if (!mounted) return;

      Navigator.pop(context);
      showAppMessage(context, 'تم نشر مغامرتك بنجاح 🌿');
    } catch (e) {
      if (mounted) showAppMessage(context, 'تعذر النشر: $e');
    } finally {
      if (mounted) setState(() => uploading = false);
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
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(24),
          ),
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
                      label: const Text('صورة'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: uploading ? null : _pickVideo,
                      icon: const Icon(Icons.video_library),
                      label: const Text('فيديو'),
                    ),
                  ),
                ],
              ),
              if (selectedFile != null) ...[
                const SizedBox(height: 12),
                if (isVideo)
                  Container(
                    height: 170,
                    width: double.infinity,
                    color: Colors.black,
                    child: const Icon(
                      Icons.play_circle_fill,
                      size: 65,
                      color: Colors.white,
                    ),
                  )
                else
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(selectedFile!.path),
                      height: 190,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                TextButton.icon(
                  onPressed: uploading
                      ? null
                      : () {
                          setState(() => selectedFile = null);
                        },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('إزالة الوسائط'),
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: locationController,
                decoration: const InputDecoration(
                  labelText: 'موقع المغامرة',
                  hintText: 'غابة أكفادو - بجاية',
                  prefixIcon: Icon(Icons.location_on),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: captionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'اكتب وصفاً لمغامرتك',
                ),
              ),
              const SizedBox(height: 15),
              if (uploading)
                const LinearProgressIndicator(color: green),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: uploading ? null : _publish,
                  icon: const Icon(Icons.publish),
                  label: Text(uploading ? 'جارٍ النشر...' : 'نشر المغامرة'),
                  style: FilledButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(15),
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

// ==========================================
// 27. المنشورات المحفوظة
// ==========================================

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        title: const Text('المحفوظات'),
        backgroundColor: Colors.white,
      ),
      body: StreamBuilder<List<CampPost>>(
        stream: PostService().getSavedPosts(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('تعذر تحميل المحفوظات'),
            );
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

// ==========================================
// 28. Reels
// ==========================================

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
                style: TextStyle(color: Colors.white),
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
                            fontSize: 19,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          post.caption,
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 6),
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
  VideoPlayerController? controller;
  bool ready = false;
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

      await video.setLooping(true);
      await video.play();

      if (mounted) setState(() => ready = true);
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
      return const Center(
        child: Icon(Icons.error, color: Colors.white, size: 45),
      );
    }

    if (!ready || controller == null) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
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
      child: Center(
        child: AspectRatio(
          aspectRatio: controller!.value.aspectRatio,
          child: VideoPlayer(controller!),
        ),
      ),
    );
  }
}

// ==========================================
// 29. الملف الشخصي
// ==========================================

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('يجب تسجيل الدخول')),
      );
    }

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        title: const Text('حسابي'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MessagesScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService().logout();
            },
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          final data = snapshot.data?.data() ?? {};

          final name = data['name'] ?? currentUserName(user);
          final photo = data['photoUrl'] ?? user.photoURL ?? '';
          final bio = data['bio'] ?? '';
          final location = data['location'] ?? 'الجزائر';

          return ListView(
            children: [
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundColor: paleGreen,
                      backgroundImage: photo.isNotEmpty
                          ? NetworkImage(photo)
                          : null,
                      child: photo.isEmpty
                          ? const Icon(
                              Icons.person,
                              size: 50,
                              color: green,
                            )
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 21,
                      ),
                    ),
                    Text(
                      user.email ?? '',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Text(bio, textAlign: TextAlign.center),
                    Text(
                      '📍 $location',
                      style: const TextStyle(color: green),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const EditProfileScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text('تعديل الملف الشخصي'),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(15),
                child: Text(
                  'منشوراتي',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              StreamBuilder<List<CampPost>>(
                stream: PostService().getPosts(),
                builder: (context, postSnapshot) {
                  if (postSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: green),
                    );
                  }

                  final myPosts = (postSnapshot.data ?? [])
                      .where((post) => post.userId == user.uid)
                      .toList();

                  if (myPosts.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(30),
                      child: Center(
                        child: Text('لم تنشر أي مغامرة بعد'),
                      ),
                    );
                  }

                  return Column(
                    children: myPosts
                        .map((post) => PostCard(post: post))
                        .toList(),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

// ==========================================
// 30. تعديل الملف الشخصي
// ==========================================

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final name = TextEditingController();
  final bio = TextEditingController();
  final location = TextEditingController();

  bool loading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final data = await UserService().getUser(user.uid);

    if (!mounted || data == null) return;

    name.text = data['name'] ?? currentUserName(user);
    bio.text = data['bio'] ?? '';
    location.text = data['location'] ?? 'الجزائر';

    setState(() {});
  }

  Future<void> _save() async {
    if (name.text.trim().isEmpty) {
      showAppMessage(context, 'أدخل اسمك');
      return;
    }

    setState(() => loading = true);

    try {
      await UserService().updateProfile(
        name: name.text,
        bio: bio.text,
        location: location.text,
      );

      if (!mounted) return;

      Navigator.pop(context);
      showAppMessage(context, 'تم تحديث الملف الشخصي');
    } catch (e) {
      if (mounted) showAppMessage(context, '$e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    name.dispose();
    bio.dispose();
    location.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تعديل الملف الشخصي')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          TextField(
            controller: name,
            decoration: const InputDecoration(labelText: 'الاسم'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: bio,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'نبذة عنك'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: location,
            decoration: const InputDecoration(labelText: 'الموقع'),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: loading ? null : _save,
            style: FilledButton.styleFrom(backgroundColor: green),
            child: Text(loading ? 'جارٍ الحفظ...' : 'حفظ التغييرات'),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// 31. التعليقات
// ==========================================

class CommentsScreen extends StatefulWidget {
  final CampPost post;

  const CommentsScreen({
    super.key,
    required this.post,
  });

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
      final postRef = FirebaseFirestore.instance
          .collection('posts')
          .doc(widget.post.id);

      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final post = await transaction.get(postRef);

        if (!post.exists) throw Exception('المنشور غير موجود');

        final count =
            (post.data()?['comments'] as num?)?.toInt() ?? 0;

        transaction.set(commentsRef.doc(), {
          'text': text,
          'userId': user.uid,
          'username': currentUserName(user),
          'userPhoto': user.photoURL ?? '',
          'createdAt': FieldValue.serverTimestamp(),
        });

        transaction.update(postRef, {
          'comments': count + 1,
        });
      });

      controller.clear();
    } catch (e) {
      if (mounted) showAppMessage(context, 'تعذر إرسال التعليق: $e');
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
      appBar: AppBar(title: const Text('التعليقات')),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: commentsRef
                  .orderBy('createdAt')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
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
                      leading: CircleAvatar(
                        backgroundColor: paleGreen,
                        backgroundImage:
                            (data['userPhoto'] ?? '').toString().isNotEmpty
                                ? NetworkImage(data['userPhoto'])
                                : null,
                        child: (data['userPhoto'] ?? '').toString().isEmpty
                            ? const Icon(Icons.person, color: green)
                            : null,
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
// ==========================================
// 32. صندوق المحادثات
// ==========================================

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('يجب تسجيل الدخول')),
      );
    }

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        title: const Text('الرسائل'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'محادثة جديدة',
            icon: const Icon(Icons.edit_square),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NewChatScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: MessageService().getInbox(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('تعذر تحميل المحادثات: ${snapshot.error}'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: green),
            );
          }

          final conversations = snapshot.data?.docs ?? [];

          if (conversations.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.chat_bubble_outline,
                    size: 65,
                    color: green,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'لا توجد محادثات بعد',
                    style: TextStyle(fontSize: 17),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NewChatScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('ابدأ محادثة'),
                    style: FilledButton.styleFrom(
                      backgroundColor: green,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: conversations.length,
            itemBuilder: (context, index) {
              final data = conversations[index].data();

              final participants =
                  List<String>.from(data['participants'] ?? []);

              final otherId = participants.firstWhere(
                (id) => id != user.uid,
                orElse: () => '',
              );

              if (otherId.isEmpty) {
                return const SizedBox.shrink();
              }

              final names = Map<String, dynamic>.from(
                data['userNames'] ?? {},
              );

              final photos = Map<String, dynamic>.from(
                data['userPhotos'] ?? {},
              );

              final name = names[otherId] ?? 'مستخدم Camplite';
              final photo = photos[otherId] ?? '';

              final unread =
                  (data['unread_${user.uid}'] as num?)?.toInt() ?? 0;

              final lastMessage = data['lastMessage'] ?? '';

              return ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 5,
                ),
                leading: CircleAvatar(
                  radius: 27,
                  backgroundColor: paleGreen,
                  backgroundImage: photo.toString().isNotEmpty
                      ? NetworkImage(photo)
                      : null,
                  child: photo.toString().isEmpty
                      ? const Icon(Icons.person, color: green)
                      : null,
                ),
                title: Text(
                  name.toString(),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  lastMessage.toString(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: unread > 0
                    ? CircleAvatar(
                        radius: 12,
                        backgroundColor: green,
                        child: Text(
                          '$unread',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                          ),
                        ),
                      )
                    : null,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        otherUserId: otherId,
                        otherName: name.toString(),
                        otherPhoto: photo.toString(),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

// ==========================================
// 33. البحث عن مستخدم لبدء محادثة
// ==========================================

class NewChatScreen extends StatefulWidget {
  const NewChatScreen({super.key});

  @override
  State<NewChatScreen> createState() => _NewChatScreenState();
}

class _NewChatScreenState extends State<NewChatScreen> {
  final searchController = TextEditingController();
  String query = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('محادثة جديدة')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() => query = value.trim());
              },
              decoration: const InputDecoration(
                hintText: 'ابحث عن اسم المستخدم...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: query.isEmpty
                ? const Center(
                    child: Text('اكتب اسم المستخدم للبحث'),
                  )
                : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: UserService().searchUsers(query),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Center(
                          child: Text('تعذر البحث عن المستخدمين'),
                        );
                      }

                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(color: green),
                        );
                      }

                      final users = (snapshot.data?.docs ?? [])
                          .where((doc) => doc.id != currentUid)
                          .toList();

                      if (users.isEmpty) {
                        return const Center(
                          child: Text('لم يتم العثور على مستخدم'),
                        );
                      }

                      return ListView.builder(
                        itemCount: users.length,
                        itemBuilder: (context, index) {
                          final doc = users[index];
                          final data = doc.data();

                          final name =
                              data['name'] ?? 'مستخدم Camplite';

                          final photo = data['photoUrl'] ?? '';

                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: paleGreen,
                              backgroundImage: photo.toString().isNotEmpty
                                  ? NetworkImage(photo)
                                  : null,
                              child: photo.toString().isEmpty
                                  ? const Icon(
                                      Icons.person,
                                      color: green,
                                    )
                                  : null,
                            ),
                            title: Text(name),
                            subtitle: const Text('ابدأ محادثة'),
                            trailing: const Icon(
                              Icons.chat_outlined,
                              color: green,
                            ),
                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChatScreen(
                                    otherUserId: doc.id,
                                    otherName: name.toString(),
                                    otherPhoto: photo.toString(),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// 34. شاشة المحادثة
// ==========================================

class ChatScreen extends StatefulWidget {
  final String otherUserId;
  final String otherName;
  final String otherPhoto;

  const ChatScreen({
    super.key,
    required this.otherUserId,
    required this.otherName,
    required this.otherPhoto,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final controller = TextEditingController();
  final recorder = AudioRecorder();

  StreamSubscription<List<ChatMessage>>? messageSubscription;

  bool sending = false;
  bool recording = false;
  bool blocked = false;
  bool checkingBlock = true;

  @override
  void initState() {
    super.initState();

    _checkBlock();

    messageSubscription = MessageService()
        .getMessages(widget.otherUserId)
        .listen(
      (_) {
        MessageService().markDelivered(widget.otherUserId);
        MessageService().markRead(widget.otherUserId);
      },
      onError: (_) {},
    );
  }

  Future<void> _checkBlock() async {
    try {
      final value = await MessageService().isBlocked(
        widget.otherUserId,
      );

      if (mounted) {
        setState(() {
          blocked = value;
          checkingBlock = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => checkingBlock = false);
    }
  }

  Future<void> _sendText() async {
    final value = controller.text.trim();

    if (value.isEmpty || sending || blocked) return;

    setState(() => sending = true);

    try {
      await MessageService().sendMessage(
        otherUserId: widget.otherUserId,
        otherName: widget.otherName,
        otherPhoto: widget.otherPhoto,
        type: 'text',
        text: value,
      );

      controller.clear();
    } catch (e) {
      if (mounted) showAppMessage(context, 'تعذر إرسال الرسالة: $e');
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<void> _sendMedia(String type) async {
    if (blocked || sending) return;

    try {
      final file = type == 'image'
          ? await MediaService().pickImage()
          : await MediaService().pickVideo();

      if (file == null || !mounted) return;

      setState(() => sending = true);

      final chatId = makeChatId(
        FirebaseAuth.instance.currentUser!.uid,
        widget.otherUserId,
      );

      final url = await MediaService().uploadMessageFile(
        file,
        chatId,
        type,
      );

      await MessageService().sendMessage(
        otherUserId: widget.otherUserId,
        otherName: widget.otherName,
        otherPhoto: widget.otherPhoto,
        type: type,
        mediaUrl: url,
      );
    } catch (e) {
      if (mounted) showAppMessage(context, 'تعذر إرسال الوسائط: $e');
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  // بدء التسجيل الصوتي بالضغط على زر الميكروفون
  Future<void> _startRecording() async {
    if (blocked || recording || sending) return;

    try {
      final permitted = await recorder.hasPermission();

      if (!permitted) {
        if (mounted) {
          showAppMessage(context, 'يرجى السماح باستخدام الميكروفون');
        }
        return;
      }

      final directory = await getTemporaryDirectory();

      final path =
          '${directory.path}/camplite_${DateTime.now().millisecondsSinceEpoch}.m4a';

      await recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: path,
      );

      if (mounted) {
        setState(() => recording = true);
        showAppMessage(context, 'جارٍ تسجيل الرسالة الصوتية...');
      }
    } catch (e) {
      if (mounted) showAppMessage(context, 'تعذر بدء التسجيل: $e');
    }
  }

  // إيقاف التسجيل وإرساله إلى Firebase Storage
  Future<void> _stopRecording() async {
    if (!recording) return;

    try {
      final path = await recorder.stop();

      if (mounted) setState(() => recording = false);

      if (path == null) return;

      final file = XFile(path);

      setState(() => sending = true);

      final chatId = makeChatId(
        FirebaseAuth.instance.currentUser!.uid,
        widget.otherUserId,
      );

      final url = await MediaService().uploadMessageFile(
        file,
        chatId,
        'audio',
      );

      await MessageService().sendMessage(
        otherUserId: widget.otherUserId,
        otherName: widget.otherName,
        otherPhoto: widget.otherPhoto,
        type: 'audio',
        mediaUrl: url,
      );

      if (mounted) showAppMessage(context, 'تم إرسال الرسالة الصوتية');
    } catch (e) {
      if (mounted) showAppMessage(context, 'تعذر إرسال التسجيل: $e');
    } finally {
      if (mounted) setState(() {
        recording = false;
        sending = false;
      });
    }
  }

  Future<void> _sendLocation() async {
    if (blocked || sending) return;

    try {
      setState(() => sending = true);

      final position =
          await LocationService().getCurrentPosition();

      await MessageService().sendMessage(
        otherUserId: widget.otherUserId,
        otherName: widget.otherName,
        otherPhoto: widget.otherPhoto,
        type: 'location',
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } catch (e) {
      if (mounted) showAppMessage(context, 'تعذر مشاركة الموقع: $e');
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<void> _blockOrUnblock() async {
    try {
      final service = MessageService();

      if (await service.hasBlocked(widget.otherUserId)) {
        await service.unblockUser(widget.otherUserId);
        if (mounted) {
          setState(() => blocked = false);
          showAppMessage(context, 'تم إلغاء الحظر');
        }
      } else {
        await service.blockUser(widget.otherUserId);
        if (mounted) {
          setState(() => blocked = true);
          showAppMessage(context, 'تم حظر المستخدم');
        }
      }
    } catch (e) {
      if (mounted) showAppMessage(context, 'تعذر تنفيذ العملية: $e');
    }
  }

  @override
  void dispose() {
    messageSubscription?.cancel();
    controller.dispose();
    recorder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: paleGreen,
              backgroundImage: widget.otherPhoto.isNotEmpty
                  ? NetworkImage(widget.otherPhoto)
                  : null,
              child: widget.otherPhoto.isEmpty
                  ? const Icon(Icons.person, color: green)
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.otherName,
                style: const TextStyle(fontSize: 17),
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'block') _blockOrUnblock();
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'block',
                child: Text(
                  blocked ? 'إلغاء الحظر' : 'حظر المستخدم',
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (checkingBlock)
            const LinearProgressIndicator(color: green),
          if (blocked)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              color: Colors.orange.shade100,
              child: const Text(
                'هذه المحادثة محظورة. لا يمكن إرسال الرسائل.',
                textAlign: TextAlign.center,
              ),
            ),
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: MessageService().getMessages(widget.otherUserId),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Text('تعذر تحميل الرسائل'),
                  );
                }

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: green),
                  );
                }

                final messages = snapshot.data ?? [];

                if (messages.isEmpty) {
                  return const Center(
                    child: Text(
                      'ابدأ أول محادثة بينكما 🌿',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(12),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];

                    return MessageBubble(
                      message: message,
                      own: message.senderId ==
                          FirebaseAuth.instance.currentUser?.uid,
                    );
                  },
                );
              },
            ),
          ),
          if (!blocked)
            SafeArea(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
                color: Colors.white,
                child: Column(
                  children: [
                    if (recording)
                      const Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(
                          '🔴 جارٍ تسجيل الصوت... اضغط إرسال لإنهاء التسجيل',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    Row(
                      children: [
                        PopupMenuButton<String>(
                          enabled: !sending && !recording,
                          icon: const Icon(
                            Icons.add_circle_outline,
                            color: green,
                          ),
                          onSelected: (value) {
                            if (value == 'image') _sendMedia('image');
                            if (value == 'video') _sendMedia('video');
                            if (value == 'location') _sendLocation();
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'image',
                              child: Text('إرسال صورة'),
                            ),
                            PopupMenuItem(
                              value: 'video',
                              child: Text('إرسال فيديو'),
                            ),
                            PopupMenuItem(
                              value: 'location',
                              child: Text('مشاركة الموقع'),
                            ),
                          ],
                        ),
                        Expanded(
                          child: TextField(
                            controller: controller,
                            enabled: !sending && !recording,
                            minLines: 1,
                            maxLines: 4,
                            decoration: InputDecoration(
                              hintText: 'اكتب رسالة...',
                              filled: true,
                              fillColor: pageBg,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 10,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(25),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        if (controller.text.trim().isEmpty)
                          IconButton(
                            onPressed: sending
                                ? null
                                : recording
                                    ? _stopRecording
                                    : _startRecording,
                            icon: Icon(
                              recording ? Icons.stop_circle : Icons.mic,
                              color: recording ? Colors.red : green,
                              size: 28,
                            ),
                          )
                        else
                          IconButton(
                            onPressed: sending ? null : _sendText,
                            icon: const Icon(Icons.send, color: green),
                          ),
                      ],
                    ),
                    if (sending)
                      const LinearProgressIndicator(color: green),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ==========================================
// 35. فقاعة الرسالة
// ==========================================

class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool own;

  const MessageBubble({
    super.key,
    required this.message,
    required this.own,
  });

  String _time() {
    final date = message.createdAt;

    if (date == null) return '';

    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final color = own ? paleGreen : Colors.white;

    return Align(
      alignment: own ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 3,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _content(context),
            const SizedBox(height: 5),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _time(),
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                  ),
                ),
                if (own) ...[
                  const SizedBox(width: 4),
                  Icon(
                    message.status == 'read'
                        ? Icons.done_all
                        : Icons.done,
                    size: 15,
                    color: message.status == 'read'
                        ? Colors.blue
                        : Colors.grey,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    switch (message.type) {
      case 'image':
        return ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            message.mediaUrl,
            width: 220,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
          ),
        );

      case 'video':
        return SizedBox(
          width: 230,
          child: NetworkVideoPlayer(url: message.mediaUrl),
        );

      case 'audio':
        return AudioMessagePlayer(url: message.mediaUrl);

      case 'location':
        return Column(
          children: [
            const Icon(
              Icons.location_on,
              color: green,
              size: 35,
            ),
            const Text('موقع جغرافي'),
            TextButton.icon(
              onPressed: () async {
                if (message.latitude == null ||
                    message.longitude == null) {
                  return;
                }

                final uri = Uri.parse(
                  'https://www.google.com/maps/search/?api=1&query=${message.latitude},${message.longitude}',
                );

                await url_launcher.launchUrl(
                  uri,
                  mode: url_launcher.LaunchMode.externalApplication,
                );
              },
              icon: const Icon(Icons.map),
              label: const Text('فتح الموقع'),
            ),
          ],
        );

      default:
        return Text(
          message.text,
          style: const TextStyle(fontSize: 15),
        );
    }
  }
}

// ==========================================
// 36. مشغل الرسالة الصوتية
// ==========================================

class AudioMessagePlayer extends StatefulWidget {
  final String url;

  const AudioMessagePlayer({
    super.key,
    required this.url,
  });

  @override
  State<AudioMessagePlayer> createState() =>
      _AudioMessagePlayerState();
}

class _AudioMessagePlayerState extends State<AudioMessagePlayer> {
  final player = AudioPlayer();
  bool playing = false;
  bool failed = false;

  Future<void> _toggle() async {
    try {
      if (playing) {
        await player.pause();
        if (mounted) setState(() => playing = false);
      } else {
        await player.play(UrlSource(widget.url));
        if (mounted) setState(() => playing = true);
      }
    } catch (_) {
      if (mounted) setState(() => failed = true);
    }
  }

  @override
  void initState() {
    super.initState();

    player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => playing = false);
    });
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (failed) {
      return const Text('تعذر تشغيل التسجيل الصوتي');
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: _toggle,
          icon: Icon(
            playing ? Icons.pause_circle : Icons.play_circle,
            color: green,
            size: 35,
          ),
        ),
        const Text('رسالة صوتية'),
      ],
    );
  }
}
