# Plan Calendar

Generate calendar diagrams for planning and scheduling using the life/calendar system.

## Quick Start

```bash
cd /Users/dav717/Library/CloudStorage/OneDrive-CSIRO/Documents/boxes/plan

# 1. Set up the Python environment (first time only)
./setup.sh

# 2. Activate the virtual environment
source venv/bin/activate

# 3. Generate your calendar
python3 ../life/calendar/make_calendar.py @plan.args -o plan.md
python3 ../life/calendar/make_calendar.py @plan.args -o plan.txt
python3 ../life/calendar/make_calendar.py @plan.args --format svg -o plan.svg
```

## Directory Structure

```
plan/
  README.md           # This file
  setup.sh            # Setup script (creates venv, installs dependencies)
  plan.args           # Configuration: settings and data files to use
  layout.yaml         # Your settings (overrides defaults)
  events.yaml         # Your events and appointments
  tasks.yaml          # Your tasks and to-dos
  venv/               # Python virtual environment (created by setup.sh)
  plan.md             # Generated calendar (Markdown)
  plan.txt            # Generated calendar (plain text)
  plan.svg            # Generated calendar (SVG diagram)
```

## Setup Instructions

### 1. Create Virtual Environment and Install Dependencies

Run the setup script:

```bash
./setup.sh
```

This creates a Python virtual environment in `venv/` and installs:
- **pyyaml** - Required for reading YAML config and data files
- **icalendar** - Optional, for importing from Google Calendar

### 2. Activate the Virtual Environment

**macOS/Linux:**
```bash
source venv/bin/activate
```

**Windows:**
```bash
venv\Scripts\activate
```

You'll see `(venv)` in your prompt when activated.

### 3. Edit Your Configuration

**plan.args** - Which files to use:
```bash
# Settings files (later ones override earlier)
--config ../life/calendar/layout.yaml     # Base settings from repo
--config layout.yaml                      # Your custom settings

# Data files (your events and tasks)
events.yaml
tasks.yaml
```

**layout.yaml** - Your custom settings (only what you want to change):
```yaml
start: 2026-12-03        # First day to show
weeks: 4                 # How many weeks to show

labels:
  time_style: 24h        # 24h or 12h
```

**events.yaml** - Your events:
```yaml
default: calendar

items:
  - Mon-Fri 09:00-17:15 Work
  - 2026-12-10 14:00 Team meeting
  - Weekly Review the task pile +task +calendar
```

**tasks.yaml** - Your tasks:
```yaml
default: task

items:
  - Buy groceries
  - 2026-12-05 Submit report
  - Weekly Water plants
```

## Usage

### Generate Calendar

**Markdown (for GitHub, editors with checkboxes):**
```bash
python3 ../life/calendar/make_calendar.py @plan.args -o plan.md
```

**Plain text (for terminals, fixed-width fonts):**
```bash
python3 ../life/calendar/make_calendar.py @plan.args -o plan.txt
```

**SVG diagram (for browsers, presentations):**
```bash
python3 ../life/calendar/make_calendar.py @plan.args --format svg --show calendar -o plan.svg
```

### View Output

**Markdown:**
```bash
# In VS Code, preview with Cmd+Shift+V (Mac) or Ctrl+Shift+V (Windows)
# Or open in any Markdown viewer
code plan.md
```

**Plain text:**
```bash
# View in terminal with fixed-width font
cat plan.txt
# Or open in any text editor
```

**SVG:**
```bash
# Open in browser
open plan.svg            # macOS
start plan.svg           # Windows
xdg-open plan.svg        # Linux
```

### Common Options

**Show specific date range:**
```bash
python3 ../life/calendar/make_calendar.py @plan.args \
  --range 2026-12-01..2026-12-31 -o december.md
```

**Show as wall calendar:**
```bash
python3 ../life/calendar/make_calendar.py @plan.args \
  --arrange calendar --week-start sunday -o wall.txt
```

**Show tasks only:**
```bash
python3 ../life/calendar/make_calendar.py @plan.args \
  --show tasks -o tasks-only.md
```

**Show calendar only:**
```bash
python3 ../life/calendar/make_calendar.py @plan.args \
  --show calendar -o calendar-only.txt
```

**Generate multiple outputs at once:**
```bash
python3 ../life/calendar/make_calendar.py @plan.args \
  -o plan.md \
  --calendar-out calendar.svg --format svg \
  --tasks-out tasks.txt
```

## Writing Items

### Quick Format

```yaml
items:
  # One-off events
  - 2026-12-10 14:00 Dentist
  - 2026-12-25 Christmas day
  
  # Recurring events
  - Mon-Fri 09:00-17:15 Work
  - Mon,Wed 19:00-20:30 Gym
  - Daily 07:00 Take vitamins +task
  - Weekly Review weekly tasks +task
  - Monthly 1 Pay rent +task
  
  # Date ranges
  - 2026-12-20..2027-01-05 Holiday
  - Mon-Fri 09:00-17:15 Work from 2027-01-06 until 2027-03-31
  
  # Tasks (without dates)
  - Buy birthday present +task
  - Call dentist +task
```

