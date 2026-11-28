import SwiftUI

struct ProjectsView: View {
    @Bindable var store: TaskStore
    var onAddTask: () -> Void
    var onEditTask: (TaskItem) -> Void

    @State private var newProjectName = ""
    @State private var selectedIcon = "terminal.fill"
    @State private var selectedColorHex = "#C5E063"
    @State private var selectedProjectName: String?
    @State private var reminderPopoverProjectID: UUID?
    @State private var bulkDeadlineEnabled = true
    @State private var bulkPeriodicEnabled = true
    @State private var bulkIntervalHours = 2

    private let iconOptions = [
        "terminal.fill",
        "cpu",
        "chevron.left.forwardslash.chevron.right",
        "function",
        "book.closed.fill",
        "folder.fill"
    ]

    private let colorOptions = [
        "#C5E063",
        "#A78BFA",
        "#3B82F6",
        "#FBBF24",
        "#F472B6",
        "#34D399"
    ]

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                headerAndCreateBar
                projectsGrid
                selectedProjectTasksSection
            }
            .padding(.horizontal, 28)
            .padding(.top, 20)
            .padding(.bottom, 100)
        }
    }

    private var headerAndCreateBar: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Courses & Projects")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.textPrimary)
                    Text("Add, organize, or remove labs, courses, and repositories")
                        .font(.system(size: 14, design: .rounded))
                        .foregroundStyle(AppTheme.textSecondary)
                }
                Spacer()
            }

            HStack(spacing: 12) {
                // Icon picker menu
                Menu {
                    ForEach(iconOptions, id: \.self) { icon in
                        Button {
                            selectedIcon = icon
                        } label: {
                            Label(icon, systemImage: icon)
                        }
                    }
                } label: {
                    Image(systemName: selectedIcon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color(hex: selectedColorHex))
                        .frame(width: 38, height: 38)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(Color(hex: selectedColorHex).opacity(0.16))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(AppTheme.cardBorder, lineWidth: 1)
                                )
                        )
                }
                .menuStyle(.borderlessButton)
                .frame(width: 38, height: 38)

                // Color dots
                HStack(spacing: 6) {
                    ForEach(colorOptions, id: \.self) { hex in
                        Button {
                            selectedColorHex = hex
                        } label: {
                            Circle()
                                .fill(Color(hex: hex))
                                .frame(width: 16, height: 16)
                                .overlay(
                                    Circle()
                                        .stroke(Color.white, lineWidth: selectedColorHex == hex ? 2 : 0)
                                        .padding(-2)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }

                TextField("New course or repo name (e.g. Computer Networks)...", text: $newProjectName)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13, design: .rounded))
                    .foregroundStyle(AppTheme.textPrimary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(
                        Capsule()
                            .fill(AppTheme.inputSurface)
                            .overlay(Capsule().stroke(AppTheme.cardBorder, lineWidth: 1))
                    )
                    .onSubmit(createProject)

                Button(action: createProject) {
                    Text("+ Add")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.textOnAccent)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(AppTheme.limeAccent))
                }
                .buttonStyle(.plain)
                .disabled(newProjectName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .opacity(newProjectName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.55 : 1)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(AppTheme.cardWhite)
                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(AppTheme.cardBorder, lineWidth: 1))
            )
        }
    }

    private var projectsGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 260), spacing: 16)], spacing: 16) {
            ForEach(store.projects) { project in
                let projectTasks = store.tasks.filter { $0.projectName == project.name }
                let doneCount = projectTasks.filter { $0.status == .done }.count
                let progress = projectTasks.isEmpty ? 0.0 : Double(doneCount) / Double(projectTasks.count)
                let isSelected = selectedProjectName == project.name

                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Image(systemName: project.iconName)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Color(hex: project.colorHex))
                            .frame(width: 40, height: 40)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(Color(hex: project.colorHex).opacity(0.16))
                            )

                        Spacer()

                        Text("\(projectTasks.count) tasks")
                            .font(.system(size: 12, weight: .semibold, design: .monospaced))
                            .foregroundStyle(AppTheme.textSecondary)

                        Button {
                            reminderPopoverProjectID = project.id
                        } label: {
                            Image(systemName: "bell.badge")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(AppTheme.purpleTag)
                                .frame(width: 30, height: 30)
                                .background(Circle().fill(AppTheme.purpleTagBg))
                        }
                        .buttonStyle(.plain)
                        .help("Assign reminders to all tasks in \(project.name)")
                        .popover(
                            isPresented: Binding(
                                get: { reminderPopoverProjectID == project.id },
                                set: { if !$0 { reminderPopoverProjectID = nil } }
                            ),
                            arrowEdge: .bottom
                        ) {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Bulk Reminders: \(project.name)")
                                    .font(.system(size: 13, weight: .bold, design: .rounded))
                                    .foregroundStyle(AppTheme.textPrimary)

                                Toggle("Deadline Reminder (15m before)", isOn: $bulkDeadlineEnabled)
                                    .toggleStyle(.switch)
                                    .font(.system(size: 12, design: .rounded))

                                Toggle("Periodic Reminder (Ara Sıra)", isOn: $bulkPeriodicEnabled)
                                    .toggleStyle(.switch)
                                    .font(.system(size: 12, design: .rounded))

                                IntervalSelectorView(hours: $bulkIntervalHours)
                                    .opacity(bulkPeriodicEnabled ? 1.0 : 0.55)

                                Button {
                                    store.applyRemindersToProject(
                                        projectName: project.name,
                                        deadlineEnabled: bulkDeadlineEnabled,
                                        periodicEnabled: bulkPeriodicEnabled,
                                        intervalHours: bulkIntervalHours
                                    )
                                    reminderPopoverProjectID = nil
                                } label: {
                                    Text("Apply to All \(projectTasks.count) Tasks")
                                        .font(.system(size: 12, weight: .bold, design: .rounded))
                                        .foregroundStyle(AppTheme.textOnAccent)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(Capsule().fill(AppTheme.limeAccent))
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(16)
                            .frame(width: 305)
                            .background(AppTheme.darkSurfaceSecondary)
                        }

                        Button {
                            deleteProject(project)
                        } label: {
                            Image(systemName: "trash")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(AppTheme.highRed)
                                .frame(width: 30, height: 30)
                                .background(Circle().fill(AppTheme.highRedBg))
                        }
                        .buttonStyle(.plain)
                        .help("Delete \(project.name)")
                    }

                    Text(project.name)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.textPrimary)
                        .lineLimit(1)

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Progress")
                                .font(.system(size: 11, weight: .medium, design: .rounded))
                                .foregroundStyle(AppTheme.textSecondary)
                            Spacer()
                            Text("\(Int(progress * 100))%")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundStyle(AppTheme.textPrimary)
                        }
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Color.white.opacity(0.08))
                                Capsule()
                                    .fill(Color(hex: project.colorHex))
                                    .frame(width: geo.size.width * progress)
                            }
                        }
                        .frame(height: 7)
                    }
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(AppTheme.cardWhite)
                        .overlay(
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .stroke(isSelected ? AppTheme.limeAccent : AppTheme.cardBorder, lineWidth: isSelected ? 1.8 : 1)
                        )
                        .shadow(color: Color.black.opacity(0.22), radius: 12, x: 0, y: 5)
                )
                .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .onTapGesture {
                    withAnimation(.spring(response: 0.28)) {
                        selectedProjectName = (selectedProjectName == project.name) ? nil : project.name
                    }
                }
                .contextMenu {
                    Button("Delete Course / Project", role: .destructive) {
                        deleteProject(project)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var selectedProjectTasksSection: some View {
        if let selectedProjectName {
            let matching = store.tasks.filter { $0.projectName == selectedProjectName }
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("\(selectedProjectName) Tasks")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.textPrimary)
                    Spacer()
                    Button("Add Task", action: onAddTask)
                        .buttonStyle(.plain)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.textOnAccent)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(AppTheme.limeAccent))
                }

                if matching.isEmpty {
                    Text("No tasks in this workspace yet.")
                        .font(.system(size: 13, design: .rounded))
                        .foregroundStyle(AppTheme.textSecondary)
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(AppTheme.cardWhite)
                                .overlay(RoundedRectangle(cornerRadius: 18).stroke(AppTheme.cardBorder, lineWidth: 1))
                        )
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 300), spacing: 14)], spacing: 14) {
                        ForEach(matching) { task in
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
    }

    private func createProject() {
        store.addProject(name: newProjectName, colorHex: selectedColorHex, iconName: selectedIcon)
        newProjectName = ""
    }

    private func deleteProject(_ project: ProjectItem) {
        withAnimation(.spring(response: 0.25)) {
            if selectedProjectName == project.name {
                selectedProjectName = nil
            }
            store.deleteProject(id: project.id)
        }
    }
}
