#!/usr/bin/env bash
#
# Configure macOS defaults for development
# Targets macOS 26 (Tahoe) on Apple Silicon

#
# Usage: set-defaults.sh [--yes] [--wipe-dock]
#   --yes        don't ask for confirmation (also implied when not run from a terminal)
#   --wipe-dock  remove all app icons from the Dock without asking
# The administrator password is still needed for the sudo steps.

echo 'start macos/set-defaults.sh'

ASSUME_YES=false
WIPE_DOCK=ask
for arg in "$@"; do
    case "$arg" in
        -y|--yes) ASSUME_YES=true ;;
        --wipe-dock) WIPE_DOCK=yes ;;
        *) echo "Unknown option: $arg"; exit 1 ;;
    esac
done

# Without a terminal there's nobody to answer the prompts
INTERACTIVE=true
[ -t 0 ] || INTERACTIVE=false
if ! $INTERACTIVE; then
    ASSUME_YES=true
fi

set -e

# Colors
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

step() { echo ""; echo -e "${BLUE}➜${NC} $1"; }
success() { echo -e "${GREEN}✓${NC} $1"; }
warn() { echo -e "${YELLOW}⚠${NC} $1"; }

echo ""
warn "This will change macOS system settings."
echo "Close System Settings before continuing."
if ! $ASSUME_YES; then
    echo ""
    read -p "Continue? (y/n) " -n 1 -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Cancelled."
        exit 0
    fi
fi

# Ask for the administrator password upfront
sudo -v

# Keep sudo alive until script completes
while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &

###############################################################################
# General UI/UX                                                               #
###############################################################################

step "Configuring general UI/UX settings"

# Set sidebar icon size to medium
defaults write NSGlobalDomain NSTableViewDefaultSizeMode -int 2

# Increase window resize speed for Cocoa applications
defaults write NSGlobalDomain NSWindowResizeTime -float 0.001

# Expand save panel by default
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true

# Expand print panel by default
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true

# Save to disk (not to iCloud) by default
defaults write NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool false

# Automatically quit printer app once the print jobs complete
defaults write com.apple.print.PrintingPrefs "Quit When Finished" -bool true

# Disable Resume system-wide
defaults write NSGlobalDomain NSQuitAlwaysKeepsWindows -bool false

# Disable automatic termination of inactive apps
defaults write NSGlobalDomain NSDisableAutomaticTermination -bool true

# Don't minimize windows when double clicking the title bar
defaults write NSGlobalDomain AppleMiniaturizeOnDoubleClick -bool false

# Reveal IP address, hostname, OS version, etc. when clicking the clock
# in the login window
sudo defaults write /Library/Preferences/com.apple.loginwindow AdminHostInfo HostName

# Disable smart quotes as they’re annoying when typing code
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false

# Disable smart dashes as they're annoying when typing code
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false

success "General settings configured"

###############################################################################
# Keyboard and input                                                          #
###############################################################################

step "Configuring keyboard and input"

# Enable full keyboard access for all controls
# (e.g. enable Tab in modal dialogs)
defaults write NSGlobalDomain AppleKeyboardUIMode -int 3

# Set language and text formats
defaults write NSGlobalDomain AppleLanguages -array "en-US" "es-ES"
defaults write NSGlobalDomain AppleLocale -string "en_US@rg=eszzzz"
defaults write NSGlobalDomain AppleMeasurementUnits -string "Centimeters"
defaults write NSGlobalDomain AppleMetricUnits -bool true

# Set the timezone; see `sudo systemsetup -listtimezones` for other values
# (|| warn: a failure here shouldn't stop the rest of the script, which runs with set -e)
sudo systemsetup -settimezone "Europe/Madrid" > /dev/null || warn "Could not set the timezone (set it in System Settings > General > Date & Time)"

# Disable auto-correct
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false

success "Keyboard and input configured"

###############################################################################
# Trackpad                                                                    #
###############################################################################

step "Configuring trackpad"

# Enable tap to click for this user and for the login screen
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
defaults write NSGlobalDomain com.apple.mouse.tapBehavior -int 1

