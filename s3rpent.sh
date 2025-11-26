#!/bin/bash

read -p "Enter your iPhone model: " MODEL_INPUT
MODEL_INPUT=$(echo "$MODEL_INPUT" | tr '[:upper:]' '[:lower:]' | sed 's/ //g')

# Normalize variations
case "$MODEL_INPUT" in
    "iphone2g"|"2g"|"iphone2") MODEL="iPhone 2G" ;;
    "iphone3g"|"3g"|"iphone3") MODEL="iPhone 3G" ;;
    "iphone3gs"|"3gs"|"iphone3gs") MODEL="iPhone 3GS" ;;
    "iphone4"|"4"|"iphone4g") MODEL="iPhone 4" ;;
    "iphone4s"|"4s"|"iphone4s") MODEL="iPhone 4S" ;;
    "iphone5"|"5"|"iphone5g") MODEL="iPhone 5" ;;
    "iphone5c"|"5c"|"iphone5c") MODEL="iPhone 5C" ;;
    "iphone5s"|"5s"|"iphone5s") MODEL="iPhone 5S" ;;
    *)
        echo "[!] Unknown model!"
        exit 1
        ;;
esac

# Define min and max supported iOS per model
case "$MODEL" in
    "iPhone 2G") MIN_VERSION="1.0"; MAX_VERSION="3.1.3" ;;
    "iPhone 3G") MIN_VERSION="2.0"; MAX_VERSION="4.2.1" ;;
    "iPhone 3GS") MIN_VERSION="3.0"; MAX_VERSION="6.1.6" ;;
    "iPhone 4") MIN_VERSION="4.0"; MAX_VERSION="7.1.2" ;;
    "iPhone 4S") MIN_VERSION="5.0"; MAX_VERSION="9.3.6" ;;
    "iPhone 5") MIN_VERSION="6.0"; MAX_VERSION="10.3.4" ;;
    "iPhone 5C") MIN_VERSION="7.0"; MAX_VERSION="10.3.3" ;;
    "iPhone 5S") MIN_VERSION="7.0"; MAX_VERSION="12.5.7" ;;
    *) MIN_VERSION="1.0"; MAX_VERSION="10.3.4" ;;
esac

read -p "Enter iOS version to downgrade to (format X, X.Y or X.Y.Z): " VERSION

# Compare versions
version_gt() {
    [ "$(printf "%s\n%s" "$1" "$2" | sort -V | tail -n1)" = "$1" ] && [ "$1" != "$2" ]
}

# Verify version support
if version_gt "$MIN_VERSION" "$VERSION"; then
    echo "[!] iDevice does not support iOS $VERSION! (Minimum supported: $MIN_VERSION)"
    exit 1
fi
if version_gt "$VERSION" "$MAX_VERSION"; then
    echo "[!] iDevice does not support iOS $VERSION! (Maximum supported: $MAX_VERSION)"
    exit 1
fi

echo "[*] Selected model: $MODEL"
echo "[*] Model supports iOS $VERSION."
sleep 1

# Function to simulate a progress bar
progress_bar() {
    local step_name="$1"
    local width=40
    local duration="$2"  # approx total duration in seconds

    echo "[*] $step_name"
    for i in $(seq 1 100); do
        filled=$((i*width/100))
        bar=$(printf "%${filled}s" | tr ' ' '=')">"$(printf "%$((width-filled))s")
        printf "\r%3d%% [%s]" "$i" "$bar"
        sleep_time=$(awk -v d="$duration" 'BEGIN{printf "%.3f", d/100 * (0.8 + rand()*0.4)}')
        sleep $sleep_time
    done
    echo
}

# idevicerestore-style steps with slow progress bars
progress_bar "Extracting filesystem..." 8
progress_bar "Restoring filesystem..." 12
progress_bar "Verifying restore..." 10
progress_bar "Flashing NOR..." 6
progress_bar "Creating SystemPartition..." 7
progress_bar "Writing SystemPartition..." 9
progress_bar "Creating DataPartition..." 6
progress_bar "Writing DataPartition..." 8
progress_bar "Updating baseband..." 7
progress_bar "Finalizing restore..." 12
progress_bar "Starting installation progress..." 10

echo
echo "✔ Your iDevice has been successfully downgraded to iOS $VERSION!"