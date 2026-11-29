
import tkinter as tk
import subprocess
import re
import time
from datetime import datetime
import math

# ==============================
# THEME
# ==============================

BG = "#090817"
CARD = "#131326"
CARD2 = "#1b1b35"

CYAN = "#00f5ff"
PURPLE = "#bd93f9"
WHITE = "#e6e1ff"
GRAY = "#777799"
RED = "#ff5555"
GREEN = "#50fa7b"
ORANGE = "#ffb86c"

FONT = "JetBrainsMono Nerd Font"

root = tk.Tk()
root.title("Temperature Monitor")
root.geometry("520x620")
root.configure(bg=BG)
root.resizable(False, False)

# ==============================
# WINDOW
# ==============================

root.bind("<Escape>", lambda e: root.destroy())
root.protocol("WM_DELETE_WINDOW", root.destroy)

# ==============================
# ANIMATION STATE
# ==============================

pulse = 0
scan_position = 0
temperatures = []
animated_values = {}
bar_widgets = []

# ==============================
# HEADER
# ==============================

header = tk.Frame(root, bg=BG)
header.pack(fill="x", padx=22, pady=(18, 5))

title = tk.Label(
    header,
    text="◈ SYSTEM MONITOR",
    font=(FONT, 17, "bold"),
    fg=CYAN,
    bg=BG
)
title.pack(side="left")

close_btn = tk.Button(
    header,
    text="✕",
    command=root.destroy,
    bg=BG,
    fg=RED,
    activebackground=CARD,
    activeforeground=WHITE,
    relief="flat",
    bd=0,
    font=(FONT, 15, "bold"),
    cursor="hand2"
)
close_btn.pack(side="right")

# ==============================
# STATUS
# ==============================

status_frame = tk.Frame(root, bg=BG)
status_frame.pack(fill="x", padx=25, pady=5)

status_dot = tk.Label(
    status_frame,
    text="●",
    font=(FONT, 10),
    fg=GREEN,
    bg=BG
)
status_dot.pack(side="left")

status_text = tk.Label(
    status_frame,
    text="SYSTEM ONLINE",
    font=(FONT, 9, "bold"),
    fg=GREEN,
    bg=BG
)
status_text.pack(side="left", padx=7)

clock = tk.Label(
    status_frame,
    text="",
    font=(FONT, 9),
    fg=PURPLE,
    bg=BG
)
clock.pack(side="right")

# ==============================
# MAIN TEMPERATURE
# ==============================

main_card = tk.Frame(
    root,
    bg=CARD,
    highlightbackground="#29294a",
    highlightthickness=1
)
main_card.pack(fill="x", padx=20, pady=15)

tk.Label(
    main_card,
    text="MAIN TEMPERATURE",
    font=(FONT, 10, "bold"),
    fg=GRAY,
    bg=CARD
).pack(anchor="w", padx=18, pady=(15, 0))

main_temp = tk.Label(
    main_card,
    text="--.- °C",
    font=(FONT, 39, "bold"),
    fg=CYAN,
    bg=CARD
)
main_temp.pack(pady=3)

main_description = tk.Label(
    main_card,
    text="WAITING FOR SENSORS...",
    font=(FONT, 9),
    fg=PURPLE,
    bg=CARD
)
main_description.pack(pady=(0, 15))

# ==============================
# STATISTICS
# ==============================

stats = tk.Frame(root, bg=BG)
stats.pack(fill="x", padx=20, pady=5)

def create_stat(parent, title, value, color):
    card = tk.Frame(
        parent,
        bg=CARD,
        highlightbackground="#29294a",
        highlightthickness=1
    )

    card.pack(side="left", fill="both", expand=True, padx=4)

    tk.Label(
        card,
        text=title,
        font=(FONT, 8),
        fg=GRAY,
        bg=CARD
    ).pack(pady=(10, 3))

    label = tk.Label(
        card,
        text=value,
        font=(FONT, 16, "bold"),
        fg=color,
        bg=CARD
    )
    label.pack(pady=(0, 10))

    return label

