class ApiConstants {
  ApiConstants._();

  // ----------------------------------------
  // Base URLs & Prefixes
  // ----------------------------------------
  static const String baseUrl = 'http://localhost:3000';
  static const String socketUrl = 'http://localhost:3000';
  static const String apiPrefix = '/api';

  // ----------------------------------------
  // 1. Authentication Endpoints
  // ----------------------------------------
  static const String register = '$apiPrefix/auth/register';
  static const String login = '$apiPrefix/auth/login';

  // ----------------------------------------
  // 2. Users Endpoints
  // ----------------------------------------
  static const String users = '$apiPrefix/users';
  static const String userById = '$apiPrefix/users/:id'; // GET, PATCH, DELETE
  static const String userProfilePicture = '$apiPrefix/users/:id/profile-picture'; // PATCH

  // ----------------------------------------
  // 3. Tasks Endpoints
  // ----------------------------------------
  static const String tasks = '$apiPrefix/tasks';
  static const String taskById = '$apiPrefix/tasks/:id'; // GET, PATCH, DELETE

  // ----------------------------------------
  // 4. Training Plans Endpoints
  // ----------------------------------------
  static const String trainingPlans = '$apiPrefix/training-plans';
  static const String trainingPlanById = '$apiPrefix/training-plans/:id'; // GET, PATCH, DELETE

  // ----------------------------------------
  // 5. Attendance Endpoints
  // ----------------------------------------
  static const String clockIn = '$apiPrefix/attendance/clock-in';
  static const String clockOut = '$apiPrefix/attendance/clock-out/:id'; // PATCH
  static const String markStatus = '$apiPrefix/attendance/mark-status';
  static const String attendance = '$apiPrefix/attendance'; // GET

  // ----------------------------------------
  // 6. Messages Endpoints
  // ----------------------------------------
  static const String messages = '$apiPrefix/messages'; // POST
  static const String messagesConversation = '$apiPrefix/messages/conversation'; // GET
  static const String readMessage = '$apiPrefix/messages/:id/read'; // PATCH

  // ----------------------------------------
  // 7. Notifications Endpoints
  // ----------------------------------------
  static const String notifications = '$apiPrefix/notifications'; // POST, GET
  static const String readNotification = '$apiPrefix/notifications/:id/read'; // PATCH
}
