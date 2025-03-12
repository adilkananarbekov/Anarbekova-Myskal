mixin Logger {

  void log(String message) {
    final timestamp = DateTime.now().toIso8601String();
    print('[$timestamp] $message');
  }

  void logError(String message, [Exception? error]) {
    final timestamp = DateTime.now().toIso8601String();
    print('[$timestamp] ERROR: $message');
    if (error != null) {
      print('[$timestamp] Exception details: $error');
    }
  }
}

mixin Validator {
  bool validateEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }
  
  bool validatePassword(String password) {
    return password.length >= 8 && password.contains(RegExp(r'[0-9]'));
  }
  
  bool validatePhoneNumber(String phone) {
    final phoneRegex = RegExp(r'^\+?[0-9]{10,15}$');
    return phoneRegex.hasMatch(phone);
  }
}

mixin DatabaseOperations {
  List<Map<String, dynamic>> _mockDb = [];
  
  void insert(Map<String, dynamic> record) {
    _mockDb.add(record);
    print('Record inserted. Total records: ${_mockDb.length}');
  }
  
  List<Map<String, dynamic>> query([String? filterKey, dynamic filterValue]) {
    if (filterKey != null && filterValue != null) {
      return _mockDb.where((record) => record[filterKey] == filterValue).toList();
    }
    return List.from(_mockDb);
  }
}

class UserService with Logger, Validator, DatabaseOperations {
  bool registerUser(String name, String email, String password) {
    log('Attempting to register user: $name');
    
    if (!validateEmail(email)) {
      logError('Invalid email format: $email');
      return false;
    }
    
    if (!validatePassword(password)) {
      logError('Password does not meet requirements');
      return false;
    }
 
    final userId = DateTime.now().millisecondsSinceEpoch;
    final user = {
      'id': userId,
      'name': name,
      'email': email,
      'passwordHash': _hashPassword(password),
      'createdAt': DateTime.now().toIso8601String(),
    };
    
    insert(user);
    log('User registered successfully with ID: $userId');
    return true;
  }

  String _hashPassword(String password) {

    return password.split('').reversed.join() + 'hashed';
  }

  static String generateRandomPassword(int length) {
    if (length < 8) length = 8;
    
    final chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#\$%^&*()';
    final random = DateTime.now().millisecondsSinceEpoch;
    
    String password = '';
    for (int i = 0; i < length; i++) {
      final charIndex = (random + i) % chars.length;
      password += chars[charIndex];
    }
    
    return password;
  }

  static bool validateUserObject(Map<String, dynamic> user) {
    final requiredFields = ['name', 'email', 'passwordHash', 'id'];
    for (final field in requiredFields) {
      if (!user.containsKey(field) || user[field] == null) {
        print('Missing required field: $field');
        return false;
      }
    }
    
    return true;
  }
}

void main() {
  print('Generated password: ${UserService.generateRandomPassword(12)}');

  final userService = UserService();

  userService.registerUser(
    'Aizirek Ibraimova', 
    'aizirek.ibraimova@alatoo.edu.kg', 
    'password123'
  );

  userService.registerUser(
    'Aizirek Ibraimova', 
    'invalid-email', 
    'password456'
  );
  
  userService.registerUser(
    'Ibraim Aziretov', 
    'ibraim.aziretov@alatoo.edu.kg', 
    'weak'
  );
 
  final users = userService.query();
  print('Total registered users: ${users.length}');
  
  if (users.isNotEmpty) {
    final isValid = UserService.validateUserObject(users.first);
    print('Is first user valid? $isValid');
  }
}