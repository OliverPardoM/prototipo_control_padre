import 'package:control_parental/core/theme/app_theme.dart';
import 'package:control_parental/core/widgets/buttons/custom_button.dart';
import 'package:control_parental/core/widgets/snackbar/snackbar_helper.dart';
import 'package:control_parental/features/notifications/domain/provider/notification_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ============================================================================
// MODELOS DE DATOS
// ============================================================================

enum ContentCategory {
  socialMedia(
    'Redes sociales',
    Icons.people_alt_rounded,
    'Instagram, TikTok, Facebook',
  ),
  violentGames(
    'Videojuegos violentos',
    Icons.sports_esports_rounded,
    'PEGI 16+ o PEGI 18+',
  ),
  casualGames('Videojuegos casuales', Icons.games_rounded, 'PEGI 3+, PEGI 7+'),
  videoStreaming(
    'Streaming de video',
    Icons.smart_display_rounded,
    'YouTube, Netflix, Twitch',
  ),
  adultContent(
    'Contenido para adultos',
    Icons.no_adult_content_rounded,
    'Páginas web, apps 18+',
  ),
  gambling(
    'Apuestas',
    Icons.casino_rounded,
    'Casinos online, apuestas deportivas',
  ),
  chatWithStrangers(
    'Chat con desconocidos',
    Icons.chat_bubble_rounded,
    'Omegle, salas de chat',
  ),
  inAppPurchases(
    'Compras integradas',
    Icons.shopping_cart_rounded,
    'Compras dentro de apps',
  ),
  education('Educación', Icons.school_rounded, 'Apps educativas, tutoriales'),
  music('Música', Icons.music_note_rounded, 'Spotify, Apple Music'),
  news('Noticias', Icons.newspaper_rounded, 'Google News, CNN'),
  messaging(
    'Mensajería',
    Icons.message_rounded,
    'WhatsApp, Telegram, Messenger',
  );

  final String displayName;
  final IconData icon;
  final String description;

  const ContentCategory(this.displayName, this.icon, this.description);
}

enum AppRiskLevel {
  safe('Segura', Colors.green),
  moderate('Moderada', Colors.orange),
  high('Alta', Colors.red),
  unknown('Desconocida', Colors.grey);

  final String displayName;
  final Color color;

  const AppRiskLevel(this.displayName, this.color);
}

class AppInfo {
  final String id;
  final String name;
  final String packageName;
  final ContentCategory category;
  final AppRiskLevel riskLevel;
  final bool isSystemApp;
  final String? iconUrl;

  const AppInfo({
    required this.id,
    required this.name,
    required this.packageName,
    required this.category,
    this.riskLevel = AppRiskLevel.unknown,
    this.isSystemApp = false,
    this.iconUrl,
  });
}

class AgeRule {
  final int minAge;
  final int maxAge;
  final String groupName;
  final Map<ContentCategory, bool> defaultRestrictions;
  final String description;

  const AgeRule({
    required this.minAge,
    required this.maxAge,
    required this.groupName,
    required this.defaultRestrictions,
    required this.description,
  });
}

class FilterSettings {
  final int childAge;
  final Map<ContentCategory, bool> categoryOverrides;
  final Map<String, bool> appOverrides; // appId -> isBlocked
  final bool useAgeBasedDefaults;

  const FilterSettings({
    required this.childAge,
    this.categoryOverrides = const {},
    this.appOverrides = const {},
    this.useAgeBasedDefaults = true,
  });

  FilterSettings copyWith({
    int? childAge,
    Map<ContentCategory, bool>? categoryOverrides,
    Map<String, bool>? appOverrides,
    bool? useAgeBasedDefaults,
  }) {
    return FilterSettings(
      childAge: childAge ?? this.childAge,
      categoryOverrides: categoryOverrides ?? this.categoryOverrides,
      appOverrides: appOverrides ?? this.appOverrides,
      useAgeBasedDefaults: useAgeBasedDefaults ?? this.useAgeBasedDefaults,
    );
  }
}

// ============================================================================
// SERVICIO DE FILTRADO (LÓGICA DE NEGOCIO)
// ============================================================================

