import AppKit
import SwiftUI

enum SheetMode: Identifiable {
    case create(Date)
    case edit(TaskItem)
    case aiPlanner

    var id: String {
        switch self {
        case .create: return "create"
        case .edit(let task): return "edit-\(task.id.uuidString)"
        case .aiPlanner: return "aiPlanner"
        }
    }
}

@main
struct TaskFlowApp: App {
    @State private var store = TaskStore()
    @State private var selectedTab: AppTab = .home
    @State private var activeSheet: SheetMode?

    init() {
        NSApplication.shared.setActivationPolicy(.regular)
        NotificationManager.shared.configureDelegate()
        if let iconURL = Bundle.main.url(forResource: "AppIcon", withExtension: "icns"),
           let iconImage = NSImage(contentsOf: iconURL) {
            NSApplication.shared.applicationIconImage = iconImage
        }
        NSApplication.shared.activate(ignoringOtherApps: true)
    }

    var body: some Scene {
        WindowGroup {
            ZStack(alignment: .bottom) {
                PastelMeshBackground()

                Group {
                    switch selectedTab {
                    case .home:
                        HomeView(
                            store: store,
                            selectedTab: $selectedTab,
                            onAddTask: { activeSheet = .create(Date()) },
                            onEditTask: { task in activeSheet = .edit(task) },
                            onOpenAIPlanner: { activeSheet = .aiPlanner }
                        )
                    case .projects:
                        ProjectsView(
                            store: store,
                            onAddTask: { activeSheet = .create(Date()) },
                            onEditTask: { task in activeSheet = .edit(task) }
                        )
                    case .calendar:
                        CalendarView(
                            store: store,
                            selectedTab: $selectedTab,
                            onAddTask: { date in activeSheet = .create(date) },
                            onEditTask: { task in activeSheet = .edit(task) }
                        )
                    case .profile:
                        ProfileView(store: store)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                FloatingNavBar(selectedTab: $selectedTab)
                    .padding(.bottom, 18)
            }
            .frame(minWidth: 880, minHeight: 640)
            .preferredColorScheme(.dark)
            .sheet(item: $activeSheet) { mode in
                switch mode {
                case .create(let date):
                    TaskEditorSheet(store: store, existingTask: nil, initialDate: date)
                case .edit(let task):
                    TaskEditorSheet(store: store, existingTask: task, initialDate: task.dueDate)
                case .aiPlanner:
                    AIPlannerSheet(store: store)
                }
            }
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1080, height: 740)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("New Task") {
                    activeSheet = .create(Date())
                }
                .keyboardShortcut("n", modifiers: .command)

                Button("AI Study & Task Planner") {
                    activeSheet = .aiPlanner
                }
                .keyboardShortcut("k", modifiers: .command)
            }
            CommandMenu("Navigate") {
                Button("Home") { selectedTab = .home }
                    .keyboardShortcut("1", modifiers: .command)
                Button("Projects") { selectedTab = .projects }
                    .keyboardShortcut("2", modifiers: .command)
                Button("Calendar") { selectedTab = .calendar }
                    .keyboardShortcut("3", modifiers: .command)
                Button("Profile") { selectedTab = .profile }
                    .keyboardShortcut("4", modifiers: .command)
            }
        }
    }
}