### Where Items Show

Add tags to control where items appear:
- **+calendar** - Show on calendar diagram
- **+task** - Show in task list
- **+calendar +task** - Show in both

Or set a default for all items in a file:
```yaml
default: calendar           # or: task, or: [calendar, task]
```

### Full Format

```yaml
items:
  - name: Team standup
    days: Mon,Wed,Fri        # or: when: 2026-12-10
    time: "09:30-10:00"      # quotes required for full format
    show: [calendar, task]
    from: 2026-12-01
    until: 2027-03-31
```

## Importing from Google Calendar

If you have events in Google Calendar, you can import them:

### 1. Get Your Calendar's Secret Address

1. Open Google Calendar (web)
2. Settings → (your calendar) → Integrate calendar
3. Copy the **Secret address in iCal format**

### 2. Save It Securely

```bash
mkdir -p ~/.config/life
nano ~/.config/life/google-ics-url    # Paste address, save
chmod 600 ~/.config/life/google-ics-url
```

**⚠️ This address is a password** - anyone with it can read your calendar. Never commit it to git.

### 3. Import

```bash
# Install icalendar if not already done
source venv/bin/activate
pip install icalendar

# Import from URL
python3 ../life/calendar/import_ics.py \
  --url-file ~/.config/life/google-ics-url \
  -o google.yaml

# Or import from downloaded .ics file
python3 ../life/calendar/import_ics.py my-calendar.ics -o google.yaml
```

### 4. Add to plan.args

```bash
# Add this line to plan.args after your other data files
google.yaml
```

### Import Options

```bash
# Save a backup of the downloaded calendar
--save-ics backup.ics

# Set timezone for times
--tz Australia/Sydney

# Date range to import
--from 2026-11-01 --until 2027-12-31

# Exclude events you've declined
--me your@email.com

# Show imported events in task list too
--show both
```

## Settings Reference

See `../life/calendar/README.md` for complete documentation.

**Common settings to customize in `layout.yaml`:**

```yaml
# Date range
start: 2026-12-01       # First day (required)
weeks: 6                # Number of weeks (or use end: or days:)

# Arrangement
arrange: weeks          # weeks | calendar | column | row
week_start: monday      # monday | sunday

# Size
size:
  cell_width: 32        # Characters per week column
  day_start: 6          # First hour (6 = 6am)
  day_end: 24           # Last hour (24 = midnight)
  rows_per_hour: 1      # 1, 2 (half-hours), 3, 4, or 6

# All-day events
all_day:
  lines: 2              # Lines reserved at top of each square
  overflow: more        # more | grow

# Labels
labels:
  show_times: true
  time_style: 24h       # 24h | 12h
  month_header: full    # full | short | none
  
# Task list
task_list:
  layout: summary       # summary | weekly

# Handling clashes and long names
spillover:
  long_names: truncate  # truncate | wrap | widen
  clashes: stack        # stack | join | count
  outside_hours: edge   # edge | hide
```

## Deactivate Virtual Environment

When you're done:

```bash
deactivate
```

## Troubleshooting

**Command not found: python3**
- On Windows, use `python` instead of `python3`
- Or activate the venv first: `source venv/bin/activate` then use `python`

**Chart doesn't line up in my editor**
- Use a fixed-width/monospace font
- Or generate SVG instead: `--format svg -o plan.svg`

**Too wide / doesn't fit on screen**
- Reduce `size.cell_width` in layout.yaml
- Or reduce `weeks` to show fewer weeks
- Or scroll horizontally

**Setup script fails**
- Make it executable: `chmod +x setup.sh`
- Or run with bash: `bash setup.sh`

## Examples

**4-week plan:**
```bash
python3 ../life/calendar/make_calendar.py @plan.args -o plan.md
```

**Next 2 weeks as a wall calendar:**
```bash
python3 ../life/calendar/make_calendar.py @plan.args \
  --range 2026-12-03..2026-12-16 \
  --arrange calendar \
  -o wall.txt
```

**This week only, side by side:**
```bash
python3 ../life/calendar/make_calendar.py @plan.args \
  --range 2026-12-02..2026-12-08 \
  --arrange row \
  -o week.txt
```

**Month view as SVG:**
```bash
python3 ../life/calendar/make_calendar.py @plan.args \
  --range 2026-12 \
  --arrange calendar \
  --format svg \
  -o december.svg
```

## Resources

- **Full documentation:** `../life/calendar/README.md`
- **Example data:** `../life/calendar/events.yaml`, `../life/calendar/tasks.yaml`
- **More examples:** `../life/calendar/local-example/`
