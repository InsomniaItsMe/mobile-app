import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

const webVapidKey = String.fromEnvironment('FCM_WEB_VAPID_KEY');

final messengerKey = GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'AIzaSyCzIDNNRUPXefkYl9nQpZ-yroyEQiHoTKA',
        authDomain: 'mobile-app-2da33.firebaseapp.com',
        projectId: 'mobile-app-2da33',
        storageBucket: 'mobile-app-2da33.firebasestorage.app',
        messagingSenderId: '46233112628',
        appId: '1:46233112628:web:063eab79cfe3c02d44ba61',
        measurementId: 'G-6JEZMHYMR9',
      ),
    );
  } else {
    await Firebase.initializeApp();
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scaffoldMessengerKey: messengerKey,
      debugShowCheckedModeBanner: false,
      title: 'Mobile App',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  StreamSubscription<RemoteMessage>? subscription;

  String? token;
  String status = '';
  bool busy = false;

  @override
  void initState() {
    super.initState();

    subscription = FirebaseMessaging.onMessage.listen((message) {
      final messenger = messengerKey.currentState;

      if (!mounted || messenger == null) return;

      final title = message.notification?.title ?? 'Уведомление';
      final body = message.notification?.body ?? '';

      messenger.hideCurrentMaterialBanner();

      messenger.showMaterialBanner(
        MaterialBanner(
          backgroundColor: const Color(0xFF176B58),
          leading: const Icon(
            Icons.notifications_active,
            color: Colors.white,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              Text(
                body,
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => messenger.hideCurrentMaterialBanner(),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
              ),
              child: const Text('Закрыть'),
            ),
          ],
        ),
      );
    });
  }

  @override
  void dispose() {
    subscription?.cancel();
    super.dispose();
  }

  Future<void> enablePush() async {
    if (busy) return;

    setState(() {
      busy = true;
      status = 'Подключение...';
    });

    try {
      if (kIsWeb && webVapidKey.isEmpty) {
        throw Exception('Не задан FCM_WEB_VAPID_KEY');
      }

      final messaging = FirebaseMessaging.instance;

      if (kIsWeb && !await messaging.isSupported()) {
        throw Exception('Браузер не поддерживает FCM');
      }

      final settings = await messaging.requestPermission();

      if (settings.authorizationStatus != AuthorizationStatus.authorized &&
          settings.authorizationStatus != AuthorizationStatus.provisional) {
        if (mounted) {
          setState(() => status = 'Уведомления запрещены');
        }
        return;
      }

      String? result;

      if (kIsWeb) {
        for (int attempt = 0; attempt < 6; attempt++) {
          try {
            result = await messaging.getToken(
              vapidKey: webVapidKey,
              serviceWorkerScriptPath:
                  Uri.base.resolve('firebase-messaging-sw.js').toString(),
            );
            break;
          } catch (e) {
            final workerNotReady = e
                .toString()
                .toLowerCase()
                .contains('no active service worker');

            if (!workerNotReady || attempt == 5) rethrow;

            await Future.delayed(const Duration(seconds: 1));
          }
        }
      } else {
        result = await messaging.getToken();
      }

      if (!mounted) return;

      setState(() {
        token = result;
        status = result == null
            ? 'Токен недоступен'
            : 'Уведомления подключены';
      });
    } catch (e) {
      if (mounted) {
        setState(() => status = 'Ошибка: $e');
      }
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  Future<void> copyToken() async {
    if (token == null) return;

    await Clipboard.setData(ClipboardData(text: token!));

    if (!mounted) return;

    messengerKey.currentState?.showSnackBar(
      const SnackBar(
        content: Text('FCM-токен скопирован'),
      ),
    );
  }

  Future<void> login(BuildContext context) async {
    try {
      final provider = GithubAuthProvider();

      if (kIsWeb) {
        await FirebaseAuth.instance.signInWithPopup(provider);
      } else {
        await FirebaseAuth.instance.signInWithProvider(provider);
      }
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: $e')),
      );
    }
  }

  Future<void> logout() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      if (!mounted) return;

      messengerKey.currentState?.showSnackBar(
        SnackBar(content: Text('Ошибка выхода: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Авторизация'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              final user = snapshot.data;

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.account_circle,
                    size: 90,
                  ),

                  const SizedBox(height: 20),

                  Text(
                    user == null
                        ? 'Вход в приложение'
                        : 'Вы вошли как: ${user.displayName ?? user.email ?? user.uid}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 22),
                  ),

                  const SizedBox(height: 24),

                  if (user == null)
                    FilledButton(
                      onPressed: () => login(context),
                      child: const Text('Войти через GitHub'),
                    )
                  else
                    FilledButton(
                      onPressed: logout,
                      child: const Text('Выйти из аккаунта'),
                      if (FirebaseAuth.instance.currentUser != null)
  Padding(
    padding: const EdgeInsets.only(top: 12),
    child: FilledButton.icon(
      icon: const Icon(Icons.person),
      label: const Text('Личный кабинет'),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ProfilePage(),
          ),
        );
      },
    ),
  ),
                    ),

                  const SizedBox(height: 16),

                  OutlinedButton.icon(
                    onPressed: busy ? null : enablePush,
                    icon: const Icon(Icons.notifications),
                    label: const Text('Включить уведомления'),
                  ),

                  if (status.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        status,
                        textAlign: TextAlign.center,
                      ),
                    ),

                  if (token != null)
                    TextButton.icon(
                      onPressed: copyToken,
                      icon: const Icon(Icons.copy),
                      label: const Text('Скопировать FCM-токен'),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
class ProfilePage extends StatefulWidget {
const ProfilePage({super.key});

@override
State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
late Future<User?> userFuture;

@override
void initState() {
super.initState();
userFuture = loadUser();
}

Future<User?> loadUser() async {
final user = FirebaseAuth.instance.currentUser;

if (user == null) return null;

await user.reload();

return FirebaseAuth.instance.currentUser;
}

void refreshProfile() {
setState(() {
userFuture = loadUser();
});
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: const Text('Личный кабинет'),
centerTitle: true,
),
body: FutureBuilder<User?>(
future: userFuture,
builder: (context, snapshot) {
if (snapshot.connectionState ==
ConnectionState.waiting) {
return const Center(
child: CircularProgressIndicator(),
);
}

      if (snapshot.hasError) {
        return Center(
          child: FilledButton(
            onPressed: refreshProfile,
            child: const Text('Повторить загрузку'),
          ),
        );
      }

      final user = snapshot.data;

      if (user == null) {
        return const Center(
          child: Text('Пользователь не авторизован'),
        );
      }

      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 420,
            ),
            child: Card(
              elevation: 5,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.account_circle,
                      size: 100,
                      color: Colors.blue,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user.displayName ?? 'Пользователь',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ListTile(
                      leading: const Icon(Icons.email),
                      title: const Text('Email'),
                      subtitle: Text(
                        user.email ?? 'Не указан',
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.badge),
                      title: const Text('ID пользователя'),
                      subtitle: Text(user.uid),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: refreshProfile,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Обновить данные'),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Назад'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  ),
);
}
}
