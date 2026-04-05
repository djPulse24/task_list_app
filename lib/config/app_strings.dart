/// Centralized strings for the entire application
class AppStrings {
  // Prevent instantiation
  AppStrings._();

  // ============ App ============
  static const String appName = 'TaskFlow';
  static const String appTagline = 'Sign in to manage your tasks';

  // ============ Authentication ============
  static const String loginScreenTitle = 'TaskFlow';
  static const String loginScreenSubtitle = 'Sign in to manage your tasks';
  static const String usernameLabel = 'Username';
  static const String passwordLabel = 'Password';
  static const String signInButton = 'Sign In';
  static const String signInHint = 'Enter username';
  static const String passwordHint = 'Enter password';
  static const String invalidCredentials = 'Invalid username or password';
  static const String demoCredentialsTitle = 'Demo Credentials';
  static const String demoCredentialsFormat = 'admin / admin123';

  // ============ Todo List Screen ============
  static const String helloPrefix = 'Hello, ';
  static const String noTasksHere = 'No tasks here';
  static const String tapToAddTask = 'Tap + to add a new task';
  static const String addTaskButton = 'Add Task';
  static const String logoutButton = 'Logout';
  static const String searchTasks = 'Search tasks...';

  // ============ Todo Stats ============
  static const String progressLabel = 'Progress';
  static const String totalLabel = 'Total';
  static const String doneLabel = 'Done';
  static const String pendingLabel = 'Pending';
  static const String syncingLabel = 'Syncing...';

  // ============ Tab Labels ============
  static const String tabAll = 'All';
  static const String tabPending = 'Pending';
  static const String tabDone = 'Done';

  // ============ Todo Actions ============
  static const String undoAction = 'Undo';
  static const String doneAction = 'Done';
  static const String deleteAction = 'Delete';
  static const String cancelAction = 'Cancel';
  static const String localBadge = 'Local';
  static const String pendingSyncBadge = 'Pending sync';

  // ============ Add Todo Dialog ============
  static const String newTaskTitle = 'New Task';
  static const String newTaskSubtitle = 'What do you need to get done?';
  static const String newTaskHint = 'e.g. Buy groceries, Call dentist...';
  static const String taskMinLength = 'Task must be at least 3 characters';
  static const String taskRequired = 'Please enter a task';

  // ============ Connectivity ============
  static const String offlineMessage = 'You\'re offline — changes will sync when connected';
  static const String deletedMessage = 'Deleted: ';

  // ============ Error Messages ============
  static const String connectionError = 'Connection Error';
  static const String failedToLoadTodos = 'Failed to load todos';
  static const String failedToCreateTodo = 'Failed to create task';
  static const String failedToUpdateTodo = 'Failed to update task';
  static const String failedToDeleteTodo = 'Failed to delete task';
  static const String networkError = 'Network error';
  static const String refreshFailed = 'Refresh failed';
  static const String refreshFailedMessage = 'Refresh failed: ';
  static const String failedToAddTask = 'Failed to add task: ';
  static const String failedToUpdateTaskMessage = 'Failed to update task';
  static const String failedToDeleteTaskMessage = 'Failed to delete task';

  // ============ Button Labels ============
  static const String retryButton = 'Retry';
  static const String refreshButton = 'Refresh';

  // ============ Tooltips ============
  static const String visibilityToggle = 'Toggle password visibility';

  // ============ Logging Tags ============
  static const String tagApiService = 'TodoApiService';
  static const String tagCacheService = 'LocalCacheService';
  static const String tagConnectivityService = 'ConnectivityService';
  static const String tagTodoRepository = 'TodoRepository';
  static const String tagTodoBloc = 'TodoBloc';
  static const String tagLoginScreen = 'LoginScreen';
  static const String tagTodoListScreen = 'TodoListScreen';
  static const String tagConnectivityBanner = 'ConnectivityBanner';
  static const String tagAuthBloc = 'AuthBloc';
  static const String tagLogService = 'LogService';

