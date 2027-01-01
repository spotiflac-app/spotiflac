import 'package:flutter/widgets.dart';

enum ShellTab { home, library, downloads, repository, settings, search }

class ShellNavigationService {
  static final searchRequests = ValueNotifier<int>(0);
  static final downloadsSegmentRequests = ValueNotifier<int>(0);
  static int? _requestedDownloadsSegment;
  static final chromeBrightness = ValueNotifier<Brightness?>(null);
  static final chromeSurface = ValueNotifier<Color?>(null);
  static final _visiblePages = <GlobalKey<NavigatorState>, Route<dynamic>?>{};
  static final _chromeScopes =
      <
        Object,
        ({ModalRoute<dynamic> route, Brightness brightness, Color? surface})
      >{};
  static bool _chromeUpdateScheduled = false;
  static int _searchGeneration = 0;

  static void setChromeBrightness({
    required Object owner,
    required ModalRoute<dynamic> route,
    required Brightness brightness,
    Color? surface,
  }) {
    final scope = (route: route, brightness: brightness, surface: surface);
    if (_chromeScopes[owner] == scope) return;
    _chromeScopes[owner] = scope;
    _scheduleChromeUpdate();
  }

  static void clearChromeBrightness(Object owner) {
    _chromeScopes.remove(owner);
    _scheduleChromeUpdate();
  }