# Secondary click by clicking the bottom right corner
defaults write com.apple.AppleMultitouchTrackpad TrackpadCornerSecondaryClick -int 2
defaults write com.apple.AppleMultitouchTrackpad TrackpadRightClick -bool false
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadCornerSecondaryClick -int 2
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadRightClick -bool false
defaults -currentHost write NSGlobalDomain com.apple.trackpad.trackpadCornerClickBehavior -int 1
defaults -currentHost write NSGlobalDomain com.apple.trackpad.enableSecondaryClick -bool false

success "Trackpad configured (log out to fully apply)"

###############################################################################
# Security                                                                    #
###############################################################################

step "Configuring security"

# Require password immediately after sleep or screen saver begins.
# The old com.apple.screensaver askForPassword keys are ignored since macOS 10.13.
# sysadminctl asks for your login password, so this is skipped without a terminal.
if $INTERACTIVE; then
    sysadminctl -screenLock immediate -password - || warn "Could not set screen lock delay"
else
    warn "Skipped screen lock delay (needs a terminal): run sysadminctl -screenLock immediate -password -"
fi

# Enable the application firewall
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate on > /dev/null || \
    warn "Could not turn on the firewall (System Settings > Network > Firewall)"

if ! fdesetup isactive &> /dev/null; then
    warn "FileVault is off. Enable it in System Settings > Privacy & Security > FileVault."
fi

success "Security configured"

###############################################################################
# Finder                                                                      #
###############################################################################

step "Configuring Finder"

# Set Home as the default location for new Finder windows
# For Desktop, use `PfDe`. For other paths, use `PfLo` and `file:///full/path/here/`
defaults write com.apple.finder NewWindowTarget -string "PfHm"
defaults write com.apple.finder NewWindowTargetPath -string "file://${HOME}/"

# Show icons for hard drives and removable media on the desktop
defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool true
defaults write com.apple.finder ShowHardDrivesOnDesktop -bool true
defaults write com.apple.finder ShowMountedServersOnDesktop -bool false
defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool true

# Finder: show all filename extensions
defaults write NSGlobalDomain AppleShowAllExtensions -bool true

# Finder: show status bar
defaults write com.apple.finder ShowStatusBar -bool true

# Finder: hide recent tags in the sidebar
defaults write com.apple.finder ShowRecentTags -bool false

# Display full POSIX path as Finder window title
defaults write com.apple.finder _FXShowPosixPathInTitle -bool true

# When performing a search, search the current folder by default
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"

# Disable the warning when changing a file extension
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false

# Avoid creating .DS_Store files on network volumes
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true

# Use icon view in all Finder windows by default
# Four-letter codes for the other view modes: `Nlsv`, `clmv`, `glyv`
defaults write com.apple.finder FXPreferredViewStyle -string "icnv"

# Disable the warning before emptying the Trash
defaults write com.apple.finder WarnOnEmptyTrash -bool false

# Show the ~/Library folder
chflags nohidden ~/Library

# Expand the following File Info panes:
# “General”, “Open with”, and “Sharing & Permissions”
defaults write com.apple.finder FXInfoPanesExpanded -dict \
	General -bool true \
	OpenWith -bool true \
	Privileges -bool true

success "Finder configured"

###############################################################################
# Desktop and windows                                                         #
###############################################################################

step "Configuring desktop and windows"

# Only reveal the desktop when clicking the wallpaper in Stage Manager
defaults write com.apple.WindowManager EnableStandardClickToShowDesktop -bool false

# No margins between tiled windows
defaults write com.apple.WindowManager EnableTiledWindowMargins -bool false

success "Desktop and windows configured"

###############################################################################
# Screenshots                                                                 #
###############################################################################

step "Configuring screenshots"

# Include date and time in screenshot filenames
defaults write com.apple.screencapture "include-date" -bool true

# Change the default screenshot file name
defaults write com.apple.screencapture "name" -string "screenshot"

# Don't show the floating thumbnail after taking a screenshot
defaults write com.apple.screencapture "show-thumbnail" -bool false

success "Screenshot settings configured"

###############################################################################
# Dock and hot corners                                                        #
###############################################################################

step "Configuring Dock"

# Prevent applications from bouncing in Dock
defaults write com.apple.dock no-bouncing -bool true

# Set the icon size of Dock items to 64 pixels, magnified to 105 on hover
defaults write com.apple.dock tilesize -int 64
defaults write com.apple.dock magnification -bool true
defaults write com.apple.dock largesize -int 105