  // ============ Status Messages ============
  static const String syncingPending = 'Syncing...';
  static const String online = 'online';
  static const String offline = 'offline';
  static const String todoCreatedOnServer = 'Todo created on server';
  static const String todoToggled = 'Todo toggled on server';
  static const String todoDeleted = 'Todo deleted on server';
  static const String todoAddedLocally = 'Todo added locally';
  static const String todoToggleQueued = 'Todo toggle queued for sync';
  static const String todoDeletionQueued = 'Todo deletion queued for sync';

  // ============ Formatting ============
  static const String percentFormat = '%';
  static const String slashFormat = ' / ';
  static const String colonFormat = ': ';

  // ============ API Service Strings ============
  static const String fetchingTodos = 'Fetching todos';
  static const String userId = 'userId';
  static const String page = 'page';
  static const String successfullyFetchedTodos = 'Successfully fetched todos';
  static const String creatingTodo = 'Creating todo';
  static const String successfullyCreatedTodo = 'Successfully created todo';
  static const String updatingTodo = 'Updating todo';
  static const String successfullyUpdatedTodo = 'Successfully updated todo';
  static const String deletingTodo = 'Deleting todo';
  static const String successfullyDeletedTodo = 'Successfully deleted todo';
  static const String failedToFetchTodos = 'Failed to fetch todos';
  static const String requestFailed = 'Request failed';
  static const String retryingIn = 'retrying in';
  static const String attempt = 'attempt';
  static const String disposingApiService = 'Disposing API service';

  // ============ HTTP Headers ============
  static const String acceptHeader = 'Accept';
  static const String contentTypeHeader = 'Content-Type';
  static const String applicationJson = 'application/json';

  // ============ API Endpoints ============
  static const String todosEndpoint = '/todos';
  static const String completedKey = 'completed';
  static const String titleKey = 'title';
  static const String pageKey = '_page';
  static const String limitKey = '_limit';

  // ============ Status Codes ============
  static const String statusLabel = 'status';
  static const String status200 = '200';
  static const String status201 = '201';

  // ============ Log Messages ============
  static const String statusCode = 'Status';
  static const String seconds = 's';

  // ============ Cache Service Strings ============
  static const String todoBoxName = 'todos';
  static const String pendingOpsKey = 'pending_operations';
  static const String lastSyncKey = 'last_sync_timestamp';
  static const String initializingCacheService = 'Initializing cache service';
  static const String registeredTodoAdapter = 'Registered TodoAdapter';
  static const String cacheInitialized = 'Cache initialized';
  static const String cachedTodos = 'Cached todos';
  static const String pendingOps = 'Pending ops';
  static const String failedToInitializeCache = 'Failed to initialize cache';
  static const String cacheNotInitialized =
      'Cache not initialized. Call init() first.';
  static const String savingTodosToCache = 'Saving todos to cache';
  static const String successfullySavedTodosToCache =
      'Successfully saved todos to cache';
  static const String failedToSaveTodos = 'Failed to save todos';
  static const String savingTodo = 'Saving todo';
  static const String id = 'id';
  static const String uuid = 'uuid';
  static const String savedLocalTodoWithHashKey =
      'Saved local todo with hash key';
  static const String savedServerTodoWithId = 'Saved server todo with id';
  static const String failedToSaveTodo = 'Failed to save todo';
  static const String deletingTodoFromCache = 'Deleting todo from cache';
  static const String deletedLocalTodoWithHashKey =
      'Deleted local todo with hash key';
  static const String deletedServerTodoWithId = 'Deleted server todo with id';
  static const String failedToDeleteTodoFromCache =
      'Failed to delete todo from cache';
  static const String retrievedTodosFromCache = 'Retrieved todos from cache';
  static const String failedToGetCachedTodos = 'Failed to get cached todos';
  static const String failedToGetCachedTodo = 'Failed to get cached todo';
  static const String addingPendingOperation = 'Adding pending operation';
  static const String type = 'type';
  static const String unknown = 'unknown';
  static const String pendingOperationsCount = 'Pending operations count';
  static const String failedToAddPendingOperation =
      'Failed to add pending operation';
  static const String clearingPendingOperations = 'Clearing pending operations';
  static const String failedToClearPendingOperations =
      'Failed to clear pending operations';
  static const String gettingCachedPendingOperations =
      'Getting cached pending operations';
  static const String count = 'count';
  static const String loadedPendingOperations =
      'Loaded pending operations from preferences';
  static const String failedToLoadPendingOperations =
      'Failed to load pending operations';
  static const String failedToParseOperations =
      'Failed to parse pending operations from preferences';
  static const String updatedLastSyncTimestamp = 'Updated last sync timestamp';
  static const String failedToUpdateLastSync = 'Failed to update last sync';
  static const String lastSync = 'Last sync';
  static const String failedToGetLastSync = 'Failed to get last sync';
  static const String clearingAllCache = 'Clearing all cache';
  static const String cacheCleared = 'Cache cleared successfully';
  static const String failedToClearCache = 'Failed to clear cache';
  static const String disposingCacheService = 'Disposing cache service';
  static const String errorDisposingCacheService =
      'Error disposing cache service';

