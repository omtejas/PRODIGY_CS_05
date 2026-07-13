#!/bin/bash

# Exit on error
set -e

# Get the absolute path of the project directory
PROJECT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"

echo "=========================================================="
echo " Setting up Network Packet Analyzer Environment"
echo "=========================================================="
echo "Project Directory: $PROJECT_DIR"
echo ""

# 1. Clean up existing virtual environment to ensure clean slate
if [ -d "$PROJECT_DIR/venv" ]; then
    echo "[*] Removing existing virtual environment..."
    rm -rf "$PROJECT_DIR/venv"
fi

# 2. Check for python3-venv package (required on Debian/Ubuntu)
if ! dpkg -s python3-venv >/dev/null 2>&1; then
    echo "[!] Warning: python3-venv package is not installed."
    echo "    Please run: sudo apt update && sudo apt install -y python3-venv"
    echo "    Attempting to create venv anyway..."
fi

# 3. Create a fully isolated virtual environment
echo "[*] Creating fully isolated virtual environment..."
python3 -m venv --copies --system-site-packages "$PROJECT_DIR/venv"

# Define venv python path
VENV_PYTHON="$PROJECT_DIR/venv/bin/python3"

# 4. Upgrade pip inside the virtual environment
echo "[*] Upgrading pip inside virtual environment..."
"$VENV_PYTHON" -m pip install --upgrade pip

# 5. Install dependencies from requirements.txt
if [ -f "$PROJECT_DIR/requirements.txt" ]; then
    echo "[*] Installing dependencies from requirements.txt..."
    "$VENV_PYTHON" -m pip install -r "$PROJECT_DIR/requirements.txt"
else
    echo "[!] Warning: requirements.txt not found. Installing default packages..."
    "$VENV_PYTHON" -m pip install Flask Flask-SocketIO pywebview scapy
fi

# 6. Get the site-packages path dynamically
VENV_SITE_PACKAGES=$("$VENV_PYTHON" -c "import site; print(site.getsitepackages()[0])")
echo "[*] Detected site-packages at: $VENV_SITE_PACKAGES"

# 7. Generate/overwrite the run_app.sh wrapper script
echo "[*] Generating wrapper script (run_app.sh)..."
cat << 'EOF' > "$PROJECT_DIR/run_app.sh"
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
EOF

# Make run_app.sh executable
chmod +x "$PROJECT_DIR/run_app.sh"

echo ""
echo "=========================================================="
echo " Setup Completed Successfully!"
echo "=========================================================="
echo "To run the application, execute:"
echo "  ./run_app.sh"
echo "=========================================================="
