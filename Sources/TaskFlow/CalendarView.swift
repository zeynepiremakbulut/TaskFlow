import SwiftUI

struct CalendarView: View {
    @Bindable var store: TaskStore
    @Binding var selectedTab: AppTab
    var onAddTask: (Date) -> Void
    var onEditTask: (TaskItem) -> Void

    @State private var selectedDate: Date = Date()
    @State private var selectedCategory: TaskCategory = .all
    @State private var showDatePickerPopover = false

    private let calendar = Calendar.current

    private var weekDays: [Date] {
        let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: selectedDate)?.start ?? selectedDate
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: startOfWeek) }
    }

    private var tasksForSelectedDate: [TaskItem] {
        store.tasks
            .filter { calendar.isDate($0.dueDate, inSameDayAs: selectedDate) }
            .filter { task in
                switch selectedCategory {
                case .all: return true
                case .courses: return task.category == .courses
                case .coding: return task.category == .coding
                case .personal: return task.category == .personal
                case .starred: return task.isStarred
                }
            }
            .sorted { $0.dueDate < $1.dueDate }
    }

    private var morningTasks: [TaskItem] {
        tasksForSelectedDate.filter { calendar.component(.hour, from: $0.dueDate) < 12 }
    }

    private var afternoonTasks: [TaskItem] {
        tasksForSelectedDate.filter {
            let h = calendar.component(.hour, from: $0.dueDate)
            return h >= 12 && h < 17
        }
    }

    private var eveningTasks: [TaskItem] {
        tasksForSelectedDate.filter { calendar.component(.hour, from: $0.dueDate) >= 17 }
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                topBar
                titleAndCalendarButton
                weekStrip
                categoryPills
                timelineSections
            }
            .padding(.horizontal, 28)
            .padding(.top, 16)
            .padding(.bottom, 100)
        }
    }

    private var topBar: some View {
        HStack {
            CircleIconButton(icon: "arrow.left", isAccent: false) {
                withAnimation(.spring(response: 0.3)) {
                    selectedTab = .home
                }
            }

            Spacer()

            Text(selectedDate.formatted(.dateTime.weekday(.abbreviated).month(.wide).day()))
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(AppTheme.textPrimary)

            Spacer()

            HStack(spacing: 10) {
                CircleIconButton(icon: "plus", isAccent: true) {
                    onAddTask(selectedDate)
                }

                Menu {
                    Button("Jump to Today") {
                        withAnimation { selectedDate = Date() }
                    }
                    Button("Reset Sample Data") {
                        store.resetToSampleData()
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(AppTheme.textPrimary)
                        .frame(width: 42, height: 42)
                        .background(
                            Circle()
                                .fill(AppTheme.cardElevated)
                                .overlay(Circle().stroke(AppTheme.cardBorder, lineWidth: 1))
                                .shadow(color: Color.black.opacity(0.25), radius: 8, x: 0, y: 4)
                        )
                }
                .menuStyle(.borderlessButton)
                .frame(width: 42, height: 42)
            }
        }
    }

    private var titleAndCalendarButton: some View {
        HStack(alignment: .center) {
            Text("Task Schedule")
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.textPrimary)

            Spacer()

            Button {
                showDatePickerPopover.toggle()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "calendar")
                        .font(.system(size: 14, weight: .semibold))
                    Text("Calendar")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                }
                .foregroundStyle(AppTheme.textPrimary)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(AppTheme.cardElevated)
                        .overlay(Capsule().stroke(AppTheme.cardBorder, lineWidth: 1))
                )
            }
            .buttonStyle(.plain)
            .popover(isPresented: $showDatePickerPopover, arrowEdge: .bottom) {
                DatePicker("Select Date", selection: $selectedDate, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .padding(14)
                    .frame(width: 300)
            }
        }
    }

    private var weekStrip: some View {
        HStack(spacing: 10) {
            ForEach(weekDays, id: \.self) { day in
                let isSelected = calendar.isDate(day, inSameDayAs: selectedDate)
                let weekdayText = day.formatted(.dateTime.weekday(.abbreviated))
                let dayNumber = day.formatted(.dateTime.day())

                Button {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
                        selectedDate = day
                    }
                } label: {
                    VStack(spacing: 8) {
                        Text(weekdayText)
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundStyle(isSelected ? AppTheme.textPrimary : AppTheme.textSecondary)

                        Text(dayNumber)
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .foregroundStyle(isSelected ? AppTheme.textOnAccent : AppTheme.textPrimary)
                            .frame(width: 34, height: 34)
                            .background(
                                Circle()
                                    .fill(isSelected ? AppTheme.limeAccent : Color.clear)
                            )
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(isSelected ? AppTheme.cardElevated : AppTheme.cardWhite.opacity(0.65))
                            .overlay(
                                RoundedRectangle(cornerRadius: 24, style: .continuous)
                                    .stroke(isSelected ? AppTheme.limeAccent.opacity(0.45) : AppTheme.cardBorder, lineWidth: 1)
                            )
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var categoryPills: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(TaskCategory.allCases) { category in
                    let isSelected = selectedCategory == category
                    Button {
                        withAnimation(.spring(response: 0.25)) {
                            selectedCategory = category
                        }
                    } label: {
                        HStack(spacing: 7) {
                            if category != .all {
                                Image(systemName: category.iconName)
                                    .font(.system(size: 12, weight: .semibold))
                            }
                            Text(category.rawValue)
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                        }
                        .foregroundStyle(isSelected ? AppTheme.textOnAccent : AppTheme.textPrimary)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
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
    }

    private var timelineSections: some View {
        VStack(alignment: .leading, spacing: 22) {
            if tasksForSelectedDate.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "calendar.badge.plus")
                        .font(.system(size: 28))
                        .foregroundStyle(AppTheme.textSecondary)
                    Text("No tasks scheduled for this day")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.textPrimary)
                    Button("Schedule a Task") {
                        onAddTask(selectedDate)
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.textOnAccent)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(AppTheme.limeAccent))
                }
                .frame(maxWidth: .infinity)
                .padding(32)
                .background(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(AppTheme.cardWhite)
                        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(AppTheme.cardBorder, lineWidth: 1))
                )
            } else {
                if !morningTasks.isEmpty {
                    timelineGroup(title: "Morning", icon: "sun.max", tasks: morningTasks)
                }
                if !afternoonTasks.isEmpty {
                    timelineGroup(title: "Afternoon", icon: "sun.haze", tasks: afternoonTasks)
                }
                if !eveningTasks.isEmpty {
                    timelineGroup(title: "Evening", icon: "moon.stars", tasks: eveningTasks)
                }
            }
        }
    }

    private func timelineGroup(title: String, icon: String, tasks: [TaskItem]) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                HStack(spacing: 7) {
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(AppTheme.limeAccent)
                    Text(title)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.textPrimary)
                }
                Spacer()
                if calendar.isDateInToday(selectedDate) {
                    Text("Today")
                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }

            VStack(spacing: 14) {
                ForEach(tasks) { task in
                    ScheduleTaskRow(
                        task: task,
                        onCycleStatus: { store.cycleStatus(for: task.id) },
                        onEdit: { onEditTask(task) }
                    )
                }
            }
        }
    }
}

