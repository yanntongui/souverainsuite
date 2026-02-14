import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:souverainsuite_portal_frontend/blocs/auth/auth_bloc.dart';
import 'package:souverainsuite_portal_frontend/blocs/theme/theme_cubit.dart';
import 'package:souverainsuite_portal_frontend/theme/app_theme.dart';
import 'package:souverainsuite_portal_frontend/services/api_service.dart';
import 'package:souverainsuite_portal_frontend/widgets/app_card.dart';
import 'package:souverainsuite_portal_frontend/widgets/search_bar.dart';
import 'package:souverainsuite_portal_frontend/widgets/notification_panel.dart';
import 'package:souverainsuite_portal_frontend/screens/login_screen.dart';
import 'package:souverainsuite_portal_frontend/screens/settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ApiService _apiService = ApiService();
  List<dynamic> _apps = [];
  List<dynamic> _categories = [];
  bool _isLoading = true;
  String _selectedCategory = 'all';
  bool _showNotifications = false;

  @override
  void initState() {
    super.initState();
    _loadApps();
  }

  Future<void> _loadApps() async {
    try {
      final data = await _apiService.getApps();
      setState(() {
        _apps = data['apps'] ?? [];
        _categories = data['categories'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  List<dynamic> get _filteredApps {
    if (_selectedCategory == 'all') return _apps;
    return _apps.where((app) => app['category'] == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: const Text('SouverainSuite'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(context: context, delegate: AppSearchDelegate(_apps));
            },
          ),
          IconButton(
            icon: Badge(
              isLabelVisible: true,
              label: const Text('2'),
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () {
              setState(() => _showNotifications = !_showNotifications);
            },
          ),
          IconButton(
            icon: Icon(
              context.watch<ThemeCubit>().state == ThemeMode.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            onPressed: () => context.read<ThemeCubit>().toggleTheme(),
          ),
          PopupMenuButton(
            icon: const CircleAvatar(
              backgroundColor: AppTheme.primaryColor,
              child: Icon(Icons.person, color: Colors.white, size: 20),
            ),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'settings',
                child: ListTile(
                  leading: Icon(Icons.settings),
                  title: Text('Paramètres'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: ListTile(
                  leading: Icon(Icons.logout),
                  title: Text('Déconnexion'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
            onSelected: (value) {
              if (value == 'logout') {
                context.read<AuthBloc>().add(AuthLogoutRequested());
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              } else if (value == 'settings') {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              }
            },
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: Stack(
        children: [
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _buildContent(),
          if (_showNotifications)
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: 350,
              child: const NotificationPanel(),
            ),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: AppTheme.primaryColor,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.shield,
                    size: 36,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'SouverainSuite',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Suite Numérique Souveraine',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Dashboard'),
            selected: true,
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.cloud),
            title: const Text('Cloud'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.chat),
            title: const Text('Messagerie'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.psychology),
            title: const Text('Assistant IA'),
            onTap: () => Navigator.pop(context),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Paramètres'),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bienvenue sur SouverainSuite',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Votre espace de travail numérique souverain',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.shield,
                      size: 40,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          // Category filters
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildCategoryChip('all', 'Tout'),
                ..._categories.map((cat) => _buildCategoryChip(
                  cat['id'],
                  cat['name'],
                )),
              ],
            ),
          ),
          const SizedBox(height: 16),
          
          // Apps grid
          Text(
            _selectedCategory == 'all'
                ? 'Toutes les applications'
                : _categories.firstWhere(
                    (c) => c['id'] == _selectedCategory,
                    orElse: () => {'name': 'Applications'},
                  )['name'],
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 1.1,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: _filteredApps.length,
            itemBuilder: (context, index) {
              final app = _filteredApps[index];
              return AppCard(
                name: app['name'] ?? '',
                description: app['description'] ?? '',
                icon: app['icon'] ?? 'apps',
                url: app['url'] ?? '',
                onTap: () {
                  // Open app URL
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String id, String label) {
    final isSelected = _selectedCategory == id;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() => _selectedCategory = id);
        },
        selectedColor: AppTheme.primaryColor.withOpacity(0.2),
        checkmarkColor: AppTheme.primaryColor,
      ),
    );
  }
}

class AppSearchDelegate extends SearchDelegate<String> {
  final List<dynamic> apps;

  AppSearchDelegate(this.apps);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () => query = '',
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, ''),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchResults();
  }

  Widget _buildSearchResults() {
    final results = apps.where((app) {
      final name = (app['name'] ?? '').toLowerCase();
      final desc = (app['description'] ?? '').toLowerCase();
      final searchQuery = query.toLowerCase();
      return name.contains(searchQuery) || desc.contains(searchQuery);
    }).toList();

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final app = results[index];
        return ListTile(
          leading: Icon(_getIconData(app['icon'] ?? 'apps')),
          title: Text(app['name'] ?? ''),
          subtitle: Text(app['description'] ?? ''),
          onTap: () => close(context, app['name']),
        );
      },
    );
  }

  IconData _getIconData(String iconName) {
    const iconMap = {
      'cloud': Icons.cloud,
      'description': Icons.description,
      'email': Icons.email,
      'chat': Icons.chat,
      'videocam': Icons.videocam,
      'assignment': Icons.assignment,
      'storage': Icons.storage,
      'apps': Icons.apps,
      'menu_book': Icons.menu_book,
      'psychology': Icons.psychology,
      'how_to_vote': Icons.how_to_vote,
      'fact_check': Icons.fact_check,
    };
    return iconMap[iconName] ?? Icons.apps;
  }
}
