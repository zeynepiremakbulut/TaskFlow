import Foundation
import Observation

@MainActor
@Observable
final class TaskStore {
    var tasks: [TaskItem] = []
    var projects: [ProjectItem] = []
    var profile: UserProfile = UserProfile(
        name: "Zeynep",
        role: "Computer Engineering • 3rd Year",
        notificationsEnabled: true
    )

    private let fileURL: URL

    init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = appSupport.appendingPathComponent("TaskFlow", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        self.fileURL = dir.appendingPathComponent("data_ce_v2.json")
        load()
    }

    var totalTaskCount: Int { tasks.count }
    var completedTaskCount: Int { tasks.filter { $0.status == .done }.count }
    var pendingTaskCount: Int { tasks.filter { $0.status != .done }.count }

    var completionPercentage: Int {
        guard !tasks.isEmpty else { return 0 }
        return Int((Double(completedTaskCount) / Double(tasks.count) * 100.0).rounded())
    }

    func count(for status: TaskStatus) -> Int {
        tasks.filter { $0.status == status }.count
    }

    func addTask(_ task: TaskItem) {
        tasks.insert(task, at: 0)
        save()
    }

    func updateTask(_ task: TaskItem) {
        if let idx = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[idx] = task
            save()
        }
    }

    func deleteTask(id: UUID) {
        tasks.removeAll { $0.id == id }
        save()
    }

    func clearAllTasks() {
        tasks.removeAll()
        save()
    }

    func cycleStatus(for id: UUID) {
        if let idx = tasks.firstIndex(where: { $0.id == id }) {
            tasks[idx].status = tasks[idx].status.nextStatus
            save()
        }
    }

    func toggleStar(for id: UUID) {
        if let idx = tasks.firstIndex(where: { $0.id == id }) {
            tasks[idx].isStarred.toggle()
            save()
        }
    }

    func addProject(name: String, colorHex: String = "#A78BFA", iconName: String = "terminal.fill") {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        guard !projects.contains(where: { $0.name.lowercased() == trimmed.lowercased() }) else { return }
        projects.append(ProjectItem(name: trimmed, colorHex: colorHex, iconName: iconName))
        save()
    }

    func deleteProject(id: UUID, deleteAssociatedTasks: Bool = false) {
        guard let project = projects.first(where: { $0.id == id }) else { return }
        projects.removeAll { $0.id == id }
        if deleteAssociatedTasks {
            tasks.removeAll { $0.projectName == project.name }
        }
        save()
    }

    func applyRemindersToProject(
        projectName: String,
        deadlineEnabled: Bool,
        periodicEnabled: Bool,
        intervalHours: Int
    ) {
        for idx in tasks.indices where tasks[idx].projectName == projectName {
            tasks[idx].deadlineReminderEnabled = deadlineEnabled
            tasks[idx].periodicReminderEnabled = periodicEnabled
            tasks[idx].periodicIntervalHours = intervalHours
        }
        save()
    }

    func updateProfile(
        name: String,
        role: String,
        notificationsEnabled: Bool,
        periodicRemindersEnabled: Bool,
        reminderIntervalHours: Int
    ) {
        profile.name = name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Zeynep" : name
        profile.role = role.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Computer Engineering" : role
        profile.notificationsEnabled = notificationsEnabled
        profile.periodicRemindersEnabled = periodicRemindersEnabled
        profile.reminderIntervalHours = reminderIntervalHours
        save()
    }

    func resetToSampleData() {
        let defaults = Self.makeSampleData()
        self.tasks = defaults.tasks
        self.projects = defaults.projects
        self.profile = defaults.profile
        save()
    }

    func save() {
        let snapshot = AppDataSnapshot(tasks: tasks, projects: projects, profile: profile)
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(snapshot)
            try data.write(to: fileURL, options: .atomic)
            NotificationManager.shared.syncNotifications(tasks: tasks, profile: profile)
        } catch {
            print("Failed to save TaskFlow data: \(error)")
        }
    }

    private func load() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            resetToSampleData()
            return
        }
        do {
            let data = try Data(contentsOf: fileURL)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let snapshot = try decoder.decode(AppDataSnapshot.self, from: data)
            self.tasks = snapshot.tasks
            self.projects = snapshot.projects
            self.profile = snapshot.profile
        } catch {
            resetToSampleData()
        }
    }

    private static func makeSampleData() -> AppDataSnapshot {
        let cal = Calendar.current
        let today = Date()

        func dateAt(dayOffset: Int, hour: Int, minute: Int) -> Date {
            let base = cal.date(byAdding: .day, value: dayOffset, to: today) ?? today
            return cal.date(bySettingHour: hour, minute: minute, second: 0, of: base) ?? base
        }

        let projects = [
            ProjectItem(name: "OS Lab (C / POSIX)", colorHex: "#C5E063", iconName: "terminal.fill"),
            ProjectItem(name: "Data Structures", colorHex: "#A78BFA", iconName: "cpu"),
            ProjectItem(name: "Full-Stack App", colorHex: "#3B82F6", iconName: "chevron.left.forwardslash.chevron.right"),
            ProjectItem(name: "Linear Algebra", colorHex: "#FBBF24", iconName: "function"),
            ProjectItem(name: "Personal", colorHex: "#F472B6", iconName: "person.fill")
        ]

        let tasks: [TaskItem] = [
            TaskItem(
                title: "Implement Mutex & Thread Pool",
                description: "Finish pthread worker queue, handle condition variables, and pass Valgrind leak checks.",
                dueDate: dateAt(dayOffset: 0, hour: 10, minute: 30),
                endTime: dateAt(dayOffset: 0, hour: 12, minute: 0),
                priority: .high,
                status: .todo,
                projectName: "OS Lab (C / POSIX)",
                category: .coding,
                tags: ["C", "POSIX", "Lab 4"],
                isStarred: true,
                hasMeetingLink: false,
                collaboratorCount: 2
            ),
            TaskItem(
                title: "Algorithms Study Group",
                description: "Review Dijkstra, Bellman-Ford, and topological sort proofs before Friday's quiz.",
                dueDate: dateAt(dayOffset: 0, hour: 9, minute: 0),
                endTime: dateAt(dayOffset: 0, hour: 10, minute: 0),
                priority: .high,
                status: .todo,
                projectName: "Data Structures",
                category: .courses,
                tags: ["Graphs", "Exam Prep"],
                isStarred: true,
                hasMeetingLink: true,
                collaboratorCount: 4
            ),
            TaskItem(
                title: "Fix REST API Auth Middleware",
                description: "Validate JWT refresh tokens and add rate limiting on /auth/login endpoint.",
                dueDate: dateAt(dayOffset: 0, hour: 13, minute: 30),
                endTime: dateAt(dayOffset: 0, hour: 15, minute: 0),
                priority: .medium,
                status: .inProgress,
                projectName: "Full-Stack App",
                category: .coding,
                tags: ["TypeScript", "API", "Backend"],
                isStarred: false,
                hasMeetingLink: false,
                collaboratorCount: 3
            ),
            TaskItem(
                title: "LeetCode DP Practice Set",
                description: "Solve 3 medium dynamic programming problems (Knapsack, LIS, Coin Change).",
                dueDate: dateAt(dayOffset: 0, hour: 15, minute: 30),
                endTime: dateAt(dayOffset: 0, hour: 16, minute: 45),
                priority: .medium,
                status: .inProgress,
                projectName: "Data Structures",
                category: .coding,
                tags: ["DP", "Interview"],
                isStarred: false,
                hasMeetingLink: false,
                collaboratorCount: 0
            ),
            TaskItem(
                title: "Review PR #42 & Unit Tests",
                description: "Check edge cases for database migration script and run CI test suite.",
                dueDate: dateAt(dayOffset: 1, hour: 11, minute: 0),
                endTime: dateAt(dayOffset: 1, hour: 12, minute: 0),
                priority: .low,
                status: .inReview,
                projectName: "Full-Stack App",
                category: .coding,
                tags: ["Git", "Testing"],
                isStarred: true,
                hasMeetingLink: false,
                collaboratorCount: 3
            ),
            TaskItem(
                title: "Gym & Evening Walk",
                description: "45 min workout and take a screen break.",
                dueDate: dateAt(dayOffset: 0, hour: 19, minute: 0),
                endTime: dateAt(dayOffset: 0, hour: 20, minute: 0),
                priority: .low,
                status: .todo,
                projectName: "Personal",
                category: .personal,
                tags: ["Health"],
                isStarred: false,
                hasMeetingLink: false,
                collaboratorCount: 0
            ),
            TaskItem(
                title: "Solve Eigenvalue Problem Set",
                description: "Completed SVD & diagonalization exercises for Homework 3.",
                dueDate: dateAt(dayOffset: -1, hour: 14, minute: 0),
                endTime: dateAt(dayOffset: -1, hour: 15, minute: 30),
                priority: .low,
                status: .done,
                projectName: "Linear Algebra",
                category: .courses,
                tags: ["Math", "HW3"],
                isStarred: false,
                hasMeetingLink: false,
                collaboratorCount: 1
            ),
            TaskItem(
                title: "Configure Docker Compose Env",
                description: "Containerized PostgreSQL + Redis services for local development.",
                dueDate: dateAt(dayOffset: -1, hour: 11, minute: 0),
                endTime: dateAt(dayOffset: -1, hour: 12, minute: 0),
                priority: .medium,
                status: .done,
                projectName: "Full-Stack App",
                category: .coding,
                tags: ["Docker", "DevOps"],
                isStarred: false,
                hasMeetingLink: false,
                collaboratorCount: 2
            ),
            TaskItem(
                title: "Read Operating Systems Ch. 6",
                description: "CPU scheduling algorithms: MLFQ & CFS notes summarized.",
                dueDate: dateAt(dayOffset: 0, hour: 17, minute: 0),
                endTime: dateAt(dayOffset: 0, hour: 18, minute: 0),
                priority: .low,
                status: .done,
                projectName: "OS Lab (C / POSIX)",
                category: .courses,
                tags: ["OS", "Reading"],
                isStarred: false,
                hasMeetingLink: false,
                collaboratorCount: 0
            )
        ]

        return AppDataSnapshot(
            tasks: tasks,
            projects: projects,
            profile: UserProfile(
                name: "Zeynep",
                role: "Computer Engineering • 3rd Year",
                notificationsEnabled: true
            )
        )
    }
}
