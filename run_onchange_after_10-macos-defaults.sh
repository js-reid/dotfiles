#!/bin/bash
# macOS preferences. chezmoi runs this after the first apply and again only
# when this file changes. Some settings take effect after logging out.
set -euo pipefail
[ "$(uname)" = Darwin ] || exit 0

# Dock
defaults write com.apple.dock orientation -string right
defaults write com.apple.dock tilesize -int 52
defaults write com.apple.dock show-recents -bool false
defaults write com.apple.dock minimize-to-application -bool true

# Appearance
defaults write NSGlobalDomain AppleInterfaceStyle -string Dark

# Trackpad: tap to click, no natural scrolling
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
defaults write NSGlobalDomain com.apple.swipescrolldirection -bool false

# Typing: no autocorrect, auto-capitalization, smart quotes or smart dashes
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
defaults write NSGlobalDomain WebAutomaticSpellingCorrectionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false

# Save dialogs: expanded, save to disk rather than iCloud
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true
defaults write NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool false

# Finder
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder FXPreferredViewStyle -string Nlsv
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

# Window manager: clicking the wallpaper doesn't show the desktop; no tile gaps
defaults write com.apple.WindowManager EnableStandardClickToShowDesktop -bool false
defaults write com.apple.WindowManager EnableTiledWindowMargins -bool false

# Built-in display: "More Space" (the largest Retina mode). Display scaling isn't a
# defaults key, so set it through CoreGraphics; swift ships with the Command Line Tools.
swift - <<'EOF' || echo "Couldn't set display scaling; use System Settings > Displays."
import CoreGraphics
var ids = [CGDirectDisplayID](repeating: 0, count: 16); var n: UInt32 = 0
CGGetOnlineDisplayList(16, &ids, &n)
guard let d = ids.prefix(Int(n)).first(where: { CGDisplayIsBuiltin($0) != 0 }) else { exit(0) }
let opts = [kCGDisplayShowDuplicateLowResolutionModes: true] as CFDictionary
let modes = (CGDisplayCopyAllDisplayModes(d, opts) as? [CGDisplayMode] ?? [])
  .filter { $0.isUsableForDesktopGUI() && $0.pixelWidth == 2 * $0.width }
guard let best = modes.max(by: { ($0.width, $0.height, $0.refreshRate) < ($1.width, $1.height, $1.refreshRate) }) else { exit(1) }
var config: CGDisplayConfigRef?
CGBeginDisplayConfiguration(&config)
CGConfigureDisplayWithDisplayMode(config, d, best, nil)
exit(CGCompleteDisplayConfiguration(config, .permanently) == .success ? 0 : 1)
EOF

killall Dock Finder 2>/dev/null || true
