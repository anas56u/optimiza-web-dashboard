import 'package:http/http.dart' as http;
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Core
import 'core/network/http_api_client.dart';

// Auth Feature
import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/login_usecase.dart';
import 'features/auth/presentation/providers/auth_provider.dart';

// Tasks Feature
import 'features/tasks/data/datasources/task_remote_data_source.dart';
import 'features/tasks/data/repositories/task_repository_impl.dart';
import 'features/tasks/domain/repositories/task_repository.dart';
import 'features/tasks/domain/usecases/create_task_usecase.dart';
import 'features/tasks/domain/usecases/delete_task_usecase.dart';
import 'features/tasks/domain/usecases/update_task_status_usecase.dart';
import 'features/tasks/domain/usecases/get_tasks_usecase.dart';
import 'features/tasks/presentation/providers/task_provider.dart';

// Training Plans Feature
import 'features/training_plans/data/datasources/training_plan_remote_data_source.dart';
import 'features/training_plans/data/repositories/training_plan_repository_impl.dart';
import 'features/training_plans/domain/repositories/training_plan_repository.dart';
import 'features/training_plans/domain/usecases/create_training_plan_usecase.dart';
import 'features/training_plans/domain/usecases/delete_training_plan_usecase.dart';
import 'features/training_plans/domain/usecases/get_training_plan_by_id_usecase.dart';
import 'features/training_plans/domain/usecases/get_training_plans_usecase.dart';
import 'features/training_plans/domain/usecases/update_training_plan_usecase.dart';
import 'features/training_plans/domain/usecases/get_trainees_usecase.dart';
import 'features/training_plans/presentation/providers/training_plan_provider.dart';

// Users Feature
import 'features/users/data/datasources/user_remote_data_source.dart';
import 'features/users/data/datasources/user_remote_data_source_impl.dart';
import 'features/users/data/repositories/user_repository_impl.dart';
import 'features/users/domain/repositories/user_repository.dart';
import 'features/users/domain/usecases/create_user_usecase.dart';
import 'features/users/domain/usecases/delete_user_usecase.dart';
import 'features/users/domain/usecases/get_users_usecase.dart';
import 'features/users/domain/usecases/update_user_usecase.dart';
import 'features/users/domain/usecases/upload_profile_picture_usecase.dart';
import 'features/users/presentation/providers/user_provider.dart';

// Notifications Feature
import 'features/notifications/data/datasources/notification_remote_data_source.dart';
import 'features/notifications/data/datasources/notification_remote_data_source_impl.dart';
import 'features/notifications/data/repositories/notification_repository_impl.dart';
import 'features/notifications/domain/repositories/notification_repository.dart';
import 'features/notifications/domain/usecases/get_notifications_usecase.dart';
import 'features/notifications/domain/usecases/create_notification_usecase.dart';
import 'features/notifications/domain/usecases/mark_notification_read_usecase.dart';
import 'features/notifications/presentation/providers/notification_provider.dart';

// Messages Feature
import 'features/messages/data/datasources/message_remote_data_source.dart';
import 'features/messages/data/datasources/message_remote_data_source_impl.dart';
import 'features/messages/data/repositories/message_repository_impl.dart';
import 'features/messages/domain/repositories/message_repository.dart';
import 'features/messages/domain/usecases/send_message_usecase.dart';
import 'features/messages/domain/usecases/get_conversation_usecase.dart';
import 'features/messages/domain/usecases/mark_message_read_usecase.dart';
import 'features/messages/presentation/providers/message_provider.dart';

final sl = GetIt.instance; // sl stands for Service Locator

Future<void> init() async {
  // 1. Core
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  sl.registerLazySingleton(() => http.Client());
  sl.registerLazySingleton(() => HttpApiClient(sl(), sl()));

  // 2. Data Sources
  sl.registerLazySingleton<RemoteDataSource>(
    () => RemoteDataSourceImpl(sl(), sl()),
  );
  sl.registerLazySingleton<TaskRemoteDataSource>(
    () => TaskRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<TrainingPlanRemoteDataSource>(
    () => TrainingPlanRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<UserRemoteDataSource>(
    () => UserRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<NotificationRemoteDataSource>(
    () => NotificationRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<MessageRemoteDataSource>(
    () => MessageRemoteDataSourceImpl(apiClient: sl()),
  );

  // 3. Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => RepositoryImpl(sl()),
  );
  sl.registerLazySingleton<TaskRepository>(
    () => TaskRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<TrainingPlanRepository>(
    () => TrainingPlanRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<MessageRepository>(
    () => MessageRepositoryImpl(remoteDataSource: sl()),
  );

  // 4. UseCases
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => GetTasksUseCase(sl()));
  sl.registerLazySingleton(() => CreateTaskUseCase(sl()));
  sl.registerLazySingleton(() => UpdateTaskStatusUseCase(sl()));
  sl.registerLazySingleton(() => DeleteTaskUseCase(sl()));
  
  sl.registerLazySingleton(() => GetTrainingPlansUseCase(sl()));
  sl.registerLazySingleton(() => GetTrainingPlanByIdUseCase(sl()));
  sl.registerLazySingleton(() => CreateTrainingPlanUseCase(sl()));
  sl.registerLazySingleton(() => UpdateTrainingPlanUseCase(sl()));
  sl.registerLazySingleton(() => DeleteTrainingPlanUseCase(sl()));
  sl.registerLazySingleton(() => GetTraineesUseCase(sl()));

  sl.registerLazySingleton(() => GetUsersUseCase(sl()));
  sl.registerLazySingleton(() => CreateUserUseCase(sl()));
  sl.registerLazySingleton(() => UpdateUserUseCase(sl()));
  sl.registerLazySingleton(() => DeleteUserUseCase(sl()));
  sl.registerLazySingleton(() => UploadProfilePictureUseCase(sl()));

  sl.registerLazySingleton(() => GetNotificationsUseCase(sl()));
  sl.registerLazySingleton(() => CreateNotificationUseCase(sl()));
  sl.registerLazySingleton(() => MarkNotificationReadUseCase(sl()));

  sl.registerLazySingleton(() => SendMessageUseCase(sl()));
  sl.registerLazySingleton(() => GetConversationUseCase(sl()));
  sl.registerLazySingleton(() => MarkMessageReadUseCase(sl()));

  // 5. Providers
  sl.registerFactory(() => AuthProvider(sl()));
  sl.registerFactory(() => TaskProvider(sl(), sl(), sl(), sl()));
  sl.registerFactory(() => TrainingPlanProvider(
        getTrainingPlansUseCase: sl(),
        createTrainingPlanUseCase: sl(),
        updateTrainingPlanUseCase: sl(),
        deleteTrainingPlanUseCase: sl(),
        getTraineesUseCase: sl(),
      ));
  sl.registerFactory(() => UserProvider(
        getUsersUseCase: sl(),
        createUserUseCase: sl(),
        updateUserUseCase: sl(),
        deleteUserUseCase: sl(),
        uploadProfilePictureUseCase: sl(),
      ));
  sl.registerFactory(() => NotificationProvider(
        getNotificationsUseCase: sl(),
        createNotificationUseCase: sl(),
        markNotificationReadUseCase: sl(),
      ));
  sl.registerFactory(() => MessageProvider(
        getConversationUseCase: sl(),
        sendMessageUseCase: sl(),
        markMessageReadUseCase: sl(),
      ));
}

