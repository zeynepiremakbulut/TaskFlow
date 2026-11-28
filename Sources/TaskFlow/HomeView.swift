import SwiftUI

struct HomeView: View {
    @Bindable var store: TaskStore
    @Binding var selectedTab: AppTab
    var onAddTask: () -> Void
    var onEditTask: (TaskItem) -> Void
    var onOpenAIPlanner: () -> Void

    @State private var selectedStatus: TaskStatus = .todo
    @State private var showNotifications = false

    private var initials: String {
        let parts = store.profile.name.split(separator: " ")
        let letters = parts.prefix(2).compactMap { $0.first }
        return letters.isEmpty ? "ZN" : String(letters).uppercased()
    }

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        default: return "Good Evening"
        }
    }

    private var filteredTasks: [TaskItem] {
        store.tasks.filter { $0.status == selectedStatus }
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                headerBar
                heroAndProgressSection
                todaysTasksSection
            }
            .padding(.horizontal, 28)
            .padding(.top, 16)
            .padding(.bottom, 100)
        }
    }

    private var headerBar: some View {
        HStack {
            HStack(spacing: 12) {
                UserAvatarCircle(initials: initials, size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text(greetingText)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(AppTheme.textSecondary)
                    HStack(spacing: 8) {
                        Text(store.profile.name)
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.textPrimary)
                        Text(store.profile.role)
                            .font(.system(size: 11, weight: .medium, design: .monospaced))
                            .foregroundStyle(AppTheme.limeAccent)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(AppTheme.limeAccent.opacity(0.14)))
                    }
                }
            }

            Spacer()

            HStack(spacing: 10) {
                Button(action: onOpenAIPlanner) {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 13, weight: .semibold))
                        Text("AI Plan")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(AppTheme.purpleTag)
                    .padding(.horizontal, 14)
                    .frame(height: 42)
                    .background(
                        Capsule()
                            .fill(AppTheme.purpleTagBg)
                            .overlay(Capsule().stroke(AppTheme.purpleTag.opacity(0.5), lineWidth: 1))
                    )
                }
                .buttonStyle(.plain)
                .help("Open Local AI Planner (⌘K)")

                CircleIconButton(icon: "plus", isAccent: true, action: onAddTask)

                CircleIconButton(icon: "bell", isAccent: false) {
                    showNotifications.toggle()
                }
                .popover(isPresented: $showNotifications, arrowEdge: .bottom) {
                    notificationsPopover
                }
            }
        }
    }

    private var notificationsPopover: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Upcoming Deadlines")
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.textPrimary)
            let pending = store.tasks.filter { $0.status != .done }.prefix(4)
            if pending.isEmpty {
                Text("All caught up! Zero pending tasks.")
                    .font(.system(size: 13, design: .rounded))
                    .foregroundStyle(AppTheme.textSecondary)
            } else {
                ForEach(Array(pending)) { task in
                    HStack(spacing: 10) {
                        Circle()
                            .fill(AppTheme.priorityColor(task.priority))
                            .frame(width: 8, height: 8)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(task.title)
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundStyle(AppTheme.textPrimary)
                                .lineLimit(1)
                            Text(task.dueDate.formatted(date: .abbreviated, time: .shortened))
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundStyle(AppTheme.textSecondary)
                        }
                        Spacer()
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .padding(16)
        .frame(width: 290)
        .background(AppTheme.darkSurfaceSecondary)
    }

    private var heroAndProgressSection: some View {
        HStack(alignment: .center, spacing: 24) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Let's Build &\nShip Today")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.textPrimary)
                    .lineSpacing(2)

                Text("\(store.pendingTaskCount) active tasks across \(store.projects.count) courses & repos.")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(AppTheme.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            progressCard
                .frame(width: 390)
        }
    }

    private var progressCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Today's Progress")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(AppTheme.textPrimary)
                Spacer()
                Text("sprint.status")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(AppTheme.limeAccent)
            }

            HStack(spacing: 24) {
                CircularProgressRing(percentage: store.completionPercentage, size: 104, lineWidth: 12)

                VStack(alignment: .leading, spacing: 12) {
                    progressStatRow(
                        icon: "terminal",
                        value: "\(store.totalTaskCount)",
                        label: "Total Tasks"
                    )
                    progressStatRow(
                        icon: "checkmark.circle",
                        value: "\(store.completedTaskCount)",
                        label: "Completed"
                    )
                    progressStatRow(
                        icon: "clock",
                        value: "\(store.pendingTaskCount)",
                        label: "Pending"
                    )
                }
                Spacer(minLength: 0)
            }
        }
        .padding(22)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "#1B1D26"), Color(hex: "#111218")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.35), radius: 22, x: 0, y: 10)
        )
    }

    private func progressStatRow(icon: String, value: String, label: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(AppTheme.limeAccent)
                .frame(width: 28, height: 28)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.white.opacity(0.07))
                )

            VStack(alignment: .leading, spacing: 1) {
                Text(value)
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundStyle(AppTheme.textPrimary)
                Text(label)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(AppTheme.textSecondary)
            }
        }
    }

    private var todaysTasksSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 10) {
                Text("Today's Tasks")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.textPrimary)

                Spacer()

                if !store.tasks.isEmpty {
                    Button {
                        withAnimation(.spring(response: 0.3)) {
                            store.clearAllTasks()
                        }
                    } label: {
                        Text("Clear All")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(AppTheme.highRed)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(AppTheme.highRedBg)
                            )
                    }
                    .buttonStyle(.plain)
                }

                Button {
                    withAnimation(.spring(response: 0.3)) {
                        selectedTab = .calendar
                    }
                } label: {
                    Text("View Schedule →")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(AppTheme.textPrimary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(AppTheme.cardElevated)
                                .overlay(Capsule().stroke(AppTheme.cardBorder, lineWidth: 1))
                        )
                }
                .buttonStyle(.plain)
            }

            // Status filter pills
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(TaskStatus.allCases) { status in
                        let isSelected = selectedStatus == status
                        let count = store.count(for: status)
                        Button {
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
                                selectedStatus = status
                            }
                        } label: {
                            HStack(spacing: 8) {
                                Text("\(count)")
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundStyle(isSelected ? AppTheme.limeAccent : AppTheme.textPrimary)
                                    .frame(width: 24, height: 24)
                                    .background(
                                        Circle()
                                            .fill(isSelected ? AppTheme.textOnAccent : Color.white.opacity(0.08))
                                    )

                                Text(status.rawValue)
                                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                                    .foregroundStyle(isSelected ? AppTheme.textOnAccent : AppTheme.textPrimary)
                            }
                            .padding(.leading, 6)
                            .padding(.trailing, 14)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(isSelected ? AppTheme.limeAccent : AppTheme.cardWhite)
                                    .overlay(
                                        Capsule()
                                            .stroke(isSelected ? Color.clear : AppTheme.cardBorder, lineWidth: 1)
                                    )
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if filteredTasks.isEmpty {
                emptyTasksCard
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 310), spacing: 16)], spacing: 16) {
                    ForEach(filteredTasks) { task in
                        HomeTaskCard(
                            task: task,
                            onCycleStatus: { store.cycleStatus(for: task.id) },
                            onEdit: { onEditTask(task) },
                            onDelete: { store.deleteTask(id: task.id) }
                        )
                    }
                }
            }
        }
    }

    private var emptyTasksCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text("No tasks in \(selectedStatus.rawValue)")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.textPrimary)
                Text("Press + or ⌘N to create a new task.")
                    .font(.system(size: 13, design: .rounded))
                    .foregroundStyle(AppTheme.textSecondary)
            }
            Spacer()
            Button("Add Task", action: onAddTask)
                .buttonStyle(.plain)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.textOnAccent)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Capsule().fill(AppTheme.limeAccent))
        }
        .padding(22)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(AppTheme.cardWhite)
                .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(AppTheme.cardBorder, lineWidth: 1))
        )
    }
}