max_label = create_stat(stats, "MAX TEMP", "--°C", RED)
avg_label = create_stat(stats, "AVERAGE", "--°C", CYAN)
sensor_label = create_stat(stats, "SENSORS", "0", PURPLE)

# ==============================
# SENSOR TITLE
# ==============================

sensor_header = tk.Frame(root, bg=BG)
sensor_header.pack(fill="x", padx=25, pady=(18, 8))

tk.Label(
    sensor_header,
    text="◈ TEMPERATURE SENSORS",
    font=(FONT, 10, "bold"),
    fg=CYAN,
    bg=BG
).pack(side="left")

tk.Label(
    sensor_header,
    text="LIVE DATA",
    font=(FONT, 8),
    fg=PURPLE,
    bg=BG
).pack(side="right")

# ==============================
# SCROLLABLE SENSOR AREA
# ==============================

outer = tk.Frame(root, bg=BG)
outer.pack(fill="both", expand=True, padx=20, pady=(0, 5))

canvas = tk.Canvas(
    outer,
    bg=BG,
    highlightthickness=0
)

scrollbar = tk.Scrollbar(
    outer,
    orient="vertical",
    command=canvas.yview,
    bg=CARD
)

container = tk.Frame(canvas, bg=BG)

container.bind(
    "<Configure>",
    lambda e: canvas.configure(
        scrollregion=canvas.bbox("all")
    )
)

canvas_window = canvas.create_window(
    (0, 0),
    window=container,
    anchor="nw"
)

canvas.configure(yscrollcommand=scrollbar.set)

canvas.pack(side="left", fill="both", expand=True)
scrollbar.pack(side="right", fill="y")

canvas.bind(
    "<Configure>",
    lambda e: canvas.itemconfig(
        canvas_window,
        width=e.width
    )
)

# ==============================
# GET SENSORS
# ==============================

def get_sensors():
    try:
        result = subprocess.check_output(
            ["sensors"],
            text=True,
            stderr=subprocess.DEVNULL,
            timeout=3
        )
        return result
    except Exception:
        return ""

def read_temperatures():
    data = get_sensors()
    found = []

    for line in data.splitlines():

        match = re.search(
            r"^([^:]+):\s+\+?(-?\d+(?:\.\d+)?)°C",
            line
        )

        if match:
            name = match.group(1).strip()
            temp = float(match.group(2))

            # Avoid duplicate sensor entries
            found.append({
                "name": name,
                "temp": temp
            })

    return found

# ==============================
# TEMPERATURE COLORS
# ==============================

def get_color(temp):

    if temp >= 85:
        return RED

    elif temp >= 70:
        return ORANGE

    elif temp >= 55:
        return PURPLE

    return CYAN

def get_status(temp):

    if temp >= 85:
        return "CRITICAL"

    elif temp >= 70:
        return "HIGH"

    elif temp >= 55:
        return "WARM"

    return "NORMAL"

# ==============================
# SENSOR CARD
# ==============================

def create_sensor_card(sensor, index):

    name = sensor["name"]
    temp = sensor["temp"]

    card = tk.Frame(
        container,
        bg=CARD,
        highlightbackground="#29294a",
        highlightthickness=1
    )

    card.pack(fill="x", pady=5)

    top = tk.Frame(card, bg=CARD)
    top.pack(fill="x", padx=13, pady=(10, 4))

    name_label = tk.Label(
        top,
        text=f"◈ {name}",
        font=(FONT, 9, "bold"),
        fg=WHITE,
        bg=CARD
    )
    name_label.pack(side="left")

    value_label = tk.Label(
        top,
        text=f"{temp:.1f} °C",
        font=(FONT, 12, "bold"),
        fg=get_color(temp),
        bg=CARD
    )
    value_label.pack(side="right")

    bar = tk.Canvas(
        card,
        height=9,
        bg=CARD,
        highlightthickness=0
    )
    bar.pack(fill="x", padx=13, pady=5)

    status = tk.Label(
        card,
        text=get_status(temp),
        font=(FONT, 8),
        fg=get_color(temp),
        bg=CARD
    )
    status.pack(anchor="w", padx=14, pady=(0, 8))

    bar_widgets.append({
        "canvas": bar,
        "value": value_label,
        "status": status,
        "target": temp,
        "current": 0
    })

