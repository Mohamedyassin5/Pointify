import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../ui/auth/auth_service.dart';
import '../ui/theme/app_theme.dart';
import '../models/api.services.dart';
import '../models/user_cadeau.dart';
import '../widgets/unified_nav_bar.dart';
import 'user_profile_page.dart';
import 'boutique_page.dart';
import 'purchase_history_page.dart';

class UserHomePage extends StatefulWidget {
  final AuthService authService;

  const UserHomePage({
    Key? key,
    required this.authService,
  }) : super(key: key);

  @override
  State<UserHomePage> createState() => _UserHomePageState();
}

class _UserHomePageState extends State<UserHomePage> {
  int _selectedIndex = 0;
  late List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      BoutiquePage(authService: widget.authService),
      UserDashboard(authService: widget.authService),
      UserProfilePage(authService: widget.authService),
    ];
  }

  String _getPageTitle() {
    switch (_selectedIndex) {
      case 0:
        return 'Boutique';
      case 1:
        return 'Dashboard';
      case 2:
        return 'My Profile';
      default:
        return 'User Dashboard';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: _selectedIndex == 1 
          ? TransparentNavBar(
              title: _getPageTitle(),
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () {
                    widget.authService.logout();
                  },
                ),
              ],
            )
          : GradientNavBar(
              title: _getPageTitle(),
              emoji: _selectedIndex == 0 ? '🎁' : '👤',
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () {
                    widget.authService.logout();
                  },
                ),
              ],
            ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardBackground,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedItemColor: AppTheme.primaryOrange,
            unselectedItemColor: Colors.grey,
            selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 12,
            ),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.store_rounded),
                activeIcon: Icon(Icons.store),
                label: 'Boutique',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.dashboard_rounded),
                activeIcon: Icon(Icons.dashboard),
                label: 'Dashboard',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_rounded),
                activeIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class UserDashboard extends StatefulWidget {
  final AuthService? authService;
  
  const UserDashboard({Key? key, this.authService}) : super(key: key);

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  final ApiService _apiService = ApiService();
  List<UserCadeau> _recentPurchases = [];
  bool _isLoadingPurchases = true;
  String? _purchasesErrorMessage;

  @override
  void initState() {
    super.initState();
    _loadRecentPurchases();
  }

  Future<void> _loadRecentPurchases() async {
    if (widget.authService?.currentUser?.id == null) {
      setState(() {
        _isLoadingPurchases = false;
      });
      return;
    }

    try {
      final userId = widget.authService!.currentUser!.id!;
      final purchases = await _apiService.getUserRecentPurchases(userId, limit: 3);
      
      setState(() {
        _recentPurchases = purchases;
        _isLoadingPurchases = false;
      });
    } catch (e) {
      setState(() {
        _purchasesErrorMessage = e.toString();
        _isLoadingPurchases = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome to Your Dashboard',
              style: AppTheme.headerStyle.copyWith(
                color: Colors.white,
                fontSize: 28,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Here\'s what\'s happening today',
              style: AppTheme.cardSubtitleStyle.copyWith(
                color: Colors.white.withOpacity(0.8),
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 24),
            const PointsCard(),
            const SizedBox(height: 24),
            
            // Recent Purchases Section
            AnimatedCard(
              decoration: AppTheme.cardDecoration,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                gradient: AppTheme.primaryGradient,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.shopping_bag_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Recent Purchases',
                              style: AppTheme.cardTitleStyle.copyWith(
                                fontSize: 20,
                              ),
                            ),
                          ],
                        ),
                        GradientButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PurchaseHistoryPage(
                                  authService: widget.authService!,
                                ),
                              ),
                            ).then((_) => _loadRecentPurchases());
                          },
                          text: 'View All',
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _isLoadingPurchases
                        ? Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryOrange),
                            ),
                          )
                        : _purchasesErrorMessage != null
                            ? Center(
                                child: Text(
                                  'Error loading purchases: $_purchasesErrorMessage',
                                  style: AppTheme.cardSubtitleStyle.copyWith(
                                    color: Colors.red.shade700,
                                  ),
                                ),
                              )
                            : _recentPurchases.isEmpty
                                ? Center(
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.shopping_bag_outlined,
                                          size: 48,
                                          color: Colors.grey.shade400,
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          'No purchases yet',
                                          style: AppTheme.cardSubtitleStyle.copyWith(
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        GradientButton(
                                          onPressed: () {
                                            // Navigate to the boutique page
                                            final userHomePage = context.findAncestorWidgetOfExactType<UserHomePage>();
                                            if (userHomePage != null) {
                                              (userHomePage as dynamic)._selectedIndex = 0;
                                              (userHomePage as dynamic).setState(() {});
                                            }
                                          },
                                          text: 'Go to Boutique',
                                        ),
                                      ],
                                    ),
                                  )
                                : Column(
                                    children: _recentPurchases.map((purchase) {
                                      return _buildPurchaseItem(purchase);
                                    }).toList(),
                                  ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPurchaseItem(UserCadeau purchase) {
    final dateFormat = DateFormat('dd MMM yyyy');
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: purchase.cadeauImageUrl != null
                ? Image.network(
                    purchase.cadeauImageUrl!.startsWith('http')
                        ? purchase.cadeauImageUrl!
                        : 'https://localhost:7111${purchase.cadeauImageUrl}',
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 60,
                        height: 60,
                        color: AppTheme.primaryOrange.withOpacity(0.1),
                        child: Icon(
                          Icons.redeem_rounded,
                          color: AppTheme.primaryOrange,
                        ),
                      );
                    },
                  )
                : Container(
                    width: 60,
                    height: 60,
                    color: AppTheme.primaryOrange.withOpacity(0.1),
                    child: Icon(
                      Icons.redeem_rounded,
                      color: AppTheme.primaryOrange,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  purchase.cadeauTitle,
                  style: AppTheme.cardTitleStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  purchase.cadeauDescription,
                  style: AppTheme.cardSubtitleStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 12,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      dateFormat.format(purchase.purchaseDate),
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      Icons.stars_rounded,
                      size: 12,
                      color: AppTheme.primaryOrange,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${purchase.pointsSpent} pts',
                      style: TextStyle(
                        color: AppTheme.primaryOrange,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PointsCard extends StatelessWidget {
  const PointsCard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authService = context.findAncestorWidgetOfExactType<UserHomePage>()?.authService;
    
    return Container(
      decoration: AppTheme.pointsCardDecoration,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Points',
                      style: AppTheme.headerStyle.copyWith(
                        color: Colors.white,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${authService?.currentUser?.points ?? 0}',
                      style: AppTheme.pointsStyle,
                    ),
                  ],
                ),
                const Icon(
                  Icons.stars,
                  size: 60,
                  color: Colors.white,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Keep earning points by completing activities!',
              style: AppTheme.cardSubtitleStyle.copyWith(
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