class FilteringService {
  static final Map<int, AgeRule> _ageRules = {
    1: AgeRule(
      minAge: 3,
      maxAge: 5,
      groupName: '3–5 años',
      description:
          'Restricciones máximas: juegos violentos, redes sociales y lenguaje inapropiado bloqueados.',
      defaultRestrictions: {
        ContentCategory.socialMedia: true,
        ContentCategory.violentGames: true,
        ContentCategory.adultContent: true,
        ContentCategory.chatWithStrangers: true,
        ContentCategory.gambling: true,
        ContentCategory.inAppPurchases: true,
        ContentCategory.videoStreaming: false,
        ContentCategory.casualGames: false,
        ContentCategory.education: false,
        ContentCategory.music: false,
        ContentCategory.news: false,
        ContentCategory.messaging: true,
      },
    ),
    2: AgeRule(
      minAge: 6,
      maxAge: 10,
      groupName: '6–10 años',
      description:
          'Apps con chat público, videos con escenas fuertes y compras sin control bloqueados.',
      defaultRestrictions: {
        ContentCategory.socialMedia: true,
        ContentCategory.violentGames: true,
        ContentCategory.adultContent: true,
        ContentCategory.chatWithStrangers: true,
        ContentCategory.gambling: true,
        ContentCategory.inAppPurchases: true,
        ContentCategory.videoStreaming: false,
        ContentCategory.casualGames: false,
        ContentCategory.education: false,
        ContentCategory.music: false,
        ContentCategory.news: false,
        ContentCategory.messaging: false,
      },
    ),
    3: AgeRule(
      minAge: 11,
      maxAge: 13,
      groupName: '11–13 años',
      description:
          'Contenido 16+, apps con compras integradas y acceso a adultos bloqueados.',
      defaultRestrictions: {
        ContentCategory.socialMedia: false,
        ContentCategory.violentGames: true,
        ContentCategory.adultContent: true,
        ContentCategory.chatWithStrangers: true,
        ContentCategory.gambling: true,
        ContentCategory.inAppPurchases: true,
        ContentCategory.videoStreaming: false,
        ContentCategory.casualGames: false,
        ContentCategory.education: false,
        ContentCategory.music: false,
        ContentCategory.news: false,
        ContentCategory.messaging: false,
      },
    ),
    4: AgeRule(
      minAge: 14,
      maxAge: 17,
      groupName: '14–17 años',
      description: 'Solo contenido extremo bloqueado. Supervisión moderada.',
      defaultRestrictions: {
        ContentCategory.socialMedia: false,
        ContentCategory.violentGames: false,
        ContentCategory.adultContent: true,
        ContentCategory.chatWithStrangers: true,
        ContentCategory.gambling: true,
        ContentCategory.inAppPurchases: false,
        ContentCategory.videoStreaming: false,
        ContentCategory.casualGames: false,
        ContentCategory.education: false,
        ContentCategory.music: false,
        ContentCategory.news: false,
        ContentCategory.messaging: false,
      },
    ),
  };

  static AgeRule getAgeRuleForChild(int age) {
    return _ageRules.values.firstWhere(
      (rule) => age >= rule.minAge && age <= rule.maxAge,
      orElse: () => _ageRules[3]!, // Default to 11-13 if no match
    );
  }

  static bool isCategoryBlocked(
    ContentCategory category,
    int childAge,
    Map<ContentCategory, bool> overrides,
  ) {
    final ageRule = getAgeRuleForChild(childAge);
    final defaultValue = ageRule.defaultRestrictions[category] ?? false;
    return overrides[category] ?? defaultValue;
  }

  static bool isAppBlocked(
    AppInfo app,
    int childAge,
    Map<ContentCategory, bool> categoryOverrides,
    Map<String, bool> appOverrides,
  ) {
    // App override takes precedence
    if (appOverrides.containsKey(app.id)) {
      return appOverrides[app.id]!;
    }

    // Otherwise use category filter
    return isCategoryBlocked(app.category, childAge, categoryOverrides);
  }

