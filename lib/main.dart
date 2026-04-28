import 'package:dynamic_app_icon_flutter_plus/dynamic_app_icon_flutter_plus.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dynamic App Icon Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        cardTheme: const CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        cardTheme: const CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        ),
      ),
      themeMode: ThemeMode.system,
      home: const IconSelectorScreen(),
    );
  }
}

class IconSelectorScreen extends StatefulWidget {
  const IconSelectorScreen({super.key});

  @override
  State<IconSelectorScreen> createState() => _IconSelectorScreenState();
}

class _IconSelectorScreenState extends State<IconSelectorScreen> {
  bool _isSupported = false;
  bool _isLoading = true;
  List<String> _availableIcons = [];
  String? _currentIcon;
  bool _isChangingIcon = false;
  bool _hasAutoSetIcon = false;

  @override
  void initState() {
    debugPrint('=== DYNAMIC APP ICON - INIT STATE ===');
    super.initState();
    _loadData();
  }

  // Simulate icon API call (separate from login)
  Future<Map<String, dynamic>> _fetchUserIconAPI() async {
    debugPrint('=== FETCHING USER ICON FROM API ===');
    debugPrint('Calling user icon API...');

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    // Fake API response - in real app, this comes from backend user preferences endpoint
    final response = {
      "userId": "12345",
      "iconName": "bangla_pathshala", // Change this to test different icons
      "timestamp": DateTime.now().toIso8601String(),
      "status": "success"
    };

    debugPrint('API Response: $response');
    debugPrint('User icon from API: ${response["iconName"]}');

    return response;
  }