  static void _scheduleChromeUpdate() {
    if (_chromeUpdateScheduled) return;
    _chromeUpdateScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _chromeUpdateScheduled = false;
      final activePage = _visiblePages[_activeTabNavigatorKey()];
      Brightness? brightness;
      Color? surface;
      for (final scope in _chromeScopes.values) {
        if (identical(scope.route, activePage)) {
          brightness = scope.brightness;
          surface = scope.surface;
        }
      }
      chromeBrightness.value = brightness;
      chromeSurface.value = surface;
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  static int get _searchTabIndex =>
      _showSearchTab
          ? 2 + (_showDownloadsTab ? 1 : 0) + (_showRepoTab ? 1 : 0)
          : 0;

  static void requestSearch() {
    if (!requestTab(ShellTab.search)) return;
    final generation = ++_searchGeneration;
    final owner = _tabSelectionOwner;
    // PageView creates Search lazily. Deliver the request after its navigator
    // and focus listener mount, rather than losing the first tap on another tab.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (generation != _searchGeneration ||
          !identical(owner, _tabSelectionOwner) ||
          _currentTabIndex != _searchTabIndex) {
        return;
      }
      final navigatorKey = _showSearchTab
          ? searchTabNavigatorKey
          : homeTabNavigatorKey;
      navigatorKey.currentState?.popUntil((route) => route.isFirst);
      searchRequests.value++;
      // Search scrolls to its field and requests focus after layout.
      // Scheduling that frame avoids waiting for another tap to wake it up.
      WidgetsBinding.instance.ensureVisualUpdate();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  static final GlobalKey<NavigatorState> homeTabNavigatorKey =
      GlobalKey<NavigatorState>();
  static final GlobalKey<NavigatorState> libraryTabNavigatorKey =
      GlobalKey<NavigatorState>();
  static final GlobalKey<NavigatorState> downloadsTabNavigatorKey =
      GlobalKey<NavigatorState>();
  static final GlobalKey<NavigatorState> repoTabNavigatorKey =
      GlobalKey<NavigatorState>();
  static final GlobalKey<NavigatorState> searchTabNavigatorKey =
      GlobalKey<NavigatorState>();

  static int _currentTabIndex = 0;
  static bool _showDownloadsTab = false;
  static bool _showRepoTab = false;
  static bool _showSearchTab = false;
  static Object? _tabSelectionOwner;
  static ValueChanged<ShellTab>? _tabSelectionHandler;
  static bool Function(String id)? _libraryLinkHandler;

  static void registerTabSelectionHandler({
    required Object owner,
    required ValueChanged<ShellTab> handler,
    bool Function(String id)? libraryLinkHandler,
  }) {
    _tabSelectionOwner = owner;
    _tabSelectionHandler = handler;
    _libraryLinkHandler = libraryLinkHandler;
  }

  static void unregisterTabSelectionHandler(Object owner) {
    if (!identical(_tabSelectionOwner, owner)) return;
    _tabSelectionOwner = null;
    _tabSelectionHandler = null;
    _libraryLinkHandler = null;
  }

  static bool requestTab(ShellTab tab) {
    final handler = _tabSelectionHandler;
    if (handler == null) return false;
    handler(tab);
    return true;
  }

  /// Switches to the Downloads tab and requests the [segment] (`0` Downloaded,
  /// `1` Downloading).
  static bool requestDownloads({int segment = 0}) {
    _requestedDownloadsSegment = segment;
    downloadsSegmentRequests.value++;
    return requestTab(ShellTab.downloads);
  }

  /// Returns and clears the latest requested Downloads segment, if any.
  static int? consumeRequestedDownloadsSegment() {
    final segment = _requestedDownloadsSegment;
    _requestedDownloadsSegment = null;
    return segment;
  }

  /// Opens a Library sidebar link (`downloads`, `songs`, ...) where the
  /// shell has them, the SpotiFLAC desktop sidebar. Returns false elsewhere, so
  /// callers fall back to [requestTab].
  static bool requestLibraryLink(String id) =>
      _libraryLinkHandler?.call(id) ?? false;

  static void syncState({
    required int currentTabIndex,
    bool showDownloadsTab = false,
    required bool showRepoTab,
    bool showSearchTab = false,
  }) {
    if (_currentTabIndex == currentTabIndex &&
        _showDownloadsTab == showDownloadsTab &&
        _showRepoTab == showRepoTab &&
        _showSearchTab == showSearchTab) {
      return;
    }
    _currentTabIndex = currentTabIndex;
    _showDownloadsTab = showDownloadsTab;
    _showRepoTab = showRepoTab;
    _showSearchTab = showSearchTab;
    _scheduleChromeUpdate();
  }

  static GlobalKey<NavigatorState>? _activeTabNavigatorKey() {
    if (_currentTabIndex == 0) return homeTabNavigatorKey;
    if (_currentTabIndex == 1) return libraryTabNavigatorKey;
    if (_showDownloadsTab && _currentTabIndex == 2) {
      return downloadsTabNavigatorKey;
    }
    final repoIndex = _showDownloadsTab ? 3 : 2;
    if (_showRepoTab && _currentTabIndex == repoIndex) {
      return repoTabNavigatorKey;
    }
    if (_showSearchTab && _currentTabIndex == _searchTabIndex) {
      return searchTabNavigatorKey;
    }
    return null;
  }

  static Object? _settingsDetailOwner;
  static ValueGetter<NavigatorState?>? _settingsDetailNavigator;

  /// Registers the desktop Settings detail pane, whose pages Escape and Back
  /// close while Settings is the active destination.
  static void registerSettingsDetailNavigator({
    required Object owner,
    required ValueGetter<NavigatorState?> navigator,
  }) {
    _settingsDetailOwner = owner;
    _settingsDetailNavigator = navigator;
  }

  static void unregisterSettingsDetailNavigator(Object owner) {
    if (!identical(_settingsDetailOwner, owner)) return;
    _settingsDetailOwner = null;
    _settingsDetailNavigator = null;
  }

  static NavigatorState? activeTabNavigator() =>
      _activeTabNavigatorKey()?.currentState;

  /// The navigator whose pages Back closes in the active destination.
  /// Settings has no tab navigator; on desktop its detail pane stands in.
  static NavigatorState? activeBackNavigator() {
    final key = _activeTabNavigatorKey();
    if (key != null) return key.currentState;
    return _settingsDetailNavigator?.call();
  }
}

/// Track the top page in each tab. Dialogs keep the underlying page's contrast;
/// a pushed album, another tab, or a back gesture restores its own appearance.
class ShellChromeObserver extends NavigatorObserver {
  ShellChromeObserver(this.navigatorKey);

  final GlobalKey<NavigatorState> navigatorKey;
  final _routes = <Route<dynamic>>[];

  void _update() {
    Route<dynamic>? page;
    for (final route in _routes.reversed) {
      if (route is PageRoute<dynamic>) {
        page = route;
        break;
      }
    }
    ShellNavigationService._visiblePages[navigatorKey] = page;
    ShellNavigationService._scheduleChromeUpdate();
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.add(route);
    _update();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.remove(route);
    _update();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.remove(route);
    _update();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final index = oldRoute == null ? -1 : _routes.indexOf(oldRoute);
    if (index >= 0) {
      if (newRoute == null) {
        _routes.removeAt(index);
      } else {
        _routes[index] = newRoute;
      }
    }
    _update();
  }

  void detach() {
    _routes.clear();
    ShellNavigationService._visiblePages.remove(navigatorKey);
    ShellNavigationService._scheduleChromeUpdate();
  }
}
