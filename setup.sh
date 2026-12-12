#!/bin/bash
# Setup script for plan calendar
# Creates Python virtual environment and installs dependencies

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "PLAN CALENDAR SETUP"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Check if Python 3 is available
if ! command -v python3 &> /dev/null; then
    echo "❌ python3 not found"
    echo ""
    echo "Please install Python 3:"
    echo "  - macOS: brew install python3"
    echo "  - Ubuntu/Debian: sudo apt install python3 python3-venv"
    echo "  - Windows: Download from python.org"
    exit 1
fi

PYTHON_VERSION=$(python3 --version)
echo "✅ Found: $PYTHON_VERSION"
echo ""

# Create virtual environment
if [ -d "venv" ]; then
    echo "⚠️  venv/ already exists"
    read -p "Remove and recreate? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "Removing old venv..."
        rm -rf venv
    else
        echo "Keeping existing venv"
        echo "To recreate: rm -rf venv && ./setup.sh"
        exit 0
    fi
fi

echo "📦 Creating virtual environment..."
python3 -m venv venv
echo "✅ Virtual environment created"
echo ""

# Activate virtual environment
echo "🔧 Installing dependencies..."
source venv/bin/activate

# Upgrade pip
pip install --upgrade pip > /dev/null 2>&1

# Install required packages
echo "Installing pyyaml (required)..."
pip install pyyaml

echo "Installing icalendar (optional, for Google Calendar import)..."
pip install icalendar

echo ""
echo "✅ Dependencies installed:"
pip list | grep -E "pyyaml|icalendar"
echo ""

# Deactivate
deactivate

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ SETUP COMPLETE"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Next steps:"
echo ""
echo "1. Activate the virtual environment:"
echo "   source venv/bin/activate"
echo ""
echo "2. Edit your data files:"
echo "   - layout.yaml (settings)"
echo "   - events.yaml (your events)"
echo "   - tasks.yaml (your tasks)"
echo ""
echo "3. Generate your calendar:"
echo "   python3 ../life/calendar/make_calendar.py @plan.args -o plan.md"
echo ""
echo "See README.md for full documentation."
echo ""
