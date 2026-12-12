class AppStrings {
  AppStrings._();

  static const String appName = 'Beat the Scroll';
  static const String appTagline = 'Focus more. Scroll less.';
  static const String loadingYourSpace = 'Getting your focus space ready';

  // Auth
  static const String login = 'Log in';
  static const String signUp = 'Sign up';
  static const String logout = 'Log out';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String noAccount = "Don't have an account? Sign up";
  static const String haveAccount = 'Already have an account? Log in';
  static const String checkEmail = 'Check your email to confirm your account.';

  // Home dashboard
  static const String home = 'Home';
  static const String goodMorning = 'Good morning';
  static const String goodAfternoon = 'Good afternoon';
  static const String goodEvening = 'Good evening';
  static const String hello = 'Hello';
  static const String student = 'Student';
  static const String homeSubtitle = 'Put the phone down and make today count.';
  static const String sessionsDone = 'Sessions Done';
  static const String focusTime = 'Focus Time';
  static const String dayStreak = 'Day Streak';
  static const String todaysGoal = "Today's Goal";
  static const String keepGoing = 'Keep going!';
  static const String goalReached = 'Goal reached!';
  static const String goalCloserPrefix = "You're ";
  static const String goalCloserSuffix = '% of the way to your goal.';
  static const String recentSessions = 'Recent Sessions';
  static const String seeAll = 'See all';
  static const String noSessionsYet =
      'No sessions yet. Start your first focus!';
  static const String completed = 'Completed';
  static const String inProgress = 'In progress';
  static const String cancelled = 'Cancelled';
  static const String points = 'pts';
  static const String toggleTheme = 'Toggle theme';

  // Bottom nav
  static const String navHome = 'Home';
  static const String navPlaces = 'Places';
  static const String navFocus = 'Focus';
  static const String navFavourites = 'Favourites';
  static const String navProgress = 'Progress';
  static const String comingSoon =
      'Coming soon: a teammate is building this screen.';
  static const String welcome = 'Welcome';
  static const String notes = 'Notes';
  static const String addNote = 'Add note';
  static const String noNotes = 'No notes yet';

  // Common
  static const String error = 'Error';
  static const String success = 'Success';
  static const String retry = 'Retry';
  static const String somethingWentWrong = 'Something went wrong';
  static const String requiredField = 'This field is required';
  static const String invalidEmail = 'Enter a valid email';
  static const String shortPassword = 'Password must be at least 6 characters';

  // Auth extra
  static const String name = 'Full name';
  static const String confirmPassword = 'Confirm password';
  static const String passwordsDontMatch = 'Passwords do not match';
  static const String shortName = 'Name must be at least 2 characters';
  static const String welcomeBack = 'Welcome back';
  static const String createAccount = 'Create your account';
  static const String loginSubtitle = 'Log in to keep your focus streak alive.';
  static const String signUpSubtitle = 'Start beating the scroll today.';
  static const String profileMissing =
      'Profile not found. Run supabase/schema.sql first.';

  // Timer
  static const String focusTimer = 'Focus Timer';
  static const String chooseDuration = 'Choose a duration';
  static const String sessionTitleHint = 'What are you studying? (optional)';
  static const String start = 'Start';
  static const String pause = 'Pause';
  static const String resume = 'Resume';
  static const String giveUp = 'Give up';
  static const String complete = 'Complete';
  static const String focusing = 'Stay focused';
  static const String paused = 'Paused';
  static const String readyToFocus = 'Ready to focus';
  static const String pausedLeftApp =
      'Timer paused because you left the app. Time away does not count.';
  static const String sessionRestored =
      'We restored your unfinished session. Tap Resume to continue.';
  static const String sessionComplete = 'Session complete!';
  static const String youEarned = 'You earned';
  static const String giveUpConfirm =
      'Give up this session? You will get no points.';
  static const String yes = 'Yes';
  static const String no = 'No';
  static const String ok = 'OK';
  static const String demoMinute = '1 min demo';
  static const String minutes = 'min';

  // Progress
  static const String progress = 'Progress & Rewards';
  static const String todayFocus = 'Today';
  static const String dailyGoal = 'Daily goal';
  static const String editGoal = 'Edit daily goal';
  static const String goalMinutes = 'Goal in minutes (10-960)';
  static const String invalidGoal = 'Enter a number from 10 to 960';
  static const String save = 'Save';
  static const String totalPoints = 'Total points';
  static const String bestStreak = 'Best streak';
  static const String badges = 'Badges';
  static const String history = 'Session history';
  static const String leaderboard = 'Leaderboard';
  static const String you = 'You';
  static const String goalSaved = 'Daily goal saved';

  // Places
  static const String nearbyPlaces = 'Nearby Places';
  static const String searchPlaces = 'Search by name or address';
  static const String all = 'All';
  static const String library = 'Library';
  static const String cafe = 'Café';
  static const String studyCentre = 'Study centre';
  static const String noPlaces =
      'No places found nearby. Try another category.';
  static const String noSearchResults = 'No places match your search.';
  static const String locationOff =
      'Location (GPS) is turned off. Turn it on to find nearby places.';
  static const String locationDenied =
      'Location permission denied. Allow it to find nearby places.';
  static const String locationDeniedForever =
      'Location permission is blocked. Enable it in app settings.';
  static const String noInternet =
      'No internet connection. Check your network and try again.';
  static const String apiFailed =
      'The places service failed. Please try again.';
  static const String missingApiKey =
      'Places API key missing. Add GEOAPIFY_KEY to .env.';
  static const String openSettings = 'Open settings';
  static const String turnOnGps = 'Turn on GPS';
  static const String offlineShowing = 'Offline: showing places saved at';
  static const String list = 'List';
  static const String map = 'Map';
  static const String kmAway = 'km away';
  static const String mAway = 'm away';
  static const String findingLocation = 'Finding your location...';

  // Place detail
  static const String placeDetails = 'Place details';
  static const String addToFavourites = 'Add to favourites';
  static const String removeFromFavourites = 'Remove from favourites';
  static const String addedToFavourites = 'Added to favourites';
  static const String removedFromFavourites = 'Removed from favourites';
  static const String reviews = 'Reviews';
  static const String noReviews = 'No reviews yet. Be the first!';
  static const String writeReview = 'Write a review';
  static const String yourReview = 'Your review';
  static const String reviewHint = 'How is it for studying? (3-500 characters)';
  static const String selectRating = 'Please choose a star rating';
  static const String shortReview = 'Review must be at least 3 characters';
  static const String longReview = 'Review must be under 500 characters';
  static const String submitReview = 'Submit review';
  static const String reviewSaved = 'Review saved';
  static const String openingHours = 'Opening hours';
  static const String website = 'Website';
  static const String phone = 'Phone';

  // Favourites
  static const String myFavourites = 'My Favourites';
  static const String noFavourites =
      'No favourites yet. Tap the heart on a place to save it.';

  // Admin
  static const String adminDashboard = 'Admin Dashboard';
  static const String adminOnly = 'Admins only';
  static const String users = 'Users';
  static const String totalReviews = 'Reviews';
  static const String hiddenReviews = 'Hidden';
  static const String sessionsCount = 'Sessions';
  static const String manageReviews = 'Manage reviews';
  static const String hide = 'Hide';
  static const String show = 'Show';
  static const String delete = 'Delete';
  static const String deleteReviewConfirm = 'Delete this review permanently?';
  static const String hiddenTag = 'HIDDEN';
  static const String filterAll = 'All';
  static const String filterVisible = 'Visible';
  static const String filterHidden = 'Hidden';
  static const String topStudents = 'Top students';
  static const String openUserApp = 'Open student app';

  // Notifications
  static const String notifPausedTitle = 'Focus timer paused';
  static const String notifPausedBody =
      'Come back and finish your session. Beat the scroll!';

  // Admin v2
  static const String dashboard = 'Dashboard';
  static const String places = 'Places';
  static const String students = 'Students';
  static const String focusLast7Days = 'Focus minutes, last 7 days';
  static const String ratingsBreakdown = 'Ratings breakdown';
  static const String mostFavourited = 'Most favourited places';
  static const String topRatedPlaces = 'Top rated places';
  static const String noData = 'No data yet';
  static const String addPlace = 'Add place';
  static const String editPlace = 'Edit place';
  static const String placeName = 'Place name';
  static const String address = 'Address';
  static const String category = 'Category';
  static const String description = 'Description (optional)';
  static const String latitude = 'Latitude';
  static const String longitude = 'Longitude';
  static const String useMyLocation = 'Use my current location';
  static const String gallery = 'Gallery';
  static const String camera = 'Camera';
  static const String addPhoto = 'Add a photo';
  static const String placeSaved = 'Place saved';
  static const String placeDeleted = 'Place deleted';
  static const String deletePlaceConfirm = 'Delete this place permanently?';
  static const String invalidLat = 'Latitude must be between -90 and 90';
  static const String invalidLng = 'Longitude must be between -180 and 180';
  static const String noAdminPlaces = 'No places yet. Tap + to add one.';
  static const String searchUsers = 'Search students by name or email';
  static const String admin = 'Admin';
  static const String favouritesShort = 'favs';
  static const String featured = 'Listed by Beat the Scroll';

  // Chatbot
  static const String assistantName = 'Scroll Buddy';
  static const String assistantHello =
      "Hi! I'm Scroll Buddy. Ask me anything about Beat the Scroll: your progress, the focus timer, points, streaks or study places.";
  static const String askSomething = 'Ask about the app...';
  static const String missingGroqKey =
      'Chat is unavailable: add GROQ_API_KEY to .env.';
  static const String chatFailed = 'The assistant could not answer. Try again.';
  static const String needHelp = 'Need help?';

  // Study check-in
  static const String checkInTitle = 'Hey, are you still there? 👀';
  static const String yourAnswer = 'Type your answer';
  static const String skip = 'Skip';
  static const String sendAnswer = 'Send answer';
  static const String thanksAnswer = 'Nice! Keep focusing 💪';
  static const String custom = 'Custom';
  static const String customMinutes = 'Minutes (1-240)';
  static const String invalidMinutes = 'Enter 1 to 240 minutes';

  // Drawer / settings / notifications / students
  static const String settings = 'Settings';
  static const String privacyPolicy = 'Privacy policy';
  static const String aboutApp = 'About the app';
  static const String theme = 'Theme';
  static const String light = 'Light';
  static const String dark = 'Dark';
  static const String system = 'System';
  static const String accentColour = 'Accent colour';
  static const String profile = 'Profile';
  static const String saveProfile = 'Save profile';
  static const String profileSaved = 'Profile saved';
  static const String security = 'Security';
  static const String newPassword = 'New password';
  static const String changePassword = 'Change password';
  static const String passwordChanged = 'Password changed';
  static const String notifications = 'Notifications';
  static const String markAllRead = 'Mark all read';
  static const String noNotifications = 'No notifications yet.';
  static const String newPlaceAdded = 'New study place added';
  static const String accountDeactivated =
      'Your account is deactivated. Contact the admin at admin@gmail.com';
  static const String studentDetails = 'Student details';
  static const String deactivate = 'Deactivate student';
  static const String activate = 'Activate student';
  static const String deactivated = 'DEACTIVATED';
  static const String completedSessions = 'Completed';
  static const String totalFocus = 'Focus min';
  static const String pickOnMap = 'Tap the map to choose the location';
  static const String location = 'Location';
  static const String chooseLocation = 'Choose location';
  static const String locationRequired =
      'Please choose the location on the map';
  static const String photoRequired = 'A photo is required';
  static const String deleteLocation = 'Delete location';
  static const String confirm = 'Confirm';
  static const String privacyText =
      'Beat the Scroll stores your email, display name, focus sessions, points, favourites and reviews in our database so the app can work. Your location is used only on your phone to find nearby places and is never stored. You can ask the admin to delete your account at any time.';
  static const String aboutText =
      'Beat the Scroll helps students spend less time on social media and more time studying: focus timer with server-verified points, streaks and badges, nearby study places with reviews, and Scroll Buddy, your in-app assistant. Built for the CITE 2026 Mobile App Competition.';

  static const String photoUpdated = 'Profile picture updated';
  static const String changePhoto = 'Change photo';
  static const String faqs = 'FAQs';
  static const String general = 'General';
  static const String account = 'Account';
  static const String appVersion = 'Version 1.0.0';
  static const String madeFor = 'Made for CITE 2026';

  static const String searchLocation = 'Search a place or address';

  static const String logoutConfirm = 'Are you sure you want to log out?';
  static const String exitTitle = 'Exit app?';
  static const String exitConfirm = 'Do you want to close Beat the Scroll?';
  static const String exit = 'Exit';
  static const String oldPassword = 'Current password';
  static const String wrongOldPassword = 'Current password is incorrect';
  static const String getDirections = 'Get directions';
  static const String mapsFailed = 'Could not open the maps app';
  static const String howToEarn = 'How to earn';
  static const String earned = 'Earned! 🎉';
  static const String locked = 'Locked';
  static const String thisWeek = 'This week (focus minutes)';
  static const String weeklyTotal = 'Total this week';
  static const String dailyAverage = 'Daily average';
  static const String bestDay = 'Best day';
  static const String choosePhotoFrom = 'Choose photo from';
  static const String adminContactEmail = 'admin@gmail.com';

  static const String offTopicReply =
      "Sorry, I'm only allowed to help with Beat the Scroll 😊 Ask me about the focus timer, points, streaks, badges, your progress or study places.";
  static const String chatUnavailable =
      "Sorry, I can't answer right now. Please try again in a moment. Meanwhile, you can check FAQs in the menu.";
  static const String chatOffline =
      'You seem to be offline. Connect to the internet and ask me again.';
  static const String filters = 'Filters';
  static const String sortBy = 'Sort by';
  static const String nearest = 'Nearest';
  static const String topRated = 'Top rated';
  static const String mostReviewed = 'Most reviewed';
  static const String minRating = 'Minimum rating';
  static const String any = 'Any';
  static const String searchFrom = 'Search near';
  static const String myLocation = 'My current location';
  static const String cityHint = 'Type a city or area, e.g. Abbottabad';
  static const String apply = 'Apply';
  static const String reset = 'Reset';
  static const String showPassword = 'Show password';

  static const String studentGrowth = 'Student growth (total, last 7 days)';
  static const String thisWeekShort = 'this week';
}