# Automatically hide and show the Dock
defaults write com.apple.dock autohide -bool true

# Don't show recent applications in Dock
defaults write com.apple.dock show-recents -bool false

# Don’t automatically rearrange Spaces based on most recent use
defaults write com.apple.dock mru-spaces -bool false

# Make Dock icons of hidden applications translucent
defaults write com.apple.dock showhidden -bool true

# Hot corners
# Possible values:
#  0: no-op
#  2: Mission Control
#  3: Application windows
#  4: Desktop
#  5: Start screen saver
#  6: Disable screen saver
# 10: Put display to sleep
# 11: Launchpad (removed in macOS 26, don't use)
# 12: Notification Center
# 13: Lock Screen
# 14: Quick Note
# Top right: Notification Center
defaults write com.apple.dock wvous-tr-corner -int 12
defaults write com.apple.dock wvous-tr-modifier -int 0
# Bottom right: Application windows
defaults write com.apple.dock wvous-br-corner -int 3
defaults write com.apple.dock wvous-br-modifier -int 0

# Wipe all (default) app icons from the Dock.
# Only useful on a new Mac, so it's opt-in: ask, or pass --wipe-dock.
# With --yes or without a terminal the Dock is left alone unless --wipe-dock is given.
if [ "$WIPE_DOCK" = ask ] && ! $ASSUME_YES; then
    read -p "Remove all app icons from the Dock? (y/n) " -n 1 -r
    echo ""
    [[ $REPLY =~ ^[Yy]$ ]] && WIPE_DOCK=yes
fi
if [ "$WIPE_DOCK" = yes ]; then
    defaults write com.apple.dock persistent-apps -array
fi

success "Dock configured"

###############################################################################
# Menu bar                                                                    #
###############################################################################

step "Configuring menu bar"

# Clock: show day of week and AM/PM, hide the date
defaults write com.apple.menuextra.clock ShowDayOfWeek -bool true
defaults write com.apple.menuextra.clock ShowAMPM -bool true
defaults write com.apple.menuextra.clock ShowDate -int 0

# Show battery percentage
defaults -currentHost write com.apple.controlcenter BatteryShowPercentage -bool true

success "Menu bar configured"

###############################################################################
# Time Machine                                                                #
###############################################################################

# Prevent Time Machine from prompting to use new hard drives as backup volume
defaults write com.apple.TimeMachine DoNotOfferNewDisksForBackup -bool true

###############################################################################
# Activity Monitor                                                            #
###############################################################################

step "Configuring Activity Monitor"

# Show the main window when launching Activity Monitor
defaults write com.apple.ActivityMonitor OpenMainWindow -bool true

# Visualize CPU usage in the Activity Monitor Dock icon
defaults write com.apple.ActivityMonitor IconType -int 5

# Show all processes in Activity Monitor
defaults write com.apple.ActivityMonitor ShowCategory -int 100

# Sort Activity Monitor results by CPU usage
defaults write com.apple.ActivityMonitor SortColumn -string "CPUUsage"
defaults write com.apple.ActivityMonitor SortDirection -int 0

success "Activity Monitor configured"

###############################################################################
# TextEdit                                                                     #
###############################################################################

step "Configuring TextEdit"

# Use plain text mode for new TextEdit documents
defaults write com.apple.TextEdit RichText -int 0

# Open and save files as UTF-8 in TextEdit
defaults write com.apple.TextEdit PlainTextEncoding -int 4
defaults write com.apple.TextEdit PlainTextEncodingForWrite -int 4

success "TextEdit configured"

###############################################################################
# Manual steps                                                                #
###############################################################################

# These can't be scripted reliably on recent macOS versions:
#  * Safari is sandboxed, so writing com.apple.Safari needs Full Disk Access.
#    Enable Safari > Settings > Advanced > "Show features for web developers".

###############################################################################
# Apply changes                                                               #
###############################################################################

step "Restarting affected applications"

for app in "Activity Monitor" "cfprefsd" "ControlCenter" "Dock" "Finder" \
	"SystemUIServer"; do
	killall "${app}" &> /dev/null || true
done

echo ""
success "macOS defaults configured!"
echo ""
warn "Some changes require a logout/restart to take effect."
warn "Manual step: Safari > Settings > Advanced > Show features for web developers"
echo ""