  static List<AppInfo> getMockApps() {
    return [
      AppInfo(
        id: 'youtube',
        name: 'YouTube',
        packageName: 'com.google.android.youtube',
        category: ContentCategory.videoStreaming,
        riskLevel: AppRiskLevel.moderate,
      ),
      AppInfo(
        id: 'tiktok',
        name: 'TikTok',
        packageName: 'com.zhiliaoapp.musically',
        category: ContentCategory.socialMedia,
        riskLevel: AppRiskLevel.high,
      ),
      AppInfo(
        id: 'instagram',
        name: 'Instagram',
        packageName: 'com.instagram.android',
        category: ContentCategory.socialMedia,
        riskLevel: AppRiskLevel.high,
      ),
      AppInfo(
        id: 'roblox',
        name: 'Roblox',
        packageName: 'com.roblox.client',
        category: ContentCategory.casualGames,
        riskLevel: AppRiskLevel.moderate,
      ),
      AppInfo(
        id: 'netflix',
        name: 'Netflix',
        packageName: 'com.netflix.mediaclient',
        category: ContentCategory.videoStreaming,
        riskLevel: AppRiskLevel.moderate,
      ),
      AppInfo(
        id: 'whatsapp',
        name: 'WhatsApp',
        packageName: 'com.whatsapp',
        category: ContentCategory.messaging,
        riskLevel: AppRiskLevel.moderate,
      ),
      AppInfo(
        id: 'spotify',
        name: 'Spotify',
        packageName: 'com.spotify.music',
        category: ContentCategory.music,
        riskLevel: AppRiskLevel.safe,
      ),
      AppInfo(
        id: 'kahnacademy',
        name: 'Khan Academy',
        packageName: 'org.khanacademy.android',
        category: ContentCategory.education,
        riskLevel: AppRiskLevel.safe,
      ),
    ];
  }
}

// ============================================================================
// WIDGET PRINCIPAL
// ============================================================================

class ContentFilterScreen extends StatefulWidget {
  const ContentFilterScreen({super.key});

  @override
  State<ContentFilterScreen> createState() => _ContentFilterScreenState();
}