struct HomeTaskCard: View {
    let task: TaskItem
    let onCycleStatus: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    private var timeRangeText: String {
        let start = task.dueDate.formatted(date: .omitted, time: .shortened)
        let end = task.endTime.formatted(date: .omitted, time: .shortened)
        return "\(start) - \(end)"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                PriorityBadge(priority: task.priority)

                Text(task.projectName)
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(AppTheme.purpleTag)
                    .lineLimit(1)

                Spacer()
                HStack(spacing: 6) {
                    Button(action: onDelete) {
                        Image(systemName: "trash")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(AppTheme.highRed)
                            .frame(width: 28, height: 28)
                            .background(Circle().fill(AppTheme.highRedBg))
                    }
                    .buttonStyle(.plain)

                    Button(action: onEdit) {
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(AppTheme.textPrimary)
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(AppTheme.cardElevated))
                    }
                    .buttonStyle(.plain)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(task.title)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.textPrimary)
                    .lineLimit(1)

                if !task.description.isEmpty {
                    Text(task.description)
                        .font(.system(size: 12, design: .rounded))
                        .foregroundStyle(AppTheme.textSecondary)
                        .lineLimit(2)
                }
            }

            if !task.tags.isEmpty {
                HStack(spacing: 6) {
                    ForEach(task.tags.prefix(3), id: \.self) { tag in
                        Text("#\(tag)")
                            .font(.system(size: 10, weight: .medium, design: .monospaced))
                            .foregroundStyle(AppTheme.purpleTag)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(AppTheme.purpleTagBg))
                    }
                }
            }

            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "clock")
                        .font(.system(size: 12))
                        .foregroundStyle(AppTheme.textSecondary)
                    Text(timeRangeText)
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundStyle(AppTheme.textSecondary)
                }

                Spacer()

                CollaboratorStack(count: task.collaboratorCount)
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(AppTheme.cardWhite)
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(AppTheme.cardBorder, lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.22), radius: 14, x: 0, y: 6)
        )
        .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .onTapGesture(perform: onEdit)
        .contextMenu {
            Button("Advance Status (\(task.status.nextStatus.rawValue))", action: onCycleStatus)
            Button("Edit Task", action: onEdit)
            Divider()
            Button("Delete Task", role: .destructive, action: onDelete)
        }
    }
}
