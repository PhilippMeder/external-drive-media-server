#!/usr/bin/env bash

# (c) Philipp Meder, 2025, v1.0.0

# Set variables (FLATPAK_APP_ID is only used when there is no comman 'jellyfin')
DEFAULT_PATH="/media/$USER/"
JELLYFIN_DATA="/media-library/jellyfin_server/data"
JELLYFIN_CONFIG="/media-library/jellyfin_server/config"
FLATPAK_APP_ID="org.jellyfin.JellyfinServer"

# Step 1: Get the path to the media library
echo "Insert path to media library (server data will be stored there) (e.g. /media/USERNAME/m1t):"
read -r -e -i "$DEFAULT_PATH" LIBRARY

# Ensure the user did not just confirm the default path by accident
if [ "$LIBRARY" = "$DEFAULT_PATH" ]; then
    read -r -p "You entered the default path: '$DEFAULT_PATH'. Are you sure? (y/n): " CONFIRM
    if [[ ! "$CONFIRM" =~ ^[Yy]$ ]]; then
        echo "Aborted by user input. Please restart the script."
        exit 1
    fi
fi

# Check if the path exists
if [ ! -d "$LIBRARY" ]; then
  echo "Error: This path does not exist!"
  exit 1
fi

# Step 2: Set/update symlink if necessary
if [ -L /media-library ] && [ "$(readlink -f /media-library)" = "$(readlink -f "$LIBRARY")" ]; then
    echo "Symlink /media-library already exists and points to $LIBRARY."
else
    sudo ln -sfn "$LIBRARY" /media-library
    echo "Symlink was set: /media-library -> $LIBRARY"
fi
echo "ALWAYS USE THIS SYMLINK TO REFERENCE THE MEDIA FILES!"
echo

# Check whether the symlink is valid
if [ ! -L /media-library ]; then
    echo "Error: /media-library is not a symlink!"
    exit 1
fi

if [ ! -d /media-library ]; then
    echo "Error: /media-library does not point to a valid directory!"
    exit 1
fi

# Step 3: Create folders for the jellyfin server data if necessary
mkdir -p "$JELLYFIN_DATA"
mkdir -p "$JELLYFIN_CONFIG"

# Step 4: Start and run the jellyfin server with the correct settings

# Define function to check if a flatpack override is necessary
function needs_override() {
    local target_path="$1"

    # Get current overrides
    local overrides=""
    if [[ "$INSTALL_PATH" == /var/lib/flatpak/* ]]; then
        overrides=$(flatpak override --show --system "$FLATPAK_APP_ID" 2>/dev/null | grep "^filesystems=" | cut -d= -f2 | tr ';' '\n')
    else
        overrides=$(flatpak override --show "$FLATPAK_APP_ID" 2>/dev/null | grep "^filesystems=" | cut -d= -f2 | tr ';' '\n')
    fi

    # Check for exact match
    if [[ -n "$overrides" ]]; then
        while IFS= read -r this_override; do
            [[ -z "$this_override" ]] && continue
            if [[ "$target_path" == "$this_override" ]]; then
                return 1  # override NOT needed
            fi
        done <<< "$overrides"
    fi

    return 0  # override needed
}

# Run jellyfin if available
if command -v jellyfin &> /dev/null; then
    # Command "jellyfin" is available
    echo "Starting jellyfin..."
    jellyfin --datadir "$JELLYFIN_DATA" --configdir "$JELLYFIN_CONFIG"
elif command -v flatpak &> /dev/null; then
    # If the "jellyfin" command is not available, but flatpak is, check if a flatpak version of jellyfin is available
    if ! flatpak info "$FLATPAK_APP_ID" &> /dev/null; then
        echo "Jellyfin is neither available as a command nor installed as a flatpak."
        exit 1
    fi

    # Flatpak is sandboxed, so the access to the library has to be granted
    REQUIRED_FILESYSTEMS=(
        "$LIBRARY"
        "/media-library"
        # "$JELLYFIN_DATA"
        # "$JELLYFIN_CONFIG"
    )
    INSTALL_PATH=$(flatpak info --show-location "$FLATPAK_APP_ID")
    if [[ "$INSTALL_PATH" == /var/lib/flatpak/* ]]; then
        echo "Setting flatpak overrides using sudo (system-wide installation)..."
        for required_path in "${REQUIRED_FILESYSTEMS[@]}"; do
            if needs_override "$required_path"; then
                echo "Adding override: $required_path"
                sudo flatpak override --system "$FLATPAK_APP_ID" --filesystem="$required_path"
            else
                echo "Override already exists: $required_path"
            fi
        done
    else
        echo "Setting flatpak overrides without sudo (user installation)..."
        for required_path in "${REQUIRED_FILESYSTEMS[@]}"; do
            if needs_override "$required_path"; then
                echo "Adding override: $required_path"
                flatpak override "$FLATPAK_APP_ID" --filesystem="$required_path"
            else
                echo "Override already exists: $required_path"
            fi
        done
    fi

    # Start and run the server
    echo
    echo "Starting jellyfin (via flatpak)..."
    flatpak run "$FLATPAK_APP_ID" --datadir "$JELLYFIN_DATA" --configdir "$JELLYFIN_CONFIG"
else
    echo "Jellyfin is not available, neither is flatpak."
    exit 1
fi
