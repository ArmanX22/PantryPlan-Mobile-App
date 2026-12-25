import 'package:flutter/material.dart';

import 'database_helper.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  debugPrint('STEP 1: App starting');

  await AppData.loadFromDatabase();
  debugPrint('STEP 2: Database loaded');

  await AuthStore.load();
  debugPrint('STEP 3: Auth loaded');

  runApp(const PantryPlanApp());
  debugPrint('STEP 4: runApp called');
}

const primaryGreen = Color(0xFF315C43);

const cream = Color(0xFFF8F5E9);

const lightGreen = Color(0xFFE5EBDD);

class PantryPlanApp extends StatelessWidget {
  const PantryPlanApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,

    title: 'PantryPlan',

    theme: ThemeData(
      useMaterial3: true,

      scaffoldBackgroundColor: cream,

      colorScheme: ColorScheme.fromSeed(seedColor: primaryGreen),

      appBarTheme: const AppBarTheme(
        backgroundColor: cream,

        foregroundColor: primaryGreen,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,

        fillColor: Colors.white,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),

          borderSide: const BorderSide(color: lightGreen),
        ),
      ),
    ),

    home: const LoginScreen(),
  );
}

// App data is loaded from the local SQLite database.
class FoodItem {
  FoodItem(this.name, this.quantity, this.expiry, {this.id});
  final int? id;
  final String name;
  final int quantity;
  final DateTime expiry;
}

class GroceryItem {
  GroceryItem(this.name, {this.id, this.bought = false});
  final int? id;
  final String name;
  bool bought;
}

class MealItem {
  MealItem(this.name, this.date, {this.id});
  final int? id;
  final String name;
  final DateTime date;
}

class AppData {
  static final foods = <FoodItem>[];
  static final groceries = <GroceryItem>[];
  static final meals = <MealItem>[];

  static Future<void> loadFromDatabase() async {
    final db = DatabaseHelper.instance;
    final foodRows = await db.getPantryItems();
    final mealRows = await db.getMeals();
    final groceryRows = await db.getGroceries();

    foods
      ..clear()
      ..addAll(
        foodRows.map(
          (r) => FoodItem(
            r['name'] as String,
            r['quantity'] as int,
            DateTime.parse(r['expiry'] as String),
            id: r['id'] as int,
          ),
        ),
      );
    meals
      ..clear()
      ..addAll(
        mealRows.map(
          (r) => MealItem(
            r['name'] as String,
            DateTime.parse(r['date'] as String),
            id: r['id'] as int,
          ),
        ),
      );
    groceries
      ..clear()
      ..addAll(
        groceryRows.map(
          (r) => GroceryItem(
            r['name'] as String,
            id: r['id'] as int,
            bought: (r['bought'] as int) == 1,
          ),
        ),
      );
  }
}

