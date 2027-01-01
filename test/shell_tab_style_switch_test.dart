import 'package:flutter_test/flutter_test.dart';
import 'package:spotiflac/screens/main_shell.dart';
import 'package:spotiflac/services/shell_navigation_service.dart';

void main() {
  int? switched(
    int index, {
    required bool fromSpotiFLAC,
    bool desktop = true,
  }) => shellIndexOfTab(
    shellTabAt(index, spotiflac: fromSpotiFLAC),
    spotiflac: !fromSpotiFLAC,
    desktop: desktop,
  );

  test('switching styles keeps the tab, not the index', () {
    const materialSettings = 3;
    const spotiflacSearch = 3;
    const spotiflacSettings = 4;

    // Material Settings stays Settings instead of becoming Search.
    expect(switched(materialSettings, fromSpotiFLAC: false), spotiflacSettings);
    expect(switched(spotiflacSettings, fromSpotiFLAC: true), materialSettings);
    // SpotiFLAC's Search lands on Material's Home, where Material searches.
    expect(switched(spotiflacSearch, fromSpotiFLAC: true), 0);
    for (final index in [0, 1, 2]) {
      expect(switched(index, fromSpotiFLAC: false), index);
    }
    // SpotiFLAC phones have no Settings destination.
    expect(
      switched(materialSettings, fromSpotiFLAC: false, desktop: false),
      isNull,
    );
    // Repo is reached via Settings, not a bottom bar tab.
    expect(
      shellIndexOfTab(ShellTab.repository, spotiflac: true, desktop: true),
      isNull,
    );
  });

  test('Downloads and Search map to their own tabs in SpotiFLAC', () {
    expect(shellTabAt(2, spotiflac: true), ShellTab.downloads);
    expect(shellTabAt(2, spotiflac: false), ShellTab.downloads);
    expect(shellTabAt(3, spotiflac: true), ShellTab.search);
  });
}