  // ============ Log Service Strings ============
  static const String logPrefix = '🔷';
  static const String debugLevel = '🐛 DEBUG';
  static const String infoLevel = 'ℹ️  INFO';
  static const String warningLevel = '⚠️  WARNING';
  static const String errorLevel = '❌ ERROR';
  static const String exception = 'Exception';
  static const String logSeparator = ' at ';

  // ============ Todo Repository Strings ============
  static const String gettingTodos = 'Getting todos';
  static const String onlineLabel = 'online';
  static const String successfullyFetchedTodosRepo =
      'Successfully fetched todos';
  static const String localOnlyLabel = 'Local-only';
  static const String apiCallFailedFallingBack = 'API call failed, falling back to cache';
  static const String offlineReturningCached = 'Offline - returning cached todos';
  static const String addingTodo = 'Adding todo';
  static const String savedOptimisticLocalTodo =
      'Saved optimistic local todo';
  static const String todoCreatedOnServerRepo = 'Todo created on server';
  static const String failedToCreateOnServerQueuing =
      'Failed to create on server, queuing for sync';
  static const String todoAddedLocallyRepo = 'Todo added locally';
  static const String togglingTodo = 'Toggling todo';
  static const String todoToggledOnServerRepo = 'Todo toggled on server';
  static const String failedToToggleOnServerReverting =
      'Failed to toggle on server, reverted';
  static const String deletingTodoRepo = 'Deleting todo';
  static const String todoDeletedOnServerRepo = 'Todo deleted on server';
  static const String failedToDeleteOnServerRestoring =
      'Failed to delete on server, restored';
  static const String todoDeletionQueuedForSyncRepo =
      'Todo deletion queued for sync';
  static const String cannotSyncOffline = 'Cannot sync - offline';
  static const String noPendingOpsToSync = 'No pending operations to sync';
  static const String startingSync = 'Starting sync of pending operations';
  static const String syncingOperationType = 'Syncing operation';
  static const String syncedCreateOp = 'Synced create operation';
  static const String syncedUpdateOp = 'Synced update operation';
  static const String syncedDeleteOp = 'Synced delete operation';
  static const String failedToSyncOp = 'Failed to sync operation';
  static const String syncCompleted = 'Sync completed';
  static const String serverIdLabel = 'server id';