# ==============================
# REFRESH DATA
# ==============================

def update_sensors():

    global temperatures, bar_widgets

    if not root.winfo_exists():
        return

    temperatures = read_temperatures()

    for widget in container.winfo_children():
        widget.destroy()

    bar_widgets.clear()

    if temperatures:

        values = [s["temp"] for s in temperatures]

        maximum = max(values)
        average = sum(values) / len(values)

        main_temp.config(
            text=f"{maximum:.1f} °C",
            fg=get_color(maximum)
        )

        main_description.config(
            text=get_status(maximum) + " | HIGHEST DETECTED SENSOR"
        )

        max_label.config(text=f"{maximum:.1f}°C")
        avg_label.config(text=f"{average:.1f}°C")
        sensor_label.config(text=str(len(values)))

        for i, sensor in enumerate(temperatures):
            create_sensor_card(sensor, i)

    else:

        main_temp.config(text="N/A", fg=RED)
        main_description.config(text="NO SENSORS DETECTED")

        max_label.config(text="--°C")
        avg_label.config(text="--°C")
        sensor_label.config(text="0")

        tk.Label(
            container,
            text="No temperature sensors found",
            font=(FONT, 10),
            fg=RED,
            bg=BG
        ).pack(pady=30)

    root.after(2000, update_sensors)

# ==============================
# ANIMATED BARS
# ==============================

def animate_bars():

    if not root.winfo_exists():
        return

    for item in bar_widgets:

        bar = item["canvas"]

        if not bar.winfo_exists():
            continue

        width = bar.winfo_width()

        if width <= 1:
            continue

        current = item["current"]
        target = item["target"]

        # Smooth animation
        item["current"] += (target - current) * 0.12

        progress = max(0, min(item["current"], 100))
        fill_width = width * progress / 100

        color = get_color(target)

        bar.delete("all")

        bar.create_rectangle(
            0, 0, width, 9,
            fill=CARD2,
            outline=""
        )

        bar.create_rectangle(
            0, 0, fill_width, 9,
            fill=color,
            outline=""
        )

    root.after(35, animate_bars)

# ==============================
# PULSE ANIMATION
# ==============================

def animate_pulse():

    global pulse

    if not root.winfo_exists():
        return

    pulse += 0.08

    brightness = (math.sin(pulse) + 1) / 2

    if temperatures:
        color = get_color(max(s["temp"] for s in temperatures))
    else:
        color = RED

    status_dot.config(
        fg=GREEN if brightness > 0.35 else "#236b45"
    )

    root.after(80, animate_pulse)

# ==============================
# CLOCK
# ==============================

def update_clock():

    if not root.winfo_exists():
        return

    clock.config(
        text=datetime.now().strftime("%H:%M:%S  |  %d.%m.%Y")
    )

    root.after(1000, update_clock)

# ==============================
# FOOTER
# ==============================

footer = tk.Frame(root, bg=BG)
footer.pack(fill="x", padx=23, pady=(5, 13))

tk.Label(
    footer,
    text="RECOILX // SYSTEM TELEMETRY",
    font=(FONT, 8),
    fg=GRAY,
    bg=BG
).pack(side="left")

tk.Label(
    footer,
    text="● LIVE",
    font=(FONT, 8, "bold"),
    fg=CYAN,
    bg=BG
).pack(side="right")

# ==============================
# START
# ==============================

update_sensors()
animate_bars()
animate_pulse()
update_clock()

root.mainloop()