String dateText(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

bool expiringSoon(DateTime date) {
  final now = DateTime.now();

  final today = DateTime(now.year, now.month, now.day);

  final expiry = DateTime(date.year, date.month, date.day);

  return expiry.difference(today).inDays <= 3;
}

// Prototype account store. For real accounts across devices/restarts, connect Firebase or a backend.

class AuthStore {
  static final Map<String, String> accounts = {};
  static final Map<String, String> names = {};
  static String? currentEmail;

  static const String _accountsKey = 'pantry_accounts';
  static const String _namesKey = 'pantry_names';
  static const String _currentEmailKey = 'pantry_current_email';

  static String get currentName => names[currentEmail] ?? 'there';

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    final savedAccounts = prefs.getString(_accountsKey);
    final savedNames = prefs.getString(_namesKey);

    if (savedAccounts != null) {
      accounts
        ..clear()
        ..addAll(Map<String, String>.from(jsonDecode(savedAccounts) as Map));
    }

    if (savedNames != null) {
      names
        ..clear()
        ..addAll(Map<String, String>.from(jsonDecode(savedNames) as Map));
    }

    currentEmail = prefs.getString(_currentEmailKey);
  }

  static Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_accountsKey, jsonEncode(accounts));
    await prefs.setString(_namesKey, jsonEncode(names));

    if (currentEmail != null) {
      await prefs.setString(_currentEmailKey, currentEmail!);
    } else {
      await prefs.remove(_currentEmailKey);
    }
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();

  final password = TextEditingController();

  bool hidePassword = true;

  @override
  void dispose() {
    email.dispose();

    password.dispose();

    super.dispose();
  }

  Future<void> login() async {
    final userEmail = email.text.trim().toLowerCase();

    if (!userEmail.contains('@') || !userEmail.contains('.')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid email address.')),
      );

      return;
    }

    if (password.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password must be at least 6 characters.'),
        ),
      );

      return;
    }

    if (AuthStore.accounts[userEmail] != password.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Account not found or password is incorrect. Please sign up first.',
          ),
        ),
      );

      return;
    }

    AuthStore.currentEmail = userEmail;

    await AuthStore.save();

    Navigator.pushReplacement(
      context,

      MaterialPageRoute(builder: (_) => const DashboardScreen()),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(26),

          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                Container(
                  height: 96,

                  decoration: BoxDecoration(
                    color: lightGreen,

                    borderRadius: BorderRadius.circular(28),
                  ),

                  child: Image.asset(
                    'assets/icon/pantryplan_icon.png',
                    height: 56,
                    width: 56,
                    fit: BoxFit.contain,
                  ),
                ),

                const SizedBox(height: 22),

                const Text(
                  'PantryPlan',

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: primaryGreen,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Plan meals. Save money. Waste less.',
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 34),

                const Text(
                  'Welcome back!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: primaryGreen,
                  ),
                ),

                const SizedBox(height: 8),

                const Text('Sign in to manage your kitchen.'),

                const SizedBox(height: 20),

                const Text('Email address'),

                const SizedBox(height: 8),

                TextField(
                  controller: email,

                  keyboardType: TextInputType.emailAddress,

                  decoration: const InputDecoration(
                    hintText: 'you@example.com',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),

                const SizedBox(height: 16),

                const Text('Password'),

                const SizedBox(height: 8),

                TextField(
                  controller: password,

                  obscureText: hidePassword,

                  decoration: InputDecoration(
                    hintText: 'Enter your password',

                    prefixIcon: const Icon(Icons.lock_outline),

                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => hidePassword = !hidePassword),

                      icon: Icon(
                        hidePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),

                  onSubmitted: (_) => login(),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  height: 54,

                  child: FilledButton(
                    onPressed: login,

                    style: FilledButton.styleFrom(
                      backgroundColor: primaryGreen,
                      foregroundColor: Colors.white,
                    ),

                    child: const Text('Log In'),
                  ),
                ),

                const SizedBox(height: 18),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    const Text("Don't have an account? "),

                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SignUpScreen()),
                      ),

                      child: const Text(
                        'Sign Up',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: primaryGreen,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final name = TextEditingController();

  final email = TextEditingController();

  final password = TextEditingController();

  final confirmPassword = TextEditingController();

  bool hidePassword = true;

  @override
  void dispose() {
    name.dispose();

    email.dispose();

    password.dispose();

    confirmPassword.dispose();

    super.dispose();
  }

  Future<void> createAccount() async {
    final userName = name.text.trim();

    final userEmail = email.text.trim().toLowerCase();

    if (userName.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter your name.')));

      return;
    }

    if (!userEmail.contains('@') || !userEmail.contains('.')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid email address.')),
      );

      return;
    }

    if (password.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password must be at least 6 characters.'),
        ),
      );

      return;
    }

    if (password.text != confirmPassword.text) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Passwords do not match.')));

      return;
    }

    if (AuthStore.accounts.containsKey(userEmail)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This email already has an account.')),
      );

      return;
    }

    AuthStore.accounts[userEmail] = password.text;

    AuthStore.names[userEmail] = userName;

    await AuthStore.save();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Account created! You can now log in.')),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Create Account')),

    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(26),

          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                Center(
                  child: Container(
                    height: 96,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: lightGreen,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Image.asset(
                      'assets/icon/pantryplan_icon.png',
                      height: 56,
                      width: 56,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Join PantryPlan',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: primaryGreen,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Create your account to get started.',
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 24),

                const Text('Full name'),

                const SizedBox(height: 8),

                TextField(
                  controller: name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    hintText: 'Your name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),

                const SizedBox(height: 16),

                const Text('Email address'),

                const SizedBox(height: 8),

                TextField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: 'you@example.com',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),

                const SizedBox(height: 16),

                const Text('Password'),

                const SizedBox(height: 8),

                TextField(
                  controller: password,
                  obscureText: hidePassword,
                  decoration: InputDecoration(
                    hintText: 'At least 6 characters',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => hidePassword = !hidePassword),
                      icon: Icon(
                        hidePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                const Text('Confirm password'),

                const SizedBox(height: 8),

                TextField(
                  controller: confirmPassword,
                  obscureText: true,
                  decoration: const InputDecoration(
                    hintText: 'Re-enter your password',
                    prefixIcon: Icon(Icons.lock_reset_outlined),
                  ),
                  onSubmitted: (_) => createAccount(),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  height: 54,
                  child: FilledButton(
                    onPressed: createAccount,
                    style: FilledButton.styleFrom(
                      backgroundColor: primaryGreen,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Create Account'),
                  ),
                ),

                const SizedBox(height: 12),

                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Already have an account? Log In',
                    style: TextStyle(color: primaryGreen),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Future<void> showProfile() async {
    await showDialog<void>(
      context: context,

      builder: (dialogContext) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.account_circle_outlined, color: primaryGreen),

            SizedBox(width: 10),

            Text('My Profile'),
          ],
        ),

        content: Column(
          mainAxisSize: MainAxisSize.min,

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Text(
              'Name: ${AuthStore.currentName}',
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 10),

            Text(
              'Email: ${AuthStore.currentEmail ?? ''}',
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> changePassword() async {
    final email = AuthStore.currentEmail;
    if (email == null) return;

    final formKey = GlobalKey<FormState>();
    String oldPasswordText = '';
    String newPasswordText = '';
    String confirmPasswordText = '';

    final changed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Change Password'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Current password',
                  ),
                  onChanged: (value) => oldPasswordText = value,
                  validator: (value) => value != AuthStore.accounts[email]
                      ? 'Current password is incorrect'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'New password'),
                  onChanged: (value) => newPasswordText = value,
                  validator: (value) => (value == null || value.length < 6)
                      ? 'Use at least 6 characters'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Confirm new password',
                  ),
                  onChanged: (value) => confirmPasswordText = value,
                  validator: (value) => value != newPasswordText
                      ? 'Passwords do not match'
                      : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );

    if (changed == true && mounted) {
      AuthStore.accounts[email] = newPasswordText;
      await AuthStore.save();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password changed successfully.')),
      );
    }
  }

  void logout() async {
    AuthStore.currentEmail = null;

    await AuthStore.save();

    Navigator.pushAndRemoveUntil(
      context,

      MaterialPageRoute(builder: (_) => const LoginScreen()),

      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final expiring = AppData.foods.where((f) => expiringSoon(f.expiry)).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'PantryPlan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        actions: [
          PopupMenuButton<String>(
            tooltip: 'Account menu',

            icon: const Icon(Icons.account_circle_outlined, size: 30),

            onSelected: (value) {
              if (value == 'profile') showProfile();

              if (value == 'password') changePassword();

              if (value == 'logout') logout();
            },

            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'profile',
                child: ListTile(
                  leading: Icon(Icons.person_outline),
                  title: Text('My Profile'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),

              PopupMenuItem(
                value: 'password',
                child: ListTile(
                  leading: Icon(Icons.lock_outline),
                  title: Text('Change Password'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),

              PopupMenuItem(
                value: 'logout',
                child: ListTile(
                  leading: Icon(Icons.logout),
                  title: Text('Log Out'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Text(
              'Hello, ${AuthStore.currentName}! 👋',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: primaryGreen,
              ),
            ),

            const SizedBox(height: 8),

            const Text('Let’s make the most of your ingredients.'),

            const SizedBox(height: 18),

            Container(
              width: double.infinity,

              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color: lightGreen,
                borderRadius: BorderRadius.circular(16),
              ),

              child: Text(
                'Pantry items: ${AppData.foods.length}  •  Expiring soon: $expiring',
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: GridView.count(
                crossAxisCount: MediaQuery.of(context).size.width > 650 ? 4 : 2,

                crossAxisSpacing: 14,

                mainAxisSpacing: 14,

                children: [
                  FeatureCard(
                    icon: Icons.kitchen_outlined,
                    title: 'My Pantry',
                    subtitle: 'Manage food items',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PantryScreen()),
                    ),
                  ),

                  FeatureCard(
                    icon: Icons.event_note_outlined,
                    title: 'Meal Planner',
                    subtitle: 'Plan your meals',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MealScreen()),
                    ),
                  ),

                  FeatureCard(
                    icon: Icons.shopping_cart_outlined,
                    title: 'Grocery List',
                    subtitle: 'Track what to buy',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const GroceryScreen()),
                    ),
                  ),

                  FeatureCard(
                    icon: Icons.access_time,
                    title: 'Expiry Tracker',
                    subtitle: 'Check expiring food',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PantryScreen(expiringOnly: true),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FeatureCard extends StatelessWidget {
  const FeatureCard({
    super.key,

    required this.icon,

    required this.title,

    required this.subtitle,

    required this.onTap,
  });

  final IconData icon;

  final String title;

  final String subtitle;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,

    borderRadius: BorderRadius.circular(20),

    child: InkWell(
      onTap: onTap,

      borderRadius: BorderRadius.circular(20),

      child: Container(
        padding: const EdgeInsets.all(12),

        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),

          border: Border.all(color: lightGreen),
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Icon(icon, size: 38, color: primaryGreen),

            const SizedBox(height: 12),

            Text(
              title,

              textAlign: TextAlign.center,

              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: primaryGreen,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              subtitle,

              textAlign: TextAlign.center,

              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    ),
  );
}

class PantryScreen extends StatefulWidget {
  const PantryScreen({super.key, this.expiringOnly = false});

  final bool expiringOnly;

  @override
  State<PantryScreen> createState() => _PantryScreenState();
}

class _PantryScreenState extends State<PantryScreen> {
  Future<void> addFood() async {
    final name = TextEditingController();

    final quantity = TextEditingController(text: '1');

    DateTime expiry = DateTime.now().add(const Duration(days: 7));

    final saved = await showDialog<bool>(
      context: context,

      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add food item'),

          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,

                  decoration: const InputDecoration(labelText: 'Food name'),
                ),

                const SizedBox(height: 12),

                TextField(
                  controller: quantity,

                  keyboardType: TextInputType.number,

                  decoration: const InputDecoration(labelText: 'Quantity'),
                ),

                ListTile(
                  contentPadding: EdgeInsets.zero,

                  title: const Text('Expiry date'),

                  subtitle: Text(dateText(expiry)),

                  trailing: const Icon(Icons.calendar_month),

                  onTap: () async {
                    final picked = await showDatePicker(
                      context: dialogContext,

                      initialDate: expiry,

                      firstDate: DateTime(2020),

                      lastDate: DateTime(2100),
                    );

                    if (picked != null) setDialogState(() => expiry = picked);
                  },
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),

              child: const Text('Cancel'),
            ),

            FilledButton(
              onPressed: () async {
                final n = name.text.trim();

                final q = int.tryParse(quantity.text.trim()) ?? 0;

                if (n.isEmpty || q < 1) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Enter a name and quantity above 0.'),
                    ),
                  );

                  return;
                }

                final itemId = await DatabaseHelper.instance.addPantryItem({
                  'name': n,
                  'quantity': q,
                  'expiry': expiry.toIso8601String(),
                });

                if (!dialogContext.mounted) return;

                AppData.foods.add(FoodItem(n, q, expiry, id: itemId));
                Navigator.pop(dialogContext, true);
              },

              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final items = AppData.foods
        .where((f) => !widget.expiringOnly || expiringSoon(f.expiry))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.expiringOnly ? 'Expiry Tracker' : 'My Pantry'),
      ),

      floatingActionButton: widget.expiringOnly
          ? null
          : FloatingActionButton.extended(
              onPressed: addFood,

              backgroundColor: primaryGreen,

              foregroundColor: Colors.white,

              icon: const Icon(Icons.add),

              label: const Text('Add food'),
            ),

      body: items.isEmpty
          ? EmptyState(
              icon: widget.expiringOnly
                  ? Icons.check_circle_outline
                  : Icons.kitchen_outlined,

              title: widget.expiringOnly
                  ? 'No food expiring soon'
                  : 'Your pantry is empty',

              message: widget.expiringOnly
                  ? 'Food expiring within 3 days will appear here.'
                  : 'Tap “Add food” to record your first item.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),

              itemCount: items.length,

              separatorBuilder: (_, _) => const SizedBox(height: 8),

              itemBuilder: (context, index) {
                final item = items[index];

                return Card(
                  color: expiringSoon(item.expiry)
                      ? const Color(0xFFFFF0D9)
                      : Colors.white,

                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: lightGreen,

                      child: Icon(Icons.restaurant, color: primaryGreen),
                    ),

                    title: Text(item.name),

                    subtitle: Text(
                      'Quantity: ${item.quantity}  •  Expires: ${dateText(item.expiry)}',
                    ),

                    trailing: IconButton(
                      tooltip: 'Delete item',

                      icon: const Icon(Icons.delete_outline, color: Colors.red),

                      onPressed: () async {
                        if (item.id != null) {
                          await DatabaseHelper.instance.deletePantryItem(
                            item.id!,
                          );
                        }
                        if (mounted) setState(() => AppData.foods.remove(item));
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class MealScreen extends StatefulWidget {
  const MealScreen({super.key});

  @override
  State<MealScreen> createState() => _MealScreenState();
}

class _MealScreenState extends State<MealScreen> {
  Future<void> addMeal() async {
    final name = TextEditingController();

    DateTime date = DateTime.now();

    final saved = await showDialog<bool>(
      context: context,

      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Plan a meal'),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,

                decoration: const InputDecoration(
                  labelText: 'Meal name',
                  hintText: 'e.g. Vegetable pasta',
                ),
              ),

              ListTile(
                contentPadding: EdgeInsets.zero,

                title: const Text('Date'),

                subtitle: Text(dateText(date)),

                trailing: const Icon(Icons.calendar_month),

                onTap: () async {
                  final picked = await showDatePicker(
                    context: dialogContext,

                    initialDate: date,

                    firstDate: DateTime(2020),

                    lastDate: DateTime(2100),
                  );

                  if (picked != null) setDialogState(() => date = picked);
                },
              ),
            ],
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),

              child: const Text('Cancel'),
            ),

            FilledButton(
              onPressed: () async {
                if (name.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enter a meal name.')),
                  );

                  return;
                }

                final mealName = name.text.trim();
                final mealId = await DatabaseHelper.instance.addMeal({
                  'name': mealName,
                  'date': date.toIso8601String(),
                });
                AppData.meals.add(MealItem(mealName, date, id: mealId));

                Navigator.pop(dialogContext, true);
              },

              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final meals = [...AppData.meals]..sort((a, b) => a.date.compareTo(b.date));

    return Scaffold(
      appBar: AppBar(title: const Text('Meal Planner')),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: addMeal,

        backgroundColor: primaryGreen,

        foregroundColor: Colors.white,

        icon: const Icon(Icons.add),

        label: const Text('Plan a meal'),
      ),

      body: meals.isEmpty
          ? const EmptyState(
              icon: Icons.event_note_outlined,

              title: 'No meals planned',

              message: 'Add a meal and choose the day to prepare it.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),

              itemCount: meals.length,

              separatorBuilder: (_, _) => const SizedBox(height: 8),

              itemBuilder: (context, i) {
                final meal = meals[i];

                return Card(
                  color: Colors.white,

                  child: ListTile(
                    leading: const Icon(
                      Icons.restaurant_menu,

                      color: primaryGreen,
                    ),

                    title: Text(meal.name),

                    subtitle: Text(dateText(meal.date)),

                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),

                      onPressed: () async {
                        if (meal.id != null) {
                          await DatabaseHelper.instance.deleteMeal(meal.id!);
                        }
                        if (mounted) setState(() => AppData.meals.remove(meal));
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class GroceryScreen extends StatefulWidget {
  const GroceryScreen({super.key});

  @override
  State<GroceryScreen> createState() => _GroceryScreenState();
}

class _GroceryScreenState extends State<GroceryScreen> {
  Future<void> addGrocery() async {
    final name = TextEditingController();

    final groceryName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add grocery'),
        content: TextField(
          controller: name,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Item name',
            hintText: 'e.g. Eggs',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = name.text.trim();

              if (value.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Enter an item name.')),
                );
                return;
              }

              Navigator.pop(dialogContext, value);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (groceryName == null || !mounted) return;

    final groceryId = await DatabaseHelper.instance.addGrocery({
      'name': groceryName,
      'bought': 0,
    });

    AppData.groceries.add(GroceryItem(groceryName, id: groceryId));

    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Grocery List')),

    floatingActionButton: FloatingActionButton.extended(
      onPressed: addGrocery,

      backgroundColor: primaryGreen,

      foregroundColor: Colors.white,

      icon: const Icon(Icons.add),

      label: const Text('Add item'),
    ),

    body: AppData.groceries.isEmpty
        ? const EmptyState(
            icon: Icons.shopping_cart_outlined,

            title: 'Your list is empty',

            message: 'Add groceries you need to buy.',
          )
        : ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),

            itemCount: AppData.groceries.length,

            separatorBuilder: (_, _) => const SizedBox(height: 8),

            itemBuilder: (context, i) {
              final item = AppData.groceries[i];

              return Card(
                color: Colors.white,

                child: CheckboxListTile(
                  value: item.bought,

                  activeColor: primaryGreen,

                  title: Text(
                    item.name,

                    style: TextStyle(
                      decoration: item.bought
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),

                  onChanged: (value) async {
                    final bought = value ?? false;
                    if (item.id != null) {
                      await DatabaseHelper.instance.updateGrocery(item.id!, {
                        'name': item.name,
                        'bought': bought ? 1 : 0,
                      });
                    }
                    if (mounted) setState(() => item.bought = bought);
                  },

                  secondary: IconButton(
                    icon: const Icon(Icons.delete_outline),

                    onPressed: () async {
                      if (item.id != null) {
                        await DatabaseHelper.instance.deleteGrocery(item.id!);
                      }
                      if (mounted)
                        setState(() => AppData.groceries.remove(item));
                    },
                  ),
                ),
              );
            },
          ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,

    required this.icon,

    required this.title,

    required this.message,
  });

  final IconData icon;

  final String title;

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),

      child: Column(
        mainAxisSize: MainAxisSize.min,

        children: [
          Icon(icon, size: 58, color: primaryGreen),

          const SizedBox(height: 16),

          Text(
            title,

            textAlign: TextAlign.center,

            style: const TextStyle(
              fontSize: 21,

              fontWeight: FontWeight.bold,

              color: primaryGreen,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            message,

            textAlign: TextAlign.center,

            style: const TextStyle(color: Colors.black54),
          ),
        ],
      ),
    ),
  );
}