struct ScheduleTaskRow: View {
    let task: TaskItem
    let onCycleStatus: () -> Void
    let onEdit: () -> Void

    private var hourText: String {
        task.dueDate.formatted(.dateTime.hour(.defaultDigits(amPM: .omitted)).minute())
    }

    private var amPmText: String {
        let str = task.dueDate.formatted(.dateTime.hour().minute())
        return str.uppercased().contains("PM") ? "PM" : "AM"
    }

    private var timeRangeText: String {
        "\(task.dueDate.formatted(date: .omitted, time: .shortened)) - \(task.endTime.formatted(date: .omitted, time: .shortened))"
    }

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(spacing: 6) {
                Text(hourText)
                    .font(.system(size: 15, weight: .bold, design: .monospaced))
                    .foregroundStyle(AppTheme.textPrimary)
                Text(amPmText)
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(AppTheme.textSecondary)
                RoundedRectangle(cornerRadius: 1)
                    .fill(Color.white.opacity(0.14))
                    .frame(width: 1.5)
                    .frame(minHeight: 42, maxHeight: .infinity)
            }
            .frame(width: 56)
            .padding(.top, 14)

            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(task.title)
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.textPrimary)

                        if !task.description.isEmpty {
                            Text(task.description)
                                .font(.system(size: 12, design: .rounded))
                                .foregroundStyle(AppTheme.textSecondary)
                                .lineLimit(2)
                        }
                    }
                    Spacer()
                    PriorityBadge(priority: task.priority)
                }

                HStack(spacing: 6) {
                    Image(systemName: "clock")
                        .font(.system(size: 11))
                        .foregroundStyle(AppTheme.textSecondary)
                    Text(timeRangeText)
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundStyle(AppTheme.textSecondary)
                }

                HStack {
                    CollaboratorStack(count: task.collaboratorCount)
                    Spacer()
                    if task.hasMeetingLink {
                        Button(action: onCycleStatus) {
                            HStack(spacing: 6) {
                                Image(systemName: "video.fill")
                                    .font(.system(size: 11))
                                Text("Meet")
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(AppTheme.meetBlue))
                        }
                        .buttonStyle(.plain)
                    } else {
                        Button(action: onCycleStatus) {
                            HStack(spacing: 6) {
                                Image(systemName: task.status == .done ? "checkmark.circle.fill" : "clock.fill")
                                    .font(.system(size: 11))
                                Text(task.status.rawValue)
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(task.status == .done ? AppTheme.lowGreen : AppTheme.purpleTag)
                            )
                        }
                        .buttonStyle(.plain)
                    }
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
                    .shadow(color: Color.black.opacity(0.22), radius: 12, x: 0, y: 5)
            )
            .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .onTapGesture(perform: onEdit)
        }
    }
}
