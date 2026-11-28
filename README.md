# TaskFlow for macOS

A native **SwiftUI** task management and study planner app for macOS, designed with a **dark developer aesthetic** and tailored for **Computer Engineering** students. Includes **local AI planning via Ollama** and **opt-in macOS native notifications**.

<p align="center">
  <img src="docs/preview.gif" alt="TaskFlow macOS App Preview" width="820" />
</p>

## Screenshots

| Home Dashboard | Courses & Projects |
| :---: | :---: |
| <img src="docs/home.png" alt="Home Dashboard" width="420" /> | <img src="docs/projects.png" alt="Courses & Projects" width="420" /> |

| Task Schedule | Ollama AI Planner |
| :---: | :---: |
| <img src="docs/calendar.png" alt="Task Schedule" width="420" /> | <img src="docs/ai-planner.png" alt="Ollama AI Planner" width="420" /> |

---

## Features

### 1. Dark Developer UI & Dashboard (`HomeView`)
- **Obsidian Mesh Theme:** Deep dark surfaces (`#0A0B0F` / `#171921`) with subtle radial glows, lime-green (`#C5E063`) accents, and monospace typography for metrics and tags.
- **Live Progress Ring:** Animated circular completion indicator with `Total Tasks`, `Completed`, and `Pending` counters.
- **Status Filtering & Quick Reset:** Filter tasks by `To Do`, `In Progress`, `In Review`, and `Done`, delete individual tasks, or clear all tasks with `Clear All`.

### 2. Task Schedule & Timeline (`CalendarView`)
- Interactive weekly strip and graphical month date picker popover.
- Category filters tailored for engineering students: `All`, `Courses`, `Coding`, `Personal`, and `Starred`.
- `Morning`, `Afternoon`, and `Evening` timeline grouping with `Meet` and status-cycling actions.

### 3. Courses & Projects Management (`ProjectsView`)
- Add custom courses, labs, or software repositories with selectable SF Symbol icons and accent colors.
- Delete courses/projects anytime and view per-project completion progress.
- **Bulk Reminder Assignment:** Click the bell icon on any course/project card to apply both **Deadline Reminders** and **Periodic Reminders** to all tasks in that project at once.

### 4. Local AI Study & Task Planner (`AIPlannerSheet` + `OllamaService`)
- Connects to **Ollama** running locally on `http://127.0.0.1:11434` (100% free & offline).
- Automatically detects installed models (e.g. `qwen2.5:3b`).
- Describe your courses, deadlines, or exams in Turkish or English — TaskFlow previews structured courses and tasks for you to confirm and add in one click.

### 5. Native macOS Notifications (`NotificationManager`)
- **Per-Task Reminders:** Configure both **Deadline Reminder** (15 minutes before due time) and **Periodic Reminder** on each task individually.
- **Suggested + Custom Intervals:** Choose from preset intervals (`1h`, `2h`, `4h`, `6h`, `12h`) or enter any custom hour interval (`1`–`168` hours).
- **System Settings Integration:** Check live `UNUserNotificationCenter` permission status, send a test notification, or open **System Settings > Notifications** directly from `ProfileView`.

---

## Keyboard Shortcuts

| Shortcut | Action |
| :--- | :--- |
| `⌘N` | Create New Task |
| `⌘K` | Open AI Study & Task Planner (Ollama) |
| `⌘1` – `⌘4` | Switch between Home, Projects, Calendar, and Profile |

---

## Requirements

- **macOS 15.0+** (Apple Silicon or Intel)
- **Swift 6.0+** / Xcode Command Line Tools
- *(Optional)* **Ollama** for local AI task generation:
  ```bash
  brew install ollama
  brew services start ollama
  ollama pull qwen2.5:3b
  ```

---

## Build & Run

Clone the repository and run the build script to compile and package `TaskFlow.app`:

```bash
git clone https://github.com/zeynepiremakbulut/TaskFlow.git
cd TaskFlow
chmod +x build.sh
./build.sh
open TaskFlow.app
```

---

## Project Structure

```text
TaskFlow/
├── Package.swift
├── build.sh
├── Resources/
│   └── AppIcon.icns
└── Sources/
    └── TaskFlow/
        ├── TaskFlowApp.swift        # App entry point, window & keyboard shortcuts
        ├── Models.swift             # TaskItem, ProjectItem, UserProfile models
        ├── TaskStore.swift          # JSON persistence & state management
        ├── Theme.swift              # Dark developer palette & mesh background
        ├── Components.swift         # Shared UI components & IntervalSelectorView
        ├── HomeView.swift           # Dashboard, progress ring & Today's Tasks
        ├── CalendarView.swift       # Weekly schedule & timeline view
        ├── ProjectsView.swift       # Courses/projects CRUD & bulk reminders
        ├── ProfileView.swift        # Profile, notification settings & permissions
        ├── TaskEditorSheet.swift    # Add/Edit task modal with per-task reminders
        ├── OllamaService.swift      # Local Ollama REST API client
        ├── AIPlannerSheet.swift     # AI planner prompt & preview modal
        └── NotificationManager.swift# macOS UNUserNotificationCenter manager
```