  // Fetch icon from API and set it (manual button trigger)
  Future<void> _fetchAndSetIconFromAPI() async {
    debugPrint('=== FETCH AND SET ICON FROM API (MANUAL) ===');

    try {
      setState(() {
        _isLoading = true;
      });

      // Call API to get user's icon preference
      final response = await _fetchUserIconAPI();
      final iconName = response["iconName"] as String?;

      if (iconName != null && iconName.isNotEmpty) {
        debugPrint('API returned icon: $iconName');
        debugPrint('Setting icon to: $iconName');

        // Set the icon
        await DynamicAppIconFlutterPlus.setAlternateIconName(iconName);

        // Reload data to show current icon
        await _loadData();

        debugPrint('Icon successfully set from API response');

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ Icon fetched from API and set to: $iconName'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      } else {
        debugPrint('API returned no icon preference');

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('⚠️ API returned no icon preference'),
              backgroundColor: Colors.orange,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('=== FETCH AND SET ICON ERROR ===');
      debugPrint('Error: $e');
      debugPrint('Stack trace: ${StackTrace.current}');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Failed to fetch icon from API: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      debugPrint('=== FETCH AND SET ICON API CALL COMPLETED ===');
    }
  }

  Future<void> _loadData() async {
    debugPrint('=== DYNAMIC APP ICON - LOAD DATA START ===');
    setState(() {
      _isLoading = true;
    });

    try {
      debugPrint('Checking if platform supports alternate icons...');
      final supported = await DynamicAppIconFlutterPlus.supportsAlternateIcons;
      debugPrint('Platform supported: $supported');

      debugPrint('Getting available icons...');
      final icons = await DynamicAppIconFlutterPlus.getAvailableIcons();
      debugPrint('Available icons found: $icons');

      debugPrint('Getting current icon name...');
      final current = await DynamicAppIconFlutterPlus.getAlternateIconName();
      debugPrint('Current icon: $current');

      if (mounted) {
        setState(() {
          _isSupported = supported;
          _availableIcons = icons;
          _currentIcon = current;
          _isLoading = false;
        });
        debugPrint('=== DYNAMIC APP ICON - LOAD DATA SUCCESS ===');
      }
    } catch (e) {
      debugPrint('=== DYNAMIC APP ICON - LOAD DATA ERROR ===');
      debugPrint('Error: $e');
      debugPrint('Stack trace: ${StackTrace.current}');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _setIcon(String? iconName) async {
    debugPrint('=== DYNAMIC APP ICON - SET ICON START ===');
    debugPrint('Requested icon change to: $iconName');
    debugPrint('Current icon before change: $_currentIcon');

    setState(() {
      _isChangingIcon = true;
    });

    try {
      debugPrint('Calling setAlternateIconName with: $iconName');
      await DynamicAppIconFlutterPlus.setAlternateIconName(iconName);
      debugPrint('setAlternateIconName completed successfully');

      debugPrint('Reloading data to verify change...');
      await _loadData();

      if (mounted) {
        final message = iconName == null
            ? 'Default icon restored'
            : 'Icon changed to "$iconName"';
        debugPrint('Showing success message: $message');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        debugPrint('=== DYNAMIC APP ICON - SET ICON SUCCESS ===');
      }
    } catch (e) {
      debugPrint('=== DYNAMIC APP ICON - SET ICON ERROR ===');
      debugPrint('Error: $e');
      debugPrint('Error type: ${e.runtimeType}');
      debugPrint('Stack trace: ${StackTrace.current}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error changing icon: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isChangingIcon = false;
        });
      }
      debugPrint('Icon change process completed');
    }
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('=== BUILD METHOD ===');
    debugPrint('Loading: $_isLoading, Supported: $_isSupported');
    debugPrint('Available icons: $_availableIcons');
    debugPrint('Current icon: $_currentIcon');
    debugPrint('Changing icon: $_isChangingIcon');
    debugPrint('Has auto-set icon: $_hasAutoSetIcon');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dynamic App Icon'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Debug Info Card
                  _buildDebugInfoCard(),
                  const SizedBox(height: 16),

                  // API Icon Setter Section
                  _buildApiIconSetterSection(),
                  const SizedBox(height: 16),

                  if (_isSupported) _buildSupportStatusCard(),
                  if (_isSupported) const SizedBox(height: 16),
                  if (_isSupported) _buildCurrentIconCard(),
                  if (_isSupported) const SizedBox(height: 16),
                  if (_isSupported) _buildAvailableIconsCard(),
                  if (!_isSupported) _buildNotSupportedCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildDebugInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bug_report, color: Theme.of(context).colorScheme.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Debug Info',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Platform Support: $_isSupported',
                style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface)),
            Text('Available Icons: $_availableIcons',
                style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface)),
            Text('Current Icon: ${_currentIcon ?? "None"}',
                style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface)),
            Text('Is Loading: $_isLoading',
                style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface)),
            Text('Is Changing: $_isChangingIcon',
                style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface)),
            Text('Has auto-set icon: $_hasAutoSetIcon',
                style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface)),
          ],
        ),
      ),
    );
  }

  Widget _buildApiIconSetterSection() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      color: isDark ? Colors.orange.withValues(alpha: 0.15) : Colors.orange.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.cloud_download, color: Colors.orange.shade700, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Fetch Icon from API',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Call API to get user\'s icon preference and set it automatically.',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.sync),
              label: const Text('Fetch & Set Icon from API'),
              onPressed: _fetchAndSetIconFromAPI,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportStatusCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Platform Support',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Dynamic icons are supported on this platform',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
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

  Widget _buildNotSupportedCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              Icons.info_outline,
              size: 48,
              color: Colors.orange[400],
            ),
            const SizedBox(height: 16),
            const Text(
              'Dynamic Icons Not Supported',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your device doesn\'t support dynamic app icons.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentIconCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.apps, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 12),
                Text(
                  'Current Icon',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.android,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _currentIcon ?? 'Default',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _currentIcon == null
                              ? 'Using the default app icon'
                              : 'Alternate icon is active',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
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

  Widget _buildAvailableIconsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.palette,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Text(
                  'Available Icons',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_availableIcons.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 48,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No alternate icons available',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Configure icons in AndroidManifest.xml',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ..._availableIcons.map((iconName) => _buildIconTile(iconName)),
            const SizedBox(height: 8),
            _buildDefaultIconTile(),
          ],
        ),
      ),
    );
  }

  Widget _buildIconTile(String iconName) {
    final isSelected = _currentIcon == iconName;
    debugPrint('Building icon tile: $iconName (selected: $isSelected)');

    // Display names and icons for each academy
    final displayInfo = _getDisplayInfoForIcon(iconName);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected
            ? Theme.of(context).colorScheme.primaryContainer
            : null,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Colors.transparent,
          width: 2,
        ),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            displayInfo['icon'],
            color: isSelected
                ? Theme.of(context).colorScheme.onPrimary
                : Theme.of(context).colorScheme.onSurfaceVariant,
            size: 24,
          ),
        ),
        title: Text(
          displayInfo['title'],
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        trailing: isSelected
            ? Icon(
                Icons.check_circle,
                color: Theme.of(context).colorScheme.primary,
              )
            : const Icon(Icons.radio_button_unchecked),
        onTap: _isChangingIcon
            ? null
            : () {
                debugPrint('Icon tile tapped: $iconName');
                _setIcon(iconName);
              },
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildDefaultIconTile() {
    final isSelected = _currentIcon == null;
    debugPrint('Building default icon tile (selected: $isSelected)');

    return Container(
      decoration: BoxDecoration(
        color: isSelected
            ? Theme.of(context).colorScheme.primaryContainer
            : null,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Colors.transparent,
          width: 2,
        ),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.home,
            color: isSelected
                ? Theme.of(context).colorScheme.onPrimary
                : Theme.of(context).colorScheme.onSurfaceVariant,
            size: 24,
          ),
        ),
        title: const Text(
          'Default',
          style: TextStyle(
            fontWeight: FontWeight.normal,
          ),
        ),
        trailing: isSelected
            ? Icon(
                Icons.check_circle,
                color: Theme.of(context).colorScheme.primary,
              )
            : const Icon(Icons.radio_button_unchecked),
        onTap: _isChangingIcon ? null : () => _setIcon(null),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Map<String, dynamic> _getDisplayInfoForIcon(String iconName) {
    // Returns display title and icon for each academy
    final displayInfo = {
      'smarttalkacademy': {
        'title': 'SmartTalk Academy',
        'icon': Icons.school,
      },
      'bornilacademy': {
        'title': 'Bornil Academy',
        'icon': Icons.menu_book,
      },
      'brightveilacademy': {
        'title': 'Brightveil Academy',
        'icon': Icons.lightbulb,
      },
      'bangla_pathshala': {
        'title': 'Bangla Pathshala',
        'icon': Icons.translate,
      },
      'ielts_pro': {
        'title': 'IELTS Pro',
        'icon': Icons.emoji_events,
      },
    };

    return displayInfo[iconName] ?? {
      'title': iconName,
      'icon': Icons.apps,
    };
  }
}