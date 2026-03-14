import 'package:flutter/material.dart';
import '../ui/auth/auth_service.dart';
import '../models/api.services.dart';
import '../models/users.dart';
import 'admin_user_list.dart';
import 'admin_cadeau_list.dart';

// Purple gradient colors matching the CSS
class AdminTheme {
  static const purpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF2A003F), // #2a003f
      Color(0xFF4A148C), // #4a148c
      Color(0xFF6A1B9A), // #6a1b9a
    ],
  );
  
  static const lightPurpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF6A1B9A), // #6a1b9a
      Color(0xFF9C27B0), // #9c27b0
    ],
  );
  
  static const textGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFE1BEE7), // #e1bee7
      Color(0xFFBA68C8), // #ba68c8
    ],
  );
}

class AdminHomePage extends StatefulWidget {
  final AuthService authService;

  const AdminHomePage({
    Key? key,
    required this.authService,
  }) : super(key: key);

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  int _selectedIndex = 0;
  late List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      const AdminDashboard(),
      AdminUserList(authService: widget.authService),
      AdminCadeauList(authService: widget.authService),
      const AdminSettings(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: Container(
          decoration: const BoxDecoration(
            gradient: AdminTheme.purpleGradient,
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: AppBar(
            leading: Container(
              margin: const EdgeInsets.all(8),
              child: Image.asset(
                'assets/Capturedcran2025-09-12011531.png',
                width: 40,
                height: 40,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.admin_panel_settings,
                    size: 24,
                    color: Colors.white,
                  );
                },
              ),
            ),
            title: const Text(
              'ADMIN DASHBOARD',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
                fontSize: 18,
              ),
            ),
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: const Icon(Icons.logout_rounded),
                  onPressed: () {
                    widget.authService.logout();
                  },
                  tooltip: 'Logout',
                ),
              ),
            ],
          ),
        ),
      ),
      drawer: Drawer(
        child: Container(
          decoration: const BoxDecoration(
            gradient: AdminTheme.purpleGradient,
          ),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Container(
                height: 200,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AdminTheme.lightPurpleGradient,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.admin_panel_settings_rounded,
                          size: 30,
                          color: Color(0xFF6A1B9A),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'ADMIN',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 20,
                        letterSpacing: 1.5,
                      ),
                    ),
                    Text(
                      widget.authService.currentUser?.email ?? 'admin@example.com',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              _buildDrawerItem(
                Icons.dashboard_rounded,
                'Dashboard',
                _selectedIndex == 0,
                () {
                  setState(() {
                    _selectedIndex = 0;
                  });
                  Navigator.pop(context);
                },
              ),
              _buildDrawerItem(
                Icons.people_rounded,
                'User Management',
                _selectedIndex == 1,
                () {
                  setState(() {
                    _selectedIndex = 1;
                  });
                  Navigator.pop(context);
                },
              ),
              _buildDrawerItem(
                Icons.card_giftcard_rounded,
                'Cadeau Management',
                _selectedIndex == 2,
                () {
                  setState(() {
                    _selectedIndex = 2;
                  });
                  Navigator.pop(context);
                },
              ),
              _buildDrawerItem(
                Icons.settings_rounded,
                'Settings',
                _selectedIndex == 3,
                () {
                  setState(() {
                    _selectedIndex = 3;
                  });
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 20),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                height: 1,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.white.withOpacity(0.3),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _buildDrawerItem(
                Icons.logout_rounded,
                'Logout',
                false,
                () {
                  Navigator.pop(context);
                  widget.authService.logout();
                },
              ),
            ],
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AdminTheme.purpleGradient,
        ),
        child: _pages[_selectedIndex],
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, bool isSelected, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? Colors.white.withOpacity(0.15) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: isSelected ? Border.all(color: Colors.white.withOpacity(0.3)) : null,
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            letterSpacing: 0.5,
          ),
        ),
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final ApiService _apiService = ApiService();

  bool _isLoading = true;

  // User stats
  int _totalUsers = 0;
  int _totalAdmins = 0;
  int _regularUsers = 0;

  // Cadeau stats
  int _totalCadeaux = 0;
  int _availableCadeaux = 0;

  // Recent users (to show in activity)
  List<User> _recentUsers = [];

  // System status
  bool _apiOnline = false;
  bool _statusChecked = false;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);

    // Run all requests in parallel
    await Future.wait([
      _loadUserStats(),
      _loadCadeauStats(),
      _checkApiStatus(),
    ]);

    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _loadUserStats() async {
    try {
      final users = await _apiService.getUsers();
      if (mounted) {
        setState(() {
          _totalUsers = users.length;
          _totalAdmins = users.where((u) => u.role == UserRole.admin).length;
          _regularUsers = users.where((u) => u.role == UserRole.user).length;
          // Show up to 3 most-recently-added users (highest IDs)
          _recentUsers = [...users]
            ..sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
          if (_recentUsers.length > 3) _recentUsers = _recentUsers.sublist(0, 3);
        });
      }
    } catch (_) {}
  }

  Future<void> _loadCadeauStats() async {
    try {
      final all = await _apiService.getCadeaux();
      final available = all.where((c) => c.estDisponible).length;
      if (mounted) {
        setState(() {
          _totalCadeaux = all.length;
          _availableCadeaux = available;
        });
      }
    } catch (_) {}
  }

  Future<void> _checkApiStatus() async {
    try {
      final ok = await _apiService.testApiConnection();
      if (mounted) {
        setState(() {
          _apiOnline = ok;
          _statusChecked = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _apiOnline = false;
          _statusChecked = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          strokeWidth: 3,
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 32,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'DASHBOARD',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                    color: Colors.white,
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: AdminTheme.lightPurpleGradient,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: TextButton.icon(
                    onPressed: _loadDashboardData,
                    icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
                    label: const Text(
                      'REFRESH',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                        fontSize: 12,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // ── User Stats ──────────────────────────────────────────────────────
          _buildSectionLabel('👥  USER STATISTICS'),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.9,
            children: [
              _buildGlassmorphismStatCard(
                Icons.people_rounded,
                'Total Users',
                '$_totalUsers',
              ),
              _buildGlassmorphismStatCard(
                Icons.person_rounded,
                'Regular Users',
                '$_regularUsers',
              ),
              _buildGlassmorphismStatCard(
                Icons.admin_panel_settings_rounded,
                'Admins',
                '$_totalAdmins',
              ),
            ],
          ),
          const SizedBox(height: 32),

          // ── Cadeau Stats ─────────────────────────────────────────────────────
          _buildSectionLabel('🎁  CADEAU STATISTICS'),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.4,
            children: [
              _buildGlassmorphismStatCard(
                Icons.card_giftcard_rounded,
                'Total Cadeaux',
                '$_totalCadeaux',
              ),
              _buildGlassmorphismStatCard(
                Icons.check_circle_rounded,
                'Available',
                '$_availableCadeaux',
              ),
            ],
          ),
          const SizedBox(height: 32),

          // ── Recent Users ─────────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 32,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'RECENTLY ADDED USERS',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                if (_recentUsers.isEmpty)
                  Center(
                    child: Text(
                      'No users found',
                      style: TextStyle(color: Colors.white.withOpacity(0.6)),
                    ),
                  )
                else
                  ..._recentUsers.asMap().entries.map((entry) {
                    final u = entry.value;
                    return Column(
                      children: [
                        if (entry.key > 0) const SizedBox(height: 16),
                        _buildGlassmorphismActivityItem(
                          '${u.name} ${u.lastName}',
                          u.email,
                          u.role == UserRole.admin ? 'ADMIN' : 'USER',
                          u.role == UserRole.admin
                              ? Icons.admin_panel_settings_rounded
                              : Icons.person_rounded,
                        ),
                      ],
                    );
                  }).toList(),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // ── System Status ────────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 32,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SYSTEM STATUS',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                _buildGlassmorphismStatusItem(
                  'API Server',
                  _statusChecked
                      ? (_apiOnline ? 'Online' : 'Offline')
                      : 'Checking...',
                  _apiOnline
                      ? Icons.cloud_done_rounded
                      : Icons.cloud_off_rounded,
                  _apiOnline
                      ? const Color(0xFF4CAF50)
                      : const Color(0xFFFF5722),
                ),
                const SizedBox(height: 16),
                _buildGlassmorphismStatusItem(
                  'Database',
                  _statusChecked
                      ? (_apiOnline ? 'Online' : 'Unreachable')
                      : 'Checking...',
                  _apiOnline
                      ? Icons.storage_rounded
                      : Icons.storage_rounded,
                  _apiOnline
                      ? const Color(0xFF4CAF50)
                      : const Color(0xFFFF5722),
                ),
                const SizedBox(height: 16),
                _buildGlassmorphismStatusItem(
                  'Flutter App',
                  'Running',
                  Icons.phone_android_rounded,
                  const Color(0xFF4CAF50),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        color: Colors.white.withOpacity(0.7),
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildGlassmorphismStatCard(
    IconData icon,
    String title,
    String value,
  ) {
    return Container(
      height: 160,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: AdminTheme.lightPurpleGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(height: 8),
          Flexible(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 4),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: ShaderMask(
                shaderCallback: (bounds) => AdminTheme.textGradient.createShader(bounds),
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassmorphismActivityItem(
    String title,
    String user,
    String time,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: AdminTheme.lightPurpleGradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassmorphismStatusItem(
    String service,
    String status,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              service,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AdminSettings extends StatelessWidget {
  const AdminSettings({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            margin: const EdgeInsets.only(bottom: 24),
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 32,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: AdminTheme.lightPurpleGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.settings_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Text(
                  'ADMIN SETTINGS',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          // General Settings Card
          Container(
            margin: const EdgeInsets.only(bottom: 24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 32,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'General Settings',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildGlassmorphismSettingItem(
                    'Dark Mode',
                    'Enable dark mode for the admin panel',
                    Icons.dark_mode_rounded,
                    true,
                    const Color(0xFF6A1B9A),
                  ),
                  const SizedBox(height: 16),
                  _buildGlassmorphismSettingItem(
                    'Notifications',
                    'Enable email notifications',
                    Icons.notifications_rounded,
                    false,
                    const Color(0xFF2196F3),
                  ),
                  const SizedBox(height: 16),
                  _buildGlassmorphismSettingItem(
                    'Analytics',
                    'Enable usage analytics',
                    Icons.analytics_rounded,
                    true,
                    const Color(0xFF6A1B9A),
                  ),
                ],
              ),
            ),
          ),
          // Security Settings Card
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 32,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Security Settings',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildGlassmorphismSettingItem(
                    'Two-Factor Authentication',
                    'Require 2FA for admin login',
                    Icons.security_rounded,
                    false,
                    const Color(0xFF4CAF50),
                  ),
                  const SizedBox(height: 16),
                  _buildGlassmorphismSettingItem(
                    'Session Timeout',
                    'Automatically log out after inactivity',
                    Icons.timer_rounded,
                    true,
                    const Color(0xFF6A1B9A),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassmorphismSettingItem(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    Color accentColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: accentColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 60,
            height: 32,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: value ? accentColor : Colors.white.withOpacity(0.2),
              border: Border.all(
                color: value ? accentColor : Colors.white.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Stack(
              children: [
                AnimatedAlign(
                  duration: const Duration(milliseconds: 200),
                  alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    width: 24,
                    height: 24,
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}