import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'injection_container.dart' as di;
import 'features/auth/presentation/pages/phone_auth_page.dart';
import 'features/chat/presentation/pages/chat_list_page.dart';
import 'features/auth/presentation/bloc/phone_auth_bloc.dart';
import 'features/chat/presentation/bloc/chat_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await di.init();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Provide both blocs at the app level (above MaterialApp)
        BlocProvider(create: (context) => di.sl<PhoneAuthBloc>()),
        BlocProvider(create: (context) => di.sl<ChatBloc>()),
      ],
      child: MaterialApp(
        title: 'Chat App',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (snapshot.hasData) {
              // ChatBloc is now available from the root MultiBlocProvider
              return ChatListPage(currentUserId: snapshot.data!.uid);
            }

            return PhoneAuthPage();
          },
        ),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}