  // ============ Auth Bloc Strings ============
  static const String initializingAuthBloc = 'Initializing AuthBloc';
  static const String loginAttempt = 'Login attempt for username';
  static const String loginSuccessful = 'Login successful';
  static const String userLabel = 'user';
  static const String loginFailedInvalidCreds = 'Login failed - invalid credentials';
  static const String errorDuringLogin = 'Error during login';
  static const String anErrorOccurredDuringLogin =
      'An error occurred during login';
  static const String logoutEventTriggered = 'Logout event triggered';
  static const String logoutSuccessful = 'Logout successful';
  static const String errorDuringLogout = 'Error during logout';
  static const String checkingAuthState = 'Checking authentication state';
  static const String authStateFound = 'Auth state found';
  static const String noAuthStateFound = 'No auth state found';
  static const String errorCheckingAuth = 'Error checking auth';
  static const String loggedInUser = 'logged_in_user';
  static const String loggedInUserId = 'logged_in_user_id';
  static const String exampleEmailFormat = '@example.com';

  // ============ Todo Bloc Strings ============
  static const String loadingTodos = 'Loading todos';
  static const String todosLoadedSuccessfully = 'Todos loaded successfully';
  static const String failedToLoadTodosBloc = 'Failed to load todos';
  static const String refreshingTodos = 'Refreshing todos';
  static const String todosRefreshedSuccessfully = 'Todos refreshed successfully';
  static const String refreshFailedShowingErrorState =
      'Refresh failed, showing error state';
  static const String addTodoEventTriggered = 'Add todo event triggered';
  static const String todoAddedSuccessfully = 'Todo added successfully';
  static const String errorInAddTodo = 'Error in addTodo';
  static const String togglingTodoBloc = 'Toggling todo';
  static const String todoToggledSuccessfully = 'Todo toggled successfully';
  static const String failedToToggleTodoReverting =
      'Failed to toggle todo, reverting';
  static const String deletingTodoBloc = 'Deleting todo';
  static const String todoDeletedSuccessfully = 'Todo deleted successfully';
  static const String failedToDeleteTodoReverting =
      'Failed to delete todo, reverting';
  static const String searchingTodos = 'Searching todos';
  static const String query = 'query';
  static const String syncingPendingOps = 'Syncing pending operations';
  static const String syncCompletedSuccessfully = 'Sync completed successfully';
  static const String syncFailedBloc = 'Sync failed';
  static const String connectedTriggering = 'Connected - triggering sync';
  static const String closingTodoBloc = 'Closing TodoBloc';
  static const String connectivityChangedEvent = 'Connectivity changed event';

  // ============ API Error Messages ============
  static const String networkErrorMessage =
      'Network connection failed. Please check your internet connection.';
  static const String serverErrorMessage = 'Server error';
  static const String timeoutErrorMessage =
      'Request timeout. The server took too long to respond.';
  static const String unknownErrorMessage = 'An unknown error occurred';
  static const String parsingErrorMessage = 'Failed to parse server response';
  static const String todoNotFound = 'Todo not found';
  static const String somethingWentWrong = 'Something went wrong';

  /// ============ Additional Log Strings ============

// Generic
  static const String requestUri = 'Request URI';
  static const String requestBody = 'Request body';
  static const String noTodosFound = 'No todos found';
  static const String maxRetriesExceeded = 'Max retries exceeded';

// Sync Tracker
  static const String trackedSyncedTodo = 'Tracked synced todo';
  static const String failedToTrackSyncedTodo = 'Failed to track synced todo';
  static const String failedToGetSyncedIds = 'Failed to get synced todo IDs';
  static const String clearedSyncedTracking = 'Cleared synced todos tracking';
  static const String failedToClearTracking = 'Failed to clear tracking';

  // Repository
  static const String optimisticUpdateCache = 'Optimistic update in cache';
  static const String optimisticDeleteCache = 'Optimistic delete from cache';
  static const String todoUpdatedLocallyOnly = 'Todo updated locally only';
  static const String todoDeletedLocallyOnly = 'Todo deleted locally only';

  // ============ Mock Credentials ============
  static const String adminUsername = 'admin';
  static const String adminPassword = 'admin123';
  static const String adminEmail = 'admin@example.com';
  static const String userUsername = 'user';
  static const String userPassword = 'user123';
  static const String userEmail = 'user@example.com';
  static const String demoUsername = 'demo';
  static const String demoPassword = 'demo';
  static const String demoEmail = 'demo@example.com';
}