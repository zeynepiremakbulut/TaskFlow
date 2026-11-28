import SwiftUI

struct TaskEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var store: TaskStore

    let existingTask: TaskItem?
    let initialDate: Date

    @State private var title: String
    @State private var description: String
    @State private var dueDate: Date
    @State private var priority: TaskPriority
    @State private var status: TaskStatus
    @State private var projectName: String
    @State private var category: TaskCategory
    @State private var tags: [String]
    @State private var hasMeetingLink: Bool
    @State private var isStarred: Bool
    @State private var deadlineReminderEnabled: Bool
    @State private var periodicReminderEnabled: Bool
    @State private var periodicIntervalHours: Int

    @State private var showAddTagPopover = false
    @State private var newTagText = ""

    init(store: TaskStore, existingTask: TaskItem? = nil, initialDate: Date = Date()) {
        self.store = store
        self.existingTask = existingTask
        self.initialDate = initialDate

        _title = State(initialValue: existingTask?.title ?? "")
        _description = State(initialValue: existingTask?.description ?? "")
        _dueDate = State(initialValue: existingTask?.dueDate ?? initialDate)
        _priority = State(initialValue: existingTask?.priority ?? .medium)
        _status = State(initialValue: existingTask?.status ?? .todo)
        _projectName = State(initialValue: existingTask?.projectName ?? store.projects.first?.name ?? "OS Lab (C / POSIX)")
        _category = State(initialValue: existingTask?.category ?? .coding)
        _tags = State(initialValue: existingTask?.tags ?? ["C", "Lab", "Code"])
        _hasMeetingLink = State(initialValue: existingTask?.hasMeetingLink ?? false)
        _isStarred = State(initialValue: existingTask?.isStarred ?? false)
        _deadlineReminderEnabled = State(initialValue: existingTask?.deadlineReminderEnabled ?? true)
        _periodicReminderEnabled = State(initialValue: existingTask?.periodicReminderEnabled ?? false)
        _periodicIntervalHours = State(initialValue: existingTask?.periodicIntervalHours ?? 2)
    }

    var body: some View {
        ZStack {
            PastelMeshBackground()

            VStack(spacing: 0) {
                topBar
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    .padding(.bottom, 12)

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        fieldSection("Task Title") {
                            TextField("Implement Mutex & Thread Pool", text: $title)
                                .textFieldStyle(.plain)
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundStyle(AppTheme.textPrimary)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 14)
                                .background(
                                    Capsule()
                                        .fill(AppTheme.inputSurface)
                                        .overlay(Capsule().stroke(AppTheme.cardBorder, lineWidth: 1))
                                )
                        }

                        fieldSection("Description") {
                            ZStack(alignment: .topLeading) {
                                if description.isEmpty {
                                    Text("Notes, repo branch, or lab requirements...")
                                        .font(.system(size: 13, design: .rounded))
                                        .foregroundStyle(AppTheme.textSecondary.opacity(0.65))
                                        .padding(.horizontal, 18)
                                        .padding(.vertical, 14)
                                }
                                TextEditor(text: $description)
                                    .font(.system(size: 13, design: .rounded))
                                    .foregroundStyle(AppTheme.textPrimary)
                                    .scrollContentBackground(.hidden)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 10)
                            }
                            .frame(height: 84)
                            .background(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .fill(AppTheme.inputSurface)
                                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(AppTheme.cardBorder, lineWidth: 1))
                            )
                        }

                        fieldSection("Due Date & time") {
                            HStack(spacing: 12) {
                                HStack(spacing: 8) {
                                    Image(systemName: "calendar")
                                        .font(.system(size: 13))
                                        .foregroundStyle(AppTheme.limeAccent)
                                    DatePicker("", selection: $dueDate, displayedComponents: .date)
                                        .labelsHidden()
                                        .datePickerStyle(.compact)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(
                                    Capsule()
                                        .fill(AppTheme.inputSurface)
                                        .overlay(Capsule().stroke(AppTheme.cardBorder, lineWidth: 1))
                                )

                                HStack(spacing: 8) {
                                    Image(systemName: "clock")
                                        .font(.system(size: 13))
                                        .foregroundStyle(AppTheme.limeAccent)
                                    DatePicker("", selection: $dueDate, displayedComponents: .hourAndMinute)
                                        .labelsHidden()
                                        .datePickerStyle(.compact)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(
                                    Capsule()
                                        .fill(AppTheme.inputSurface)
                                        .overlay(Capsule().stroke(AppTheme.cardBorder, lineWidth: 1))
                                )
                            }
                        }

                        fieldSection("Priority") {
                            HStack(spacing: 10) {
                                ForEach(TaskPriority.allCases) { item in
                                    let isSelected = priority == item
                                    Button {
                                        withAnimation(.spring(response: 0.25)) {
                                            priority = item
                                        }
                                    } label: {
                                        Text(item.rawValue)
                                            .font(.system(size: 13, weight: isSelected ? .bold : .medium, design: .rounded))
                                            .foregroundStyle(AppTheme.priorityColor(item))
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 12)
                                            .background(
                                                Capsule()
                                                    .fill(AppTheme.priorityBg(item))
                                                    .overlay(
                                                        Capsule()
                                                            .stroke(
                                                                AppTheme.priorityColor(item).opacity(isSelected ? 0.95 : 0.25),
                                                                lineWidth: isSelected ? 1.8 : 1
                                                            )
                                                    )
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        HStack(spacing: 12) {
                            fieldSection("Course / Project") {
                                Menu {
                                    ForEach(store.projects) { proj in
                                        Button(proj.name) {
                                            projectName = proj.name
                                        }
                                    }
                                } label: {
                                    HStack(spacing: 10) {
                                        Image(systemName: "terminal.fill")
                                            .font(.system(size: 13))
                                            .foregroundStyle(AppTheme.purpleTag)
                                        Text(projectName)
                                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                                            .foregroundStyle(AppTheme.textPrimary)
                                        Spacer()
                                        Image(systemName: "chevron.down")
                                            .font(.system(size: 11, weight: .semibold))
                                            .foregroundStyle(AppTheme.textSecondary)
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 13)
                                    .background(
                                        Capsule()
                                            .fill(AppTheme.inputSurface)
                                            .overlay(Capsule().stroke(AppTheme.cardBorder, lineWidth: 1))
                                    )
                                }
                                .menuStyle(.borderlessButton)
                            }

                            fieldSection("Category") {
                                Menu {
                                    ForEach([TaskCategory.coding, .courses, .personal]) { cat in
                                        Button(cat.rawValue) { category = cat }
                                    }
                                } label: {
                                    HStack {
                                        Text(category.rawValue)
                                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                                            .foregroundStyle(AppTheme.textPrimary)
                                        Spacer()
                                        Image(systemName: "chevron.down")
                                            .font(.system(size: 11, weight: .semibold))
                                            .foregroundStyle(AppTheme.textSecondary)
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 13)
                                    .background(
                                        Capsule()
                                            .fill(AppTheme.inputSurface)
                                            .overlay(Capsule().stroke(AppTheme.cardBorder, lineWidth: 1))
                                    )
                                }
                                .menuStyle(.borderlessButton)
                            }
                            .frame(width: 140)
                        }

                        if existingTask != nil {
                            fieldSection("Status") {
                                Menu {
                                    ForEach(TaskStatus.allCases) { st in
                                        Button(st.rawValue) { status = st }
                                    }
                                } label: {
                                    HStack {
                                        Text(status.rawValue)
                                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                                            .foregroundStyle(AppTheme.textPrimary)
                                        Spacer()
                                        Image(systemName: "chevron.down")
                                            .font(.system(size: 11, weight: .semibold))
                                            .foregroundStyle(AppTheme.textSecondary)
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 13)
                                    .background(
                                        Capsule()
                                            .fill(AppTheme.inputSurface)
                                            .overlay(Capsule().stroke(AppTheme.cardBorder, lineWidth: 1))
                                    )
                                }
                                .menuStyle(.borderlessButton)
                            }
                        }

                        fieldSection("Tags") {
                            FlowTagsRow(
                                tags: tags,
                                onRemove: { tag in
                                    tags.removeAll { $0 == tag }
                                },
                                onAddTap: {
                                    showAddTagPopover = true
                                }
                            )
                            .popover(isPresented: $showAddTagPopover) {
                                HStack(spacing: 8) {
                                    TextField("Tag (e.g. C++, Exam)...", text: $newTagText)
                                        .textFieldStyle(.roundedBorder)
                                        .frame(width: 150)
                                        .onSubmit(appendTag)
                                    Button("Add", action: appendTag)
                                        .buttonStyle(.borderedProminent)
                                }
                                .padding(12)
                            }
                        }

                        HStack(spacing: 18) {
                            Toggle("Meeting Call", isOn: $hasMeetingLink)
                                .toggleStyle(.switch)
                                .font(.system(size: 12, weight: .medium, design: .rounded))

                            Toggle("Starred", isOn: $isStarred)
                                .toggleStyle(.switch)
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                        }
                        .foregroundStyle(AppTheme.textPrimary)
                        .padding(.top, 2)

                        fieldSection("Task Reminders (Mac Notifications)") {
                            VStack(alignment: .leading, spacing: 10) {
                                Toggle("Deadline Reminder (15 min before)", isOn: $deadlineReminderEnabled)
                                    .toggleStyle(.switch)
                                    .font(.system(size: 12, weight: .medium, design: .rounded))

                                Toggle("Periodic Reminder (Ara Sıra Hatırlat)", isOn: $periodicReminderEnabled)
                                    .toggleStyle(.switch)
                                    .font(.system(size: 12, weight: .medium, design: .rounded))

                                IntervalSelectorView(hours: $periodicIntervalHours)
                                    .opacity(periodicReminderEnabled ? 1.0 : 0.55)
                            }
                            .foregroundStyle(AppTheme.textPrimary)
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(AppTheme.inputSurface)
                                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(AppTheme.cardBorder, lineWidth: 1))
                            )
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 20)
                }

                bottomActionBar
                    .padding(.horizontal, 24)
                    .padding(.bottom, 20)
                    .padding(.top, 8)
            }
        }
        .frame(width: 500, height: 680)
        .preferredColorScheme(.dark)
    }

    private var topBar: some View {
        HStack {
            CircleIconButton(icon: "xmark", isAccent: false, size: 38) {
                dismiss()
            }
            Spacer()
            Text(existingTask == nil ? "Add New Task" : "Edit Task")
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.textPrimary)
            Spacer()
            CircleIconButton(icon: "checkmark", isAccent: true, size: 38) {
                saveTask()
            }
        }
    }

    private var bottomActionBar: some View {
        HStack(spacing: 12) {
            if let existingTask {
                Button {
                    store.deleteTask(id: existingTask.id)
                    dismiss()
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(AppTheme.highRed)
                        .frame(width: 52, height: 52)
                        .background(Circle().fill(AppTheme.highRedBg))
                }
                .buttonStyle(.plain)
            }

            Button(action: saveTask) {
                Text(existingTask == nil ? "Create Task" : "Save Changes")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.textOnAccent)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(
                        Capsule()
                            .fill(AppTheme.limeAccent)
                            .shadow(color: AppTheme.limeAccent.opacity(0.28), radius: 14, x: 0, y: 6)
                    )
            }
            .buttonStyle(.plain)
        }
    }

    private func fieldSection<Content: View>(_ label: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(AppTheme.textPrimary)
            content()
        }
    }

    private func appendTag() {
        let trimmed = newTagText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty && !tags.contains(trimmed) {
            tags.append(trimmed)
        }
        newTagText = ""
        showAddTagPopover = false
    }

    private func saveTask() {
        let finalTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !finalTitle.isEmpty else { return }

        if var edited = existingTask {
            edited.title = finalTitle
            edited.description = description
            edited.dueDate = dueDate
            edited.endTime = dueDate.addingTimeInterval(3600)
            edited.priority = priority
            edited.status = status
            edited.projectName = projectName
            edited.category = category
            edited.tags = tags
            edited.hasMeetingLink = hasMeetingLink
            edited.isStarred = isStarred
            edited.deadlineReminderEnabled = deadlineReminderEnabled
            edited.periodicReminderEnabled = periodicReminderEnabled
            edited.periodicIntervalHours = periodicIntervalHours
            store.updateTask(edited)
        } else {
            let newTask = TaskItem(
                title: finalTitle,
                description: description,
                dueDate: dueDate,
                endTime: dueDate.addingTimeInterval(3600),
                priority: priority,
                status: .todo,
                projectName: projectName,
                category: category,
                tags: tags,
                isStarred: isStarred,
                hasMeetingLink: hasMeetingLink,
                collaboratorCount: 2,
                deadlineReminderEnabled: deadlineReminderEnabled,
                periodicReminderEnabled: periodicReminderEnabled,
                periodicIntervalHours: periodicIntervalHours
            )
            store.addTask(newTask)
        }
        dismiss()
    }
}

struct FlowTagsRow: View {
    let tags: [String]
    let onRemove: (String) -> Void
    let onAddTap: () -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(tags, id: \.self) { tag in
                    HStack(spacing: 6) {
                        Text("#\(tag)")
                            .font(.system(size: 12, weight: .semibold, design: .monospaced))
                            .foregroundStyle(AppTheme.purpleTag)
                        Button {
                            onRemove(tag)
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(AppTheme.purpleTag)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(AppTheme.purpleTagBg)
                            .overlay(
                                Capsule()
                                    .stroke(AppTheme.purpleTag.opacity(0.55), lineWidth: 1)
                            )
                    )
                }

                Button(action: onAddTap) {
                    Text("+ Add")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(AppTheme.textPrimary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(AppTheme.inputSurface)
                                .overlay(Capsule().stroke(AppTheme.cardBorder, lineWidth: 1))
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }
}
