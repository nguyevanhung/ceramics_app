/// App-wide Constants
/// Centralized constants for strings, durations, padding, etc.

class AppStrings {
  // App Strings
  static const String appName = 'Ceramics Shop';
  static const String welcome = 'Welcome to Ceramics Shop';
  static const String loading = 'Loading...';
  static const String error = 'Error';
  static const String success = 'Success';
  
  // Navigation
  static const String home = 'Home';
  static const String products = 'Products';
  static const String orders = 'Orders';
  static const String reports = 'Reports';
  static const String profile = 'Profile';
  
  // Auth
  static const String login = 'Login';
  static const String logout = 'Logout';
  static const String register = 'Register';
  static const String forgotPassword = 'Forgot Password';
  static const String phoneNumber = 'Phone Number';
  static const String password = 'Password';
  static const String confirmPassword = 'Confirm Password';
  
  // Product
  static const String productList = 'Product List';
  static const String addProduct = 'Add Product';
  static const String editProduct = 'Edit Product';
  static const String deleteProduct = 'Delete Product';
  static const String productName = 'Product Name';
  static const String productPrice = 'Price';
  static const String productStock = 'Stock';
  static const String category = 'Category';
  
  // Order
  static const String orderList = 'Order List';
  static const String createOrder = 'Create Order';
  static const String orderDate = 'Order Date';
  static const String totalAmount = 'Total Amount';
  static const String quantity = 'Quantity';
  static const String add = 'Add';
  static const String remove = 'Remove';
  
  // Report
  static const String statistics = 'Statistics';
  static const String salesReport = 'Sales Report';
  static const String soldProducts = 'Sold Products';
  static const String revenue = 'Revenue';
  
  // Buttons
  static const String save = 'Save';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String edit = 'Edit';
  static const String submit = 'Submit';
  static const String confirm = 'Confirm';
  static const String ok = 'OK';
  static const String close = 'Close';
  static const String retry = 'Retry';
  
  // Messages
  static const String noData = 'No data available';
  static const String invalidInput = 'Invalid input';
  static const String requiredField = 'This field is required';
  static const String confirmDelete = 'Are you sure you want to delete this?';
  static const String networkError = 'Network error. Please check your connection.';
  static const String serverError = 'Server error. Please try again later.';
  static const String unauthorizedError = 'Unauthorized. Please login again.';
  static const String notFoundError = 'Resource not found.';
}

class AppDimensions {
  // Padding & Margin
  static const double paddingXSmall = 4.0;
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;
  
  // Border Radius
  static const double radiusSmall = 4.0;
  static const double radiusMedium = 8.0;
  static const double radiusLarge = 12.0;
  static const double radiusXLarge = 16.0;
  static const double radiusCircle = 50.0;
  
  // Icon Size
  static const double iconSmall = 16.0;
  static const double iconMedium = 24.0;
  static const double iconLarge = 32.0;
  static const double iconXLarge = 48.0;
  
  // Font Size
  static const double fontSmall = 12.0;
  static const double fontMedium = 14.0;
  static const double fontLarge = 16.0;
  static const double fontXLarge = 18.0;
  static const double fontHuge = 20.0;
  
  // Button Height
  static const double buttonHeightSmall = 32.0;
  static const double buttonHeightMedium = 40.0;
  static const double buttonHeightLarge = 48.0;
  
  // Card Elevation
  static const double elevationSmall = 2.0;
  static const double elevationMedium = 4.0;
  static const double elevationLarge = 8.0;
}

class AppDurations {
  // Animation Durations
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
  
  // API Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  
  // Debounce Durations
  static const Duration debounceShort = Duration(milliseconds: 300);
  static const Duration debounceMedium = Duration(milliseconds: 500);
  static const Duration debounceLong = Duration(milliseconds: 1000);
  
  // Snackbar Duration
  static const Duration snackbarDuration = Duration(seconds: 3);
  static const Duration snackbarLongDuration = Duration(seconds: 5);
}

class AppFormats {
  // Date Formats
  static const String dateFormat = 'dd/MM/yyyy';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
  static const String timeFormat = 'HH:mm';
  static const String isoDateFormat = 'yyyy-MM-dd';
  
  // Number Formats
  static const String currencyFormat = '#,##0.00 đ';
  static const String percentFormat = '0.00%';
  
  // Validation Patterns
  static const String phonePattern = r'^[0-9]{10}$';
  static const String emailPattern = r'^[^@]+@[^@]+\.[^@]+$';
  static const String numberPattern = r'^[0-9]+$';
  static const String decimalPattern = r'^[0-9]+(\.[0-9]{1,2})?$';
}

class AppConstants {
  static const String currencySymbol = '₫';
}
