import Foundation
import SwiftUI

enum TaskStatus: String, Codable, CaseIterable, Identifiable, Sendable {
    case todo = "To Do"
    case inProgress = "In Progress"
    case inReview = "In Review"
    case done = "Done"

    var id: String { rawValue }

    var nextStatus: TaskStatus {
        switch self {
        case .todo: return .inProgress
        case .inProgress: return .inReview
        case .inReview: return .done
        case .done: return .todo
        }
    }
}

enum TaskPriority: String, Codable, CaseIterable, Identifiable, Sendable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"

    var id: String { rawValue }
}

enum TaskCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case all = "All"
    case courses = "Courses"
    case coding = "Coding"
    case personal = "Personal"
    case starred = "Starred"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .all: return "square.grid.2x2"
        case .courses: return "book.closed"
        case .coding: return "chevron.left.forwardslash.chevron.right"
        case .personal: return "person"
        case .starred: return "star"
        }
    }
}

struct TaskItem: Codable, Identifiable, Hashable, Sendable {
    var id: UUID
    var title: String
    var description: String
    var dueDate: Date
    var endTime: Date
    var priority: TaskPriority
    var status: TaskStatus
    var projectName: String
    var category: TaskCategory
    var tags: [String]
    var isStarred: Bool
    var hasMeetingLink: Bool
    var collaboratorCount: Int
    var deadlineReminderEnabled: Bool
    var periodicReminderEnabled: Bool
    var periodicIntervalHours: Int

    init(
        id: UUID = UUID(),
        title: String,
        description: String = "",
        dueDate: Date = Date(),
        endTime: Date? = nil,
        priority: TaskPriority = .medium,
        status: TaskStatus = .todo,
        projectName: String = "OS Lab (C / POSIX)",
        category: TaskCategory = .coding,
        tags: [String] = ["C", "Lab"],
        isStarred: Bool = false,
        hasMeetingLink: Bool = false,
        collaboratorCount: Int = 3,
        deadlineReminderEnabled: Bool = true,
        periodicReminderEnabled: Bool = false,
        periodicIntervalHours: Int = 2
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.dueDate = dueDate
        self.endTime = endTime ?? dueDate.addingTimeInterval(3600)
        self.priority = priority
        self.status = status
        self.projectName = projectName
        self.category = category
        self.tags = tags
        self.isStarred = isStarred
        self.hasMeetingLink = hasMeetingLink
        self.collaboratorCount = collaboratorCount
        self.deadlineReminderEnabled = deadlineReminderEnabled
        self.periodicReminderEnabled = periodicReminderEnabled
        self.periodicIntervalHours = periodicIntervalHours
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        title = try c.decode(String.self, forKey: .title)
        description = try c.decode(String.self, forKey: .description)
        dueDate = try c.decode(Date.self, forKey: .dueDate)
        endTime = try c.decode(Date.self, forKey: .endTime)
        priority = try c.decode(TaskPriority.self, forKey: .priority)
        status = try c.decode(TaskStatus.self, forKey: .status)
        projectName = try c.decode(String.self, forKey: .projectName)
        category = try c.decode(TaskCategory.self, forKey: .category)
        tags = try c.decode([String].self, forKey: .tags)
        isStarred = try c.decode(Bool.self, forKey: .isStarred)
        hasMeetingLink = try c.decode(Bool.self, forKey: .hasMeetingLink)
        collaboratorCount = try c.decode(Int.self, forKey: .collaboratorCount)
        deadlineReminderEnabled = try c.decodeIfPresent(Bool.self, forKey: .deadlineReminderEnabled) ?? true
        periodicReminderEnabled = try c.decodeIfPresent(Bool.self, forKey: .periodicReminderEnabled) ?? false
        periodicIntervalHours = try c.decodeIfPresent(Int.self, forKey: .periodicIntervalHours) ?? 2
    }
}

struct ProjectItem: Codable, Identifiable, Hashable, Sendable {
    var id: UUID
    var name: String
    var colorHex: String
    var iconName: String

    init(id: UUID = UUID(), name: String, colorHex: String, iconName: String = "terminal.fill") {
        self.id = id
        self.name = name
        self.colorHex = colorHex
        self.iconName = iconName
    }
}

struct UserProfile: Codable, Sendable {
    var name: String
    var role: String
    var notificationsEnabled: Bool
    var periodicRemindersEnabled: Bool
    var reminderIntervalHours: Int

    init(
        name: String,
        role: String,
        notificationsEnabled: Bool,
        periodicRemindersEnabled: Bool = false,
        reminderIntervalHours: Int = 2
    ) {
        self.name = name
        self.role = role
        self.notificationsEnabled = notificationsEnabled
        self.periodicRemindersEnabled = periodicRemindersEnabled
        self.reminderIntervalHours = reminderIntervalHours
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.name = try container.decode(String.self, forKey: .name)
        self.role = try container.decode(String.self, forKey: .role)
        self.notificationsEnabled = try container.decode(Bool.self, forKey: .notificationsEnabled)
        self.periodicRemindersEnabled = try container.decodeIfPresent(Bool.self, forKey: .periodicRemindersEnabled) ?? false
        self.reminderIntervalHours = try container.decodeIfPresent(Int.self, forKey: .reminderIntervalHours) ?? 2
    }
}

struct AppDataSnapshot: Codable, Sendable {
    var tasks: [TaskItem]
    var projects: [ProjectItem]
    var profile: UserProfile
}