class _ContentFilterScreenState extends State<ContentFilterScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late FilterSettings _settings;
  late AgeRule _currentAgeRule;
  late List<AppInfo> _availableApps;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Initialize with mock data
    _settings = const FilterSettings(childAge: 8);
    _currentAgeRule = FilteringService.getAgeRuleForChild(_settings.childAge);
    _availableApps = FilteringService.getMockApps();
  }

  void _updateCategoryOverride(ContentCategory category, bool isBlocked) {
    setState(() {
      final newOverrides = Map<ContentCategory, bool>.from(
        _settings.categoryOverrides,
      );
      newOverrides[category] = isBlocked;
      _settings = _settings.copyWith(categoryOverrides: newOverrides);
    });
  }

  void _updateAppOverride(String appId, bool isBlocked) {
    setState(() {
      final newOverrides = Map<String, bool>.from(_settings.appOverrides);
      newOverrides[appId] = isBlocked;
      _settings = _settings.copyWith(appOverrides: newOverrides);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final custom = theme.extension<CustomColors>()!;

    return Scaffold(
      backgroundColor: custom.background,
      appBar: AppBar(
        backgroundColor: custom.background,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Filtrado de Contenido',
          style: theme.textTheme.headlineLarge?.copyWith(
            fontSize: AppTheme.textHeadline,
          ),
        ),
        actions: [
          Consumer<NotificationProvider>(
            builder: (context, notifProvider, _) {
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    tooltip: 'Notificaciones',
                    onPressed: () =>
                        Navigator.pushNamed(context, '/notifications'),
                  ),
                  if (notifProvider.unreadCount > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${notifProvider.unreadCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: cs.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.child_care_rounded, size: 14, color: cs.primary),
                const SizedBox(width: 4),
                Text(
                  '${_settings.childAge} años',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: cs.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Age summary banner
          _AgeInfoBanner(
            ageRule: _currentAgeRule,
            childAge: _settings.childAge,
          ),

          // Tab bar
          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: cs.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: cs.onPrimary,
              unselectedLabelColor: cs.onSurface.withOpacity(0.6),
              labelStyle: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              tabs: const [
                Tab(text: 'Por Edad'),
                Tab(text: 'Personalizados'),
              ],
            ),
          ),

          // Tab views
          // En el build de ContentFilterScreen, dentro del TabBarView:
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _AgeFilterTab(
                  ageRule: _currentAgeRule,
                  settings: _settings,
                  availableApps: _availableApps, // AÑADE ESTA LÍNEA
                  onCategoryChanged: _updateCategoryOverride,
                ),
                _CustomFilterTab(
                  settings: _settings,
                  availableApps: _availableApps,
                  onCategoryChanged: _updateCategoryOverride,
                  onAppChanged: _updateAppOverride,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _SaveButton(settings: _settings),
    );
  }
}

// ============================================================================
// AGE INFO BANNER
// ============================================================================

class _AgeInfoBanner extends StatelessWidget {
  final AgeRule ageRule;
  final int childAge;

  const _AgeInfoBanner({required this.ageRule, required this.childAge});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            cs.primary.withOpacity(0.15),
            cs.secondary.withOpacity(0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.primary.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: cs.primary.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.verified_user_rounded,
              color: cs.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filtros automáticos activos · ${ageRule.groupName}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: cs.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  ageRule.description,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                    height: 1.4,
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

// ============================================================================
// AGE FILTER TAB
// ============================================================================

// ============================================================================
// AGE FILTER TAB (ACTUALIZADO)
// ============================================================================

class _AgeFilterTab extends StatelessWidget {
  final AgeRule ageRule;
  final FilterSettings settings;
  final List<AppInfo> availableApps; // AÑADE ESTA LÍNEA
  final void Function(ContentCategory, bool) onCategoryChanged;

  const _AgeFilterTab({
    required this.ageRule,
    required this.settings,
    required this.availableApps, // AÑADE ESTA LÍNEA
    required this.onCategoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final custom = theme.extension<CustomColors>()!;

    // Combine defaults with overrides
    final Map<ContentCategory, bool> activeFilters = {};
    for (final category in ContentCategory.values) {
      final defaultValue = ageRule.defaultRestrictions[category] ?? false;
      activeFilters[category] =
          settings.categoryOverrides[category] ?? defaultValue;
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        _SectionHeader(
          icon: Icons.auto_awesome_rounded,
          title: 'Restricciones automáticas',
          subtitle:
              'Activas según la edad de tu hijo/a. Puedes desactivarlas manualmente.',
        ),
        const SizedBox(height: 12),
        ...activeFilters.entries.map(
          (entry) => _FilterTile(
            category: entry.key,
            isBlocked: entry.value,
            isAutomatic: ageRule.defaultRestrictions[entry.key] == entry.value,
            showDescription: true,
            onChanged: (val) => onCategoryChanged(entry.key, val),
            availableApps: availableApps, // AÑADE ESTA LÍNEA
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFFD54F).withOpacity(0.6)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.lightbulb_rounded,
                color: Color(0xFFF9A825),
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Los filtros automáticos se ajustan al crecer tu hijo/a. Puedes ir a "Personalizados" para hacer excepciones.',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: const Color(0xFF6D4C00),
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// CUSTOM FILTER TAB
// ============================================================================

// ============================================================================
// CUSTOM FILTER TAB (ACTUALIZADO)
// ============================================================================

class _CustomFilterTab extends StatelessWidget {
  final FilterSettings settings;
  final List<AppInfo> availableApps;
  final void Function(ContentCategory, bool) onCategoryChanged;
  final void Function(String, bool) onAppChanged;

  const _CustomFilterTab({
    required this.settings,
    required this.availableApps,
    required this.onCategoryChanged,
    required this.onAppChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ageRule = FilteringService.getAgeRuleForChild(settings.childAge);

    // Group apps by category
    final Map<ContentCategory, List<AppInfo>> appsByCategory = {};
    for (final app in availableApps) {
      appsByCategory.putIfAbsent(app.category, () => []).add(app);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        _SectionHeader(
          icon: Icons.tune_rounded,
          title: 'Categorías de contenido',
          subtitle: 'Bloquea o permite categorías enteras de contenido.',
        ),
        const SizedBox(height: 12),
        ...ContentCategory.values.map((category) {
          final isBlocked = FilteringService.isCategoryBlocked(
            category,
            settings.childAge,
            settings.categoryOverrides,
          );
          final isOverridden = settings.categoryOverrides.containsKey(category);

          return _FilterTile(
            category: category,
            isBlocked: isBlocked,
            isAutomatic: !isOverridden,
            showDescription: true,
            onChanged: (val) => onCategoryChanged(category, val),
            availableApps: availableApps, // AÑADE ESTA LÍNEA
          );
        }),
        const SizedBox(height: 24),
        _SectionHeader(
          icon: Icons.apps_rounded,
          title: 'Apps específicas',
          subtitle:
              'Control individual. Sobrescribe los filtros por categoría.',
        ),
        const SizedBox(height: 12),
        ...availableApps.map((app) {
          final isBlocked = FilteringService.isAppBlocked(
            app,
            settings.childAge,
            settings.categoryOverrides,
            settings.appOverrides,
          );
          final isOverridden = settings.appOverrides.containsKey(app.id);

          return _AppFilterTile(
            app: app,
            isBlocked: isBlocked,
            isOverridden: isOverridden,
            onChanged: (val) => onAppChanged(app.id, val),
          );
        }),
      ],
    );
  }
}

// ============================================================================
// FILTER TILE REUTILIZABLE
// ============================================================================

// ============================================================================
// FILTER TILE REUTILIZABLE (ACTUALIZADO)
// ============================================================================

// ============================================================================
// FILTER TILE REUTILIZABLE (CON MODAL)
// ============================================================================

class _FilterTile extends StatelessWidget {
  final ContentCategory category;
  final bool isBlocked;
  final bool isAutomatic;
  final bool showDescription;
  final void Function(bool) onChanged;
  final List<AppInfo> availableApps; // Añade esta línea

  const _FilterTile({
    required this.category,
    required this.isBlocked,
    required this.isAutomatic,
    this.showDescription = false,
    required this.onChanged,
    required this.availableApps, // Añade esta línea
  });

  void _showCategoryAppsModal(BuildContext context) {
    final appsInCategory = availableApps
        .where((app) => app.category == category)
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _CategoryAppsModal(
        category: category,
        apps: appsInCategory,
        isCategoryBlocked: isBlocked,
        onCategoryToggle: onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final custom = theme.extension<CustomColors>()!;

    final badgeText = isBlocked ? 'Bloqueado' : 'Permitido';
    final badgeColor = isBlocked
        ? const Color(0xFFBA1A1A).withOpacity(0.12)
        : const Color(0xFF2E7D32).withOpacity(0.12);
    final badgeTextColor = isBlocked
        ? const Color(0xFFBA1A1A)
        : const Color(0xFF2E7D32);

    return GestureDetector(
      onTap: () => _showCategoryAppsModal(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: custom.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: custom.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              // Leading icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  category.icon,
                  size: 20,
                  color: cs.onSurface.withOpacity(0.65),
                ),
              ),
              const SizedBox(width: 12),
              // Title + badge + optional description
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            category.displayName,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: cs.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            Icons.visibility_rounded,
                            size: 14,
                            color: cs.primary,
                          ),
                        ),
                      ],
                    ),
                    if (showDescription) ...[
                      const SizedBox(height: 2),
                      Text(
                        category.description,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: cs.onSurface.withOpacity(0.5),
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isAutomatic) ...[
                          Icon(
                            Icons.auto_fix_high_rounded,
                            size: 11,
                            color: cs.primary.withOpacity(0.7),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            'Auto · ',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: cs.primary.withOpacity(0.7),
                              fontSize: 11,
                            ),
                          ),
                        ],
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: badgeColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            badgeText,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: badgeTextColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Ver apps →',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: cs.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Switch
              Switch.adaptive(
                value: isBlocked,
                onChanged: (val) {
                  onChanged(val);
                },
                activeColor: cs.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// ============================================================================
// APP FILTER TILE
// ============================================================================

class _AppFilterTile extends StatelessWidget {
  final AppInfo app;
  final bool isBlocked;
  final bool isOverridden;
  final void Function(bool) onChanged;

  const _AppFilterTile({
    required this.app,
    required this.isBlocked,
    required this.isOverridden,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final custom = theme.extension<CustomColors>()!;

    final badgeText = isBlocked ? 'Bloqueado' : 'Permitido';
    final badgeColor = isBlocked
        ? const Color(0xFFBA1A1A).withOpacity(0.12)
        : const Color(0xFF2E7D32).withOpacity(0.12);
    final badgeTextColor = isBlocked
        ? const Color(0xFFBA1A1A)
        : const Color(0xFF2E7D32);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: custom.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: custom.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            // App icon (placeholder or from URL)
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _iconForApp(app.name),
                size: 20,
                color: cs.onSurface.withOpacity(0.65),
              ),
            ),
            const SizedBox(width: 12),
            // App info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    app.name,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: app.riskLevel.color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          app.riskLevel.displayName,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: app.riskLevel.color,
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        app.category.displayName,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: cs.onSurface.withOpacity(0.4),
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isOverridden) ...[
                        Icon(
                          Icons.tune_rounded,
                          size: 11,
                          color: cs.primary.withOpacity(0.7),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          'Manual · ',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: cs.primary.withOpacity(0.7),
                            fontSize: 11,
                          ),
                        ),
                      ],
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: badgeColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          badgeText,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: badgeTextColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Switch
            Switch.adaptive(
              value: isBlocked,
              onChanged: onChanged,
              activeColor: cs.primary,
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconForApp(String appName) {
    switch (appName) {
      case 'YouTube':
        return Icons.play_circle_rounded;
      case 'TikTok':
        return Icons.music_video_rounded;
      case 'Instagram':
        return Icons.photo_camera_rounded;
      case 'Roblox':
        return Icons.videogame_asset_rounded;
      case 'Netflix':
        return Icons.live_tv_rounded;
      case 'WhatsApp':
        return Icons.chat_rounded;
      case 'Spotify':
        return Icons.music_note_rounded;
      case 'Khan Academy':
        return Icons.school_rounded;
      default:
        return Icons.apps_rounded;
    }
  }
}

// ============================================================================
// MODAL DE APPS POR CATEGORÍA
// ============================================================================
class _CategoryAppsModal extends StatefulWidget {
  final ContentCategory category;
  final List<AppInfo> apps;
  final bool isCategoryBlocked;
  final void Function(bool) onCategoryToggle;

  const _CategoryAppsModal({
    required this.category,
    required this.apps,
    required this.isCategoryBlocked,
    required this.onCategoryToggle,
  });

  @override
  State<_CategoryAppsModal> createState() => _CategoryAppsModalState();
}

class _CategoryAppsModalState extends State<_CategoryAppsModal> {
  late Map<String, bool> _appOverrides;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    // Inicializar estados de apps (por defecto siguen el estado de la categoría)
    _appOverrides = {
      for (var app in widget.apps) app.id: widget.isCategoryBlocked,
    };
  }

  List<AppInfo> get _filteredApps {
    if (_searchQuery.isEmpty) return widget.apps;
    return widget.apps
        .where(
          (app) => app.name.toLowerCase().contains(_searchQuery.toLowerCase()),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final custom = theme.extension<CustomColors>()!;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: custom.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header con título y acciones
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: cs.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    widget.category.icon,
                    color: cs.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.category.displayName,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.apps.length} aplicaciones • Toca para ver detalles',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // Control global de la categoría
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: custom.border),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: widget.isCategoryBlocked
                          ? const Color(0xFFBA1A1A).withOpacity(0.1)
                          : const Color(0xFF2E7D32).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      widget.isCategoryBlocked
                          ? Icons.block_rounded
                          : Icons.check_circle_rounded,
                      color: widget.isCategoryBlocked
                          ? const Color(0xFFBA1A1A)
                          : const Color(0xFF2E7D32),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Control general',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          widget.isCategoryBlocked
                              ? 'Toda la categoría está bloqueada'
                              : 'Toda la categoría está permitida',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cs.onSurface.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch.adaptive(
                    value: widget.isCategoryBlocked,
                    onChanged: (value) {
                      widget.onCategoryToggle(value);
                      setState(() {
                        // Actualizar todas las apps para que sigan el estado de la categoría
                        for (var app in widget.apps) {
                          _appOverrides[app.id] = value;
                        }
                      });
                    },
                    activeColor: cs.primary,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Barra de búsqueda
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: custom.border),
              ),
              child: TextField(
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'Buscar aplicación...',
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: cs.onSurface.withOpacity(0.4),
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.clear_rounded,
                            size: 18,
                            color: cs.onSurface.withOpacity(0.4),
                          ),
                          onPressed: () => setState(() => _searchQuery = ''),
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Lista de apps
          Expanded(
            child: _filteredApps.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 48,
                          color: cs.onSurface.withOpacity(0.2),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No se encontraron aplicaciones',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: cs.onSurface.withOpacity(0.4),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredApps.length,
                    itemBuilder: (context, index) {
                      final app = _filteredApps[index];
                      return _ModalAppTile(
                        app: app,
                        isBlocked:
                            _appOverrides[app.id] ?? widget.isCategoryBlocked,
                        onToggle: (value) {
                          setState(() {
                            _appOverrides[app.id] = value;
                          });
                          // Aquí puedes llamar al callback para guardar el cambio
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${app.name} ${value ? "bloqueada" : "permitida"}',
                              ),
                              duration: const Duration(seconds: 1),
                              backgroundColor: value
                                  ? const Color(0xFFBA1A1A)
                                  : const Color(0xFF2E7D32),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),

          // Botón de aplicar cambios
          Container(
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              MediaQuery.of(context).padding.bottom + 12,
            ),
            decoration: BoxDecoration(
              color: custom.background,
              border: Border(top: BorderSide(color: custom.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide(color: custom.border),
                    ),
                    child: Text('Cancelar', style: theme.textTheme.bodyMedium),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      // Aquí guardarías los cambios
                      Navigator.pop(context);
                      SnackbarHelper.showSuccess(
                        context,
                        message: "Cambios guardados correctamente",
                      );
                    },
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      backgroundColor: cs.primary,
                    ),
                    child: const Text('Aplicar cambios'),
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

// ============================================================================
// TILE PARA APPS EN MODAL
// ============================================================================

class _ModalAppTile extends StatelessWidget {
  final AppInfo app;
  final bool isBlocked;
  final void Function(bool) onToggle;

  const _ModalAppTile({
    required this.app,
    required this.isBlocked,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final custom = theme.extension<CustomColors>()!;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: custom.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isBlocked
              ? const Color(0xFFBA1A1A).withOpacity(0.3)
              : custom.border,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            // Mostrar detalles de la app
            _showAppDetails(context);
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Icono de la app
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: custom.border),
                  ),
                  child: Icon(
                    _iconForApp(app.name),
                    size: 24,
                    color: cs.primary,
                  ),
                ),
                const SizedBox(width: 12),

                // Info de la app
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              app.name,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: app.riskLevel.color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: app.riskLevel.color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  app.riskLevel.displayName,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: app.riskLevel.color,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        app.packageName,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: cs.onSurface.withOpacity(0.4),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 12,
                            color: cs.onSurface.withOpacity(0.3),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              'Toca para ver detalles',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: cs.onSurface.withOpacity(0.3),
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Switch individual
                Switch.adaptive(
                  value: isBlocked,
                  onChanged: onToggle,
                  activeColor: cs.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAppDetails(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(_iconForApp(app.name), color: cs.primary),
            const SizedBox(width: 8),
            Expanded(child: Text(app.name)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow(
              context,
              Icons.info_rounded,
              'Paquete',
              app.packageName,
            ),
            const SizedBox(height: 8),
            _buildDetailRow(
              context,
              Icons.category_rounded,
              'Categoría',
              app.category.displayName,
            ),
            const SizedBox(height: 8),
            _buildDetailRow(
              context,
              Icons.warning_rounded,
              'Nivel de riesgo',
              app.riskLevel.displayName,
              color: app.riskLevel.color,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context,
    IconData icon,
    String label,
    String value, {
    Color? color,
  }) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 16, color: color ?? theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(
              color: color ?? theme.colorScheme.onSurface,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  IconData _iconForApp(String appName) {
    switch (appName) {
      case 'YouTube':
        return Icons.play_circle_rounded;
      case 'TikTok':
        return Icons.music_video_rounded;
      case 'Instagram':
        return Icons.photo_camera_rounded;
      case 'Roblox':
        return Icons.videogame_asset_rounded;
      case 'Netflix':
        return Icons.live_tv_rounded;
      case 'WhatsApp':
        return Icons.chat_rounded;
      case 'Spotify':
        return Icons.music_note_rounded;
      case 'Khan Academy':
        return Icons.school_rounded;
      default:
        return Icons.apps_rounded;
    }
  }
}

// ============================================================================
// SECTION HEADER
// ============================================================================

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: cs.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: cs.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              Text(
                subtitle,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: cs.onSurface.withOpacity(0.55),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// SAVE BUTTON
// ============================================================================

class _SaveButton extends StatelessWidget {
  final FilterSettings settings;

  const _SaveButton({required this.settings});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final custom = theme.extension<CustomColors>()!;

    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: custom.background,
        border: Border(top: BorderSide(color: custom.border)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: AppButton(
          onPressed: () {
            // Aquí iría la lógica para guardar en backend/BD
            print('Guardando configuración: $settings');

            SnackbarHelper.showSuccess(
              context,
              message: "Configuración guardada correctamente",
            );
          },
          child: Text("Guardar Configuración"),
        ),
      ),
    );
  }
}
