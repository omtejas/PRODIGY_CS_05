#!/bin/bash

# Get the absolute path of the project directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
VENV_PYTHON="$SCRIPT_DIR/venv/bin/python3"

# Verify virtual environment exists
if [ ! -f "$VENV_PYTHON" ]; then
    echo "Error: Virtual environment python not found at $VENV_PYTHON"
    echo "Please run './setup.sh' first to set up the environment."
    exit 1
fi

# Dynamically get site-packages path
VENV_SITE_PACKAGES=$("$VENV_PYTHON" -c "import site; print(site.getsitepackages()[0])")

# Detect GUI display environment variables to preserve under sudo
SUDO_ENV=()

if [ -n "$DISPLAY" ]; then
    SUDO_ENV+=("DISPLAY=$DISPLAY")
fi

if [ -n "$XAUTHORITY" ]; then
    SUDO_ENV+=("XAUTHORITY=$XAUTHORITY")
else
    # Fallback: check for default .Xauthority location if display is active
    if [ -f "$HOME/.Xauthority" ]; then
        SUDO_ENV+=("XAUTHORITY=$HOME/.Xauthority")
    fi
fi

if [ -n "$WAYLAND_DISPLAY" ]; then
    SUDO_ENV+=("WAYLAND_DISPLAY=$WAYLAND_DISPLAY")
fi

if [ -n "$XDG_RUNTIME_DIR" ]; then
    SUDO_ENV+=("XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR")
fi

if [ -n "$DBUS_SESSION_BUS_ADDRESS" ]; then
    SUDO_ENV+=("DBUS_SESSION_BUS_ADDRESS=$DBUS_SESSION_BUS_ADDRESS")
fi

# Pass the PYTHONPATH pointing directly to the virtual environment's site-packages.
# This prevents ModuleNotFoundError even if running the system Python under sudo.
SUDO_ENV+=("PYTHONPATH=$VENV_SITE_PACKAGES")

echo "=========================================================="
echo " Starting Network Packet Analyzer with Sudo Privileges"
echo "=========================================================="
echo "Virtual Env Python:  $VENV_PYTHON"
echo "Python Path:         $VENV_SITE_PACKAGES"
echo "Env Variables:       ${SUDO_ENV[*]}"
echo "=========================================================="
echo ""

# Run the application with sudo and the preserved environment
sudo env "${SUDO_ENV[@]}" "$VENV_PYTHON" "$SCRIPT_DIR/app.py"
