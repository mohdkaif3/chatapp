import 'package:get_it/get_it.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Core
import 'core/errors/error_handler.dart';

// Auth Feature
import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/send_otp_usecase.dart';
import 'features/auth/domain/usecases/verify_otp_usecase.dart';
import 'features/auth/presentation/bloc/phone_auth_bloc.dart';

// Chat Feature - Add these imports
import 'features/chat/data/datasources/chat_remote_data_source.dart';
import 'features/chat/data/repositories/chat_repository_impl.dart';
import 'features/chat/domain/repositories/chat_repository.dart';
import 'features/chat/domain/usecases/send_message_usecase.dart';
import 'features/chat/domain/usecases/get_chats_usecase.dart';
import 'features/chat/domain/usecases/stream_chats_usecase.dart'; // Add this
import 'features/chat/domain/usecases/create_chat_usecase.dart';
import 'features/chat/presentation/bloc/chat_bloc.dart';

final GetIt sl = GetIt.instance;

Future<void> init() async {
  //! External Dependencies
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);

  //! Core
  sl.registerLazySingleton(() => ErrorHandler());

  //! Features - Auth
  // Bloc
  sl.registerFactory(() => PhoneAuthBloc(
    sendOTPUseCase: sl(),
    verifyOTPUseCase: sl(),
  ));

  // Use cases
  sl.registerLazySingleton(() => SendOTPUseCase(sl()));
  sl.registerLazySingleton(() => VerifyOTPUseCase(sl()));

  // Repository
  sl.registerLazySingleton<AuthRepository>(
        () => AuthRepositoryImpl(remoteDataSource: sl()),
  );

  // Data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
        () => AuthRemoteDataSourceImpl(firebaseAuth: sl()),
  );

  //! Features - Chat
  // Bloc
  sl.registerFactory(() => ChatBloc(
    getChatsUseCase: sl(),
    streamMessagesUseCase: sl(), // Use StreamMessagesUseCase
    sendMessageUseCase: sl(),
    createChatUseCase: sl(),
  ));

  // Use cases
  sl.registerLazySingleton(() => GetChatsUseCase(sl()));
  sl.registerLazySingleton(() => StreamMessagesUseCase(sl())); // Add this
  sl.registerLazySingleton(() => SendMessageUseCase(sl()));
  sl.registerLazySingleton(() => CreateChatUseCase(sl()));

  // Repository
  sl.registerLazySingleton<ChatRepository>(
        () => ChatRepositoryImpl(remoteDataSource: sl(), errorHandler: sl()),
  );

  // Data sources
  sl.registerLazySingleton<ChatRemoteDataSource>(
        () => ChatRemoteDataSourceImpl(firestore: sl()),
  );
}